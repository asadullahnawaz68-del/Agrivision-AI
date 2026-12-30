"""The scan figures on the overview: real counts, and only for the staff."""

from datetime import UTC, datetime, timedelta

import pytest


def add_scan(db, number: int, days_ago: int, crop_id: str, disease_id: str | None):
    received = datetime.now(UTC) - timedelta(days=days_ago)
    db.detections.insert_one(
        {
            "_id": f"scan-{number}",
            "user_id": "user-farmer",
            "crop_id": crop_id,
            "disease_id": disease_id,
            "received_at": received,
        }
    )


def test_a_farmer_and_a_guest_are_refused(client, login):
    assert client.get("/scan-figures", headers=login("farmer")).status_code == 403
    assert client.get("/scan-figures").status_code == 401


@pytest.mark.parametrize("role", ["administrator", "extension_officer", "analyst"])
def test_without_scans_every_day_is_zero(client, login, role):
    figures = client.get("/scan-figures", headers=login(role)).json()
    assert figures["total"] == 0
    assert len(figures["days"]) == 30
    assert {day["scans"] for day in figures["days"]} == {0}
    assert figures["results"] == []


def test_scans_are_counted_by_day_and_by_result(client, login, db):
    add_scan(db, 1, 0, "wheat", "wheat_leaf_rust")
    add_scan(db, 2, 0, "wheat", "wheat_leaf_rust")
    add_scan(db, 3, 4, "rice", None)
    add_scan(db, 4, 29, "rice", "rice_blast")
    add_scan(db, 5, 30, "rice", "rice_blast")  # too old

    figures = client.get("/scan-figures", headers=login("administrator")).json()

    assert figures["total"] == 4
    scans = [day["scans"] for day in figures["days"]]
    assert (scans[0], scans[-5], scans[-1], sum(scans)) == (1, 1, 2, 4)
    assert figures["days"][-1]["day"] == datetime.now(UTC).date().isoformat()
    assert figures["results"] == [
        {"disease_id": "wheat_leaf_rust", "crop_id": "wheat", "scans": 2},
        {"disease_id": None, "crop_id": "rice", "scans": 1},
        {"disease_id": "rice_blast", "crop_id": "rice", "scans": 1},
    ]
