"""Advice entries of the knowledge base (KB-01). Only administrators read and write them."""

from fastapi import APIRouter, Depends
from pymongo.database import Database

from app.core.db import get_db
from app.core.security import Role, require_roles
from app.modules.kb_entries import service
from app.modules.kb_entries.schemas import ChangeOut, EntryIn, EntryOut
from app.modules.kb_entries.service import create_indexes  # noqa: F401  (used by app.main)

router = APIRouter(tags=["knowledge base"])
admin_only = require_roles(Role.ADMINISTRATOR)


@router.get("/kb-entries")
def list_entries(
    crop_id: str | None = None,
    disease_id: str | None = None,
    _: dict = Depends(admin_only),
    db: Database = Depends(get_db),
) -> list[EntryOut]:
    return service.list_entries(db, crop_id, disease_id)


@router.post("/kb-entries", status_code=201)
def add_entry(
    data: EntryIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> EntryOut:
    return service.add_entry(db, data, admin)


@router.put("/kb-entries/{entry_id}")
def edit_entry(
    entry_id: str, data: EntryIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> EntryOut:
    return service.edit_entry(db, entry_id, data, admin)


@router.get("/kb-entries/{entry_id}/changes")
def list_changes(
    entry_id: str, _: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> list[ChangeOut]:
    return service.list_changes(db, entry_id)
