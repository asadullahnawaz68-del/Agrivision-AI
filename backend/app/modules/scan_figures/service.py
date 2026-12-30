"""Counts the saved scans for the overview. It reads no names, photos or places."""

from collections import Counter
from datetime import UTC, datetime, time, timedelta

from pymongo.database import Database

from app.modules.scan_figures.schemas import DayCount, DiseaseCount, ScanFigures

DAYS = 30


def create_indexes(db: Database) -> None:
    db.detections.create_index("received_at")


def scan_figures(db: Database, now: datetime) -> ScanFigures:
    today = now.astimezone(UTC).date()
    first = today - timedelta(days=DAYS - 1)
    period = {"received_at": {"$gte": datetime.combine(first, time(), UTC)}}
    by_day = db.detections.aggregate(
        [
            {"$match": period},
            {
                "$group": {
                    "_id": {"$dateToString": {"format": "%Y-%m-%d", "date": "$received_at"}},
                    "scans": {"$sum": 1},
                }
            },
        ]
    )
    counts = Counter({row["_id"]: row["scans"] for row in by_day})
    results = db.detections.aggregate(
        [
            {"$match": period},
            {
                "$group": {
                    "_id": {"disease_id": "$disease_id", "crop_id": "$crop_id"},
                    "scans": {"$sum": 1},
                }
            },
        ]
    )
    days = [first + timedelta(days=i) for i in range(DAYS)]
    return ScanFigures(
        total=sum(counts.values()),
        days=[DayCount(day=day, scans=counts[day.isoformat()]) for day in days],
        results=sorted(
            (DiseaseCount(**row["_id"], scans=row["scans"]) for row in results),
            key=lambda row: (-row.scans, row.crop_id, row.disease_id or ""),
        ),
    )
