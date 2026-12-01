# Dial: notes for Claude

- Read `CONTRIBUTING.md` before changing code. Hard rule: every feature PR includes its unit, widget/UI and integration (`integration_test/`) tests, and CI must be green.
- Stack: signals + get_it + drift, `material_ui` / `cupertino_ui` packages, FR/EN l10n. Never GetX or Riverpod.
- Always target the latest stable Flutter and latest stable package versions.
- Generated files (`*.g.dart`, `lib/l10n/gen/`) are committed; regenerate them in the same PR.
- PRs target `develop` and are squash-merged.
