"""Account rules (AM-01, AM-02, AM-04, OH-02)."""

from datetime import UTC, datetime

from pymongo.database import Database
from pymongo.errors import DuplicateKeyError

from app.core.errors import ApiError
from app.core.security import Role
from app.modules.accounts.schemas import AccountCheckIn, ConsentIn, RegisterIn


def create_indexes(db: Database) -> None:
    # Sparse: an account has a phone or an email, and the other field is left out.
    db.users.create_index("phone", unique=True, sparse=True)
    db.users.create_index("email", unique=True, sparse=True)
    db.consents.create_index([("user_id", 1), ("terms_version", 1)], unique=True)


def register(db: Database, identity: dict, data: RegisterIn) -> dict:
    phone = identity.get("phone_number")
    email = identity.get("email")
    if not phone and not email:
        raise ApiError(422, "no_contact", "The account has no phone number or email")
    if not phone and not identity.get("email_verified"):
        raise ApiError(403, "email_not_verified", "Open the link in the email first")

    user = {
        "_id": identity["uid"],
        "name": data.name,
        "language": data.language,
        "role": Role.FARMER.value,  # other roles are given by an administrator only
        "active": True,
        "created_at": datetime.now(UTC),
    }
    if phone:
        user["phone"] = phone
    if email:
        user["email"] = email.lower()
    try:
        # The unique indexes make this safe even if two requests arrive together.
        db.users.insert_one(user)
    except DuplicateKeyError as exc:
        raise ApiError(409, "already_registered", "Account exists, please log in") from exc
    return user


def is_registered(db: Database, data: AccountCheckIn) -> bool:
    query = {"phone": data.phone} if data.phone else {"email": data.email.lower()}
    return db.users.find_one(query, {"_id": 1}) is not None


def save_consent(db: Database, user: dict, data: ConsentIn) -> None:
    # The first acceptance of a version is the record, so sending it again changes nothing.
    db.consents.update_one(
        {"user_id": user["_id"], "terms_version": data.terms_version},
        {
            "$setOnInsert": {
                "accepted_at": data.accepted_at,
                "share_photos": data.share_photos,
                "received_at": datetime.now(UTC),
            }
        },
        upsert=True,
    )
