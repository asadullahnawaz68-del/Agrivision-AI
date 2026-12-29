"""Knowledge-base schema for crops, diseases and sources (KB-02, KB-05)."""

import re
from datetime import UTC, datetime

from pydantic import BaseModel, ConfigDict, Field, HttpUrl, field_validator, model_validator

_ARABIC_SCRIPT = re.compile(r"[\u0600-\u06ff]")


class _Input(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class _Named(_Input):
    name_en: str = Field(min_length=2, max_length=80)
    name_ur: str = Field(min_length=2, max_length=80)

    @field_validator("name_ur")
    @classmethod
    def must_be_urdu(cls, value: str) -> str:
        if not _ARABIC_SCRIPT.search(value):
            raise ValueError("write the Urdu name in Urdu script")
        return value


class CropIn(_Named):
    phase: int = Field(default=1, ge=1, le=2)


class DiseaseIn(_Named):
    crop_id: str
    description_en: str = Field(default="", max_length=2000)
    description_ur: str = Field(default="", max_length=2000)
    # Severity in % of the leaf: low is below low_max, moderate is up to moderate_max,
    # and everything above moderate_max is high.
    low_max: float = Field(default=10, gt=0, lt=100)
    moderate_max: float = Field(default=25, gt=0, lt=100)
    source_ids: list[str] = Field(default_factory=list, max_length=20)

    @model_validator(mode="after")
    def thresholds_in_order(self) -> "DiseaseIn":
        if self.low_max >= self.moderate_max:
            raise ValueError("the low limit must be smaller than the moderate limit")
        return self


class SourceIn(_Input):
    title: str = Field(min_length=3, max_length=200)
    organisation: str = Field(min_length=2, max_length=120)
    year: int = Field(ge=1950)
    url: HttpUrl | None = None

    @field_validator("year")
    @classmethod
    def not_in_the_future(cls, value: int) -> int:
        if value > datetime.now(UTC).year:
            raise ValueError("the year is in the future")
        return value


class ActiveIn(_Input):
    active: bool


class CropOut(CropIn):
    crop_id: str
    active: bool


class DiseaseOut(DiseaseIn):
    disease_id: str
    active: bool


class SourceOut(SourceIn):
    source_id: str
    used_by: int = 0


class ContentVersion(BaseModel):
    version: int


class ContentBundle(ContentVersion):
    crops: list[CropOut]
    diseases: list[DiseaseOut]
    sources: list[SourceOut]
