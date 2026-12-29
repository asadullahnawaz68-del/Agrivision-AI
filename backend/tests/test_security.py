"""TID6: secure request handling (NFR-05)."""

from io import BytesIO

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from PIL import Image

from app.core.config import Settings
from app.core.errors import ApiError
from app.core.http_security import install_https_only
from app.core.images import strip_metadata


@pytest.mark.parametrize("path", ["/users/me", "/dashboard/session"])
def test_request_without_a_token_is_refused(client, path):
    response = client.get(path)
    assert response.status_code == 401
    assert response.headers["www-authenticate"] == "Bearer"


def test_production_refuses_plain_http():
    app = FastAPI()
    settings = Settings(
        _env_file=None,
        environment="production",
        mongodb_uri="mongodb+srv://x",
        firebase_auth_emulator_host=None,
        photo_bucket="photos",
    )
    install_https_only(app, settings)

    @app.get("/ping")
    def ping():
        return "pong"

    client = TestClient(app)
    assert client.get("/ping", headers={"x-forwarded-proto": "http"}).status_code == 403
    secure = client.get("/ping", headers={"x-forwarded-proto": "https"})
    assert secure.status_code == 200
    assert "strict-transport-security" in secure.headers


def test_production_refuses_the_auth_emulator():
    with pytest.raises(ValueError, match="FIREBASE_AUTH_EMULATOR_HOST"):
        Settings(
            _env_file=None,
            environment="production",
            mongodb_uri="mongodb+srv://x",
            firebase_auth_emulator_host="localhost:9099",
        )


def test_production_needs_a_bucket_for_photos():
    # Without it the photos would be written to a container that is thrown away.
    with pytest.raises(ValueError, match="PHOTO_BUCKET"):
        Settings(
            _env_file=None,
            environment="production",
            mongodb_uri="mongodb+srv://x",
            firebase_auth_emulator_host=None,
        )


def test_gps_and_camera_details_are_removed():
    photo = Image.new("RGB", (40, 20), "green")
    exif = Image.Exif()
    exif[0x0110] = "Test Phone"
    exif[0x0112] = 6  # stored sideways
    exif.get_ifd(0x8825)[2] = (31.0, 28.0, 0.0)  # GPS latitude
    raw = BytesIO()
    photo.save(raw, format="JPEG", exif=exif)
    assert b"Test Phone" in raw.getvalue()

    clean = strip_metadata(raw.getvalue())
    with Image.open(BytesIO(clean)) as result:
        assert len(result.getexif()) == 0
        assert result.size == (20, 40)  # turned upright before the tag was dropped
    assert b"Test Phone" not in clean


def test_a_file_that_is_not_a_photo_is_refused():
    with pytest.raises(ApiError):
        strip_metadata(b"not an image")
