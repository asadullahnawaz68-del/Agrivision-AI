"""Firebase: verifies ID tokens (AM-02, NFR-05) and deletes sign-ins (AM-06)."""

import json
import os
from collections.abc import Callable
from functools import lru_cache

import firebase_admin
from firebase_admin import auth, credentials
from firebase_admin.exceptions import FirebaseError

from app.core.config import get_settings
from app.core.errors import ApiError

TokenVerifier = Callable[[str], dict]
AccountDeleter = Callable[[str], None]


@lru_cache
def firebase_app() -> firebase_admin.App:
    settings = get_settings()
    if settings.firebase_auth_emulator_host:
        os.environ["FIREBASE_AUTH_EMULATOR_HOST"] = settings.firebase_auth_emulator_host
    key = settings.firebase_service_account
    return firebase_admin.initialize_app(
        credentials.Certificate(json.loads(key)) if key else None,
        options={"projectId": settings.firebase_project_id},
    )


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


def _delete(uid: str) -> None:
    try:
        auth.delete_user(uid, app=firebase_app())
    except auth.UserNotFoundError:
        pass  # an earlier attempt already deleted it
    except FirebaseError as exc:
        raise ApiError(502, "sign_in_not_deleted", "Please try again in a minute") from exc


def get_account_deleter() -> AccountDeleter:
    """FastAPI dependency. Tests replace it."""
    return _delete
