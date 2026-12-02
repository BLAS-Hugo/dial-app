// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('v1 to v2 leaves a usable, empty domain', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
    expect(await db.select(db.cups).get(), isEmpty);

    // Foreign keys are enforced after the upgrade.
    await expectLater(
      db
          .into(db.beans)
          .insert(BeansCompanion.insert(roasterId: 'missing', name: 'Ghost')),
      throwsA(anything),
    );
    await db.close();
  });
  test(
    'v2 to v3 gives espresso cups started from a recipe its targets',
    () async {
      final schema = await verifier.schemaAt(2);
      const now = "'2026-12-02T07:52:00.000'";
      schema.rawDatabase.execute('''
      INSERT INTO method_definitions (id, code, kind, variables_json, created_at, updated_at)
        VALUES ('m-esp', 'espresso', 'espresso', '[]', $now, $now),
               ('m-v60', 'v60', 'pour_over', '[]', $now, $now);
      INSERT INTO recipes (id, code, method_id, name, ratio, dose_g, target_time_min_s, target_time_max_s, created_at, updated_at)
        VALUES ('r-classic', 'espresso_classic', 'm-esp', 'Classic 1:2', 2, 18, 25, 32, $now, $now),
               ('r-v60', 'v60_classic', 'm-v60', 'V60', 16.7, NULL, 180, 180, $now, $now);
      INSERT INTO cups (id, kind, method_id, brewed_at, start_kind, start_ref_id, dose_g, water_or_yield_g, total_time_s, created_at, updated_at)
        VALUES ('morning', 'home', 'm-esp', $now, 'recipe', 'r-classic', 18, 45, 36, $now, $now),
               ('from-last', 'home', 'm-esp', $now, 'last', 'morning', 18, 40, 30, $now, $now),
               ('filter', 'home', 'm-v60', $now, 'recipe', 'r-v60', 15, 250, 200, $now, $now);
    ''');
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 3);

      final cups = {for (final c in await db.select(db.cups).get()) c.id: c};
      // This morning's cup: 45 g pulled against the 36 g of a 1:2.
      expect(cups['morning']!.waterOrYieldG, 45);
      expect(cups['morning']!.totalTimeS, 36);
      expect(cups['morning']!.targetOutG, 36);
      expect(cups['morning']!.targetTimeS, 29);
      // Nothing is invented where the recipe is unknown, or on filter.
      expect(cups['from-last']!.targetOutG, isNull);
      expect(cups['from-last']!.targetTimeS, isNull);
      expect(cups['filter']!.targetOutG, isNull);
      await db.close();
    },
  );
}
