"""One error shape for the whole API: {"error": {"code": ..., "message": ...}}.

The app and the dashboard translate `code` into Urdu or English, so a code must
not change once a client uses it.
"""

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse


class ApiError(Exception):
    def __init__(self, status: int, code: str, message: str):
        super().__init__(message)
        self.status = status
        self.code = code
        self.message = message


def install_error_handler(app: FastAPI) -> None:
    @app.exception_handler(ApiError)
    async def handle(_: Request, exc: ApiError) -> JSONResponse:
        headers = {"WWW-Authenticate": "Bearer"} if exc.status == 401 else None
        return JSONResponse(
            status_code=exc.status,
            content={"error": {"code": exc.code, "message": exc.message}},
            headers=headers,
        )
