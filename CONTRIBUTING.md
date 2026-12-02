# Contributing to Dial

## Every feature ships with its tests

A feature PR is not complete until it includes all three layers, in the same PR:

| Layer | Where | What it covers |
| --- | --- | --- |
| Unit | `test/<mirror of lib path>/*_test.dart` | Pure Dart logic: domain models, formatting, stores, drift queries (in-memory `NativeDatabase.memory()`). |
| Widget / UI | `test/ui/...` or next to the unit tests | Each new screen or component renders, reacts to input and shows the right l10n strings. Pump `DialApp` or the widget with `setupLocator(database: AppDatabase(NativeDatabase.memory()))`. |
| Engine | `packages/coffee_engine/test/` | The pure-Dart rules engine, with fixture cup histories (`dart test` in the package). |
| Integration | `integration_test/*_test.dart` | The user flow end to end on a real emulator/simulator, with the on-device database and real plugins. |

Bug fixes add a test that fails without the fix. Refactors keep the suite green without weakening it. Never skip or delete a test to make CI pass.

## Database changes

Drift tables live in `lib/core/db/tables.dart`. Every schema change:

1. Bumps `schemaVersion` in `lib/core/db/app_database.dart` and adds a `fromNToM` step to `stepByStep`.
2. Runs `dart run drift_dev make-migrations`, which dumps `drift_schemas/dial/drift_schema_vN.json`, regenerates `app_database.steps.dart` and the schema helpers in `test/core/db/migrations/`. Commit all of them.
3. Keeps `test/core/db/migrations/dial/migration_test.dart` green; add a data-integrity test when a migration rewrites existing columns.

Rows in synced tables are never hard-deleted: repositories soft-delete through `deletedAt`, and ids are UUID v7 (`newId()`).

## CI

`.github/workflows/ci.yml` runs on every pull request and on pushes to `develop`:

1. **Checks** (Ubuntu): `dart format` check, generated code up to date (drift + l10n), `flutter analyze --fatal-infos`, `flutter test --coverage`.
2. **Integration, Android** (Ubuntu + KVM emulator, API 35) and **Integration, iOS** (macOS + iPhone simulator), in parallel once checks pass.

All jobs must be green before merging.

### Android APK

`.github/workflows/android-apk.yml` builds a release APK on every push to `develop`, on manual runs (Actions → Android APK → Run workflow), and on PRs that touch the Android build. Download it from the run's **Artifacts** (`dial-apk-<run>`) and sideload it. The versionCode is the workflow run number, so each build is an upgrade of the previous one.

Signing: with these repository secrets set, the APK is signed with a stable release key; without them it falls back to a per-runner debug key, and each update needs an uninstall first.

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 dial-release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | key alias (e.g. `dial`) |
| `ANDROID_KEY_PASSWORD` | key password |

Create the keystore once (keep it and its passwords somewhere safe, losing it means uninstalling to update):

```sh
keytool -genkeypair -v -keystore dial-release.jks -alias dial \
  -keyalg RSA -keysize 4096 -validity 10000
```

Locally, `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`; git-ignored) is picked up the same way.

## Running locally

```sh
dart format lib test integration_test
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test                                   # unit + widget
flutter test integration_test -d <device-id>   # emulator, simulator or phone
```

Flutter: latest stable. Dependencies: latest stable versions (Dependabot opens weekly grouped updates for pub and GitHub Actions).
