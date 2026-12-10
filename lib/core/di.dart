import 'package:coffee_engine/coffee_engine.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:get_it/get_it.dart';

import 'quick_actions_gateway.dart';
import 'screen_awake_gateway.dart';
import '../data/repositories/bags_repository.dart';
import '../data/repositories/beans_repository.dart';
import '../data/repositories/catalog_repositories.dart';
import '../data/repositories/cups_repository.dart';
import '../data/repositories/roasters_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/stock_repository.dart';
import '../data/seed/seed_importer.dart';
import '../data/services/backup_service.dart';
import '../data/services/cup_log_service.dart';
import '../data/services/file_gateway.dart';
import '../data/services/insights_service.dart';
import '../data/services/method_editor_service.dart';
import '../data/services/prior_service.dart';
import '../data/services/last_dose_service.dart';
import '../data/services/suggestion_service.dart';
import '../domain/catalog/seed_catalog.dart';
import 'db/app_database.dart';
import 'settings/settings_store.dart';

final getIt = GetIt.instance;

/// Full startup: registers services, restores settings, loads the seed
/// catalog and imports built-in methods and recipes on first run or after
/// a seed bump.
Future<void> bootstrap({AppDatabase? database, AssetBundle? bundle}) async {
  final catalog = await SeedCatalog.load(bundle ?? rootBundle);
  setupLocator(database: database, catalog: catalog);
  await getIt<SettingsStore>().load();
  await getIt<SeedImporter>().run(catalog);
}

/// Registers app-wide singletons. Tests can pass their own [database] and
/// a [catalog] read from disk.
void setupLocator({AppDatabase? database, SeedCatalog? catalog}) {
  if (catalog != null) getIt.registerSingleton<SeedCatalog>(catalog);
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
    ..registerLazySingleton(() => BackupService(getIt()))
    ..registerLazySingleton(FileGateway.new)
    ..registerLazySingleton(QuickActionsGateway.new)
    ..registerLazySingleton(ScreenAwakeGateway.new)
    ..registerLazySingleton(
      () => CupLogService(getIt(), getIt(), getIt(), getIt(), getIt()),
    )
    ..registerLazySingleton(CoffeeEngine.new)
    ..registerLazySingleton(
      () => LastDoseService(getIt(), getIt(), getIt(), getIt()),
    )
    ..registerLazySingleton(() => InsightsService(getIt()))
    ..registerLazySingleton(() => MethodEditorService(getIt()))
    ..registerLazySingleton(() => PriorService(getIt(), getIt()))
    ..registerLazySingleton(
      () => SuggestionService(
        engine: getIt(),
        catalog: getIt(),
        cups: getIt(),
        bags: getIt(),
        gear: getIt(),
        methods: getIt(),
        suggestions: getIt(),
        includeMilk: () => getIt<SettingsStore>().adviseMilkDrinks.value,
      ),
    )
    ..registerLazySingleton(() => SettingsRepository(getIt()))
    ..registerLazySingleton(() => SeedImporter(getIt(), getIt()))
    ..registerSingleton<SettingsStore>(
      SettingsStore(getIt()),
      dispose: (s) => s.dispose(),
    );
}
