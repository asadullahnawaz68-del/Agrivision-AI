"""Grad-CAM heat-map from the class maps of the model (DD-03, S2-19).

The class maps are already the weighted sum of Grad-CAM (see `ml/disease_detection/models.py`).
What is left is the ReLU, the scale from 0 to 1 and the colours. The app does the same on the phone,
in `mobile/packages/heat_map`. Change both together.
"""

from io import BytesIO

import cv2
import numpy as np
from PIL import Image

SIZE = 224
# Value from 0 to 1, then red, green, blue and opacity. No influence is transparent.
STOPS = [
    (0.0, (255, 235, 59, 0)),
    (0.35, (255, 235, 59, 70)),
    (0.65, (255, 152, 0, 140)),
    (1.0, (213, 0, 0, 185)),
]


def heat_map_png(maps: np.ndarray, class_number: int) -> bytes:
    cam = np.maximum(maps[..., class_number], 0).astype(np.float32)
    if cam.max() > 0:
        cam /= cam.max()
    cam = np.clip(cv2.resize(cam, (SIZE, SIZE), interpolation=cv2.INTER_LINEAR), 0, 1)
    values = [stop for stop, _ in STOPS]
    channels = [np.interp(cam, values, [colour[i] for _, colour in STOPS]) for i in range(4)]
    out = BytesIO()
    picture = np.round(np.dstack(channels)).astype(np.uint8)
    Image.fromarray(picture, "RGBA").save(out, format="PNG")
    return out.getvalue()
