from datetime import datetime
from enum import StrEnum
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator


class DeviceResult(BaseModel):
    """What the model on the phone found. The app sends it as JSON, next to the photo."""

    model_config = ConfigDict(extra="forbid")

    record_id: UUID  # made by the app, so sending it again does not make a second record
    class_id: str = Field(max_length=80)
    crop_id: str = Field(max_length=80)
    disease_id: str | None = Field(default=None, max_length=120)  # None means healthy
    confidence: float = Field(ge=0, le=1)
    model_version: str = Field(max_length=20)
    selected_crop: str | None = Field(default=None, max_length=80)  # IC-05
    created_at: datetime

    @field_validator("created_at")
    @classmethod
    def needs_time_zone(cls, value: datetime) -> datetime:
        if value.tzinfo is None:
            raise ValueError("created_at needs a time zone")
        return value


class Outcome(StrEnum):
    """The rules of the decision table "Final Result of a Detection"."""

    NOT_CHECKED = "not_checked"  # R2: the server has no answer, the result of the phone counts
    DISAGREEMENT = "disagreement"  # R3: shown as uncertain, with both predictions
    CROSS_CHECKED = "cross_checked"  # R4


class ServerPrediction(BaseModel):
    class_id: str
    crop_id: str
    disease_id: str | None
    confidence: float
    model_version: str


class Severity(BaseModel):
    method: Literal["colour", "unet"]
    percentage: float | None
    reason: Literal["leaf_not_found", "not_measurable"] | None
    overlay_png: str | None  # base64


class AnalysisOut(BaseModel):
    record_id: UUID
    outcome: Outcome
    server: ServerPrediction | None
    severity: Severity | None  # None for a healthy leaf
