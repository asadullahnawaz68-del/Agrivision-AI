"""Writes the seed data to mobile/assets/content.json, the content of a new app (DD-04).

    python -m scripts.export_app_content

A phone that never was online then also has the descriptions. Run it after every change of the
seed data. Later changes from the dashboard reach the app through GET /content.
"""

import json
from pathlib import Path

from app.modules.knowledge_base.schemas import CropOut, DiseaseOut, SourceOut
from scripts.seed_knowledge_base import _DATA

APP_FILE = Path(__file__).parents[2] / "mobile/assets/content.json"


def app_content() -> dict:
    def read(name: str, schema, id_name: str, **defaults) -> list[dict]:
        items = json.loads((_DATA / f"{name}.json").read_text(encoding="utf-8"))
        items = [defaults | {id_name: item.pop("_id")} | item for item in items]
        return [schema(**item).model_dump(mode="json") for item in items]

    diseases = read("diseases", DiseaseOut, "disease_id", active=True)
    return {
        "version": 0,  # so every version of the server is newer
        "crops": read("crops", CropOut, "crop_id"),
        "diseases": sorted(diseases, key=lambda d: d["disease_id"]),
        "sources": read("sources", SourceOut, "source_id"),
    }


if __name__ == "__main__":
    text = json.dumps(app_content(), ensure_ascii=False, indent=2)
    APP_FILE.write_text(text + "\n", encoding="utf-8")
    print("Wrote", APP_FILE)
