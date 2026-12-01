import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

class CupsRepository extends SyncableRepository<$CupsTable, Cup> {
  CupsRepository(AppDatabase db) : super(db, db.cups);

  /// Live cups, newest first.
  Stream<List<Cup>> watchJournal() =>
      (db.select(db.cups)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)]))
          .watch();

  Future<List<Cup>> byBag(String bagId) =>
      (db.select(db.cups)
            ..where((t) => t.bagId.equals(bagId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)]))
          .get();

  /// Most recent live cup of [bagId] brewed with [methodId].
  Future<Cup?> lastFor({required String bagId, required String methodId}) =>
      (db.select(db.cups)
            ..where(
              (t) =>
                  t.bagId.equals(bagId) &
                  t.methodId.equals(methodId) &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)])
            ..limit(1))
          .getSingleOrNull();

  /// Most recent live cup brewed with [methodId], any bag.
  Future<Cup?> lastForMethod(String methodId) =>
      (db.select(db.cups)
            ..where((t) => t.methodId.equals(methodId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<Set<String>> flavours(String cupId) async => {
    for (final r in await (db.select(
      db.cupFlavours,
    )..where((t) => t.cupId.equals(cupId))).get())
      r.flavour,
  };

  /// Flavours tasted most often in the last [cups] cups, most used first.
  Future<List<String>> recentFlavours({int cups = 20, int limit = 8}) async {
    final recent =
        await (db.selectOnly(db.cups)
              ..addColumns([db.cups.id])
              ..where(db.cups.deletedAt.isNull())
              ..orderBy([OrderingTerm.desc(db.cups.brewedAt)])
              ..limit(cups))
            .map((r) => r.read(db.cups.id)!)
            .get();
    if (recent.isEmpty) return const [];
    final count = db.cupFlavours.flavour.count();
    final rows =
        await (db.selectOnly(db.cupFlavours)
              ..addColumns([db.cupFlavours.flavour, count])
              ..where(db.cupFlavours.cupId.isIn(recent))
              ..groupBy([db.cupFlavours.flavour])
              ..orderBy([
                OrderingTerm.desc(count),
                OrderingTerm.asc(db.cupFlavours.flavour),
              ])
              ..limit(limit))
            .get();
    return [for (final r in rows) r.read(db.cupFlavours.flavour)!];
  }

  /// Replaces the cup's flavours and bumps its `updatedAt`.
  Future<void> setFlavours(String cupId, Set<String> flavours) =>
      db.transaction(() async {
        await (db.delete(
          db.cupFlavours,
        )..where((t) => t.cupId.equals(cupId))).go();
        await db.batch(
          (b) => b.insertAll(db.cupFlavours, [
            for (final f in flavours)
              CupFlavoursCompanion.insert(cupId: cupId, flavour: f),
          ]),
        );
        await update(cupId, const CupsCompanion());
      });
}
