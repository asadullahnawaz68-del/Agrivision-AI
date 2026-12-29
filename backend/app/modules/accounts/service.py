"""Account rules (AM-01, AM-02, AM-04, AM-05, AM-06, AM-07, OH-02)."""

import re
from datetime import UTC, datetime

from pymongo.database import Database
from pymongo.errors import DuplicateKeyError

from app.core.errors import ApiError
from app.core.firebase import AccountDeleter
from app.core.security import Role
from app.core.storage import PhotoStorage
from app.modules.accounts.schemas import AccountCheckIn, ConsentIn, ProfileIn, RegisterIn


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


def change_profile(db: Database, user: dict, data: ProfileIn) -> dict:
    """AM-05: the district is used only for anonymous counts, never shown with the name."""
    changes = data.model_dump(exclude_unset=True)
    if "main_crops" in changes:
        wanted = changes["main_crops"] = list(dict.fromkeys(changes["main_crops"]))
        if db.crops.count_documents({"_id": {"$in": wanted}}) != len(wanted):
            raise ApiError(422, "unknown_crop", "Choose the crops from the list")
    if not changes:
        return user
    db.users.update_one({"_id": user["_id"]}, {"$set": changes})
    return user | changes


def delete_account(
    db: Database, uid: str, photos: PhotoStorage, delete_sign_in: AccountDeleter
) -> None:
    """AM-06: deletes everything about one person.

    The sign-in is deleted last. When a step before it fails, the person can still sign in and
    try again, and the steps that already worked do nothing the second time.
    """
    user = db.users.find_one({"_id": uid})
    if user and user["role"] == Role.ADMINISTRATOR:
        others = {"role": Role.ADMINISTRATOR.value, "active": True, "_id": {"$ne": uid}}
        if db.users.count_documents(others) == 0:
            raise ApiError(409, "last_administrator", "First make someone else an administrator")
    photos.delete_folder(uid)
    for collection in (db.detections, db.feedback, db.consents):
        collection.delete_many({"user_id": uid})
    db.users.delete_one({"_id": uid})
    delete_sign_in(uid)


def list_users(db: Database, search: str, role: Role | None, skip: int, limit: int) -> dict:
    """AM-07: finds users by a part of the name, phone or email."""
    query: dict = {"role": role.value} if role else {}
    if search.strip():
        part = {"$regex": re.escape(search.strip()), "$options": "i"}
        query["$or"] = [{"name": part}, {"phone": part}, {"email": part}]
    found = db.users.find(query).sort([("name", 1), ("_id", 1)]).skip(skip).limit(limit)
    return {"users": list(found), "total": db.users.count_documents(query)}


def change_role(db: Database, admin: dict, user_id: str, role: Role) -> dict:
    """AM-07. Nobody changes their own role, so there is always one administrator left."""
    if user_id == admin["_id"]:
        raise ApiError(409, "own_role", "Ask another administrator to change your role")
    before = db.users.find_one_and_update({"_id": user_id}, {"$set": {"role": role.value}})
    if before is None:
        raise ApiError(404, "not_found", "This user does not exist")
    if before["role"] != role:
        db.audit_log.insert_one(
            {
                "action": "role_changed",
                "user_id": user_id,
                "from": before["role"],
                "to": role.value,
                "changed_by": admin["_id"],
                "changed_at": datetime.now(UTC),
            }
        )
    return before | {"role": role.value}
