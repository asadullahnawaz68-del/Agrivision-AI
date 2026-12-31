# Tests

## Run them

| Part | Folder | Command |
| --- | --- | --- |
| API | `backend` | `ruff check .` and `pytest` |
| App | `mobile` | `flutter analyze` and `flutter test` |
| Photo checks | `mobile/packages/leaf_checks` | `flutter test` |
| Disease model on the phone | `mobile/packages/disease_detection` | `flutter test` |
| Heat-map on the phone | `mobile/packages/heat_map` | `flutter test` |
| Leaf, disease and severity models | `ml` | `pytest` |
| Detection time (NFR-01) | `mobile`, with a real phone | see TID36 |
| Dashboard | `dashboard` | `npm run typecheck` and `npm run e2e` |

The API tests use an in-memory database and a tiny model with random numbers, so they show that the
code works and not that the results are right. The dashboard tests use a real browser, so first start
the database, the emulator and the API as in [SETUP.md](SETUP.md), and once run
`npx playwright install chromium`.

GitHub Actions runs all of them on every push (`.github/workflows/ci.yml`) and also builds a
debug APK, which can be downloaded from the run. Under Settings > Branches, require the checks
before merging to `main`.

## Test cases of the report

"Automatic" means that a test covers the main steps. "By hand" is what a person still has to
check and write down in the report.

| Test case | Automatic | By hand |
| --- | --- | --- |
| TID1 Register with a phone number or email | `mobile/test/account_test.dart`, `dashboard/e2e/sign-up.spec.ts`, `backend/tests/test_accounts.py` | Real SMS on a real phone |
| TID2 Log in and log out | `mobile/test/account_test.dart`, `dashboard/e2e/access.spec.ts` | With the real Firebase project |
| TID3 Guest | `mobile/test/first_launch_test.dart`, `mobile/test/capture_test.dart` | |
| TID4 Recover access | `mobile/test/account_test.dart` | The email arrives and the link works |
| Home screen, disease guide and menu bar | `mobile/test/home_test.dart`, `mobile/test/account_test.dart` | A guest logs in on a real phone and sees their own home |
| Website, intro, show password and overview | `dashboard/e2e/website.spec.ts`, `backend/tests/test_scan_figures.py` | The 3D intro on a real phone and on a slow computer |
| Leaf photo on the website | `dashboard/e2e/scan.spec.ts`, `backend/tests/test_photo_checks.py` | The camera on an Android phone, an iPhone and a laptop |
| TID5 Dashboard by role | `dashboard/e2e/access.spec.ts`, `backend/tests/test_accounts.py` | |
| TID6 Secure requests | `backend/tests/test_security.py` | HTTPS on the deployed API |
| TID7 Onboarding | `mobile/test/first_launch_test.dart` | The 3D intro runs smoothly on a real phone |
| TID8 Terms | `mobile/test/first_launch_test.dart` | |
| TID9 Language | `mobile/test/first_launch_test.dart`, `mobile/test/unit_test.dart` | A native speaker reads every screen |
| TID10 Camera | `mobile/test/capture_test.dart`, `mobile/test/camera_test.dart` (permission only) | Frame, flash and photo on a real phone |
| TID11 Gallery | `mobile/test/capture_test.dart`, `mobile/test/unit_test.dart` | |
| TID12 Blurry photo | `leaf_checks/test/image_quality_checker_test.dart` | Photos from real phones |
| TID13 Dark or bright photo | `leaf_checks/test/image_quality_checker_test.dart` | Photos from real phones |
| TID14 Not a leaf | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | Rejection rate of the trained model, at least 90% |
| TID15 Low confidence | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | With the trained model |
| TID16 Valid leaf | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | With the trained model |
| TID17 Sources | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/knowledge-base.spec.ts` | |
| TID18 Crops and diseases | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/knowledge-base.spec.ts` | |
| TID19 CI on push | The first run on GitHub | Push a failing test once and see it blocked |

### Sprint 2

| Test case | Automatic | By hand |
| --- | --- | --- |
| TID20 Profile | `mobile/test/profile_test.dart`, `backend/tests/test_profile_and_roles.py` | On a real phone, with the real API |
| TID21 Delete the account | `mobile/test/profile_test.dart`, `backend/tests/test_profile_and_roles.py` | The account is gone in Firebase, Atlas and the photo bucket |
| TID22 Give a role | `dashboard/e2e/users.spec.ts`, `backend/tests/test_profile_and_roles.py` | |
| TID23 Photo guide | `mobile/test/analysis_test.dart` | In flight mode, on a real phone |
| TID24 Choose the crop | `mobile/test/analysis_test.dart` | |
| TID25 Crop and rotate | `mobile/test/analysis_test.dart` | With the fingers, on a real phone |
| TID26 Progress | `mobile/test/analysis_test.dart` | |
| TID27 Without internet (R2) | `mobile/test/analysis_test.dart` | Trained model, in flight mode |
| TID28 Uncertain (R1) | `mobile/test/analysis_test.dart`, `disease_detection/test/disease_detection_test.dart` | With the trained model |
| TID29 Heat-map | `heat_map/test/heat_map_test.dart`, `backend/tests/test_heatmap.py` | The red places are really the disease |
| TID30 Disease page | `mobile/test/analysis_test.dart` | An expert reads the texts |
| TID31 Both agree (R4) | `mobile/test/analysis_test.dart`, `backend/tests/test_analyses.py` | With both trained models |
| TID32 They disagree (R3) | `mobile/test/analysis_test.dart`, `backend/tests/test_analyses.py` | With both trained models |
| TID33 Affected area | `backend/tests/test_severity.py`, `ml/tests/test_severity.py` (drawn leaves) | `python -m severity.compare` on real masks |
| TID34 Advice entry | `backend/tests/test_kb_entries.py`, `dashboard/e2e/kb-entries.spec.ts` | |
| TID35 Chemical entry | `backend/tests/test_kb_entries.py`, `dashboard/e2e/kb-entries.spec.ts` | |
| TID36 Time and size | The size, in `ml/disease_detection/export_model.py` | The time, on at least two phones |

TID36 needs the trained model and a phone on the cable:

```
cd mobile
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/detection_benchmark_test.dart
```
