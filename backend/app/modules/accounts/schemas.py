from datetime import datetime
from typing import Literal

import phonenumbers
from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator, model_validator

from app.core.security import Role


class _Input(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class RegisterIn(_Input):
    """Phone, email and role are not accepted here: they come from the verified token."""

    name: str = Field(min_length=2, max_length=80)
    language: Literal["ur", "en"] = "ur"


class UserOut(BaseModel):
    user_id: str
    name: str
    phone: str | None
    email: str | None
    role: Role
    language: str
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
            created_at=doc["created_at"],
        )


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
