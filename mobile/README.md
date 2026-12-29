# AgriVision AI app

Flutter app for Android 8.0 and later, in English and Urdu.

```
flutter pub get
flutter run
```

It runs without any account, in guest mode. [docs/SETUP.md](../docs/SETUP.md) shows how to
connect it to the API and Firebase.

| Folder | What is in it |
| --- | --- |
| `lib/core/` | Theme, page order (`router.dart`), app state, input rules |
| `lib/data/` | Database on the phone (drift), API client, Firebase sign-in, crop content |
| `lib/features/start/` | Splash, language, onboarding, terms, welcome |
| `lib/features/account/` | Register, log in, SMS code, email check, recovery |
| `lib/features/capture/` | Camera, gallery, preview, result of the photo checks |
| `lib/features/home/` | Home, my scans, settings |
| `lib/l10n/` | All texts. Edit the two `.arb` files, then run `flutter gen-l10n` |
| `packages/leaf_checks/` | Blur, light and leaf checks (Anas) |
| `test/` | Tests. `support/fakes.dart` replaces Firebase, the API and the camera |

- `router.dart` decides which page may be opened. A user cannot skip the language, the
  onboarding or the terms.
- `assets/content.json` has the crops and diseases for a phone that was never online. The app
  replaces it when `GET /content/version` shows a newer version.
- Photos stay on the phone. GPS and phone details are removed from every photo.
