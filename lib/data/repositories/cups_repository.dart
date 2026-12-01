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
