import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:get_it/get_it.dart';

import '../data/repositories/bags_repository.dart';
import '../data/repositories/beans_repository.dart';
import '../data/repositories/catalog_repositories.dart';
import '../data/repositories/cups_repository.dart';
import '../data/repositories/roasters_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/stock_repository.dart';
import '../data/seed/seed_importer.dart';
import '../domain/catalog/seed_catalog.dart';
import 'db/app_database.dart';
import 'settings/settings_store.dart';

final getIt = GetIt.instance;

/// Full startup: registers services, restores settings, loads the seed
/// catalog and imports built-in methods and recipes on first run or after
/// a seed bump.
Future<void> bootstrap({AppDatabase? database, AssetBundle? bundle}) async {
  setupLocator(database: database);
  await getIt<SettingsStore>().load();
  final catalog = await SeedCatalog.load(bundle ?? rootBundle);
  getIt.registerSingleton<SeedCatalog>(catalog);
  await getIt<SeedImporter>().run(catalog);
}

/// Registers app-wide singletons. Tests can pass their own [database].
void setupLocator({AppDatabase? database}) {
  getIt
    ..registerLazySingleton<AppDatabase>(
      () => database ?? AppDatabase(),
      dispose: (db) => db.close(),
    )
    ..registerLazySingleton(() => RoastersRepository(getIt()))
    ..registerLazySingleton(() => BeansRepository(getIt()))
    ..registerLazySingleton(() => StockRepository(getIt()))
    ..registerLazySingleton(() => BagsRepository(getIt(), getIt()))
    ..registerLazySingleton(() => GearRepository(getIt()))
    ..registerLazySingleton(() => MethodsRepository(getIt()))
    ..registerLazySingleton(() => RecipesRepository(getIt()))
    ..registerLazySingleton(() => VenuesRepository(getIt()))
    ..registerLazySingleton(() => CupsRepository(getIt()))
    ..registerLazySingleton(() => SuggestionsRepository(getIt()))
    ..registerLazySingleton(() => SettingsRepository(getIt()))
    ..registerLazySingleton(() => SeedImporter(getIt(), getIt()))
    ..registerSingleton<SettingsStore>(
      SettingsStore(getIt()),
      dispose: (s) => s.dispose(),
    );
}
