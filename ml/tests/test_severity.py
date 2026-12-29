"""Runs the severity scripts on drawn leaves. This says nothing about real photos."""

import numpy as np
import pytest
from PIL import Image, ImageDraw

from severity import compare, import_masks, unet

COLOURS = {"background": (0, 0, 0), "leaf": (52, 209, 83), "lesion": (200, 30, 40)}


@pytest.fixture(scope="module")
def data(tmp_path_factory):
    """24 drawn leaves in the format of a CVAT export, then imported."""
    root = tmp_path_factory.mktemp("cvat")
    (root / "export/SegmentationClass").mkdir(parents=True)
    (root / "photos").mkdir()
    lines = ["# label:color_rgb:parts:actions"]
    lines += [f"{name}:{','.join(map(str, c))}::" for name, c in COLOURS.items()]
    (root / "export/labelmap.txt").write_text("\n".join(lines))
    rng = np.random.default_rng(3)
    for number in range(24):
        photo = Image.new("RGB", (320, 240), (120, 90, 65))
        mask = Image.new("RGB", (320, 240), COLOURS["background"])
        spots = [tuple(rng.integers((110, 90), (200, 140))) for _ in range(number % 6)]
        for picture, leaf, lesion in (
            (photo, (70, 130, 50), (200, 110, 30)),
            (mask, COLOURS["leaf"], COLOURS["lesion"]),
        ):
            draw = ImageDraw.Draw(picture)
            draw.ellipse((40, 60, 280, 180), leaf)
            for x, y in spots:
                draw.ellipse((x, y, x + 16, y + 16), lesion)
        photo.save(root / f"photos/leaf_{number}.jpg", quality=95)
        mask.save(root / f"export/SegmentationClass/leaf_{number}.png")
    out = root / "severity"
    assert import_masks.import_masks(root / "export", root / "photos", out) == 24
    return out


def test_every_photo_is_in_one_split(data):
    splits = [import_masks.read_split(s, data) for s in ("train", "val", "test")]
    assert sum(len(s) for s in splits) == 24
    mask = np.asarray(Image.open(splits[0][0][1]))
    assert set(np.unique(mask)) <= {0, 1, 2}


def test_unknown_colours_are_refused():
    colours = {(0, 0, 0): 0, (52, 209, 83): 1, (200, 30, 40): 2}
    with pytest.raises(ValueError, match="not in labelmap"):
        import_masks.to_numbers(np.full((4, 4, 3), 9, np.uint8), colours)


def test_unet_is_trained_exported_and_compared(data, tmp_path):
    path = unet.train(data, tmp_path / "unet.tflite", epochs=(1, 1), weights=None, size=64)
    result = compare.compare(data, path)
    assert set(result) == {"Colour rules", "U-Net"}
    rules = result["Colour rules"]
    assert rules["leaf_iou"] > 0.9
    assert rules["lesion_iou"] > 0.7
    assert rules["severity_error"] < 2
    # One epoch without pre-training cannot be better, so it would not be copied.
    assert not compare.unet_is_better(result)


def test_only_a_better_unet_is_used():
    rules = {"severity_error": 4.0, "no_leaf_found": 1}
    better = {"severity_error": 2.0, "no_leaf_found": 1}
    blind = {"severity_error": 1.0, "no_leaf_found": 5}
    assert compare.unet_is_better({"Colour rules": rules, "U-Net": better})
    assert not compare.unet_is_better({"Colour rules": rules, "U-Net": blind})
    assert not compare.unet_is_better({"Colour rules": rules})
