"""MongoDB connection, shared by every module."""

from functools import lru_cache

from pymongo import MongoClient
from pymongo.database import Database

from app.core.config import get_settings


@lru_cache
def _client() -> MongoClient:
    return MongoClient(get_settings().mongodb_uri, tz_aware=True, serverSelectionTimeoutMS=5000)


def get_db() -> Database:
    """FastAPI dependency. Tests replace it with an in-memory database."""
    return _client()[get_settings().mongodb_db]
