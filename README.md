# AgriVision AI

Finds crop diseases from a leaf photo and gives advice from verified sources.
This is the Sprint 1 code.

| Folder | What it is | Owner in Sprint 1 |
| --- | --- | --- |
| `backend/` | API: FastAPI and MongoDB. Accounts and security | Muhammad Shahzaib Sarfaraz |
| `backend/app/modules/knowledge_base/` | Crops, diseases and sources API | Asad Ullah Nawaz |
| `dashboard/` | Web dashboard: Next.js. Sign-in and layout | Muhammad Shahzaib Sarfaraz |
| `dashboard/app/(dashboard)/knowledge-base/`, `dashboard/e2e/` | Knowledge base pages and browser tests | Asad Ullah Nawaz |
| `ml/` | Trains the model that recognises a supported leaf | Muhammad Anas Abbas Khan |
| `mobile/packages/leaf_checks/` | Blur, light and leaf checks on the phone | Muhammad Anas Abbas Khan |
| `mobile/` | Android app: Flutter | Salman Tayyab |
| `.github/workflows/ci.yml` | Tests on every push | Asad Ullah Nawaz |

- Run it on your computer: [docs/SETUP.md](docs/SETUP.md)
- Tests and test cases: [docs/TESTING.md](docs/TESTING.md)
- Put it online: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)
- What each member has to do: [docs/team/](docs/team/)

## What Sprint 1 does

A farmer chooses a language, reads the introduction, accepts the terms, and continues as a
guest or with an account. The app takes a leaf photo and refuses it when it is blurry, too
dark, too bright or not a supported leaf. Administrators manage crops, diseases and sources in
the dashboard. Disease detection, severity and advice come in Sprint 2.

## Not finished yet

- The leaf model is trained, but not yet tested on field photos from Punjab (`ml/README.md`).
- The blur limit comes from the dataset photos and the light limits from a few sample pictures.
  Check both with photos from real phones.
- Five diseases have no source yet: the three wheat diseases and the two bacterial blights.
  Add them in the dashboard.
- An agriculture expert should check the Urdu disease names.
