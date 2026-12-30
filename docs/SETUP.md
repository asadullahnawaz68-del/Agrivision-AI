# Run AgriVision AI on your computer

You need [Python 3.13](https://www.python.org/), [Node.js 24](https://nodejs.org/),
[Java 21](https://adoptium.net/), [Docker](https://www.docker.com/products/docker-desktop/) and,
for the app, [Flutter 3.50](https://docs.flutter.dev/install) with Android Studio.
No cloud account is needed: the accounts are made in the Firebase emulator on your computer.

Open one terminal for each part and leave it running.

## 1. Database and sign-in emulator

```
docker compose up -d
npx firebase-tools@16 emulators:start --only auth --project demo-agrivision
```

The emulator forgets its accounts when it stops. Run `seed_dev_users` again after a restart.

## 2. API

Windows:

```
cd backend
py -3.13 -m venv .venv
.venv\Scripts\activate
copy .env.example .env
```

Mac and Linux:

```
cd backend
python3.13 -m venv .venv
source .venv/bin/activate
cp .env.example .env
```

Then, on both:

```
pip install -r requirements-dev.txt
python -m scripts.seed_dev_users
python -m scripts.seed_knowledge_base
uvicorn app.main:app --reload --port 8080
```

Open http://localhost:8080/docs to see and try every endpoint. Photos that a farmer agreed to share
go to `backend/.photos/`.

Without a trained model in `backend/app/ai/models/`, the online analysis answers "not ready" and the
app shows the result of the phone. `ml/README.md` explains the training.

| Test account | Role |
| --- | --- |
| `admin@agrivision.pk` | Administrator |
| `officer@agrivision.pk` | Extension officer |
| `analyst@agrivision.pk` | Analyst |
| `farmer@agrivision.pk`, `test@agrivision.pk` | Farmer (no access to the dashboard) |
| `deactivated@agrivision.pk` | Switched off |

The password is `Agri#2026`. These accounts exist only in the emulator.

## 3. Dashboard

```
cd dashboard
npm install
copy .env.example .env.local      (Mac and Linux: cp)
npm run dev
```

Open http://localhost:3000 for the public website, and http://localhost:3000/login to sign in as
the administrator.

## 4. Android app

Without Firebase, the app runs in guest mode:

```
cd mobile
flutter pub get
flutter run
```

To use accounts, the app needs a Firebase project:

1. Create a project at https://console.firebase.google.com and add an Android app with the
   package name `pk.umt.agrivision`.
2. In Authentication, turn on Email/Password and Phone.
3. Add the SHA-1 and SHA-256 of your debug key to the Android app. Phone sign-in needs them.
   `cd android` and `gradlew signingReport` shows them.
4. Download `google-services.json` into `mobile/android/app/`.
5. For testing, add your own number under Authentication > Sign-in method > Phone numbers for
   testing, so that no SMS is used up. Real SMS needs the Blaze plan of Firebase, and Pakistan
   allowed under Authentication > Settings > SMS region policy.
6. In App Check, register the app and add the debug token that is printed in the log.

The API must use the same project: put its id in `FIREBASE_PROJECT_ID` in `backend/.env`,
remove `FIREBASE_AUTH_EMULATOR_HOST`, and run `gcloud auth application-default login`.

The Android emulator reaches your computer at `10.0.2.2`, which is the default. On a real phone,
use the address of your computer on the same Wi-Fi, and start uvicorn with `--host 0.0.0.0`:

```
flutter run --dart-define=API_URL=http://192.168.1.10:8080
```

A release build refuses an address without HTTPS:

```
flutter build apk --release --dart-define=API_URL=https://your-api.lambda-url.ap-southeast-2.on.aws
```

## After changing texts or tables in the app

```
flutter gen-l10n                                 texts in lib/l10n/*.arb
dart run build_runner build                      tables in lib/data/database.dart
```

The app shows crops and diseases without internet, from `mobile/assets/content.json`. After a change
of the seed data, write that file again with `python -m scripts.export_app_content` in `backend`.
