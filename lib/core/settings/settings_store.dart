import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:signals/signals.dart';

import '../../data/repositories/settings_repository.dart';

/// App-wide preferences as signals, persisted to the `settings` table.
///
/// [load] reads the stored values once at startup; after that every change
/// to a signal is written back. Writes are fire-and-forget: the signal is
/// the source of truth while the app runs.
class SettingsStore {
  SettingsStore(this._repo);

  final SettingsRepository _repo;

  static const themeKey = 'theme_mode';
  static const localeKey = 'locale';
  static const guidedTastingKey = 'guided_tasting';
  static const adviseMilkDrinksKey = 'advise_milk_drinks';
  static const lastPaperKey = 'last_paper_id';
  static const lastWaterKey = 'last_water_id';

  static const _themeCodes = {
    ThemeMode.system: 'system',
    ThemeMode.light: 'light',
    ThemeMode.dark: 'dark',
  };

  /// Follows the system by default, user can force light or dark.
  final themeMode = signal<ThemeMode>(
    ThemeMode.system,
    options: const SignalOptions(name: 'themeMode'),
  );

  /// null follows the device language (FR or EN).
  final locale = signal<Locale?>(
    null,
    options: const SignalOptions(name: 'locale'),
  );

  /// Full 8-attribute tasting instead of the quick rating + flags.
  final guidedTasting = signal<bool>(
    false,
    options: const SignalOptions(name: 'guidedTasting'),
  );

  /// The engine reads milk drinks without flags too. Off by default:
  /// milk hides most of what the shot tastes like.
  final adviseMilkDrinks = signal<bool>(
    false,
    options: const SignalOptions(name: 'adviseMilkDrinks'),
  );

  /// Gear ids preselected in the next cup ("remember last").
  final lastPaperId = signal<String?>(
    null,
    options: const SignalOptions(name: 'lastPaperId'),
  );
  final lastWaterId = signal<String?>(
    null,
    options: const SignalOptions(name: 'lastWaterId'),
  );

  final _disposers = <void Function()>[];
  Future<void> _pending = Future.value();

  /// Completes when every write issued so far has reached the database.
  Future<void> get flushed => _pending;

  /// Reads stored values, then starts persisting changes. Call once.
  Future<void> load() async {
    final theme = await _repo.get(themeKey);
    themeMode.value = _themeCodes.entries
        .firstWhere(
          (e) => e.value == theme,
          orElse: () => const MapEntry(ThemeMode.system, 'system'),
        )
        .key;
    final lang = await _repo.get(localeKey);
    locale.value = lang == null || lang.isEmpty ? null : Locale(lang);
    guidedTasting.value = await _repo.get(guidedTastingKey) == 'true';
    adviseMilkDrinks.value = await _repo.get(adviseMilkDrinksKey) == 'true';
    lastPaperId.value = await _repo.get(lastPaperKey);
    lastWaterId.value = await _repo.get(lastWaterKey);
    _persistChanges();
  }

  void _persistChanges() {
    void bind<T>(Signal<T> s, String key, String? Function(T) encode) {
      var first = true;
      _disposers.add(
        effect(() {
          final encoded = encode(s.value);
          // The first run only subscribes: the value was just loaded.
          if (first) {
            first = false;
            return;
          }
          _write(key, encoded);
        }),
      );
    }

    bind<ThemeMode>(themeMode, themeKey, (m) => _themeCodes[m]);
    bind<Locale?>(locale, localeKey, (l) => l?.languageCode);
    bind<bool>(guidedTasting, guidedTastingKey, (b) => '$b');
    bind<bool>(adviseMilkDrinks, adviseMilkDrinksKey, (b) => '$b');
    bind<String?>(lastPaperId, lastPaperKey, (id) => id);
    bind<String?>(lastWaterId, lastWaterKey, (id) => id);
  }

  void _write(String key, String? value) {
    _pending = _pending.then(
      (_) => value == null ? _repo.remove(key) : _repo.set(key, value),
    );
    unawaited(_pending);
  }

  void dispose() {
    for (final d in _disposers) {
      d();
    }
    themeMode.dispose();
    locale.dispose();
    guidedTasting.dispose();
    adviseMilkDrinks.dispose();
    lastPaperId.dispose();
    lastWaterId.dispose();
  }
}
