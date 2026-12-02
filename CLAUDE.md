# Dial: notes for Claude

- Read `CONTRIBUTING.md` before changing code. Hard rule: every feature PR includes its unit, widget/UI and integration (`integration_test/`) tests, and CI must be green.
- Stack: signals + get_it + drift, `material_ui` / `cupertino_ui` packages, FR/EN l10n. Never GetX or Riverpod.
- Always target the latest stable Flutter and latest stable package versions.
- Generated files (`*.g.dart`, `lib/l10n/gen/`) are committed; regenerate them in the same PR.
- Git Flow (details in `CONTRIBUTING.md`): `main` = released code only, `develop` = default/integration branch.
  - Claude's work goes on `feature/<short-name>` branches cut from `develop`, PR into `develop`, squash-merged. If the environment assigns a different branch name, use the assigned one but still target `develop`.
  - Never push to `main` or `develop` directly, never create or move `vX.Y.Z` tags, never squash a `release/*` / `hotfix/*` PR or a `main → develop` back-merge (merge commit only).
  - Releases: `release/X.Y.Z` from `develop` with the `pubspec.yaml` version bumped, PR into `main`, tag `vX.Y.Z` on `main` (Hugo does the tagging), back-merge `main → develop`. Hotfixes: `hotfix/X.Y.Z` from `main`, same path.
  - The APK versionCode is the run number of `android-apk.yml`; keep develop and release builds in that single workflow.
