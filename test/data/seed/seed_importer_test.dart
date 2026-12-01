import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../domain/catalog/seed_files.dart';
import '../repositories/test_db.dart';

void main() {
  late AppDatabase db;
  late SeedImporter importer;
  late SettingsRepository settings;

  setUp(() {
    db = testDb();
    settings = SettingsRepository(db);
    importer = SeedImporter(db, settings);
  });
  tearDown(() => db.close());

  /// The real seed with methods.json and recipes.json versions bumped, and
  /// [edit] applied to the decoded files.
  SeedCatalog bumped({void Function(Map<String, Map<String, dynamic>>)? edit}) {
    final files = seedJson();
    for (final f in ['methods', 'recipes']) {
      files[f] = {...files[f]!, 'version': (files[f]!['version'] as int) + 1};
    }
    edit?.call(files);
    return SeedCatalog.fromJson(files);
  }

  test('first run imports every built-in method and recipe', () async {
    final catalog = seedCatalog();
    expect(await importer.run(catalog), isTrue);

    final methods = await db.select(db.methodDefinitions).get();
    expect(
      methods.map((m) => m.code),
      unorderedEquals(catalog.methods.map((m) => m.code)),
    );
    expect(methods.every((m) => m.builtIn), isTrue);
    final v60 = methods.firstWhere((m) => m.code == 'v60');
    expect(v60.kind, MethodKind.pourOver);
    final vars = (jsonDecode(v60.variablesJson) as List)
        .cast<Map<String, dynamic>>();
    expect(vars.any((v) => v.containsKey('ref')), isFalse);

    final recipes = await db.select(db.recipes).get();
    expect(recipes, hasLength(catalog.recipes.length));
    final doubleBloom = recipes.firstWhere(
      (r) => r.code == 'v60_double_bloom_single_pour',
    );
    expect(doubleBloom.methodId, v60.id);
    expect(doubleBloom.ratio, 16.7);
    expect(doubleBloom.agitation, 'swirl');
    final classic = recipes.firstWhere((r) => r.code == 'espresso_classic');
    expect(classic.doseG, 18);
    expect(classic.targetTimeMinS, 25);
    expect(classic.targetTimeMaxS, 32);
    expect(classic.phasesJson, '[]');

    expect(
      await settings.get(SeedImporter.versionKey('methods')),
      '${catalog.versions['methods']}',
    );
    expect(await db.select(db.gear).get(), isEmpty, reason: 'presets only');
  });

  test('running again adds nothing twice', () async {
    final catalog = seedCatalog();
    await importer.run(catalog);
    final before = await db.select(db.methodDefinitions).get();
    expect(await importer.run(catalog), isFalse);
    expect(await db.select(db.methodDefinitions).get(), before);
    expect(
      await db.select(db.recipes).get(),
      hasLength(catalog.recipes.length),
    );
  });

  test('a version bump updates rows in place, keeping their ids', () async {
    await importer.run(seedCatalog());
    final v60Before = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.code.equals('v60'))).getSingle();

    final next = bumped(
      edit: (files) {
        final recipes = files['recipes']!;
        final items = [
          for (final r
              in (recipes['items'] as List).cast<Map<String, dynamic>>())
            r['code'] == 'v60_double_bloom_single_pour'
                ? {...r, 'ratio': 16}
                : r,
        ];
        files['recipes'] = {...recipes, 'items': items};
      },
    );
    expect(await importer.run(next), isTrue);

    final v60After = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.code.equals('v60'))).getSingle();
    expect(v60After.id, v60Before.id);
    expect(v60After.version, next.versions['methods']);
    final recipe = await (db.select(
      db.recipes,
    )..where((t) => t.code.equals('v60_double_bloom_single_pour'))).getSingle();
    expect(recipe.ratio, 16);
    expect(
      await db.select(db.methodDefinitions).get(),
      hasLength(next.methods.length),
    );
  });

  test('codes that leave the seed are never deleted', () async {
    await importer.run(seedCatalog());
    final next = bumped(
      edit: (files) {
        final methods = files['methods']!;
        files['methods'] = {
          ...methods,
          'methods': [
            for (final m
                in (methods['methods'] as List).cast<Map<String, dynamic>>())
              if (m['code'] != 'cafe') m,
          ],
        };
      },
    );
    await importer.run(next);
    final cafe = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.code.equals('cafe'))).getSingleOrNull();
    expect(cafe, isNotNull);
    expect(cafe!.deletedAt, isNull);
  });

  test('a built-in you removed stays removed after a bump', () async {
    await importer.run(seedCatalog());
    final now = DateTime.now();
    await (db.update(db.methodDefinitions)
          ..where((t) => t.code.equals('espresso')))
        .write(MethodDefinitionsCompanion(deletedAt: Value(now)));
    await importer.run(bumped());
    final espresso = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.code.equals('espresso'))).getSingle();
    expect(espresso.deletedAt, isNotNull);
  });

  test('an older seed never overwrites a newer import', () async {
    await importer.run(bumped());
    expect(await importer.run(seedCatalog()), isFalse);
  });
}
