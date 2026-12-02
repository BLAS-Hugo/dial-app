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
  int get schemaVersion => 3;

  static QueryExecutor _open() => driftDatabase(name: 'dial');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v1 shipped without tables: create the whole domain.
      from1To2: (m, schema) => m.createAll(),
      // Recipe targets apart from the actual result. Espresso cups started
      // from a recipe get that recipe's targets back; the others keep
      // what they recorded, which is all that is known.
      from2To3: (m, schema) async {
        await m.addColumn(schema.cups, schema.cups.targetOutG);
        await m.addColumn(schema.cups, schema.cups.targetTimeS);
        await customStatement('''
          UPDATE cups SET
            target_out_g = (
              SELECT ROUND(cups.dose_g * r.ratio * 2) / 2.0
              FROM recipes r WHERE r.id = cups.start_ref_id
            ),
            target_time_s = (
              SELECT CAST(ROUND(
                (r.target_time_min_s
                  + COALESCE(r.target_time_max_s, r.target_time_min_s))
                / 2.0) AS INTEGER)
              FROM recipes r WHERE r.id = cups.start_ref_id
            )
          WHERE start_kind = 'recipe'
            AND dose_g IS NOT NULL
            AND method_id IN (
              SELECT id FROM method_definitions WHERE kind = 'espresso'
            )
            AND start_ref_id IN (SELECT id FROM recipes)
        ''');
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
