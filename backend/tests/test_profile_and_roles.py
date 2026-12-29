"""TID20, TID21 and TID22, on the API side."""

import json
from datetime import UTC, datetime
from pathlib import Path

import pytest

from app.core.errors import ApiError
from app.core.firebase import get_account_deleter
from app.main import app
from app.modules.accounts.schemas import DISTRICTS

APP_LIST = Path(__file__).parents[2] / "mobile/assets/districts.json"

# TID20: profile


def test_profile_can_be_changed_field_by_field(client, login, db):
    db.crops.insert_many([{"_id": "wheat"}, {"_id": "cotton"}])
    headers = login("farmer")
    before = client.get("/users/me", headers=headers).json()
    assert (before["district"], before["main_crops"]) == (None, [])

    change = {"district": "multan", "main_crops": ["wheat", "cotton", "wheat"]}
    assert client.patch("/users/me", json=change, headers=headers).status_code == 200
    client.patch("/users/me", json={"name": "Ali Raza", "language": "ur"}, headers=headers)
    after = client.get("/users/me", headers=headers).json()
    assert after == before | {
        "name": "Ali Raza",
        "language": "ur",
        "district": "multan",
        "main_crops": ["wheat", "cotton"],
    }
    client.patch("/users/me", json={"district": None}, headers=headers)
    assert client.get("/users/me", headers=headers).json()["district"] is None


@pytest.mark.parametrize(
    "change",
    [
        {"district": "London"},
        {"name": "A"},
        {"name": None},
        {"language": "fr"},
        {"main_crops": ["banana"]},
        {"role": "administrator"},
        {"phone": "+923001111111"},
    ],
)
def test_wrong_profile_values_are_refused(client, login, db, change):
    headers = login("farmer")
    before = db.users.find_one()
    assert client.patch("/users/me", json=change, headers=headers).status_code == 422
    assert db.users.find_one() == before


@pytest.mark.skipif(not APP_LIST.exists(), reason="the app is not in this folder")
def test_app_and_server_have_the_same_districts():
    districts = json.loads(APP_LIST.read_text(encoding="utf-8"))
    assert {d["id"] for d in districts} == DISTRICTS
    assert len(districts) == len(DISTRICTS)
    assert all(d["name_en"] and d["name_ur"] for d in districts)


# TID21: account deletion


def _fill(db, photos, uid):
    db.consents.insert_one({"user_id": uid, "terms_version": "1.0"})
    db.detections.insert_one({"user_id": uid})
    db.feedback.insert_one({"user_id": uid})
    photos.save(uid, "a.jpg", b"photo")


def test_deleting_removes_everything_of_this_user_only(
    client, login, db, photos, deleted_sign_ins, tmp_path
):
    headers = login("farmer")
    login("analyst")
    _fill(db, photos, "user-farmer")
    _fill(db, photos, "user-analyst")

    assert client.delete("/users/me", headers=headers).status_code == 204
    for collection in (db.consents, db.detections, db.feedback):
        assert [d["user_id"] for d in collection.find()] == ["user-analyst"]
    assert [u["_id"] for u in db.users.find()] == ["user-analyst"]
    assert [p.name for p in tmp_path.iterdir()] == ["user-analyst"]
    assert deleted_sign_ins == ["user-farmer"]


def test_deleting_can_be_repeated_after_a_failure(client, login, db):
    def fail(_uid):
        raise ApiError(502, "sign_in_not_deleted", "Please try again in a minute")

    headers = login("farmer")
    works = app.dependency_overrides[get_account_deleter]
    app.dependency_overrides[get_account_deleter] = lambda: fail
    assert client.delete("/users/me", headers=headers).status_code == 502
    app.dependency_overrides[get_account_deleter] = works
    assert client.delete("/users/me", headers=headers).status_code == 204
    assert db.users.count_documents({}) == 0


def test_the_last_administrator_cannot_leave(client, login, db):
    headers = login("administrator")
    response = client.delete("/users/me", headers=headers)
    assert (response.status_code, response.json()["error"]["code"]) == (409, "last_administrator")
    assert db.users.count_documents({}) == 1


# TID22: roles


def test_only_an_administrator_changes_roles(client, login, db):
    farmer = login("farmer")
    admin = login("administrator")
    url, body = "/users/user-farmer/role", {"role": "extension_officer"}
    assert client.patch(url, json=body, headers=farmer).status_code == 403
    assert client.get("/users", headers=farmer).status_code == 403
    assert client.patch(url, json=body).status_code == 401

    assert client.get("/dashboard/session", headers=farmer).status_code == 403
    assert client.patch(url, json=body, headers=admin).json()["role"] == "extension_officer"
    assert client.get("/dashboard/session", headers=farmer).status_code == 200
    client.patch(url, json={"role": "farmer"}, headers=admin)
    assert client.get("/dashboard/session", headers=farmer).status_code == 403

    log = list(db.audit_log.find())
    assert [(e["from"], e["to"]) for e in log] == [
        ("farmer", "extension_officer"),
        ("extension_officer", "farmer"),
    ]
    assert {e["changed_by"] for e in log} == {"user-administrator"}


def test_role_change_errors(client, login):
    admin = login("administrator")
    own = client.patch("/users/user-administrator/role", json={"role": "farmer"}, headers=admin)
    assert own.json()["error"]["code"] == "own_role"
    missing = client.patch("/users/nobody/role", json={"role": "farmer"}, headers=admin)
    assert missing.status_code == 404
    wrong = client.patch("/users/user-administrator/role", json={"role": "king"}, headers=admin)
    assert wrong.status_code == 422


def test_users_can_be_searched(client, login, db):
    admin = login("administrator")
    login("analyst")
    db.users.insert_one(
        {
            "_id": "p",
            "name": "Ali (Raza)",
            "phone": "+923001234567",
            "language": "ur",
            "role": "farmer",
            "active": True,
            "created_at": datetime.now(UTC),
        }
    )

    def names(query):
        body = client.get(f"/users?{query}", headers=admin).json()
        return [u["name"] for u in body["users"]], body["total"]

    assert names("") == (["Administrator", "Ali (Raza)", "Analyst"], 3)
    assert names("search=(raza") == (["Ali (Raza)"], 1)  # not used as a pattern
    assert names("search=%2B92300") == (["Ali (Raza)"], 1)
    assert names("role=analyst") == (["Analyst"], 1)
    assert names("limit=1&skip=1") == (["Ali (Raza)"], 3)
