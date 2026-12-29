"""TID34 and TID35: the decision table "Saving a Knowledge-Base Entry" (KB-01)."""

import pytest

ENTRY = {
    "crop_id": "wheat",
    "disease_id": "wheat_leaf_rust",
    "severity_level": "low",
    "control_type": "cultural",
    "recommendation_en": "Remove volunteer wheat plants from the field.",
    "recommendation_ur": "کھیت سے خود رو گندم کے پودے نکال دیں۔",
    "source_id": "s1",
}


@pytest.fixture
def admin(login, db):
    db.crops.insert_many([{"_id": "wheat"}, {"_id": "rice"}])
    db.diseases.insert_one({"_id": "wheat_leaf_rust", "crop_id": "wheat"})
    db.sources.insert_one({"_id": "s1", "title": "Guide"})
    return login("administrator")


def code(response):
    return response.status_code, response.json()["error"]["code"]


@pytest.mark.parametrize("role", ["farmer", "extension_officer", "analyst"])
def test_r1_other_roles_are_refused(client, login, role):
    headers = login(role)
    assert code(client.post("/kb-entries", json=ENTRY, headers=headers)) == (403, "access_denied")
    assert client.get("/kb-entries", headers=headers).status_code == 403


@pytest.mark.parametrize("field", list(ENTRY))
def test_r2_every_field_is_required(client, admin, db, field):
    body = {k: v for k, v in ENTRY.items() if k != field}
    response = client.post("/kb-entries", json=body, headers=admin)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"][-1] == field
    assert db.kb_entries.count_documents({}) == 0


def test_r3_chemical_control_needs_dose_and_safety(client, admin, db):
    body = ENTRY | {"control_type": "chemical", "dose": "200 ml per acre"}
    response = client.post("/kb-entries", json=body, headers=admin)
    assert code(response) == (422, "chemical_details_required")
    assert response.json()["error"]["message"] == "Dose and safety precautions required"
    body["safety_precautions"] = "Wear gloves and a mask."
    assert client.post("/kb-entries", json=body, headers=admin).status_code == 201


def test_r4_saving_and_editing_is_logged(client, admin, db):
    entry = client.post("/kb-entries", json=ENTRY, headers=admin).json()
    assert entry["status"] == "draft"
    url = f"/kb-entries/{entry['entry_id']}"
    client.put(url, json=ENTRY | {"severity_level": "high"}, headers=admin)
    client.put(url, json=ENTRY | {"severity_level": "high"}, headers=admin)  # nothing changed

    changes = client.get(f"{url}/changes", headers=admin).json()
    assert [(c["action"], c["fields"]) for c in changes] == [
        ("edited", ["severity_level"]),
        ("created", []),
    ]
    assert {c["editor_name"] for c in changes} == {"Administrator"}
    listed = client.get("/kb-entries?crop_id=wheat", headers=admin).json()
    assert [e["severity_level"] for e in listed] == ["high"]
    assert client.get("/kb-entries?crop_id=rice", headers=admin).json() == []


def test_links_must_exist(client, admin):
    wrong_crop = client.post("/kb-entries", json=ENTRY | {"crop_id": "rice"}, headers=admin)
    assert code(wrong_crop) == (422, "unknown_disease")
    wrong_source = client.post("/kb-entries", json=ENTRY | {"source_id": "x"}, headers=admin)
    assert code(wrong_source) == (422, "unknown_source")
    assert client.put("/kb-entries/x", json=ENTRY, headers=admin).status_code == 404


def test_a_used_source_cannot_be_deleted(client, admin):
    client.post("/kb-entries", json=ENTRY, headers=admin)
    assert code(client.delete("/sources/s1", headers=admin)) == (409, "source_in_use")


def test_urdu_text_must_be_urdu(client, admin):
    body = ENTRY | {"recommendation_ur": "Khet saaf karein"}
    assert client.post("/kb-entries", json=body, headers=admin).status_code == 422
