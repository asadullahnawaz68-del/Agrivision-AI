from enum import StrEnum

from pydantic import BaseModel


class PhotoResult(StrEnum):
    """The rules of the decision table "Accepting a Leaf Photo for Analysis"."""

    BLURRY = "blurry"  # R1
    TOO_DARK = "too_dark"  # R2
    TOO_BRIGHT = "too_bright"  # R2
    NOT_SUPPORTED_LEAF = "not_supported_leaf"  # R3 and R4
    ACCEPTED = "accepted"  # R5


class PhotoCheckOut(BaseModel):
    result: PhotoResult
    crop_id: str | None = None  # only for an accepted photo
