"""TID31, TID32 (cross-check) and TID33 through POST /analyses."""

import json
from base64 import b64decode
from io import BytesIO
from uuid import uuid4

import pytest
from PIL import Image

from app.ai.detector import ClassScore, Detector, get_detector
from app.core.http_security import RateLimiter
from app.main import app
from app.modules.analyses.router import get_guest_limiter
from tests.test_detector import FIXTURES
from tests.test_severity import leaf

CLASSES = [
    {"id": "wheat_leaf_rust", "crop_id": "wheat", "disease_id": "wheat_leaf_rust"},
    {"id": "wheat_septoria", "crop_id": "wheat", "disease_id": "wheat_septoria"},
    {"id": "wheat_healthy", "crop_id": "wheat", "disease_id": None},
]


class FakeDetector:
    version = "server-1"
    classes = CLASSES

    def __init__(self, answer: str):
        self._answer = next(c for c in CLASSES if c["id"] == answer)

    def classify(self, _photo, _crop):
        return ClassScore(self._answer["id"], "wheat", self._answer["disease_id"], 0.8)


@pytest.fixture
def server(client):
    """server("wheat_septoria") makes the server model give this answer."""
    app.dependency_overrides[get_guest_limiter] = lambda: limiter
    limiter = RateLimiter(3)

    def _server(answer):
        detector = FakeDetector(answer) if answer else None
        app.dependency_overrides[get_detector] = lambda: detector

    _server(None)
    return _server


@pytest.fixture(scope="module")
def photo():
    out = BytesIO()
    leaf(20)[0].save(out, format="JPEG", quality=92)
    return out.getvalue()


def result(class_id="wheat_leaf_rust", **changes) -> dict:
    found = next(c for c in CLASSES if c["id"] == class_id)
    return {
        "record_id": str(uuid4()),
        "class_id": class_id,
        "crop_id": found["crop_id"],
        "disease_id": found["disease_id"],
        "confidence": 0.91,
        "model_version": "1.0.0",
        "created_at": "2026-12-29T10:00:00Z",
    } | changes


def send(client, photo, device, headers=None):
    return client.post(
        "/analyses",
        files={"image": photo},
        data={"device_result": json.dumps(device)},
        headers=headers,
    )


@pytest.mark.parametrize(
    ("answer", "outcome"),
    [
        (None, "not_checked"),  # R2, no server model yet
        ("wheat_septoria", "disagreement"),  # R3
        ("wheat_leaf_rust", "cross_checked"),  # R4
    ],
)
def test_decision_table(client, server, photo, login, db, answer, outcome):
    server(answer)
    device = result()
    body = send(client, photo, device, login("farmer")).json()
    assert body["outcome"] == outcome
    assert (body["server"] or {}).get("class_id") == answer
    record = db.detections.find_one()
    assert record["_id"] == device["record_id"]
    assert record["uncertain"] is (outcome == "disagreement")
    assert record["severity"]["percentage"] == body["severity"]["percentage"]
    assert "overlay_png" not in record["severity"]


def test_severity_works_without_a_server_model(client, server, photo):
    severity = send(client, photo, result()).json()["severity"]
    assert 2 < severity["percentage"] < 30
    with Image.open(BytesIO(b64decode(severity["overlay_png"]))) as overlay:
        assert overlay.format == "PNG"


def test_severity_reasons(client, server, photo):
    out = BytesIO()
    Image.new("RGB", (400, 300), (120, 90, 65)).save(out, format="JPEG")
    body = send(client, out.getvalue(), result()).json()
    assert (body["severity"]["percentage"], body["severity"]["reason"]) == (None, "leaf_not_found")
    assert send(client, photo, result("wheat_healthy")).json()["severity"] is None


def test_nothing_about_a_guest_is_stored(client, server, photo, db, tmp_path):
    assert send(client, photo, result()).status_code == 200
    assert db.detections.count_documents({}) == 0
    assert list(tmp_path.iterdir()) == []


def test_guests_have_a_limit(client, server):
    codes = [send(client, b"x", result()).status_code for _ in range(4)]
    assert codes == [422, 422, 422, 429]


def test_a_bad_token_is_not_treated_as_a_guest(client, server, photo):
    headers = {"Authorization": "Bearer expired"}
    assert send(client, photo, result(), headers).status_code == 401


@pytest.mark.parametrize(("share", "count"), [(True, 1), (False, 0)])
def test_photo_is_kept_only_with_consent(client, server, photo, login, db, tmp_path, share, count):
    headers = login("farmer")
    old = {"terms_version": "1.0", "accepted_at": "2026-11-01T00:00:00Z", "share_photos": not share}
    new = {"terms_version": "1.1", "accepted_at": "2026-12-01T00:00:00Z", "share_photos": share}
    for consent in (old, new):
        client.post("/consents", json=consent, headers=headers)
    device = result()
    send(client, photo, device, headers)
    assert len(list(tmp_path.rglob("*.jpg"))) == count
    assert bool(db.detections.find_one()["photo_path"]) is share


def test_sending_twice_keeps_one_record_and_its_owner(client, server, photo, login, db):
    farmer, other = login("farmer"), login("analyst")
    device = result()
    assert send(client, photo, device, farmer).status_code == 200
    assert send(client, photo, device, farmer).status_code == 200
    assert send(client, photo, device, other).status_code == 409
    assert [d["user_id"] for d in db.detections.find()] == ["user-farmer"]


@pytest.mark.parametrize(
    "change",
    [{"confidence": 1.4}, {"record_id": "1"}, {"created_at": "2026-12-29T10:00:00"}, {"x": 1}],
)
def test_wrong_device_results_are_refused(client, server, photo, change):
    response = send(client, photo, result(**change))
    assert response.status_code == 422
    assert "detail" in response.json()


def test_with_the_real_detector_code(client, server, photo):
    """The small random model of the tests. It only shows that all parts fit together."""
    app.dependency_overrides[get_detector] = lambda: Detector(FIXTURES)
    known = Detector(FIXTURES).classes[0]
    device = result() | {"class_id": known["id"], "crop_id": known["crop_id"]}
    body = send(client, photo, device).json()
    assert body["outcome"] in {"cross_checked", "disagreement"}
    assert (
        send(client, photo, result(class_id="wheat_healthy", selected_crop="x")).json()["server"]
        is None
    )
