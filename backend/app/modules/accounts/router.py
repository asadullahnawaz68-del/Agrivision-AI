"""Account endpoints (AM-01, AM-02, AM-04, AM-08, OH-02)."""

from functools import lru_cache

from fastapi import APIRouter, Depends, Request
from pymongo.database import Database

from app.core.config import get_settings
from app.core.db import get_db
from app.core.http_security import RateLimiter, client_key
from app.core.security import DASHBOARD_ROLES, get_current_user, get_identity, require_roles
from app.modules.accounts import service
from app.modules.accounts.menu import menu_for
from app.modules.accounts.schemas import (
    AccountCheckIn,
    AccountCheckOut,
    ConsentIn,
    DashboardSession,
    RegisterIn,
    UserOut,
)
from app.modules.accounts.service import create_indexes  # noqa: F401  (used by app.main)

router = APIRouter(tags=["accounts"])


@lru_cache
def get_account_check_limiter() -> RateLimiter:
    return RateLimiter(get_settings().account_check_limit)


@router.post("/users", status_code=201)
def register(
    data: RegisterIn,
    identity: dict = Depends(get_identity),
    db: Database = Depends(get_db),
) -> UserOut:
    """AM-01: creates the farmer profile after Firebase verified the phone or email."""
    return UserOut.from_doc(service.register(db, identity, data))


@router.get("/users/me")
def me(user: dict = Depends(get_current_user)) -> UserOut:
    """AM-02: the profile of the signed-in user."""
    return UserOut.from_doc(user)


@router.post("/consents", status_code=204)
def accept_terms(
    data: ConsentIn,
    user: dict = Depends(get_current_user),
    db: Database = Depends(get_db),
) -> None:
    """OH-02: records which version of the terms was accepted, and when."""
    service.save_consent(db, user, data)


@router.post("/accounts/check")
def check_account(
    data: AccountCheckIn,
    request: Request,
    db: Database = Depends(get_db),
    limiter: RateLimiter = Depends(get_account_check_limiter),
) -> AccountCheckOut:
    """AM-04: tells the app whether a phone or email is registered.

    New Firebase projects hide this on purpose (email enumeration protection), but the
    acceptance criteria ask for it. The rate limit keeps it from being used to scan numbers.
    """
    limiter.check(client_key(request))
    return AccountCheckOut(registered=service.is_registered(db, data))


@router.get("/dashboard/session")
def dashboard_session(user: dict = Depends(require_roles(*DASHBOARD_ROLES))) -> DashboardSession:
    """AM-08: 403 for farmers. Other roles get their profile and their menu."""
    return DashboardSession(user=UserOut.from_doc(user), menu=menu_for(user["role"]))
