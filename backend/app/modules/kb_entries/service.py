"""Rules for the advice entries (KB-01), after the table "Saving a Knowledge-Base Entry"."""

from datetime import UTC, datetime
from uuid import uuid4

from pymongo.database import Database

from app.core.errors import ApiError
from app.modules.kb_entries.schemas import EntryIn


def create_indexes(db: Database) -> None:
    db.kb_entries.create_index([("disease_id", 1), ("severity_level", 1)])
    db.kb_entries.create_index("source_id")
    db.kb_changes.create_index([("entry_id", 1), ("changed_at", -1)])


def _check(db: Database, data: EntryIn) -> None:
    disease = db.diseases.find_one({"_id": data.disease_id})
    if disease is None or disease["crop_id"] != data.crop_id:
        raise ApiError(422, "unknown_disease", "Choose a disease of this crop")
    if db.sources.find_one({"_id": data.source_id}) is None:
        raise ApiError(422, "unknown_source", "Choose a source from the list")
    if data.control_type == "chemical" and not (data.dose and data.safety_precautions):
        raise ApiError(422, "chemical_details_required", "Dose and safety precautions required")


def _log(db: Database, entry_id: str, action: str, fields: list[str], admin: dict) -> None:
    """The name is copied, so the log stays readable after the editor leaves."""
    db.kb_changes.insert_one(
        {
            "entry_id": entry_id,
            "action": action,
            "fields": fields,
            "editor_id": admin["_id"],
            "editor_name": admin["name"],
            "changed_at": datetime.now(UTC),
        }
    )


def _public(doc: dict) -> dict:
    hidden = {"_id", "updated_by"}
    return {"entry_id": doc["_id"]} | {k: v for k, v in doc.items() if k not in hidden}


def _stamp(admin: dict) -> dict:
    return {
        "status": "draft",
        "updated_at": datetime.now(UTC),
        "updated_by": admin["_id"],
        "updated_by_name": admin["name"],
    }


def list_entries(db: Database, crop_id: str | None, disease_id: str | None) -> list[dict]:
    query = {"crop_id": crop_id, "disease_id": disease_id}
    found = db.kb_entries.find({k: v for k, v in query.items() if v})
    levels = {"low": 0, "moderate": 1, "high": 2}
    entries = [_public(doc) for doc in found]
    return sorted(entries, key=lambda e: (e["disease_id"], levels[e["severity_level"]]))


def get_entry(db: Database, entry_id: str) -> dict:
    doc = db.kb_entries.find_one({"_id": entry_id})
    if doc is None:
        raise ApiError(404, "not_found", "This entry does not exist")
    return _public(doc)


def add_entry(db: Database, data: EntryIn, admin: dict) -> dict:
    _check(db, data)
    entry_id = uuid4().hex
    db.kb_entries.insert_one({"_id": entry_id} | data.model_dump() | _stamp(admin))
    _log(db, entry_id, "created", [], admin)
    return get_entry(db, entry_id)


def edit_entry(db: Database, entry_id: str, data: EntryIn, admin: dict) -> dict:
    before = get_entry(db, entry_id)
    _check(db, data)
    fields = [name for name, value in data.model_dump().items() if before.get(name) != value]
    if fields:
        db.kb_entries.update_one({"_id": entry_id}, {"$set": data.model_dump() | _stamp(admin)})
        _log(db, entry_id, "edited", fields, admin)
    return get_entry(db, entry_id)


def list_changes(db: Database, entry_id: str) -> list[dict]:
    get_entry(db, entry_id)
    return list(db.kb_changes.find({"entry_id": entry_id}).sort([("changed_at", -1), ("_id", -1)]))
