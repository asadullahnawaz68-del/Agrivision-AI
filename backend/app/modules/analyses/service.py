"""The online part of an analysis: cross-check (DD-05) and severity (SE-01)."""

from base64 import b64encode
from dataclasses import asdict
from datetime import UTC, datetime
from io import BytesIO

from PIL import Image
from pymongo.database import Database
from pymongo.errors import DuplicateKeyError

from app.ai.detector import Detector
from app.core.errors import ApiError
from app.core.storage import PhotoStorage
from app.modules.analyses.schemas import (
    AnalysisOut,
    DeviceResult,
    Outcome,
    ServerPrediction,
    Severity,
)
from app.modules.severity.service import estimate


def create_indexes(db: Database) -> None:
    db.detections.create_index([("user_id", 1), ("created_at", -1)])


def analyse(jpeg: bytes, device: DeviceResult, detector: Detector | None) -> AnalysisOut:
    with Image.open(BytesIO(jpeg)) as photo:
        photo.load()
        server = _cross_check(photo, device, detector)
        severity = None
        if device.disease_id:
            found = estimate(photo, device.disease_id)
            overlay = b64encode(found.overlay_png).decode() if found.overlay_png else None
            severity = Severity(
                method=found.method,
                percentage=found.percentage,
                reason=found.reason,
                overlay_png=overlay,
            )
    if server is None:
        outcome = Outcome.NOT_CHECKED
    elif server.class_id == device.class_id:
        outcome = Outcome.CROSS_CHECKED
    else:
        outcome = Outcome.DISAGREEMENT
    return AnalysisOut(
        record_id=device.record_id, outcome=outcome, server=server, severity=severity
    )


def _cross_check(
    photo: Image.Image, device: DeviceResult, detector: Detector | None
) -> ServerPrediction | None:
    # Two models can only be compared when both know the class.
    if detector is None or device.class_id not in {c["id"] for c in detector.classes}:
        return None
    if device.selected_crop not in {None, *(c["crop_id"] for c in detector.classes)}:
        return None
    score = detector.classify(photo, device.selected_crop)
    return ServerPrediction(**asdict(score), model_version=detector.version)


def save(
    db: Database,
    storage: PhotoStorage,
    user: dict,
    jpeg: bytes,
    device: DeviceResult,
    result: AnalysisOut,
) -> None:
    """Keeps the record of a signed-in farmer. The photo is kept only with consent (OH-02)."""
    record_id = str(device.record_id)
    owner = db.detections.find_one({"_id": record_id}, {"user_id": 1})
    if owner and owner["user_id"] != user["_id"]:
        raise ApiError(409, "record_exists", "This record belongs to another account")

    photo_path = None
    if _shares_photos(db, user["_id"]):
        photo_path = storage.save(user["_id"], f"{record_id}.jpg", jpeg)
    record = device.model_dump(exclude={"record_id"}) | {
        "outcome": result.outcome.value,
        "uncertain": result.outcome is Outcome.DISAGREEMENT,
        "server": result.server.model_dump() if result.server else None,
        "severity": result.severity.model_dump(exclude={"overlay_png"})
        if result.severity
        else None,
        "photo_path": photo_path,
        "received_at": datetime.now(UTC),
    }
    try:
        # The owner is part of the filter, so nobody can overwrite the record of another user.
        db.detections.update_one(
            {"_id": record_id, "user_id": user["_id"]}, {"$set": record}, upsert=True
        )
    except DuplicateKeyError as exc:
        raise ApiError(409, "record_exists", "This record belongs to another account") from exc


def _shares_photos(db: Database, user_id: str) -> bool:
    latest = db.consents.find_one({"user_id": user_id}, sort=[("accepted_at", -1)])
    return bool(latest and latest["share_photos"])
