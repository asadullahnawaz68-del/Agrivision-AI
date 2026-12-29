"""Shared fixtures: an in-memory MongoDB and a fake Firebase verifier.

A test token is just the uid. `TOKENS` says which claims Firebase would return for it.
"""

from datetime import UTC, datetime

import mongomock
import pytest
from fastapi.testclient import TestClient

from app.core.db import get_db
from app.core.errors import ApiError
from app.core.firebase import get_account_deleter, get_token_verifier
from app.core.http_security import RateLimiter
from app.core.storage import FolderStorage, get_photo_storage
from app.main import app
from app.modules.accounts.router import get_account_check_limiter
from app.modules.accounts.service import create_indexes

TOKENS = {
    "new-phone": {"uid": "new-phone", "phone_number": "+923000000000"},
    "same-phone": {"uid": "same-phone", "phone_number": "+923000000000"},
    "new-email": {"uid": "new-email", "email": "Ali@Agrivision.pk", "email_verified": True},
    "unverified": {"uid": "unverified", "email": "x@agrivision.pk", "email_verified": False},
}


def _fake_verify(token: str) -> dict:
    if token in TOKENS:
        return TOKENS[token]
    if token.startswith("user-"):
        return {"uid": token}
    raise ApiError(401, "invalid_token", "Please sign in again")


@pytest.fixture
def db():
    database = mongomock.MongoClient(tz_aware=True).agrivision
    create_indexes(database)
    return database


@pytest.fixture
def photos(tmp_path):
    return FolderStorage(tmp_path)


@pytest.fixture
def deleted_sign_ins():
    """The uids whose Firebase account was deleted."""
    return []


@pytest.fixture
def client(db, photos, deleted_sign_ins):
    limiter = RateLimiter(limit=5)
    app.dependency_overrides[get_db] = lambda: db
    app.dependency_overrides[get_token_verifier] = lambda: _fake_verify
    app.dependency_overrides[get_photo_storage] = lambda: photos
    app.dependency_overrides[get_account_deleter] = lambda: deleted_sign_ins.append
    app.dependency_overrides[get_account_check_limiter] = lambda: limiter
    # Not used as a context manager, so the start-up step does not look for a real MongoDB.
    yield TestClient(app)
    app.dependency_overrides.clear()


@pytest.fixture
def login(db):
    """login("administrator") stores a user with that role and returns the request headers."""

    def _login(role: str = "farmer", active: bool = True) -> dict:
        uid = f"user-{role}"
        db.users.insert_one(
            {
                "_id": uid,
                "name": role.title(),
                "email": f"{role}@agrivision.pk",
                "language": "en",
                "role": role,
                "active": active,
                "created_at": datetime.now(UTC),
            }
        )
        return bearer(uid)

    return _login


def bearer(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}
