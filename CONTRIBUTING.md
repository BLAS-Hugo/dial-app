# Contributing to Dial

## Branches: Git Flow

| Branch | Cut from | Merges into | Merge method | Lives |
| --- | --- | --- | --- | --- |
| `main` | | | | forever. Only released code; every commit on it is a tagged release. |
| `develop` | | | | forever. Default branch; the next release being built. |
| `feature/<short-name>` | `develop` | `develop` | **squash** | until merged |
| `release/X.Y.Z` | `develop` | `main` | **merge commit** | until merged |
| `hotfix/X.Y.Z` | `main` | `main` | **merge commit** | until merged |

Releases and hotfixes must be merged into `main` with a **merge commit**, never squashed: squashing would leave `main` and `develop` with unrelated commits and every later release would conflict. Back-merges from `main` into `develop` are merge commits too. Only feature PRs are squashed.

Branch names: lowercase, words separated by `-`, e.g. `feature/bag-stock-alerts`. Bug fixes headed for the next release are features too (`feature/fix-...`); only urgent fixes to the released app are hotfixes.

### Feature

```sh
git switch develop && git pull
git switch -c feature/<short-name>
# work, commit, push, open a PR into develop; squash-merge once CI is green
```

### Release

1. `git switch develop && git pull && git switch -c release/X.Y.Z`
2. Set `version: X.Y.Z+1` in `pubspec.yaml` (the `+N` build number is ignored in CI, see below). Only stabilisation fixes go on this branch from now on.
3. Push and open a PR `release/X.Y.Z → main`. CI runs on the branch and on the PR. Merge with **Create a merge commit**.
4. Tag the merge commit on `main`:
   ```sh
   git switch main && git pull
   git tag -a vX.Y.Z -m "Dial X.Y.Z"
   git push origin vX.Y.Z
   ```
   (Or create the release from the GitHub UI with a new tag `vX.Y.Z` targeting `main`; the workflow then attaches the APK to it.)
5. Back-merge: open a PR `main → develop` and merge it with **Create a merge commit**. Delete the release branch.

### Hotfix

Same as a release, but cut `hotfix/X.Y.Z` from `main` (bump the patch number), PR into `main`, tag, then back-merge `main → develop`. If a `release/*` branch is open at that time, merge the hotfix into it too.

### Versioning

Semantic versioning, `vX.Y.Z` tags on `main` only. `versionName` is the `version` in `pubspec.yaml`; the tag must match it (`v1.2.0` ↔ `version: 1.2.0+…`), or the release build fails.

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

`.github/workflows/ci.yml` runs on every pull request and on pushes to `develop` and `main` (merges). Release and hotfix branches are checked through their PR only, so open the PR right after pushing the branch:

1. **Checks** (Ubuntu): `dart format` check, generated code up to date (drift + l10n), `flutter analyze --fatal-infos`, `flutter test --coverage`.
2. **Integration, Android** (Ubuntu + KVM emulator, API 35) and **Integration, iOS** (macOS + iPhone simulator), in parallel once checks pass.

All jobs must be green before merging.

### Android APK

`.github/workflows/android-apk.yml` builds a signed release APK:

| Trigger | Result |
| --- | --- |
| Push to `develop` | Snapshot APK in the run's **Artifacts** (`dial-apk-<run>`, file `dial-<run>-<sha>.apk`), kept 30 days. |
| Push of a `vX.Y.Z` tag | Checks the tag matches `pubspec.yaml` and is on `main`, then publishes a **GitHub Release** `Dial vX.Y.Z` with `dial-vX.Y.Z.apk` attached and generated notes. Fails if the release keystore secrets are missing. |
| PR touching `android/`, `pubspec.*` or the workflow | Build check only (artifact kept). |
| Manual (Actions → Android APK → Run workflow) | Snapshot APK of the chosen branch. |

`versionCode` is the run number of this one workflow, shared by all the triggers above, so it only goes up: a release installs over any earlier develop build, and the next develop build installs over the release. Don't split the release build into a separate workflow, it would get its own counter starting at 1.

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
