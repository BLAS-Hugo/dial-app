import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.steps.dart';
import 'enums.dart';
import 'ids.dart';
import 'tables.dart';

export 'enums.dart';
export 'tables.dart' show Syncable;

part 'app_database.g.dart';

/// Local-first database. Every schema change bumps [schemaVersion], adds a
/// step in [migration] and commits a new dump with
/// `dart run drift_dev make-migrations`.
@DriftDatabase(
  tables: [
    Roasters,
    Beans,
    BeanCountries,
    BeanVarieties,
    BeanRoasterNotes,
    Bags,
    FreezePeriods,
    StockMovements,
    Gear,
    MethodDefinitions,
    Recipes,
    Venues,
    Cups,
    CupFlavours,
    Suggestions,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 2;

  static QueryExecutor _open() => driftDatabase(name: 'dial');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v1 shipped without tables: create the whole domain.
      from1To2: (m, schema) => m.createAll(),
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
