import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'stock_repository.dart';
import 'syncable_repository.dart';

class BagsRepository extends SyncableRepository<$BagsTable, Bag> {
  BagsRepository(AppDatabase db, this._stock) : super(db, db.bags);

  final StockRepository _stock;

  /// Creates a sealed bag and its `initial` ledger entry in one transaction.
  Future<Bag> create({
    required String beanId,
    required DateTime roastDate,
    required int initialWeightG,
    String? parentBagId,
  }) => db.transaction(() async {
    final bag = await insert(
      BagsCompanion.insert(
        beanId: beanId,
        roastDate: roastDate,
        initialWeightG: initialWeightG,
        parentBagId: Value(parentBagId),
      ),
    );
    await _stock.record(
      bagId: bag.id,
      deltaG: initialWeightG.toDouble(),
      reason: StockReason.initial,
    );
    return bag;
  });

  /// Marks a sealed bag open (first cup, or "open now"). No-op otherwise.
  Future<bool> openIfSealed(String bagId, {DateTime? at}) async {
    final now = DateTime.now();
    final count =
        await (db.update(db.bags)..where(
              (t) =>
                  t.id.equals(bagId) &
                  t.deletedAt.isNull() &
                  t.status.equalsValue(BagStatus.sealed),
            ))
            .write(
              BagsCompanion(
                status: const Value(BagStatus.open),
                openedAt: Value(at ?? now),
                updatedAt: Value(now),
              ),
            );
    return count > 0;
  }

  /// Marks a bag finished; it stays searchable with its cups.
  Future<void> finish(String bagId, {DateTime? at}) => update(
    bagId,
    BagsCompanion(
      status: const Value(BagStatus.finished),
      finishedAt: Value(at ?? DateTime.now()),
    ),
  );

  /// "Weigh bag": records the correction that makes stock equal
  /// [weighedG]. Returns the delta (0 when already right).
  Future<double> correctTo(String bagId, double weighedG) =>
      db.transaction(() async {
        final remaining = await _stock.remainingG(bagId);
        final delta = ((weighedG - remaining) * 10).roundToDouble() / 10;
        if (delta != 0) {
          await _stock.record(
            bagId: bagId,
            deltaG: delta,
            reason: StockReason.correction,
          );
        }
        return delta;
      });

  /// Doses of the bag's latest cups, newest first.
  Future<List<double>> recentDoses(String bagId, {int limit = 5}) async {
    final rows =
        await (db.select(db.cups)
              ..where(
                (t) =>
                    t.bagId.equals(bagId) &
                    t.deletedAt.isNull() &
                    t.doseG.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.brewedAt)])
              ..limit(limit))
            .get();
    return [for (final c in rows) c.doseG!];
  }

  /// Live bags of a bean with their remaining stock, newest roast first.
  Stream<List<(Bag, double)>> watchWithStock(String beanId) {
    final remaining = db.stockMovements.deltaG.sum();
    final query =
        db.select(db.bags).join([
            leftOuterJoin(
              db.stockMovements,
              db.stockMovements.bagId.equalsExp(db.bags.id) &
                  db.stockMovements.deletedAt.isNull(),
              useColumns: false,
            ),
          ])
          ..addColumns([remaining])
          ..where(db.bags.beanId.equals(beanId) & db.bags.deletedAt.isNull())
          ..groupBy([db.bags.id])
          ..orderBy([OrderingTerm.desc(db.bags.roastDate)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows) (r.readTable(db.bags), r.read(remaining) ?? 0),
      ],
    );
  }

  /// Bags you can brew from, with their bean and roaster: open bags first
  /// (most recently opened on top), then sealed ones, newest first.
  Future<List<(Bag, Bean, Roaster)>> forLogging() async {
    final rows =
        await (db.select(db.bags).join([
                innerJoin(db.beans, db.beans.id.equalsExp(db.bags.beanId)),
                innerJoin(
                  db.roasters,
                  db.roasters.id.equalsExp(db.beans.roasterId),
                ),
              ])
              ..where(
                db.bags.deletedAt.isNull() &
                    db.beans.deletedAt.isNull() &
                    db.bags.status.isIn([
                      BagStatus.open.code,
                      BagStatus.sealed.code,
                    ]),
              )
              ..orderBy([
                OrderingTerm.desc(db.bags.openedAt),
                OrderingTerm.desc(db.bags.id),
              ]))
            .get();
    return [
      for (final r in rows)
        (r.readTable(db.bags), r.readTable(db.beans), r.readTable(db.roasters)),
    ];
  }

  Future<List<Bag>> byBean(String beanId) =>
      (db.select(db.bags)
            ..where((t) => t.beanId.equals(beanId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.roastDate)]))
          .get();

  Stream<List<Bag>> watchByStatus(Set<BagStatus> statuses) =>
      (db.select(db.bags)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.status.isIn(statuses.map((s) => s.code)),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.roastDate)]))
          .watch();

  Future<List<FreezePeriod>> freezePeriods(String bagId) =>
      (db.select(db.freezePeriods)
            ..where((t) => t.bagId.equals(bagId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.frozenAt)]))
          .get();

  /// Opens a freeze period and marks the bag frozen.
  Future<void> freeze(String bagId, {DateTime? at}) => db.transaction(() async {
    await db
        .into(db.freezePeriods)
        .insert(
          FreezePeriodsCompanion.insert(
            bagId: bagId,
            frozenAt: at ?? DateTime.now(),
          ),
        );
    await update(bagId, const BagsCompanion(status: Value(BagStatus.frozen)));
  });

  /// Closes the open freeze period. The bag goes back to [status].
  Future<void> thaw(
    String bagId, {
    DateTime? at,
    BagStatus status = BagStatus.open,
  }) => db.transaction(() async {
    final now = DateTime.now();
    await (db.update(db.freezePeriods)..where(
          (t) =>
              t.bagId.equals(bagId) &
              t.thawedAt.isNull() &
              t.deletedAt.isNull(),
        ))
        .write(
          FreezePeriodsCompanion(
            thawedAt: Value(at ?? now),
            updatedAt: Value(now),
          ),
        );
    await update(bagId, BagsCompanion(status: Value(status)));
  });
}
