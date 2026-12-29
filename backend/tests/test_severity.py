"""TID33 on drawn leaves with a known answer. Real photos with masks: ml/severity/compare.py."""

from io import BytesIO

import cv2
import numpy as np
import pytest
from PIL import Image

from app.modules.severity import service

GREEN, SOIL, PAPER = (70, 130, 50), (120, 90, 65), (235, 235, 230)
RUST, STRAW = (200, 110, 30), (215, 200, 140)


def leaf(spots: int, colour=RUST, background=SOIL, size=1200) -> tuple[Image.Image, float]:
    """Returns the photo and the true share of the leaf that is covered by spots."""
    rng = np.random.default_rng(spots)
    photo = np.full((size * 3 // 4, size, 3), background, np.float32)
    photo += cv2.GaussianBlur(rng.normal(0, 60, photo.shape).astype(np.float32), (0, 0), 12)
    centre, axes = (size // 2, size * 3 // 8), (size * 2 // 5, size // 8)
    leaf_mask = np.zeros(photo.shape[:2], np.uint8)
    cv2.ellipse(leaf_mask, centre, axes, 20, 0, 360, 1, -1)
    lesions = np.zeros_like(leaf_mask)
    inner = np.argwhere(cv2.erode(leaf_mask, np.ones((61, 61), np.uint8)))
    for y, x in inner[rng.integers(0, len(inner), spots)]:
        cv2.circle(lesions, (int(x), int(y)), int(rng.integers(10, 24)), 1, -1)
    photo[leaf_mask == 1] = GREEN
    photo[lesions == 1] = colour
    photo += rng.normal(0, 4, photo.shape)
    share = 100 * lesions.sum() / leaf_mask.sum()
    return Image.fromarray(np.clip(photo, 0, 255).astype(np.uint8)), share


@pytest.mark.parametrize("background", [SOIL, PAPER])
@pytest.mark.parametrize("colour", [RUST, STRAW])
@pytest.mark.parametrize("spots", [8, 40])
def test_percentage_is_diseased_pixels_by_leaf_pixels(spots, colour, background):
    photo, truth = leaf(spots, colour, background)
    result = service.estimate(photo)
    assert result.percentage == pytest.approx(truth, abs=3)
    assert result.percentage == round(100 * result.diseased_pixels / result.leaf_pixels, 1)


def test_healthy_leaf_is_close_to_zero():
    assert service.estimate(leaf(0)[0]).percentage < 1


def test_same_photo_gives_the_same_number():
    photo, _ = leaf(20)
    assert service.estimate(photo).percentage == service.estimate(photo).percentage


def test_no_leaf_gives_a_reason_and_no_number():
    for colour in (SOIL, PAPER, (40, 60, 160)):
        result = service.estimate(Image.new("RGB", (800, 600), colour))
        assert (result.percentage, result.reason) == (None, "leaf_not_found")


def test_leaf_curl_has_no_percentage():
    result = service.estimate(leaf(8)[0], "cotton_leaf_curl")
    assert (result.percentage, result.reason) == (None, "not_measurable")


def test_overlay_marks_the_diseased_pixels():
    photo, _ = leaf(20)
    result = service.estimate(photo)
    with Image.open(BytesIO(result.overlay_png)) as overlay:
        assert overlay.size == (512, 384)
        assert (np.asarray(overlay)[..., 3] > 0).sum() == result.diseased_pixels
