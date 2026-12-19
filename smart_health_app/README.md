# Smart Health

[![Flutter CI](https://github.com/Muhammadkhiry/DEPI_projects/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/Muhammadkhiry/DEPI_projects/actions/workflows/flutter_ci.yml)

Smart Health is a Flutter mobile app that puts three everyday health tasks in one place: **finding and booking doctors**, **requesting and donating blood**, and **keeping your medical records in a private vault**.

It is the DEPI graduation project (Cross Platform Mobile App Developer track), executed by ITC and built by a team of five developers.

## Features and current status

We are explicit about what is finished, because some modules are still being connected to their data.

| Module | What it does | Status |
|---|---|---|
| **Accounts** | Onboarding, sign up with email verification, log in, password reset, "complete your profile" step | Working, on Firebase Auth + Firestore |
| **Profile** | Personal info with photo, medical info (blood type, allergies, chronic conditions, emergency contact), notification settings, change password link, delete account, help center, terms | Working |
| **Medical records** | Add a record by camera, gallery or file, read it with on-device OCR (date, doctor, amount), review, list and delete | Working: data in Firestore, images on Cloudinary |
| **Home** | Dashboard, notifications, emergency numbers (Egypt) | UI done, sample data |
| **Doctors** | Find doctors with search and filters, doctor profile | UI done, sample data. Booking flow is next |
| **Blood donation** | Request blood (2 steps), request details for requester and donor, donor registration with eligibility, donation history | UI done, sample data. Backend is next |

Development and testing so far were done on the **Android emulator**. iOS, macOS, web and Windows are configured by FlutterFire but have not been tested.

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter (3.47.7) and Dart, Material 3 |
| State management | Cubit (`flutter_bloc`) |
| Dependency injection | `get_it` |
| Navigation | `go_router` with auth guards (`StatefulShellRoute` for the 5 tabs) |
| Backend | Firebase Authentication, Cloud Firestore, Crashlytics, Analytics |
| Images | Cloudinary (unsigned upload), loaded with `cached_network_image` |
| On-device ML | Google ML Kit text recognition (OCR) |
| Local storage | `shared_preferences` |
| Errors | `dartz` (`Either<Failure, T>`) |
| Quality | `flutter_test`, `bloc_test`, `mocktail`, `fake_cloud_firestore`, `very_good_analysis`, GitHub Actions |

Firebase Storage is **not** used: it needs a paid plan, so every image goes to Cloudinary and only its URL is saved in Firestore.

## Project structure

```
smart_health_app/
  lib/
    core/            config, constants (Firestore paths, pref keys), errors, routing,
                     services (AuthSession, monitoring), theme, utils, shared widgets
    features/
      auth/          sign up, login, verification, session, splash
      onboarding/
      profile/       profile, personal & medical info, settings, delete account
      home/          home, notifications, emergency numbers
      doctors/       find doctors, doctor profile
      blood_donation/ requests, donor registration, history
      medical_records/ scanner, OCR parser, records repository
  test/              unit and widget tests
  docs/              ROUTES.md, FIREBASE_SETUP.md
  scripts/           package installer and the emulator seed script
  firestore.rules    Firestore security rules (deployed)
```

Each feature follows `presentation/` (views, cubits) and, where it talks to data, `data/` and `domain/`.

## Getting started

### Prerequisites

- Flutter **3.47.7**. The version is pinned in `.fvmrc`, so with [FVM](https://fvm.app) run `fvm install` and use `fvm flutter ...`.
- Android Studio with an emulator (or a phone).
- For the emulator workflow: Node.js, Java and the Firebase CLI (`npm i -g firebase-tools`).

### Run the app

```bash
cd smart_health_app
flutter pub get
flutter run
```

The Firebase project configuration (`lib/firebase_options.dart`) is committed, so the app talks to the team's Firebase project out of the box.

### Developer switches

| Command | Effect |
|---|---|
| `flutter run --dart-define=BYPASS_AUTH=true` | Skips the login and email-verification guards so you can open any screen without an account. Never use it in a release build. |
| `flutter run --dart-define=USE_EMULATOR=true` | Uses the local Firebase emulators instead of the real project. |
| `--dart-define=EMULATOR_HOST=192.168.1.20` | Where the emulators run. Default `10.0.2.2` (Android emulator). Use your PC's IP for a real phone. |

### Work offline with the Firebase Emulator

```bash
# terminal 1, from smart_health_app/
firebase emulators:start

# terminal 2: demo accounts and sample doctors
cd scripts/seed
npm install
npm run seed

# terminal 3, from smart_health_app/
flutter run --dart-define=USE_EMULATOR=true
```

The emulator UI is at <http://localhost:4000>. Demo accounts (password `Demo1234`):

| Account | State |
|---|---|
| `demo@smarthealth.test` | Verified, profile completed (opens on Home) |
| `newuser@smarthealth.test` | Verified, profile not completed |
| `unverified@smarthealth.test` | Email not verified |

Images are still uploaded to the real Cloudinary account, so the device needs internet.

## Tests and quality

```bash
flutter analyze      # must report no issues (CI fails on any info, warning or error)
flutter test         # unit and widget tests
```

The [CI workflow](../.github/workflows/flutter_ci.yml) runs both on every pull request and on every push to `main`. Tests cover the auth cubit, validators, error messages, the route-guard rules and the OCR record parser.

## Security

- Firestore rules are **deny by default**. Each user can only read and write their own profile and records. See [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md) for the data map, how to test the rules on the emulator and how to deploy them.
- Do not call `FirebaseStorage` or `FirebaseAuth` directly in new code. Use `getIt<AuthSession>()` for the signed-in user and `core/constants/firestore_paths.dart` for collection names.

### Known limits

- Record and profile images are stored on **Cloudinary with a public URL**, using an unsigned upload preset (configured in `lib/features/medical_records/data/services/cloudinary_upload_service.dart`). Anyone with the link can open the image, and deleting a record or the account removes the Firestore data but not the image on Cloudinary. Use sample documents, not real patient files, in demos.
- Doctors and Blood Donation currently use sample data.

## Documentation

- [`docs/ROUTES.md`](docs/ROUTES.md): every screen, its route, owner and status; how to wire a real screen into the router.
- [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md): what is stored where, rules testing and deployment.

## Team

Every developer owns one feature end to end.

| Developer | Area | GitHub |
|---|---|---|
| Muhammad Khairy | Team leader. Platform, auth, profile, router, CI and Firebase | [@Muhammadkhiry](https://github.com/Muhammadkhiry) |
| Malak | UI/UX, design system and Home | [@malakhanysayed208-cell](https://github.com/malakhanysayed208-cell) |
| Nour Amr | Doctors and appointments | [@engnoursabek-source](https://github.com/engnoursabek-source) |
| Amani Ahmed | Blood donation | [@amani-a7med](https://github.com/amani-a7med) |
| Yousef | Medical records, QA and CI | [@yousefwaelhassan712](https://github.com/yousefwaelhassan712) |

## Contributing

1. Update first: `git checkout main && git pull origin main`.
2. Create a branch for your task: `git checkout -b feature/<short-name>`.
3. Commit only the files you changed. Do not commit generated files in `linux/`, `macos/` or `windows/`.
4. Run `flutter analyze` and `flutter test` before pushing.
5. Open a pull request into `main` using the template. The CI must be green before merging.
6. Shared files (`pubspec.yaml`, `main.dart`, the router, the rules, `core/theme`, `core/widgets`) have code owners in `.github/CODEOWNERS`. Keep changes to them small and tell the owner.
