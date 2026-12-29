"""Who is calling, and are they allowed? (AM-02, AM-08, NFR-05)

Order of the checks follows the Sprint 1 decision table "Access to the Web Dashboard":
R1 bad token -> 401, R2 deactivated -> 403, R3 wrong role -> 403, R4 allowed.
"""

from collections.abc import Callable
from enum import StrEnum

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pymongo.database import Database

from app.core.db import get_db
from app.core.errors import ApiError
from app.core.firebase import TokenVerifier, get_token_verifier

_bearer = HTTPBearer(auto_error=False)


class Role(StrEnum):
    FARMER = "farmer"
    EXTENSION_OFFICER = "extension_officer"
    ADMINISTRATOR = "administrator"
    ANALYST = "analyst"


DASHBOARD_ROLES = (Role.EXTENSION_OFFICER, Role.ADMINISTRATOR, Role.ANALYST)


def get_identity(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    verify: TokenVerifier = Depends(get_token_verifier),
) -> dict:
    """The verified Firebase claims. The person may not have a profile yet."""
    if credentials is None:
        raise ApiError(401, "missing_token", "Sign in first")
    return verify(credentials.credentials)


def get_current_user(
    identity: dict = Depends(get_identity), db: Database = Depends(get_db)
) -> dict:
    user = db.users.find_one({"_id": identity["uid"]})
    if user is None:
        raise ApiError(404, "profile_not_found", "No profile exists for this account")
    if not user["active"]:
        raise ApiError(403, "account_deactivated", "This account is deactivated")
    return user


def get_optional_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    verify: TokenVerifier = Depends(get_token_verifier),
    db: Database = Depends(get_db),
) -> dict | None:
    """None for a guest of the app. A bad token is still refused, not treated as a guest."""
    if credentials is None:
        return None
    return get_current_user(get_identity(credentials, verify), db)


def require_roles(*roles: Role) -> Callable[..., dict]:
    """Use as `Depends(require_roles(Role.ADMINISTRATOR))`."""

    def check(user: dict = Depends(get_current_user)) -> dict:
        if user["role"] not in roles:
            raise ApiError(403, "access_denied", "Your role does not allow this")
        return user

    return check
