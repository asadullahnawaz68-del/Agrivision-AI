"""Creates the test accounts of TID2 and TID5 in the Firebase emulator and local MongoDB.

    python -m scripts.seed_dev_users

It only runs against the emulator, so it can never touch real accounts.
"""

from datetime import UTC, datetime

from firebase_admin import auth

from app.core.config import get_settings
from app.core.db import get_db
from app.core.firebase import firebase_app
from app.core.security import Role
from app.modules.accounts.service import create_indexes

DEV_PASSWORD = "Agri#2026"  # emulator only
ACCOUNTS = [
    ("test", "Ali Raza", Role.FARMER, True),
    ("farmer", "Farmer Test", Role.FARMER, True),
    ("officer", "Officer Test", Role.EXTENSION_OFFICER, True),
    ("admin", "Admin Test", Role.ADMINISTRATOR, True),
    ("analyst", "Analyst Test", Role.ANALYST, True),
    ("deactivated", "Deactivated Test", Role.EXTENSION_OFFICER, False),
]


def main() -> None:
    if not get_settings().firebase_auth_emulator_host:
        raise SystemExit("Set FIREBASE_AUTH_EMULATOR_HOST first. This script is for local use.")
    db = get_db()
    create_indexes(db)
    for key, name, role, active in ACCOUNTS:
        email = f"{key}@agrivision.pk"
        try:
            uid = auth.get_user_by_email(email, app=firebase_app()).uid
        except auth.UserNotFoundError:
            uid = auth.create_user(
                email=email, password=DEV_PASSWORD, email_verified=True, app=firebase_app()
            ).uid
        db.users.delete_many({"email": email})
        db.users.insert_one(
            {
                "_id": uid,
                "name": name,
                "email": email,
                "language": "en",
                "role": role.value,
                "active": active,
                "created_at": datetime.now(UTC),
            }
        )
        print(f"{email:32} {role.value}{'' if active else ' (deactivated)'}")
    print(f"Password for all of them: {DEV_PASSWORD}")


if __name__ == "__main__":
    main()
