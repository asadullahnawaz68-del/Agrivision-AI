"""Where the photos are kept that farmers agreed to share (AM-06, DD-05).

Every user has one folder, so that deleting the account can delete all photos of the user.
"""

import shutil
from functools import lru_cache
from pathlib import Path
from typing import Protocol

from google.cloud import storage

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
    """A private Google Cloud Storage bucket."""

    def __init__(self, bucket: storage.Bucket):
        self._bucket = bucket

    def save(self, user_id: str, name: str, jpeg: bytes) -> str:
        path = f"{user_id}/{name}"
        self._bucket.blob(path).upload_from_string(jpeg, content_type="image/jpeg")
        return path

    def delete_folder(self, user_id: str) -> None:
        # The slash matters: "ab" must not delete the photos of "abc".
        for blob in self._bucket.list_blobs(prefix=f"{user_id}/"):
            blob.delete()


@lru_cache
def get_photo_storage() -> PhotoStorage:
    """FastAPI dependency."""
    settings = get_settings()
    if settings.photo_bucket:
        return BucketStorage(storage.Client().bucket(settings.photo_bucket))
    return FolderStorage(Path(settings.photo_folder))
