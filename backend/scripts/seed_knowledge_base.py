"""Adds the phase 1 crops, diseases and first sources (S1-18, S1-20).

    python -m scripts.seed_knowledge_base

Safe to run again: it only adds what is missing and never overwrites an administrator's edits.
Diseases that were seeded in Sprint 1 get their description now (S2-20).
"""

import json
from datetime import UTC, datetime
from pathlib import Path

from pymongo.database import Database

from app.core.db import get_db
from app.modules.knowledge_base.schemas import DESCRIPTION, CropIn, DiseaseIn, SourceIn
from app.modules.knowledge_base.service import content_changed, create_indexes

_DATA = Path(__file__).parent.parent / "app/modules/knowledge_base/seed_data"
_SCHEMAS = {"crops": CropIn, "diseases": DiseaseIn, "sources": SourceIn}


def _describe(db: Database, fixed: dict, doc: dict) -> int:
    """Fills in the description of a disease that has none."""
    texts = {name: doc[name] for name in DESCRIPTION}
    empty = {"_id": fixed["_id"], "symptoms_en": {"$in": [None, ""]}}
    result = db.diseases.update_one(
        empty,
        {
            "$set": texts,
            "$addToSet": {"source_ids": {"$each": doc["source_ids"]}},
            "$unset": {"description_en": "", "description_ur": ""},  # one text in Sprint 1
        },
    )
    return result.modified_count


def seed(db: Database) -> dict[str, int]:
    create_indexes(db)
    added = {"descriptions": 0}
    for collection, schema in _SCHEMAS.items():
        added[collection] = 0
        for item in json.loads((_DATA / f"{collection}.json").read_text(encoding="utf-8")):
            fixed = {"_id": item.pop("_id")}
            if collection != "sources":
                fixed["active"] = item.pop("active", True)
            doc = fixed | schema(**item).model_dump(mode="json")
            doc |= {"updated_by": "seed", "updated_at": datetime.now(UTC)}
            result = db[collection].update_one(
                {"_id": doc.pop("_id")}, {"$setOnInsert": doc}, upsert=True
            )
            added[collection] += result.upserted_id is not None
            if collection == "diseases" and result.upserted_id is None:
                added["descriptions"] += _describe(db, fixed, doc)
    if any(added.values()):
        content_changed(db)
    return added


if __name__ == "__main__":
    print("Added:", seed(get_db()))
