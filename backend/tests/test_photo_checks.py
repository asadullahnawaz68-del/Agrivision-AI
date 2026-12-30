"""TID12 to TID16 for the website, through POST /photo-checks."""

import json
from io import BytesIO
from pathlib import Path

import numpy as np
import pytest
from PIL import Image

from app.ai.leaf_validator import MODELS
from app.core.http_security import RateLimiter
from app.main import app
from app.modules.photo_checks import service
from app.modules.photo_checks.router import get_photo_check_limiter
from app.modules.photo_checks.service import measure

LEAF_CHECKS = Path(__file__).parents[2] / "mobile/packages/leaf_checks"
PHOTOS = LEAF_CHECKS / "test/photos"

needs_app = pytest.mark.skipif(not PHOTOS.is_dir(), reason="Needs mobile/packages/leaf_checks")


@pytest.fixture
def send(client):
    limiter = RateLimiter(3)
    app.dependency_overrides[get_photo_check_limiter] = lambda: limiter

    def _send(photo: Path | Image.Image):
        if isinstance(photo, Image.Image):
            out = BytesIO()
            photo.save(out, format="JPEG", quality=92)
            data = out.getvalue()
        else:
            data = photo.read_bytes()
        return client.post("/photo-checks", files={"image": ("photo.jpg", data, "image/jpeg")})

    return _send


# Version 1.0.0 of the model also refuses cotton_healthy and wheat_rust, which are real leaves. They
# are not in this list, so that a better model does not break the test.
@needs_app
@pytest.mark.parametrize(
    ("name", "result", "crop"),
    [
        ("rice_healthy", "accepted", "rice"),
        ("blurry", "blurry", None),
        ("dark", "too_dark", None),
        ("bright", "too_bright", None),
    ],
)
def test_photos_of_the_app(send, db, monkeypatch, name, result, crop):
    monkeypatch.setattr(service, "MIN_SHORT_SIDE", 200)  # the test photos are small copies
    response = send(PHOTOS / f"{name}.jpg")
    assert response.status_code == 200
    assert response.json() == {"result": result, "crop_id": crop}
    assert db.detections.count_documents({}) == 0


@needs_app
def test_same_numbers_as_the_app():
    for name, (sharpness, brightness) in json.loads(
        (PHOTOS / "expected.json").read_text()
    ).items():
        with Image.open(PHOTOS / f"{name}.jpg") as photo:
            found = measure(np.asarray(photo.convert("RGB")))
        assert found[:2] == pytest.approx((sharpness, brightness), rel=0.02)


@needs_app
@pytest.mark.parametrize("file", ["leaf_validator.tflite", "leaf_validator.json"])
def test_same_model_as_the_app(file):
    assert (MODELS / file).read_bytes() == (LEAF_CHECKS / "assets" / file).read_bytes()


def test_something_else_is_not_a_leaf(send):
    board = np.indices((600, 600)).sum(axis=0) // 40 % 2 * 150 + 50
    photo = Image.fromarray(board.astype(np.uint8)).convert("RGB")
    assert send(photo).json() == {"result": "not_supported_leaf", "crop_id": None}


def test_a_black_photo_is_dark_and_not_blurry(send):
    assert send(Image.new("RGB", (500, 500))).json()["result"] == "too_dark"


def test_refuses_a_small_photo_a_wrong_file_and_too_many(client, send):
    small = send(Image.new("RGB", (900, 300)))
    assert (small.status_code, small.json()["error"]["code"]) == (422, "photo_too_small")
    wrong = client.post("/photo-checks", files={"image": ("a.jpg", b"no photo", "image/jpeg")})
    assert (wrong.status_code, wrong.json()["error"]["code"]) == (422, "unsupported_image")
    send(Image.new("RGB", (500, 500)))
    assert send(Image.new("RGB", (500, 500))).status_code == 429
