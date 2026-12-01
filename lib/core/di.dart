import 'package:get_it/get_it.dart';

import 'db/app_database.dart';
import 'settings/settings_store.dart';

final getIt = GetIt.instance;

/// Registers app-wide singletons. Tests can pass their own [database].
void setupLocator({AppDatabase? database}) {
  getIt
    ..registerLazySingleton<AppDatabase>(
      () => database ?? AppDatabase(),
      dispose: (db) => db.close(),
    )
    ..registerSingleton<SettingsStore>(
      SettingsStore(),
      dispose: (s) => s.dispose(),
    );
}
