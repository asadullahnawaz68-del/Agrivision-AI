"""Rules of the knowledge base (KB-02, KB-05).

Documents are stored with the public id as `_id`. Crop and disease ids are made from the
English name when they are created and never change, because the AI models use them as labels.
"""

import re
from datetime import UTC, datetime
from uuid import uuid4

from pymongo.database import Database
from pymongo.errors import DuplicateKeyError

from app.core.errors import ApiError
from app.modules.knowledge_base.schemas import CropIn, DiseaseIn, SourceIn


def create_indexes(db: Database) -> None:
    db.diseases.create_index("crop_id")
    db.diseases.create_index("source_ids")


def content_version(db: Database) -> int:
    doc = db.meta.find_one({"_id": "content"})
    return doc["version"] if doc else 0


def content_changed(db: Database) -> None:
    """Tells the apps that there is a new content update to download."""
    db.meta.update_one({"_id": "content"}, {"$inc": {"version": 1}}, upsert=True)


def _slug(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def _stamp(admin: dict) -> dict:
    return {"updated_by": admin["_id"], "updated_at": datetime.now(UTC)}


def _public(doc: dict, id_name: str) -> dict:
    # The last two were one text in Sprint 1. `seed_knowledge_base` replaces them.
    hidden = {"_id", "updated_by", "updated_at", "description_en", "description_ur"}
    return {id_name: doc["_id"]} | {k: v for k, v in doc.items() if k not in hidden}


def _insert(collection, doc: dict) -> None:
    if not doc["_id"]:
        raise ApiError(422, "invalid_name", "The English name needs letters or numbers")
    try:
        collection.insert_one(doc)
    except DuplicateKeyError as exc:
        raise ApiError(409, "already_exists", "An entry with this name already exists") from exc


def _update(collection, item_id: str, changes: dict) -> None:
    if collection.update_one({"_id": item_id}, {"$set": changes}).matched_count == 0:
        raise ApiError(404, "not_found", "This entry does not exist")


# Crops


def list_crops(db: Database) -> list[dict]:
    return [_public(d, "crop_id") for d in db.crops.find().sort([("phase", 1), ("_id", 1)])]


def get_crop(db: Database, crop_id: str) -> dict:
    return _get(db.crops, crop_id, "crop_id")


def add_crop(db: Database, data: CropIn, admin: dict) -> dict:
    crop_id = _slug(data.name_en)
    _insert(db.crops, {"_id": crop_id, "active": True} | data.model_dump() | _stamp(admin))
    content_changed(db)
    return get_crop(db, crop_id)


def edit_crop(db: Database, crop_id: str, data: CropIn, admin: dict) -> dict:
    _update(db.crops, crop_id, data.model_dump() | _stamp(admin))
    content_changed(db)
    return get_crop(db, crop_id)


def set_crop_active(db: Database, crop_id: str, active: bool, admin: dict) -> dict:
    _update(db.crops, crop_id, {"active": active} | _stamp(admin))
    content_changed(db)
    return get_crop(db, crop_id)


# Diseases


def list_diseases(db: Database, crop_id: str | None = None) -> list[dict]:
    query = {"crop_id": crop_id} if crop_id else {}
    return [_public(d, "disease_id") for d in db.diseases.find(query).sort("_id", 1)]


def get_disease(db: Database, disease_id: str) -> dict:
    return _get(db.diseases, disease_id, "disease_id")


def _check_links(db: Database, data: DiseaseIn) -> None:
    if db.crops.find_one({"_id": data.crop_id}) is None:
        raise ApiError(422, "unknown_crop", "Choose a crop from the list")
    wanted = set(data.source_ids)
    if db.sources.count_documents({"_id": {"$in": list(wanted)}}) != len(wanted):
        raise ApiError(422, "unknown_source", "One of the sources does not exist")


def add_disease(db: Database, data: DiseaseIn, admin: dict) -> dict:
    _check_links(db, data)
    slug = _slug(data.name_en)
    disease_id = f"{data.crop_id}_{slug}" if slug else ""
    _insert(db.diseases, {"_id": disease_id, "active": True} | data.model_dump() | _stamp(admin))
    content_changed(db)
    return get_disease(db, disease_id)


def edit_disease(db: Database, disease_id: str, data: DiseaseIn, admin: dict) -> dict:
    if get_disease(db, disease_id)["crop_id"] != data.crop_id:
        # The crop is part of the id, and the id is a model label.
        raise ApiError(422, "crop_is_fixed", "Add a new disease to use another crop")
    _check_links(db, data)
    _update(db.diseases, disease_id, data.model_dump() | _stamp(admin))
    content_changed(db)
    return get_disease(db, disease_id)


def set_disease_active(db: Database, disease_id: str, active: bool, admin: dict) -> dict:
    _update(db.diseases, disease_id, {"active": active} | _stamp(admin))
    content_changed(db)
    return get_disease(db, disease_id)


# Sources


def _used_by(db: Database, source_id: str) -> int:
    # `kb_entries` are the advice entries of the module kb_entries (KB-01).
    return db.diseases.count_documents({"source_ids": source_id}) + db.kb_entries.count_documents(
        {"source_id": source_id}
    )


def list_sources(db: Database) -> list[dict]:
    return [
        _public(d, "source_id") | {"used_by": _used_by(db, d["_id"])}
        for d in db.sources.find().sort("title", 1)
    ]


def get_source(db: Database, source_id: str) -> dict:
    return _get(db.sources, source_id, "source_id") | {"used_by": _used_by(db, source_id)}


def add_source(db: Database, data: SourceIn, admin: dict) -> dict:
    source_id = uuid4().hex
    _insert(db.sources, {"_id": source_id} | data.model_dump(mode="json") | _stamp(admin))
    content_changed(db)
    return get_source(db, source_id)


def edit_source(db: Database, source_id: str, data: SourceIn, admin: dict) -> dict:
    _update(db.sources, source_id, data.model_dump(mode="json") | _stamp(admin))
    content_changed(db)
    return get_source(db, source_id)


def delete_source(db: Database, source_id: str) -> None:
    used_by = _used_by(db, source_id)
    if used_by:
        entries = "entry" if used_by == 1 else "entries"
        raise ApiError(409, "source_in_use", f"Cannot delete: used by {used_by} {entries}")
    if db.sources.delete_one({"_id": source_id}).deleted_count == 0:
        raise ApiError(404, "not_found", "This entry does not exist")
    content_changed(db)


def _get(collection, item_id: str, id_name: str) -> dict:
    doc = collection.find_one({"_id": item_id})
    if doc is None:
        raise ApiError(404, "not_found", "This entry does not exist")
    return _public(doc, id_name)


def content_bundle(db: Database) -> dict:
    """Everything the app keeps offline. Phase 2 crops are included as "coming soon"."""
    # The version is read first: a change made meanwhile only causes one extra download.
    version = content_version(db)
    crops = [c for c in list_crops(db) if c["active"] or c["phase"] == 2]
    active_ids = {c["crop_id"] for c in crops if c["active"]}
    return {
        "version": version,
        "crops": crops,
        "diseases": [d for d in list_diseases(db) if d["active"] and d["crop_id"] in active_ids],
        "sources": list_sources(db),
    }
