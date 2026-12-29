"""Settings, read from environment variables (Secret Manager in production)."""

from functools import lru_cache
from typing import Literal

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    environment: Literal["dev", "test", "production"] = "dev"
    mongodb_uri: str = "mongodb://localhost:27017"
    mongodb_db: str = "agrivision"
    firebase_project_id: str = "demo-agrivision"
    firebase_auth_emulator_host: str | None = None
    cors_origins: list[str] = ["http://localhost:3000"]
    # Google Cloud Storage bucket for the photos of farmers who agreed to share them. Without a
    # bucket they are kept in a folder on this computer, for local development.
    photo_bucket: str | None = None
    photo_folder: str = ".photos"
    # Analyses per minute, for each guest address and for each signed-in user.
    guest_analysis_limit: int = 10
    user_analysis_limit: int = 20
    # Requests per minute, per client, on the public account-check endpoint.
    account_check_limit: int = 10

    @property
    def is_production(self) -> bool:
        return self.environment == "production"

    @model_validator(mode="after")
    def refuse_unsafe_production(self) -> "Settings":
        # The emulator accepts unsigned tokens, so it must never be used in production.
        if self.is_production and self.firebase_auth_emulator_host:
            raise ValueError("FIREBASE_AUTH_EMULATOR_HOST must not be set in production")
        if self.is_production and "localhost" in self.mongodb_uri:
            raise ValueError("MONGODB_URI must point to MongoDB Atlas in production")
        if self.is_production and not self.photo_bucket:
            raise ValueError("PHOTO_BUCKET must be set in production")
        return self


@lru_cache
def get_settings() -> Settings:
    return Settings()
