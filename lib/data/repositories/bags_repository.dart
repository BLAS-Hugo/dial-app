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
