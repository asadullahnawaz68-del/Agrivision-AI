"""Gives an existing account a role. Needed once, to create the first administrator.

    python -m scripts.set_role someone@example.com administrator

Role management inside the dashboard is AM-07 (Sprint 2).
"""

import argparse

from app.core.db import get_db
from app.core.security import Role


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("contact", help="email, or phone as +923001234567")
    parser.add_argument("role", choices=[r.value for r in Role])
    args = parser.parse_args()

    field = "email" if "@" in args.contact else "phone"
    result = get_db().users.update_one({field: args.contact.lower()}, {"$set": {"role": args.role}})
    if result.matched_count == 0:
        raise SystemExit(f"No account with {field} {args.contact}. Register it first.")
    print(f"{args.contact} is now {args.role}")


if __name__ == "__main__":
    main()
