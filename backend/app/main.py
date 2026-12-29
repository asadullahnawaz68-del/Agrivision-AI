"""AgriVision AI backend.

Every folder in `app/modules` that has a `router.py` is loaded automatically. A new
feature is a new folder, so two members never edit the same file to add an endpoint.
A module can also define `create_indexes(db)`, which runs once at start-up.
"""

from contextlib import asynccontextmanager
from importlib import import_module
from importlib.util import find_spec
from pkgutil import iter_modules

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

import app.modules as modules_package
from app.core.config import get_settings
from app.core.db import get_db
from app.core.errors import install_error_handler
from app.core.http_security import install_https_only


def _load_routers() -> list:
    names = [f"app.modules.{m.name}.router" for m in iter_modules(modules_package.__path__)]
    return [import_module(name) for name in names if find_spec(name)]


def create_app() -> FastAPI:
    settings = get_settings()
    feature_modules = _load_routers()

    @asynccontextmanager
    async def lifespan(_: FastAPI):
        for module in feature_modules:
            if hasattr(module, "create_indexes"):
                module.create_indexes(get_db())
        yield

    app = FastAPI(
        title="AgriVision AI API",
        version="0.1.0",
        lifespan=lifespan,
        docs_url=None if settings.is_production else "/docs",
        openapi_url=None if settings.is_production else "/openapi.json",
    )
    install_error_handler(app)
    install_https_only(app, settings)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
        allow_headers=["Authorization", "Content-Type"],
    )

    @app.get("/health", tags=["system"])
    def health() -> dict:
        return {"status": "ok"}

    for module in feature_modules:
        app.include_router(module.router)
    return app


app = create_app()
