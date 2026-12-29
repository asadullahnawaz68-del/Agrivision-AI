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
        return self


@lru_cache
def get_settings() -> Settings:
    return Settings()
