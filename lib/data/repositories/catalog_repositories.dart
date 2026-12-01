import 'dart:convert';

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

  /// Methods offered when logging: built-ins in [seedOrder] (their codes
  /// as listed in `methods.json`), then custom ones oldest first. Café is
  /// logged separately, so it is left out.
  ///
  /// Ids alone can't give the order: UUID v7 is only ordered across
  /// milliseconds, and the seed importer inserts many rows in one.
  Future<List<MethodDefinition>> forLogging({
    List<String> seedOrder = const [],
  }) async {
    final rows =
        await (db.select(db.methodDefinitions)
              ..where(
                (t) =>
                    t.deletedAt.isNull() &
                    t.kind.equalsValue(MethodKind.cafe).not(),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    int rank(MethodDefinition m) {
      final i = m.code == null ? -1 : seedOrder.indexOf(m.code!);
      return i < 0 ? seedOrder.length : i;
    }

    return sortedByRank(rows, rank);
  }
}

/// Stable sort by [rank], keeping the incoming order on ties.
List<T> sortedByRank<T>(List<T> items, int Function(T) rank) {
  final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
  indexed.sort((a, b) {
    final r = rank(a.$2).compareTo(rank(b.$2));
    return r != 0 ? r : a.$1.compareTo(b.$1);
  });
  return [for (final (_, item) in indexed) item];
}

class RecipesRepository extends SyncableRepository<$RecipesTable, Recipe> {
  RecipesRepository(AppDatabase db) : super(db, db.recipes);

  Future<List<Recipe>> byMethod(String methodId) =>
      (db.select(db.recipes)
            ..where((t) => t.methodId.equals(methodId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  /// The method's default: its built-in template that comes first in
  /// [seedOrder] (recipe codes as listed in `recipes.json`).
  Future<Recipe?> defaultFor(
    String methodId, {
    List<String> seedOrder = const [],
  }) async {
    final rows =
        await (db.select(db.recipes)..where(
              (t) =>
                  t.methodId.equals(methodId) &
                  t.code.isNotNull() &
                  t.deletedAt.isNull(),
            ))
            .get();
    if (rows.isEmpty) return null;
    int rank(Recipe r) {
      final i = seedOrder.indexOf(r.code!);
      return i < 0 ? seedOrder.length : i;
    }

    return sortedByRank(rows, rank).first;
  }

  /// Template by seed code, including soft-deleted ones.
  Future<Recipe?> byCode(String code) => (db.select(
    db.recipes,
  )..where((t) => t.code.equals(code))).getSingleOrNull();
}

class VenuesRepository extends SyncableRepository<$VenuesTable, Venue> {
  VenuesRepository(AppDatabase db) : super(db, db.venues);

  /// Live venues, by name.
  Future<List<Venue>> byName() =>
      (db.select(db.venues)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  /// The venue called [name] (case-insensitive), created if new.
  Future<Venue> findOrCreate(String name) async {
    final trimmed = name.trim();
    final existing =
        await (db.select(db.venues)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.name.lower().equals(trimmed.toLowerCase()),
            ))
            .get();
    if (existing.isNotEmpty) return existing.first;
    return insert(VenuesCompanion.insert(name: trimmed));
  }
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

  /// The option picked after [afterCupId] and not brewed yet, if any.
  Future<Suggestion?> pendingAfter({
    required String bagId,
    required String methodId,
    required String afterCupId,
  }) async {
    final rows = await byBagAndMethod(bagId, methodId);
    for (final s in rows.reversed) {
      if (s.followedByCupId != null) continue;
      final payload = jsonDecode(s.payloadJson) as Map<String, dynamic>;
      if (payload['afterCupId'] == afterCupId) return s;
    }
    return null;
  }

  /// Marks [id] as followed by [cupId], with its outcome when known.
  Future<void> follow(String id, String cupId, SuggestionOutcome? outcome) =>
      (db.update(db.suggestions)..where((t) => t.id.equals(id))).write(
        SuggestionsCompanion(
          followedByCupId: Value(cupId),
          outcome: Value(outcome),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Frees the suggestions [cupId] followed (the cup was deleted or now
  /// starts elsewhere).
  Future<void> unfollowCup(String cupId) =>
      (db.update(
        db.suggestions,
      )..where((t) => t.followedByCupId.equals(cupId))).write(
        SuggestionsCompanion(
          followedByCupId: const Value(null),
          outcome: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// The MVP-b gate: followed suggestions with an outcome, and how many of
  /// them led to a better grade.
  Future<({int followed, int better})> gate() async {
    final rows =
        await (db.select(db.suggestions)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.followedByCupId.isNotNull() &
                  t.outcome.isNotNull(),
            ))
            .get();
    return (
      followed: rows.length,
      better: rows.where((s) => s.outcome == SuggestionOutcome.better).length,
    );
  }
}

extension SuggestionHitRates on SuggestionsRepository {
  /// What following each kind of option did, by its key (rule, variable,
  /// direction): followed suggestions with an outcome, and how many of
  /// them made the next cup better.
  Future<Map<String, ({int followed, int better})>> hitRates() async {
    final rows =
        await (db.select(db.suggestions)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.followedByCupId.isNotNull() &
                  t.outcome.isNotNull(),
            ))
            .get();
    final out = <String, ({int followed, int better})>{};
    for (final s in rows) {
      final p = jsonDecode(s.payloadJson) as Map<String, dynamic>;
      final key = '${s.ruleId}/${p['variable']}/${p['towards'] ?? ''}';
      final now = out[key] ?? (followed: 0, better: 0);
      out[key] = (
        followed: now.followed + 1,
        better: now.better + (s.outcome == SuggestionOutcome.better ? 1 : 0),
      );
    }
    return out;
  }
}

/// True once at least [minFollowed] suggestions were followed and more
/// than half of them made the next cup better.
bool gateMet(({int followed, int better}) g, {int minFollowed = 20}) =>
    g.followed >= minFollowed && g.better * 2 > g.followed;
