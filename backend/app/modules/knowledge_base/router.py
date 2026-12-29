"""Knowledge-base endpoints. Reading is open to the app, changing is for administrators."""

from fastapi import APIRouter, Depends
from pymongo.database import Database

from app.core.db import get_db
from app.core.security import Role, require_roles
from app.modules.knowledge_base import service
from app.modules.knowledge_base.schemas import (
    ActiveIn,
    ContentBundle,
    ContentVersion,
    CropIn,
    CropOut,
    DiseaseIn,
    DiseaseOut,
    SourceIn,
    SourceOut,
)
from app.modules.knowledge_base.service import create_indexes  # noqa: F401  (used by app.main)

router = APIRouter(tags=["knowledge base"])
admin_only = require_roles(Role.ADMINISTRATOR)

# Content update for the app


@router.get("/content/version")
def get_content_version(db: Database = Depends(get_db)) -> ContentVersion:
    return ContentVersion(version=service.content_version(db))


@router.get("/content")
def get_content(db: Database = Depends(get_db)) -> ContentBundle:
    return service.content_bundle(db)


# Crops (KB-05)


@router.get("/crops")
def list_crops(db: Database = Depends(get_db)) -> list[CropOut]:
    return service.list_crops(db)


@router.post("/crops", status_code=201)
def add_crop(
    data: CropIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> CropOut:
    return service.add_crop(db, data, admin)


@router.put("/crops/{crop_id}")
def edit_crop(
    crop_id: str, data: CropIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> CropOut:
    return service.edit_crop(db, crop_id, data, admin)


@router.patch("/crops/{crop_id}")
def set_crop_active(
    crop_id: str, data: ActiveIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> CropOut:
    return service.set_crop_active(db, crop_id, data.active, admin)


# Diseases and severity thresholds (KB-05)


@router.get("/diseases")
def list_diseases(crop_id: str | None = None, db: Database = Depends(get_db)) -> list[DiseaseOut]:
    return service.list_diseases(db, crop_id)


@router.post("/diseases", status_code=201)
def add_disease(
    data: DiseaseIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> DiseaseOut:
    return service.add_disease(db, data, admin)


@router.put("/diseases/{disease_id}")
def edit_disease(
    disease_id: str,
    data: DiseaseIn,
    admin: dict = Depends(admin_only),
    db: Database = Depends(get_db),
) -> DiseaseOut:
    return service.edit_disease(db, disease_id, data, admin)


@router.patch("/diseases/{disease_id}")
def set_disease_active(
    disease_id: str,
    data: ActiveIn,
    admin: dict = Depends(admin_only),
    db: Database = Depends(get_db),
) -> DiseaseOut:
    return service.set_disease_active(db, disease_id, data.active, admin)


# Sources (KB-02)


@router.get("/sources")
def list_sources(db: Database = Depends(get_db)) -> list[SourceOut]:
    return service.list_sources(db)


@router.get("/sources/{source_id}")
def get_source(source_id: str, db: Database = Depends(get_db)) -> SourceOut:
    return service.get_source(db, source_id)


@router.post("/sources", status_code=201)
def add_source(
    data: SourceIn, admin: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> SourceOut:
    return service.add_source(db, data, admin)


@router.put("/sources/{source_id}")
def edit_source(
    source_id: str,
    data: SourceIn,
    admin: dict = Depends(admin_only),
    db: Database = Depends(get_db),
) -> SourceOut:
    return service.edit_source(db, source_id, data, admin)


@router.delete("/sources/{source_id}", status_code=204)
def delete_source(
    source_id: str, _: dict = Depends(admin_only), db: Database = Depends(get_db)
) -> None:
    service.delete_source(db, source_id)
