"""Where the photos are kept that farmers agreed to share (AM-06, DD-05).

Every user has one folder, so that deleting the account can delete all photos of the user.
"""

import shutil
from functools import lru_cache
from pathlib import Path
from typing import Protocol

import boto3

from app.core.config import get_settings


class PhotoStorage(Protocol):
    def save(self, user_id: str, name: str, jpeg: bytes) -> str:
        """Returns the path that is stored with the record."""

    def delete_folder(self, user_id: str) -> None: ...


class FolderStorage:
    """A folder on this computer, for development and tests."""

    def __init__(self, root: Path):
        self._root = root

    def save(self, user_id: str, name: str, jpeg: bytes) -> str:
        file = self._root / user_id / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(jpeg)
        return f"{user_id}/{name}"

    def delete_folder(self, user_id: str) -> None:
        shutil.rmtree(self._root / user_id, ignore_errors=True)


class BucketStorage:
    """A private S3 bucket."""

    def __init__(self, s3, bucket: str):
        self._s3 = s3
        self._bucket = bucket

    def save(self, user_id: str, name: str, jpeg: bytes) -> str:
        path = f"{user_id}/{name}"
        self._s3.put_object(Bucket=self._bucket, Key=path, Body=jpeg, ContentType="image/jpeg")
        return path

    def delete_folder(self, user_id: str) -> None:
        # The slash matters: "ab" must not delete the photos of "abc".
        pages = self._s3.get_paginator("list_objects_v2").paginate(
            Bucket=self._bucket, Prefix=f"{user_id}/"
        )
        for page in pages:
            for photo in page.get("Contents", []):
                self._s3.delete_object(Bucket=self._bucket, Key=photo["Key"])


@lru_cache
def get_photo_storage() -> PhotoStorage:
    """FastAPI dependency."""
    settings = get_settings()
    if settings.photo_bucket:
        return BucketStorage(boto3.client("s3"), settings.photo_bucket)
    return FolderStorage(Path(settings.photo_folder))
