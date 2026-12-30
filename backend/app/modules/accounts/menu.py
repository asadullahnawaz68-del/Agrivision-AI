"""Which dashboard pages each role may open (AM-08).

This only decides what is shown. Every endpoint checks the role again.
`available=False` pages are planned for a later sprint and are shown as "Soon".
"""

from app.core.security import Role

_ADMIN = Role.ADMINISTRATOR
_OFFICER = Role.EXTENSION_OFFICER
_ANALYST = Role.ANALYST

# key, path, available in this sprint, roles
_PAGES = [
    ("overview", "/overview", True, {_ADMIN, _OFFICER, _ANALYST}),
    ("crops", "/knowledge-base/crops", True, {_ADMIN}),
    ("diseases", "/knowledge-base/diseases", True, {_ADMIN}),
    ("entries", "/knowledge-base/entries", True, {_ADMIN}),
    ("sources", "/knowledge-base/sources", True, {_ADMIN}),
    ("analytics", "/analytics", False, {_ADMIN, _OFFICER, _ANALYST}),
    ("district_map", "/district-map", False, {_ADMIN, _OFFICER, _ANALYST}),
    ("cases", "/cases", False, {_OFFICER}),
    ("feedback", "/feedback", False, {_ADMIN}),
    ("models", "/models", False, {_ADMIN}),
    ("users", "/users", True, {_ADMIN}),
]


def menu_for(role: str) -> list[dict]:
    return [
        {"key": key, "path": path, "available": available}
        for key, path, available, roles in _PAGES
        if role in roles
    ]
