"""TID1, TID2, TID4, TID5 and TID8, on the API side."""

import pytest

from tests.conftest import bearer


def test_register_with_phone_creates_a_farmer(client, db):
    response = client.post("/users", json={"name": "Ali Raza"}, headers=bearer("new-phone"))
    assert response.status_code == 201
    body = response.json()
    assert body["role"] == "farmer"
    assert body["phone"] == "+923000000000"
    assert db.users.count_documents({}) == 1


def test_same_phone_cannot_register_twice(client, db):
    client.post("/users", json={"name": "Ali Raza"}, headers=bearer("new-phone"))
    response = client.post("/users", json={"name": "Someone"}, headers=bearer("same-phone"))
    assert response.status_code == 409
    assert response.json()["error"]["code"] == "already_registered"
    assert db.users.count_documents({}) == 1


def test_email_must_be_verified_first(client):
    response = client.post("/users", json={"name": "Ali Raza"}, headers=bearer("unverified"))
    assert response.status_code == 403
    assert response.json()["error"]["code"] == "email_not_verified"


def test_two_email_accounts_do_not_clash_on_the_missing_phone(client, login):
    login("farmer")
    response = client.post("/users", json={"name": "Ali Raza"}, headers=bearer("new-email"))
    assert response.status_code == 201
    assert response.json()["email"] == "ali@agrivision.pk"


def test_a_client_cannot_choose_its_own_role(client):
    response = client.post(
        "/users", json={"name": "Ali", "role": "administrator"}, headers=bearer("new-phone")
    )
    assert response.status_code == 422


def test_profile_is_returned_for_a_valid_token(client, login):
    response = client.get("/users/me", headers=login("farmer"))
    assert response.status_code == 200
    assert response.json()["email"] == "farmer@agrivision.pk"


def test_verified_person_without_a_profile_gets_404(client):
    response = client.get("/users/me", headers=bearer("new-phone"))
    assert response.status_code == 404
    assert response.json()["error"]["code"] == "profile_not_found"


@pytest.mark.parametrize(
    ("body", "registered"),
    [
        ({"email": "FARMER@agrivision.pk"}, True),
        ({"email": "unknown@agrivision.pk"}, False),
        ({"phone": "0300 0000000"}, True),
        ({"phone": "+923009999999"}, False),
    ],
)
def test_account_check(client, login, body, registered):
    login("farmer")
    client.post("/users", json={"name": "Ali Raza"}, headers=bearer("new-phone"))
    assert client.post("/accounts/check", json=body).json() == {"registered": registered}


def test_account_check_is_rate_limited(client):
    codes = [
        client.post("/accounts/check", json={"email": "a@agrivision.pk"}).status_code
        for _ in range(6)
    ]
    assert codes == [200] * 5 + [429]


def test_consent_keeps_the_first_acceptance(client, login, db):
    headers = login("farmer")
    first = {"terms_version": "1.0", "accepted_at": "2026-11-20T10:00:00Z"}
    later = {"terms_version": "1.0", "accepted_at": "2026-11-25T10:00:00Z"}
    assert client.post("/consents", json=first, headers=headers).status_code == 204
    assert client.post("/consents", json=later, headers=headers).status_code == 204
    stored = list(db.consents.find())
    assert len(stored) == 1
    assert stored[0]["accepted_at"].day == 20


# TID5: the four rules of the dashboard access decision table.


def test_r1_invalid_token(client):
    assert client.get("/dashboard/session", headers=bearer("expired")).status_code == 401


def test_r2_deactivated_account(client, login):
    response = client.get("/dashboard/session", headers=login("administrator", active=False))
    assert response.status_code == 403
    assert response.json()["error"]["code"] == "account_deactivated"


def test_r3_farmer_is_denied(client, login):
    response = client.get("/dashboard/session", headers=login("farmer"))
    assert response.status_code == 403
    assert response.json()["error"]["code"] == "access_denied"


@pytest.mark.parametrize(
    ("role", "sees_knowledge_base"),
    [("administrator", True), ("extension_officer", False), ("analyst", False)],
)
def test_r4_menu_follows_the_role(client, login, role, sees_knowledge_base):
    response = client.get("/dashboard/session", headers=login(role))
    assert response.status_code == 200
    keys = {item["key"] for item in response.json()["menu"]}
    assert "overview" in keys
    assert ("sources" in keys) is sees_knowledge_base
