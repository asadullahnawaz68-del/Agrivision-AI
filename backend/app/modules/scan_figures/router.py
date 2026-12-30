"""How many leaves were scanned in the last 30 days, for the overview of the dashboard."""

from datetime import UTC, datetime

from fastapi import APIRouter, Depends
from pymongo.database import Database

from app.core.db import get_db
from app.core.security import Role, require_roles
from app.modules.scan_figures import service
from app.modules.scan_figures.schemas import ScanFigures
from app.modules.scan_figures.service import create_indexes  # noqa: F401  (used by app.main)

router = APIRouter(tags=["overview"])
staff = require_roles(Role.ADMINISTRATOR, Role.EXTENSION_OFFICER, Role.ANALYST)


@router.get("/scan-figures")
def scan_figures(_: dict = Depends(staff), db: Database = Depends(get_db)) -> ScanFigures:
    return service.scan_figures(db, datetime.now(UTC))
