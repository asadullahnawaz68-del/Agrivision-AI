"""The photo checks of the app (IC-03 and IC-04), for a photo from the website.

The formula and the limits are those of
`mobile/packages/leaf_checks/lib/src/image_quality_checker.dart`. Change both together.
"""

from io import BytesIO

import cv2
import numpy as np
from PIL import Image

from app.ai.leaf_validator import LeafValidator
from app.core.errors import ApiError
from app.modules.photo_checks.schemas import PhotoCheckOut, PhotoResult

MIN_SHORT_SIDE = 400
WORKING_SIZE = 512
BLUR_THRESHOLD = 20
MIN_BRIGHTNESS = 45
MAX_BRIGHTNESS = 210
FLAT = 1.0  # below this variance the photo is one colour, and sharpness means nothing


def check(jpeg: bytes, validator: LeafValidator) -> PhotoCheckOut:
    with Image.open(BytesIO(jpeg)) as photo:
        if min(photo.size) < MIN_SHORT_SIDE:
            raise ApiError(422, "photo_too_small", "This photo is too small. Choose another one.")
        rgb = np.asarray(photo.convert("RGB"))
    if problem := quality_problem(rgb):
        return PhotoCheckOut(result=problem)
    crop_id = validator.crop_of(rgb)
    if crop_id is None:
        return PhotoCheckOut(result=PhotoResult.NOT_SUPPORTED_LEAF)
    return PhotoCheckOut(result=PhotoResult.ACCEPTED, crop_id=crop_id)


def quality_problem(rgb: np.ndarray) -> PhotoResult | None:
    sharpness, brightness, contrast = measure(rgb)
    exposure = None
    if brightness < MIN_BRIGHTNESS:
        exposure = PhotoResult.TOO_DARK
    elif brightness > MAX_BRIGHTNESS:
        exposure = PhotoResult.TOO_BRIGHT
    # Blur comes first, except for a fully black or white photo: there the light is the problem.
    if sharpness < BLUR_THRESHOLD and not (contrast < FLAT and exposure):
        return PhotoResult.BLURRY
    return exposure


def measure(rgb: np.ndarray) -> tuple[float, float, float]:
    """Returns (sharpness, brightness, contrast)."""
    height, width = rgb.shape[:2]
    scale = WORKING_SIZE / max(height, width)
    if scale < 1:
        size = (max(1, round(width * scale)), max(1, round(height * scale)))
        rgb = cv2.resize(rgb, size, interpolation=cv2.INTER_AREA)
    grey = rgb.astype(np.float64) @ [0.299, 0.587, 0.114]
    contrast = float(grey.var())
    if contrast < FLAT:
        return 0.0, float(grey.mean()), contrast
    edges = cv2.Laplacian(grey, cv2.CV_64F)[1:-1, 1:-1].var()
    return float(1000 * edges / contrast), float(grey.mean()), contrast
