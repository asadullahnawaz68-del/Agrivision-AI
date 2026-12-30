# AgriVision AI

Finds crop diseases from a leaf photo and gives advice from verified sources.
This is the code of Sprint 1 and Sprint 2.

| Folder | What it is | Owner |
| --- | --- | --- |
| `backend/` | API: FastAPI and MongoDB. Accounts, security, online analysis | Muhammad Shahzaib Sarfaraz |
| `backend/app/modules/kb_entries/` | Advice entries with their history | Muhammad Shahzaib Sarfaraz |
| `backend/app/ai/` | Runs the disease model on the server | Muhammad Anas Abbas Khan |
| `backend/app/modules/knowledge_base/` | Crops, diseases and sources API | Asad Ullah Nawaz |
| `backend/app/modules/severity/`, `heatmap/` | Affected leaf area and heat-map | Asad Ullah Nawaz |
| `dashboard/` | Web dashboard: Next.js. Sign-in, users, advice entries | Muhammad Shahzaib Sarfaraz |
| `dashboard/app/(dashboard)/knowledge-base/` | Crops, diseases and sources pages | Asad Ullah Nawaz |
| `backend/app/modules/photo_checks/`, `dashboard/app/scan/` | Leaf photo on the website | Muhammad Anas Abbas Khan |
| `ml/` | Trains the leaf check and the disease model | Muhammad Anas Abbas Khan |
| `ml/severity/` | Leaf masks and the severity test | Asad Ullah Nawaz |
| `mobile/` | Android app: Flutter | Salman Tayyab |
| `mobile/packages/leaf_checks/`, `disease_detection/` | Photo checks and disease model on the phone | Muhammad Anas Abbas Khan |
| `mobile/packages/heat_map/` | Draws the heat-map on the photo | Asad Ullah Nawaz |
| `.github/workflows/ci.yml` | Tests on every push | Asad Ullah Nawaz |

- Run it on your computer: [docs/SETUP.md](docs/SETUP.md)
- Tests and test cases: [docs/TESTING.md](docs/TESTING.md)
- Put it online: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)
- What each member has to do: [docs/team/](docs/team/)

## What it does

**Sprint 1:** a farmer chooses a language, reads the introduction, accepts the terms, and continues
as a guest or with an account. The app takes a leaf photo and refuses it when it is blurry, too
dark, too bright or not a supported leaf. Administrators manage crops, diseases and sources.

**Sprint 2:** the farmer reads the photo guide, chooses the crop, and crops or rotates the photo.
The phone finds the disease without internet. With internet, the server checks the result with a
second model, marks the important places on the photo and estimates how much of the leaf is
affected. Farmers can change their profile and delete their account. Administrators give roles
and write advice entries. The advice itself is shown to farmers in Sprint 3.

## Not finished yet

- **The disease models are not trained.** The datasets have to be downloaded in a browser and
  trained on a GPU (`ml/README.md`). Until then the app says that detection is not ready.
- The affected leaf area was only tested on drawn pictures. It needs about 100 hand-drawn masks
  (`ml/severity/ANNOTATION_GUIDE.md`).
- The detection time (NFR-01) was not measured on a real phone.
- The pictures in the photo guide (`mobile/assets/guide/`) are drawings. Replace them with photos.
- Nothing was tested with a real Firebase, Atlas or AWS account.
- The leaf check and the blur and light limits need a test with photos from real phones in Punjab.
- An agriculture expert should check the disease descriptions and the Urdu texts.
