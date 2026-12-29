"""TID29, the server fallback."""

from io import BytesIO

import numpy as np
import pytest
from PIL import Image

from app.ai.detector import Detector, get_detector
from app.main import app
from app.modules.heatmap.service import SIZE, heat_map_png
from tests.test_detector import FIXTURES


def jpeg(size=(640, 480)) -> bytes:
    out = BytesIO()
    Image.new("RGB", size, (60, 140, 60)).save(out, format="JPEG")
    return out.getvalue()


def test_strong_cells_are_red_and_negative_cells_are_transparent():
    maps = np.zeros((7, 7, 2), np.float32)
    maps[1, 5, 1], maps[5, 1, 1] = 4.0, -9.0
    with Image.open(BytesIO(heat_map_png(maps, 1))) as picture:
        pixels = np.asarray(picture)
    cell = SIZE // 7
    red, green, _, opacity = pixels[cell * 3 // 2, cell * 11 // 2]
    assert red > 200 and green < 60 and opacity > 150
    assert pixels[cell * 11 // 2, cell * 3 // 2, 3] == 0


def test_endpoint_returns_a_png(client):
    app.dependency_overrides[get_detector] = lambda: Detector(FIXTURES)
    response = client.post("/heatmap", files={"image": jpeg()}, data={"class_id": "rice_blast"})
    assert response.status_code == 200
    assert response.headers["content-type"] == "image/png"
    with Image.open(BytesIO(response.content)) as picture:
        assert picture.size == (SIZE, SIZE)
    wrong = client.post("/heatmap", files={"image": jpeg()}, data={"class_id": "banana"})
    assert wrong.json()["error"]["code"] == "unknown_class"


def test_without_a_server_model(client):
    app.dependency_overrides[get_detector] = lambda: None
    response = client.post("/heatmap", files={"image": jpeg()}, data={"class_id": "rice_blast"})
    assert (response.status_code, response.json()["error"]["code"]) == (503, "model_missing")


@pytest.mark.parametrize("data", [b"not a photo", b""])
def test_only_photos_are_accepted(client, data):
    app.dependency_overrides[get_detector] = lambda: Detector(FIXTURES)
    response = client.post("/heatmap", files={"image": data}, data={"class_id": "rice_blast"})
    assert response.status_code == 422
