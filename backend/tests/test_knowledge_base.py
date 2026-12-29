"""TID17 (sources) and TID18 (crops, diseases and thresholds)."""

import json

import pytest

from scripts.export_app_content import APP_FILE, app_content
from scripts.seed_knowledge_base import seed

SOURCE = {
    "title": "Wheat disease management",
    "organisation": "PARC",
    "year": 2023,
    "url": "https://www.parc.gov.pk/",
}
DISEASE = {
    "crop_id": "wheat",
    "name_en": "Powdery mildew",
    "name_ur": "سفوفی پھپھوندی",
    "low_max": 10,
    "moderate_max": 25,
}


@pytest.fixture
def admin(login, db):
    seed(db)
    return login("administrator")


def _version(client):
    return client.get("/content/version").json()["version"]


# TID17


def test_source_can_be_added_edited_and_deleted(client, admin):
    created = client.post("/sources", json=SOURCE, headers=admin)
    assert created.status_code == 201
    source_id = created.json()["source_id"]

    edited = client.put(f"/sources/{source_id}", json=SOURCE | {"year": 2024}, headers=admin)
    assert edited.json()["year"] == 2024
    assert client.get(f"/sources/{source_id}").json()["year"] == 2024

    assert client.delete(f"/sources/{source_id}", headers=admin).status_code == 204
    assert client.get(f"/sources/{source_id}").status_code == 404


def test_source_in_use_cannot_be_deleted(client, admin):
    source_id = client.post("/sources", json=SOURCE, headers=admin).json()["source_id"]
    for name in ("Powdery mildew", "Loose smut"):  # one source, many entries
        body = DISEASE | {"name_en": name, "source_ids": [source_id]}
        assert client.post("/diseases", json=body, headers=admin).status_code == 201

    response = client.delete(f"/sources/{source_id}", headers=admin)
    assert response.status_code == 409
    assert response.json()["error"]["code"] == "source_in_use"
    assert client.get(f"/sources/{source_id}").json()["used_by"] == 2


@pytest.mark.parametrize("bad", [{"year": 3000}, {"url": "not a link"}, {"title": ""}])
def test_source_fields_are_checked(client, admin, bad):
    assert client.post("/sources", json=SOURCE | bad, headers=admin).status_code == 422


# TID18


def test_disease_needs_an_urdu_name(client, admin):
    body = {k: v for k, v in DISEASE.items() if k != "name_ur"}
    assert client.post("/diseases", json=body, headers=admin).status_code == 422
    in_english = DISEASE | {"name_ur": "Powdery mildew"}
    assert client.post("/diseases", json=in_english, headers=admin).status_code == 422


def test_saving_a_disease_raises_the_content_version(client, admin):
    before = _version(client)
    created = client.post("/diseases", json=DISEASE, headers=admin)
    assert created.status_code == 201
    assert created.json()["disease_id"] == "wheat_powdery_mildew"
    assert _version(client) == before + 1


def test_low_threshold_must_be_below_moderate(client, admin):
    before = _version(client)
    body = DISEASE | {"low_max": 30, "moderate_max": 20}
    assert client.post("/diseases", json=body, headers=admin).status_code == 422
    assert _version(client) == before


def test_deactivated_disease_leaves_the_app_content(client, admin):
    url = "/diseases/wheat_leaf_rust"
    response = client.patch(url, json={"active": False}, headers=admin)
    assert response.json()["active"] is False
    ids = {d["disease_id"] for d in client.get("/content").json()["diseases"]}
    assert "wheat_leaf_rust" not in ids
    assert "wheat_stripe_rust" in ids


def test_deactivated_crop_hides_its_diseases(client, admin):
    client.patch("/crops/rice", json={"active": False}, headers=admin)
    content = client.get("/content").json()
    assert "rice" not in {c["crop_id"] for c in content["crops"]}
    assert "rice" not in {d["crop_id"] for d in content["diseases"]}


