import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

class RoastersRepository extends SyncableRepository<$RoastersTable, Roaster> {
  RoastersRepository(AppDatabase db) : super(db, db.roasters);

  Future<Roaster> create({
    required String name,
    String? country,
    String? city,
  }) => insert(
    RoastersCompanion.insert(
      name: name.trim(),
      country: Value(country),
      city: Value(city),
    ),
  );

  /// Live roasters whose name contains [query] (case-insensitive), by name.
  Future<List<Roaster>> search(String query) {
    final q = db.select(db.roasters)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            t.name.lower().contains(query.trim().toLowerCase()),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);
    return q.get();
  }
}
