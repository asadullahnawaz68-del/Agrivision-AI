"""POST /analyses: the app sends a photo and its own result when the phone is online."""

from functools import lru_cache

from fastapi import APIRouter, Depends, File, Form, Request, UploadFile
from fastapi.exceptions import RequestValidationError
from pydantic import ValidationError
from pymongo.database import Database

from app.ai.detector import Detector, get_detector
from app.core.config import get_settings
from app.core.db import get_db
from app.core.http_security import RateLimiter, client_key
from app.core.images import read_upload
from app.core.security import get_optional_user
from app.core.storage import PhotoStorage, get_photo_storage
from app.modules.analyses import service
from app.modules.analyses.schemas import AnalysisOut, DeviceResult
from app.modules.analyses.service import create_indexes  # noqa: F401  (used by app.main)

router = APIRouter(tags=["analysis"])


@lru_cache
def get_guest_limiter() -> RateLimiter:
    return RateLimiter(get_settings().guest_analysis_limit)


@lru_cache
def get_user_limiter() -> RateLimiter:
    return RateLimiter(get_settings().user_analysis_limit)


def _device_result(device_result: str = Form(max_length=2000)) -> DeviceResult:
    try:
        return DeviceResult.model_validate_json(device_result)
    except ValidationError as exc:
        errors = [e | {"loc": ("body", *e["loc"])} for e in exc.errors(include_context=False)]
        raise RequestValidationError(errors) from exc


@router.post("/analyses")
def analyse(
    request: Request,
    image: UploadFile = File(),
    device: DeviceResult = Depends(_device_result),
    user: dict | None = Depends(get_optional_user),
    db: Database = Depends(get_db),
    detector: Detector | None = Depends(get_detector),
    storage: PhotoStorage = Depends(get_photo_storage),
    guests: RateLimiter = Depends(get_guest_limiter),
    users: RateLimiter = Depends(get_user_limiter),
) -> AnalysisOut:
    """Works for guests too, but nothing about a guest is stored on the server."""
    if user:
        users.check(user["_id"])
    else:
        guests.check(client_key(request))
    jpeg = read_upload(image)
    result = service.analyse(jpeg, device, detector)
    if user:
        service.save(db, storage, user, jpeg, device, result)
    return result
