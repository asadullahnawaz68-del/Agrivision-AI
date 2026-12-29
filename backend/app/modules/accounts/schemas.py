import json
from datetime import datetime
from pathlib import Path
from typing import Literal

import phonenumbers
from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator, model_validator

from app.core.security import Role

_LIST = json.loads((Path(__file__).parent / "districts.json").read_text(encoding="utf-8"))
# The app has the same list in mobile/assets/districts.json. Change both together.
DISTRICTS = {district["id"] for district in _LIST}


class _Input(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class RegisterIn(_Input):
    """Phone, email and role are not accepted here: they come from the verified token."""

    name: str = Field(min_length=2, max_length=80)
    language: Literal["ur", "en"] = "ur"


class ProfileIn(_Input):
    """AM-05: only the fields that are sent are changed."""

    name: str | None = Field(default=None, min_length=2, max_length=80)
    language: Literal["ur", "en"] | None = None
    district: str | None = None
    main_crops: list[str] | None = Field(default=None, max_length=10)

    @field_validator("name", "language", "main_crops")
    @classmethod
    def cannot_be_removed(cls, value):
        # This runs only for a field that was sent.
        if value is None:
            raise ValueError("this cannot be empty")
        return value

    @field_validator("district")
    @classmethod
    def must_be_in_the_list(cls, value: str | None) -> str | None:
        if value is not None and value not in DISTRICTS:
            raise ValueError("choose a district from the list")
        return value


class RoleIn(_Input):
    role: Role


class UserOut(BaseModel):
    user_id: str
    name: str
    phone: str | None
    email: str | None
    role: Role
    language: str
    district: str | None
    main_crops: list[str]
    active: bool
    created_at: datetime

    @classmethod
    def from_doc(cls, doc: dict) -> "UserOut":
        return cls(
            user_id=doc["_id"],
            name=doc["name"],
            phone=doc.get("phone"),
            email=doc.get("email"),
            role=doc["role"],
            language=doc["language"],
            district=doc.get("district"),
            main_crops=doc.get("main_crops", []),
            active=doc["active"],
            created_at=doc["created_at"],
        )


class UserPage(BaseModel):
    users: list[UserOut]
    total: int


class ConsentIn(_Input):
    terms_version: str = Field(min_length=1, max_length=20)
    accepted_at: datetime
    share_photos: bool = False

    @field_validator("accepted_at")
    @classmethod
    def needs_time_zone(cls, value: datetime) -> datetime:
        if value.tzinfo is None:
            raise ValueError("accepted_at needs a time zone")
        return value


class AccountCheckIn(_Input):
    phone: str | None = None
    email: EmailStr | None = None

    @field_validator("phone")
    @classmethod
    def to_e164(cls, value: str | None) -> str | None:
        if value is None:
            return None
        try:
            number = phonenumbers.parse(value, "PK")
        except phonenumbers.NumberParseException as exc:
            raise ValueError("not a phone number") from exc
        if not phonenumbers.is_possible_number(number):
            raise ValueError("not a phone number")
        return phonenumbers.format_number(number, phonenumbers.PhoneNumberFormat.E164)

    @model_validator(mode="after")
    def exactly_one(self) -> "AccountCheckIn":
        if (self.phone is None) == (self.email is None):
            raise ValueError("send either phone or email")
        return self


class AccountCheckOut(BaseModel):
    registered: bool


class MenuItem(BaseModel):
    key: str
    path: str
    available: bool


class DashboardSession(BaseModel):
    user: UserOut
    menu: list[MenuItem]
