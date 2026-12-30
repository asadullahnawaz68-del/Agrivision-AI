"""POST /photo-checks: the website sends a photo, because it has no model in the browser."""

from functools import lru_cache

from fastapi import APIRouter, Depends, File, Request, UploadFile

from app.ai.leaf_validator import LeafValidator, get_leaf_validator
from app.core.config import get_settings
from app.core.http_security import RateLimiter, client_key
from app.core.images import read_upload
from app.modules.photo_checks import service
from app.modules.photo_checks.schemas import PhotoCheckOut

router = APIRouter(tags=["analysis"])


@lru_cache
def get_photo_check_limiter() -> RateLimiter:
    return RateLimiter(get_settings().guest_analysis_limit)


@router.post("/photo-checks")
def check_photo(
    request: Request,
    image: UploadFile = File(),
    validator: LeafValidator = Depends(get_leaf_validator),
    limiter: RateLimiter = Depends(get_photo_check_limiter),
) -> PhotoCheckOut:
    """Public. The photo is only checked: nothing about it or the visitor is stored."""
    limiter.check(client_key(request))
    return service.check(read_upload(image), validator)
