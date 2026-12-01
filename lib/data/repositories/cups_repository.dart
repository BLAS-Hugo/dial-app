import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

/// A cup with what the journal shows next to it.
class JournalEntry {
  const JournalEntry({
    required this.cup,
    this.bag,
    this.bean,
    this.roaster,
    this.venue,
    this.method,
    this.flavours = const {},
  });

  final Cup cup;
  final Bag? bag;
  final Bean? bean;
  final Roaster? roaster;
  final Venue? venue;
  final MethodDefinition? method;
  final Set<String> flavours;
}

class CupsRepository extends SyncableRepository<$CupsTable, Cup> {
  CupsRepository(AppDatabase db) : super(db, db.cups);

  /// Live cups, newest first.
  Stream<List<Cup>> watchJournal() =>
      (db.select(db.cups)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)]))
          .watch();

  JoinedSelectStatement<HasResultSet, dynamic> _entries() {
    final beanId = coalesce([db.bags.beanId, db.cups.beanId]);
    return db.select(db.cups).join([
      leftOuterJoin(db.bags, db.bags.id.equalsExp(db.cups.bagId)),
      leftOuterJoin(db.beans, db.beans.id.equalsExp(beanId)),
      leftOuterJoin(db.roasters, db.roasters.id.equalsExp(db.beans.roasterId)),
      leftOuterJoin(db.venues, db.venues.id.equalsExp(db.cups.venueId)),
      leftOuterJoin(
        db.methodDefinitions,
        db.methodDefinitions.id.equalsExp(db.cups.methodId),
      ),
    ])..where(db.cups.deletedAt.isNull());
  }

  Future<List<JournalEntry>> _withFlavours(List<TypedResult> rows) async {
    final ids = [for (final r in rows) r.readTable(db.cups).id];
    final tags = ids.isEmpty
        ? const <CupFlavour>[]
        : await (db.select(
            db.cupFlavours,
          )..where((t) => t.cupId.isIn(ids))).get();
    final byCup = <String, Set<String>>{};
    for (final t in tags) {
      (byCup[t.cupId] ??= {}).add(t.flavour);
    }
    return [
      for (final r in rows)
        JournalEntry(
          cup: r.readTable(db.cups),
          bag: r.readTableOrNull(db.bags),
          bean: r.readTableOrNull(db.beans),
          roaster: r.readTableOrNull(db.roasters),
          venue: r.readTableOrNull(db.venues),
          method: r.readTableOrNull(db.methodDefinitions),
          flavours: byCup[r.readTable(db.cups).id] ?? const {},
        ),
    ];
  }

  /// The journal: live cups newest first, with bean, roaster, venue,
  /// method and flavours.
  Stream<List<JournalEntry>> watchEntries() =>
      (_entries()..orderBy([OrderingTerm.desc(db.cups.brewedAt)]))
          .watch()
          .asyncMap(_withFlavours);

  /// One journal entry; null once the cup is deleted.
  Stream<JournalEntry?> watchEntry(String cupId) =>
      (_entries()..where(db.cups.id.equals(cupId))).watch().asyncMap(
        (rows) async => rows.isEmpty ? null : (await _withFlavours(rows)).first,
      );

  /// Leaves the cup out of suggestions and stats, or brings it back.
  Future<bool> setExcluded(String cupId, {required bool excluded}) =>
      update(cupId, CupsCompanion(excluded: Value(excluded)));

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

  /// Live cups of [bagId] brewed with [methodId], oldest first, up to
  /// [until] when given.
  Future<List<Cup>> forBagAndMethod({
    required String bagId,
    required String methodId,
    DateTime? until,
  }) =>
      (db.select(db.cups)
            ..where(
              (t) =>
                  t.bagId.equals(bagId) &
                  t.methodId.equals(methodId) &
                  t.deletedAt.isNull() &
                  (until == null
                      ? const Constant(true)
                      : t.brewedAt.isSmallerOrEqualValue(until)),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.brewedAt),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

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
