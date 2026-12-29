import re
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator


class EntryIn(BaseModel):
    """One piece of advice. Every field is required (KB-01). `dose` and `safety_precautions`
    are required for chemical control only, and the service checks that."""

    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)

    crop_id: str
    disease_id: str
    severity_level: Literal["low", "moderate", "high"]
    control_type: Literal["cultural", "biological", "chemical"]
    recommendation_en: str = Field(min_length=10, max_length=2000)
    recommendation_ur: str = Field(min_length=10, max_length=2000)
    source_id: str
    dose: str = Field(default="", max_length=500)
    safety_precautions: str = Field(default="", max_length=2000)

    @field_validator("recommendation_ur")
    @classmethod
    def must_be_urdu(cls, value: str) -> str:
        if not re.search(r"[\u0600-\u06ff]", value):
            raise ValueError("write the Urdu recommendation in Urdu script")
        return value


class EntryOut(EntryIn):
    entry_id: str
    # Verifying and publishing is KB-03. Until then every entry is a draft, and the app does
    # not receive drafts.
    status: Literal["draft"]
    updated_at: datetime
    updated_by_name: str


class ChangeOut(BaseModel):
    action: Literal["created", "edited"]
    fields: list[str]
    editor_name: str
    changed_at: datetime
