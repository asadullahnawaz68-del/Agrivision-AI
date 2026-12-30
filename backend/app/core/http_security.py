"""HTTPS only, security headers and a small rate limiter (NFR-05)."""

import time
from collections import defaultdict, deque
from threading import Lock

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

from app.core.config import Settings
from app.core.errors import ApiError


def install_https_only(app: FastAPI, settings: Settings) -> None:
    @app.middleware("http")
    async def https_only(request: Request, call_next):
        # Lambda ends TLS in front of the container and tells us the original scheme.
        scheme = request.headers.get("x-forwarded-proto", request.url.scheme)
        if settings.is_production and scheme != "https":
            return JSONResponse(
                status_code=403,
                content={"error": {"code": "https_required", "message": "Use HTTPS"}},
            )
        response = await call_next(request)
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["Cache-Control"] = "no-store"
        if settings.is_production:
            response.headers["Strict-Transport-Security"] = "max-age=31536000"
        return response


class RateLimiter:
    """Sliding one-minute window, kept in memory.

    Each Lambda instance counts on its own and forgets its counts when it stops, so the real
    limit is up to `limit x instances`. That slows down someone guessing numbers, no more.
    """

    def __init__(self, limit: int):
        self.limit = limit
        self._hits: dict[str, deque[float]] = defaultdict(deque)
        self._lock = Lock()

    def check(self, key: str) -> None:
        now = time.monotonic()
        with self._lock:
            if len(self._hits) > 10_000:
                self._hits.clear()
            hits = self._hits[key]
            while hits and now - hits[0] > 60:
                hits.popleft()
            if len(hits) >= self.limit:
                raise ApiError(429, "too_many_requests", "Please wait a minute and try again")
            hits.append(now)


def client_key(request: Request) -> str:
    # Lambda appends the real client address, so only the last entry can be trusted.
    forwarded = request.headers.get("x-forwarded-for")
    if forwarded:
        return forwarded.split(",")[-1].strip()
    return request.client.host if request.client else "unknown"
