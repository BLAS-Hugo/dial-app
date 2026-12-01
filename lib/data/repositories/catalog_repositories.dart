import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

class GearRepository extends SyncableRepository<$GearTable, GearItem> {
  GearRepository(AppDatabase db) : super(db, db.gear);

  Future<List<GearItem>> byType(GearType type) =>
      (db.select(db.gear)
            ..where((t) => t.type.equalsValue(type) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();
}

class MethodsRepository
    extends SyncableRepository<$MethodDefinitionsTable, MethodDefinition> {
  MethodsRepository(AppDatabase db) : super(db, db.methodDefinitions);

  /// Built-in method by seed code, including soft-deleted ones so the seed
  /// loader can revive instead of duplicating.
  Future<MethodDefinition?> byCode(String code) => (db.select(
    db.methodDefinitions,
  )..where((t) => t.code.equals(code))).getSingleOrNull();
}

class RecipesRepository extends SyncableRepository<$RecipesTable, Recipe> {
  RecipesRepository(AppDatabase db) : super(db, db.recipes);

  Future<List<Recipe>> byMethod(String methodId) =>
      (db.select(db.recipes)
            ..where((t) => t.methodId.equals(methodId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  /// Template by seed code, including soft-deleted ones.
  Future<Recipe?> byCode(String code) => (db.select(
    db.recipes,
  )..where((t) => t.code.equals(code))).getSingleOrNull();
}

class VenuesRepository extends SyncableRepository<$VenuesTable, Venue> {
  VenuesRepository(AppDatabase db) : super(db, db.venues);
}

class SuggestionsRepository
    extends SyncableRepository<$SuggestionsTable, Suggestion> {
  SuggestionsRepository(AppDatabase db) : super(db, db.suggestions);

  Future<List<Suggestion>> byBagAndMethod(String bagId, String methodId) =>
      (db.select(db.suggestions)
            ..where(
              (t) =>
                  t.bagId.equals(bagId) &
                  t.methodId.equals(methodId) &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();
}
