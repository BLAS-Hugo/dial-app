import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/test_db.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = testDb();
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('defaults when nothing is stored', () async {
    final store = SettingsStore(repo);
    await store.load();
    expect(store.themeMode.value, ThemeMode.system);
    expect(store.locale.value, isNull);
    expect(store.guidedTasting.value, isFalse);
    expect(store.adviseMilkDrinks.value, isFalse);
    expect(store.lastPaperId.value, isNull);
    store.dispose();
  });

  test('every value round-trips through the database', () async {
    final first = SettingsStore(repo);
    await first.load();
    first.themeMode.value = ThemeMode.dark;
    first.locale.value = const Locale('fr');
    first.guidedTasting.value = true;
    first.adviseMilkDrinks.value = true;
    first.lastPaperId.value = 'paper-1';
    first.lastWaterId.value = 'water-1';
    await first.flushed;
    first.dispose();

    final second = SettingsStore(repo);
    await second.load();
    expect(second.themeMode.value, ThemeMode.dark);
    expect(second.locale.value, const Locale('fr'));
    expect(second.guidedTasting.value, isTrue);
    expect(second.adviseMilkDrinks.value, isTrue);
    expect(second.lastPaperId.value, 'paper-1');
    expect(second.lastWaterId.value, 'water-1');
    second.dispose();
  });

  test('back to null removes the key', () async {
    final store = SettingsStore(repo);
    await store.load();
    store.locale.value = const Locale('en');
    await store.flushed;
    expect(await repo.get(SettingsStore.localeKey), 'en');
    store.locale.value = null;
    await store.flushed;
    expect(await repo.get(SettingsStore.localeKey), isNull);
    store.dispose();
  });

  test('loading does not write anything back', () async {
    final store = SettingsStore(repo);
    await store.load();
    await store.flushed;
    expect(await db.select(db.settings).get(), isEmpty);
    store.dispose();
  });

  test('an unknown stored theme falls back to system', () async {
    await repo.set(SettingsStore.themeKey, 'sepia');
    final store = SettingsStore(repo);
    await store.load();
    expect(store.themeMode.value, ThemeMode.system);
    store.dispose();
  });

  test('writes keep their order', () async {
    final store = SettingsStore(repo);
    await store.load();
    for (final m in [ThemeMode.dark, ThemeMode.light, ThemeMode.dark]) {
      store.themeMode.value = m;
    }
    await store.flushed;
    expect(await repo.get(SettingsStore.themeKey), 'dark');
    store.dispose();
  });
}
