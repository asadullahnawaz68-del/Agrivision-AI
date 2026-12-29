# Tests

## Run them

| Part | Folder | Command |
| --- | --- | --- |
| API | `backend` | `ruff check .` and `pytest` |
| App | `mobile` | `flutter analyze` and `flutter test` |
| Photo checks | `mobile/packages/leaf_checks` | `flutter test` |
| Leaf model | `ml` | `pytest` |
| Dashboard | `dashboard` | `npm run typecheck` and `npm run e2e` |

The API tests use an in-memory database. The dashboard tests use a real browser, so first start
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
| TID1 Register with a phone number | `mobile/test/account_test.dart`, `backend/tests/test_accounts.py` | Real SMS on a real phone |
| TID2 Log in and log out | `mobile/test/account_test.dart`, `dashboard/e2e/access.spec.ts` | With the real Firebase project |
| TID3 Guest | `mobile/test/first_launch_test.dart`, `mobile/test/capture_test.dart` | |
| TID4 Recover access | `mobile/test/account_test.dart` | The email arrives and the link works |
| TID5 Dashboard by role | `dashboard/e2e/access.spec.ts`, `backend/tests/test_accounts.py` | |
| TID6 Secure requests | `backend/tests/test_security.py` | HTTPS on the deployed API |
| TID7 Onboarding | `mobile/test/first_launch_test.dart` | |
| TID8 Terms | `mobile/test/first_launch_test.dart` | |
| TID9 Language | `mobile/test/first_launch_test.dart`, `mobile/test/unit_test.dart` | A native speaker reads every screen |
| TID10 Camera | `mobile/test/capture_test.dart` (permission only) | Frame, flash and photo on a real phone |
| TID11 Gallery | `mobile/test/capture_test.dart`, `mobile/test/unit_test.dart` | |
| TID12 Blurry photo | `leaf_checks/test/image_quality_checker_test.dart` | Photos from real phones |
| TID13 Dark or bright photo | `leaf_checks/test/image_quality_checker_test.dart` | Photos from real phones |
| TID14 Not a leaf | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | Rejection rate of the trained model, at least 90% |
| TID15 Low confidence | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | With the trained model |
| TID16 Valid leaf | `leaf_checks/test/leaf_photo_gate_test.dart` (the rule only) | With the trained model |
| TID17 Sources | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/knowledge-base.spec.ts` | |
| TID18 Crops and diseases | `backend/tests/test_knowledge_base.py`, `dashboard/e2e/knowledge-base.spec.ts` | |
| TID19 CI on push | The first run on GitHub | Push a failing test once and see it blocked |
