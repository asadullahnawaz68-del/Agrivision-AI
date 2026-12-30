from datetime import date

from pydantic import BaseModel


class DayCount(BaseModel):
    day: date
    scans: int


class DiseaseCount(BaseModel):
    disease_id: str | None  # None means healthy
    crop_id: str
    scans: int


class ScanFigures(BaseModel):
    total: int
    days: list[DayCount]  # every day of the period, also the days without a scan
    results: list[DiseaseCount]