def test_same_name_is_refused(client, admin):
    body = {"name_en": "Wheat", "name_ur": "گندم"}
    assert client.post("/crops", json=body, headers=admin).status_code == 409


def test_disease_links_must_exist(client, admin):
    for bad in ({"crop_id": "banana"}, {"source_ids": ["missing"]}):
        assert client.post("/diseases", json=DISEASE | bad, headers=admin).status_code == 422


# Access and seed


@pytest.mark.parametrize("role", ["farmer", "extension_officer", "analyst"])
def test_only_administrators_can_change_content(client, login, role):
    headers = login(role)
    assert client.post("/sources", json=SOURCE, headers=headers).status_code == 403
    assert client.post("/diseases", json=DISEASE, headers=headers).status_code == 403
    assert client.delete("/sources/x", headers=headers).status_code == 403
    assert client.post("/crops", json={}).status_code == 401


def test_seed_is_complete_and_can_run_twice(client, db):
    assert seed(db) == {"crops": 5, "diseases": 8, "sources": 6, "descriptions": 0}
    db.diseases.update_one({"_id": "rice_blast"}, {"$set": {"low_max": 7}})
    assert seed(db) == {"crops": 0, "diseases": 0, "sources": 0, "descriptions": 0}
    assert db.diseases.find_one({"_id": "rice_blast"})["low_max"] == 7

    content = client.get("/content").json()
    source_ids = {s["source_id"] for s in content["sources"]}
    assert all(set(d["source_ids"]) <= source_ids for d in content["diseases"])
    assert [c["crop_id"] for c in content["crops"] if c["active"]] == ["cotton", "rice", "wheat"]


# Descriptions (DD-04, S2-20)

TEXTS = {
    "symptoms_en": "White powder on the leaf.",
    "symptoms_ur": "پتے پر سفید سفوف۔",
    "cause_en": "A fungus.",
    "cause_ur": "ایک پھپھوندی۔",
    "spread_en": "Wind.",
    "spread_ur": "ہوا۔",
}


def test_every_seeded_disease_has_a_description_with_a_source(client, admin):
    for disease in client.get("/content").json()["diseases"]:
        assert disease["source_ids"], disease["disease_id"]
        for name in TEXTS:
            assert len(disease[name]) > 10, (disease["disease_id"], name)
            has_urdu = any("\u0600" <= letter <= "\u06ff" for letter in disease[name])
            assert has_urdu == name.endswith("_ur"), (disease["disease_id"], name)


def test_a_description_needs_both_languages_and_a_source(client, admin):
    source = client.post("/sources", json=SOURCE, headers=admin).json()["source_id"]
    complete = DISEASE | TEXTS | {"source_ids": [source]}
    for bad in ({"spread_ur": ""}, {"source_ids": []}):
        assert client.post("/diseases", json=complete | bad, headers=admin).status_code == 422
    assert client.post("/diseases", json=complete, headers=admin).status_code == 201


def test_seed_adds_descriptions_to_a_sprint_1_database(client, admin, db):
    old = {name: "" for name in TEXTS}
    db.diseases.update_one(
        {"_id": "wheat_leaf_rust"},
        {"$unset": old, "$set": {"description_en": "", "source_ids": ["own"], "low_max": 7}},
    )
    assert client.get("/diseases").status_code == 200
    assert seed(db)["descriptions"] == 1
    disease = db.diseases.find_one({"_id": "wheat_leaf_rust"})
    assert disease["cause_en"] and disease["low_max"] == 7
    assert disease["source_ids"] == ["own", "cimmyt-wheat-guide-1986"]


def test_the_app_starts_with_the_same_content(client, admin):
    if not APP_FILE.exists():
        pytest.skip("Needs the mobile folder")
    bundled = json.loads(APP_FILE.read_text(encoding="utf-8"))
    assert bundled == app_content(), "Run python -m scripts.export_app_content"
    online = client.get("/content").json()
    assert [d["disease_id"] for d in bundled["diseases"]] == [
        d["disease_id"] for d in online["diseases"]
    ]
