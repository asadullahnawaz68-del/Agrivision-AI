"""Firebase ID token verification (AM-02, NFR-05)."""

import os
from collections.abc import Callable
from functools import lru_cache

import firebase_admin
from firebase_admin import auth

from app.core.config import get_settings
from app.core.errors import ApiError

TokenVerifier = Callable[[str], dict]


@lru_cache
def firebase_app() -> firebase_admin.App:
    settings = get_settings()
    if settings.firebase_auth_emulator_host:
        os.environ["FIREBASE_AUTH_EMULATOR_HOST"] = settings.firebase_auth_emulator_host
    return firebase_admin.initialize_app(options={"projectId": settings.firebase_project_id})


def _verify(token: str) -> dict:
    try:
        return auth.verify_id_token(token, app=firebase_app(), check_revoked=True)
    except (
        ValueError,
        auth.InvalidIdTokenError,  # also covers expired and revoked tokens
        auth.UserDisabledError,
        auth.UserNotFoundError,
    ) as exc:
        raise ApiError(401, "invalid_token", "Please sign in again") from exc


def get_token_verifier() -> TokenVerifier:
    """FastAPI dependency. Tests replace it with a fake verifier."""
    return _verify
