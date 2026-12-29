"""Removes GPS and all other metadata from a photo (NFR-05).

The app already strips metadata before upload. The server does it again, because
it must not depend on the client. Every upload goes through `read_upload`.
"""

from io import BytesIO

from fastapi import UploadFile
from PIL import Image, ImageOps, UnidentifiedImageError

from app.core.errors import ApiError

_ALLOWED = {"JPEG", "PNG"}
_MAX_PIXELS = 50_000_000


def strip_metadata(data: bytes) -> bytes:
    """Returns a clean JPEG with the rotation from EXIF already applied."""
    try:
        with Image.open(BytesIO(data)) as source:
            if source.format not in _ALLOWED or source.width * source.height > _MAX_PIXELS:
                raise ApiError(422, "unsupported_image", "Send a JPEG or PNG photo")
            upright = ImageOps.exif_transpose(source).convert("RGB")
    except (UnidentifiedImageError, OSError) as exc:
        raise ApiError(422, "unsupported_image", "Send a JPEG or PNG photo") from exc

    # A new image has no EXIF, XMP, comments or embedded thumbnail to carry over.
    clean = Image.new("RGB", upright.size)
    clean.paste(upright)
    out = BytesIO()
    clean.save(out, format="JPEG", quality=92)
    return out.getvalue()


MAX_UPLOAD_BYTES = 8_000_000  # the app sends at most 1600 pixels, which is about 1 MB


def read_upload(file: UploadFile) -> bytes:
    """Reads an uploaded photo and returns it as a clean JPEG."""
    data = file.file.read(MAX_UPLOAD_BYTES + 1)
    if len(data) > MAX_UPLOAD_BYTES:
        raise ApiError(413, "image_too_large", "Send a photo of at most 8 MB")
    return strip_metadata(data)
