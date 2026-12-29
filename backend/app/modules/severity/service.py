"""How much of the leaf is diseased (SE-01).

    severity (%) = diseased leaf pixels / all leaf pixels x 100

The masks come from the U-Net when `models/severity_unet.tflite` exists, and otherwise from the
colour rules in `segmentation.py`. The severity level (low, moderate, high) is SE-02.
"""

from dataclasses import dataclass
from functools import lru_cache
from io import BytesIO
from pathlib import Path
from threading import Lock

import cv2
import numpy as np
from ai_edge_litert.interpreter import Interpreter
from PIL import Image

from app.modules.severity import segmentation

UNET = Path(__file__).parent / "models/severity_unet.tflite"
LEAF, LESION = 1, 2  # output classes of the U-Net, 0 is the background

# Leaf curl changes the shape of the leaf and not its colour. A share of coloured pixels would be
# close to 0% even on a very sick plant, so no number is better than a wrong one.
NOT_MEASURABLE = {"cotton_leaf_curl"}


@dataclass(frozen=True)
class SeverityResult:
    method: str  # "colour" or "unet"
    percentage: float | None = None
    leaf_pixels: int = 0
    diseased_pixels: int = 0
    overlay_png: bytes | None = None  # transparent, red where the leaf is diseased
    reason: str | None = None  # "leaf_not_found" or "not_measurable", when there is no number


class UNet:
    def __init__(self, path: Path):
        self._interpreter = Interpreter(model_path=str(path))
        self._interpreter.allocate_tensors()
        self._input = self._interpreter.get_input_details()[0]
        self._output = self._interpreter.get_output_details()[0]["index"]
        self._lock = Lock()

    def segment(self, rgb: np.ndarray) -> tuple[np.ndarray, np.ndarray] | None:
        small = segmentation.shrink(rgb)
        _, height, width, _ = self._input["shape"]
        photo = cv2.resize(rgb, (int(width), int(height)), interpolation=cv2.INTER_AREA)
        with self._lock:
            self._interpreter.set_tensor(self._input["index"], photo[None].astype(np.float32))
            self._interpreter.invoke()
            scores = self._interpreter.get_tensor(self._output)[0].copy()
        scores = cv2.resize(scores, small.shape[1::-1], interpolation=cv2.INTER_LINEAR)
        classes = scores.argmax(axis=-1)
        leaf = classes != 0  # a lesion is a part of the leaf
        if leaf.mean() < segmentation.MIN_LEAF_SHARE:
            return None
        return leaf, classes == LESION


@lru_cache
def _unet() -> UNet | None:
    return UNet(UNET) if UNET.exists() else None


def estimate(photo: Image.Image, disease_id: str | None = None) -> SeverityResult:
    unet = _unet()
    method = "unet" if unet else "colour"
    if disease_id in NOT_MEASURABLE:
        return SeverityResult(method, reason="not_measurable")
    rgb = np.asarray(photo.convert("RGB"))
    masks = unet.segment(rgb) if unet else segmentation.segment(rgb)
    if masks is None:
        return SeverityResult(method, reason="leaf_not_found")
    leaf, diseased = masks
    leaf_pixels, diseased_pixels = int(leaf.sum()), int((diseased & leaf).sum())
    return SeverityResult(
        method,
        percentage=round(100 * diseased_pixels / leaf_pixels, 1),
        leaf_pixels=leaf_pixels,
        diseased_pixels=diseased_pixels,
        overlay_png=_overlay(diseased & leaf),
    )


def _overlay(diseased: np.ndarray) -> bytes:
    picture = np.zeros((*diseased.shape, 4), np.uint8)
    picture[diseased] = (198, 40, 40, 150)
    out = BytesIO()
    Image.fromarray(picture, "RGBA").save(out, format="PNG", optimize=True)
    return out.getvalue()
