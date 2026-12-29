"""The server runs the exported model like the app does."""

import json
from pathlib import Path

import pytest
from PIL import Image

from app.ai.detector import Detector

FIXTURES = Path(__file__).parent / "fixtures"
PHOTOS = Path(__file__).parents[2] / "mobile/packages/leaf_checks/test/photos"


@pytest.fixture(scope="module")
def detector():
    return Detector(FIXTURES)


def test_same_numbers_as_the_training_code(detector):
    if not PHOTOS.is_dir():
        pytest.skip("Needs the test photos of mobile/packages/leaf_checks")
    expected = json.loads((FIXTURES / "expected.json").read_text())
    for name, numbers in expected.items():
        with Image.open(PHOTOS / f"{name}.jpg") as photo:
            scores, maps = detector.run(photo)
        assert scores == pytest.approx(numbers["scores"], abs=0.02)
        assert maps[0, :, 0] == pytest.approx(numbers["first_map_row"], abs=0.1)


def test_a_selected_crop_limits_the_classes(detector):
    photo = Image.new("RGB", (400, 300), (60, 140, 60))
    for crop in ("wheat", "rice", "cotton"):
        best = detector.classify(photo, crop)
        assert best.crop_id == crop
        assert best.confidence > detector.classify(photo).confidence / 2
    with pytest.raises(ValueError):
        detector.classify(photo, "banana")
