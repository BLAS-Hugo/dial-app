import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../domain/methods/custom_variables.dart';
import '../repositories/settings_repository.dart';

/// Copies the built-in methods and recipe templates from the catalog into
/// drift, so cups and recipes can reference them by id.
///
/// Runs on every launch but only writes when a file's seed `version` is
/// newer than the one last imported. Rows are matched by seed `code` and
/// updated in place; codes that left the seed are never deleted, because
/// cups may reference them. Gear presets stay in the catalog: they are
/// templates, and only gear you add goes to the database.
class SeedImporter {
  SeedImporter(this.db, this.settings);

  final AppDatabase db;
  final SettingsRepository settings;

  static String versionKey(String file) => 'seed.version.$file';

  /// Returns true when anything was written.
  Future<bool> run(SeedCatalog catalog) => db.transaction(() async {
    var wrote = false;
    if (await _isNewer(catalog, 'methods')) {
      await _upsertMethods(catalog);
      await _markImported(catalog, 'methods');
      wrote = true;
    }
    // Recipes point at methods, so a methods import also refreshes them.
    if (wrote || await _isNewer(catalog, 'recipes')) {
      await _upsertRecipes(catalog);
      await _markImported(catalog, 'recipes');
      wrote = true;
    }
    return wrote;
  });

  Future<bool> _isNewer(SeedCatalog catalog, String file) async {
    final stored = int.tryParse(await settings.get(versionKey(file)) ?? '');
    return stored == null || catalog.versions[file]! > stored;
  }

  Future<void> _markImported(SeedCatalog catalog, String file) =>
      settings.set(versionKey(file), '${catalog.versions[file]}');

  Future<void> _upsertMethods(SeedCatalog catalog) async {
    final version = catalog.versions['methods']!;
    final converter = const CodeConverter(MethodKind.values);
    for (final m in catalog.methods) {
      final fields = MethodDefinitionsCompanion(
        kind: Value(converter.fromSql(m.kind)),
        variablesJson: Value(jsonEncode(m.variables)),
        builtIn: const Value(true),
        version: Value(version),
      );
      final existing = await (db.select(
        db.methodDefinitions,
      )..where((t) => t.code.equals(m.code))).getSingleOrNull();
      if (existing == null) {
        await db
            .into(db.methodDefinitions)
            .insert(fields.copyWith(code: Value(m.code)));
      } else {
        await (db.update(
          db.methodDefinitions,
        )..where((t) => t.id.equals(existing.id))).write(
          // A built-in you removed stays removed; the variables you added
          // to it stay too.
          fields.copyWith(
            variablesJson: Value(
              jsonEncode(
                mergeSeedVariables(
                  m.variables,
                  (jsonDecode(existing.variablesJson) as List)
                      .cast<Map<String, dynamic>>(),
                ),
              ),
            ),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    }
  }

  Future<void> _upsertRecipes(SeedCatalog catalog) async {
    final methodIds = {
      for (final m in await (db.select(
        db.methodDefinitions,
      )..where((t) => t.code.isNotNull())).get())
        m.code!: m.id,
    };
    for (final r in catalog.recipes) {
      final methodId = methodIds[r.method];
      if (methodId == null) {
        throw StateError(
          'Recipe "${r.code}" uses unknown method "${r.method}"',
        );
      }
      final fields = RecipesCompanion(
        methodId: Value(methodId),
        name: Value(r.label.en),
        ratio: Value(r.ratio),
        doseG: Value(r.doseG),
        targetTimeMinS: Value(r.targetTime?.min),
        targetTimeMaxS: Value(r.targetTime?.max),
        agitation: Value(r.agitation),
        phasesJson: Value(jsonEncode(r.phases)),
      );
      final existing = await (db.select(
        db.recipes,
      )..where((t) => t.code.equals(r.code))).getSingleOrNull();
      if (existing == null) {
        await db.into(db.recipes).insert(fields.copyWith(code: Value(r.code)));
      } else {
        await (db.update(db.recipes)..where((t) => t.id.equals(existing.id)))
            .write(fields.copyWith(updatedAt: Value(DateTime.now())));
      }
    }
  }
}
