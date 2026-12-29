"""POST /heatmap: used only when the phone cannot build the heat-map itself (DD-03)."""

from functools import lru_cache
from io import BytesIO

from fastapi import APIRouter, Depends, File, Form, Request, UploadFile
from fastapi.responses import Response
from PIL import Image

from app.ai.detector import Detector, get_detector
from app.core.errors import ApiError
from app.core.http_security import RateLimiter, client_key
from app.core.images import read_upload
from app.modules.heatmap.service import heat_map_png

router = APIRouter(tags=["analysis"])


@lru_cache
def get_heat_map_limiter() -> RateLimiter:
    return RateLimiter(20)


@router.post("/heatmap", response_class=Response)
def heat_map(
    request: Request,
    image: UploadFile = File(),
    class_id: str = Form(),
    detector: Detector | None = Depends(get_detector),
    limiter: RateLimiter = Depends(get_heat_map_limiter),
) -> Response:
    """A transparent PNG for the class, to put over the photo. Nothing is stored."""
    limiter.check(client_key(request))
    if detector is None:
        raise ApiError(503, "model_missing", "The server model is not available yet")
    numbers = {c["id"]: i for i, c in enumerate(detector.classes)}
    if class_id not in numbers:
        raise ApiError(422, "unknown_class", "The model does not know this class")
    with Image.open(BytesIO(read_upload(image))) as photo:
        _, maps = detector.run(photo)
    return Response(heat_map_png(maps, numbers[class_id]), media_type="image/png")
