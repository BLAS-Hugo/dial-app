import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

/// The stock ledger. Remaining grams are always derived from it, never
/// stored.
class StockRepository
    extends SyncableRepository<$StockMovementsTable, StockMovement> {
  StockRepository(AppDatabase db) : super(db, db.stockMovements);

  Future<StockMovement> record({
    required String bagId,
    required double deltaG,
    required StockReason reason,
    String? cupId,
  }) => insert(
    StockMovementsCompanion.insert(
      bagId: bagId,
      deltaG: deltaG,
      reason: reason,
      cupId: Value(cupId),
    ),
  );

  Selectable<double> _remaining(String bagId) {
    final sum = db.stockMovements.deltaG.sum();
    return (db.selectOnly(db.stockMovements)
          ..addColumns([sum])
          ..where(
            db.stockMovements.bagId.equals(bagId) &
                db.stockMovements.deletedAt.isNull(),
          ))
        .map((row) => row.read(sum) ?? 0);
  }

  /// Sum of the bag's live movements, in grams.
  Future<double> remainingG(String bagId) => _remaining(bagId).getSingle();

  Stream<double> watchRemainingG(String bagId) =>
      _remaining(bagId).watchSingle();

  Future<List<StockMovement>> byBag(String bagId) =>
      (db.select(db.stockMovements)
            ..where((t) => t.bagId.equals(bagId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  /// Soft-deletes the movements a cup caused, so deleting a cup puts its
  /// dose back in the bag.
  Future<int> softDeleteForCup(String cupId) {
    final now = DateTime.now();
    return (db.update(
      db.stockMovements,
    )..where((t) => t.cupId.equals(cupId) & t.deletedAt.isNull())).write(
      StockMovementsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
