# Dial

Coffee journal, tasting and dial-in companion. Flutter, iOS and Android, FR/EN.

Stack: Flutter (stable, `material_ui` + `cupertino_ui` packages), [signals](https://pub.dev/packages/signals) for state, [get_it](https://pub.dev/packages/get_it) for DI, [drift](https://pub.dev/packages/drift) for local storage.

## Getting started

```sh
flutter pub get
dart run build_runner build   # drift codegen (generated files are committed)
flutter gen-l10n              # also runs automatically on pub get
flutter test                                   # unit + widget
flutter test integration_test -d <device-id>   # integration, on an emulator/simulator
```

Every feature ships with unit, widget and integration tests; CI runs all of them on each PR. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Layout

```
lib/
  core/        di, database, settings, formatting
  domain/      plain Dart models and enums
  theme/       palette, tokens, text, ThemeData, platform helpers
  ui/          shell, components, screens
  l10n/        app_en.arb, app_fr.arb (+ generated code in gen/)
docs/design/   design foundations and the approved UI mock
assets/fonts/  Fraunces and Inter (SIL OFL 1.1, licences alongside)
assets/seed/   reference lists: origins, varieties, flavours, gear, methods, recipes (docs/seed-data.md)
```

Design rules: [docs/design/DESIGN.md](docs/design/DESIGN.md).
Implementation plan, PR by PR: [docs/ROADMAP.md](docs/ROADMAP.md).
