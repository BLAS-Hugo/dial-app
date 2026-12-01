import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';

/// Basic CRUD for a [Syncable] table: reads hide soft-deleted rows, writes
/// keep `updatedAt` current, deletes are soft.
///
/// Inserts rely on the column defaults for `id`, `createdAt` and
/// `updatedAt`, so callers only pass domain fields.
class SyncableRepository<T extends Syncable, D extends DataClass> {
  SyncableRepository(this.db, this.table);

  final AppDatabase db;
  final TableInfo<T, D> table;

  SimpleSelectStatement<T, D> _live() =>
      db.select(table)..where((t) => t.deletedAt.isNull());

  /// Inserts [row] and returns it as stored (with generated id and dates).
  /// `createdAt` and `updatedAt` share one instant unless [row] sets them.
  Future<D> insert(Insertable<D> row) {
    final now = DateTime.now();
    return db
        .into(table)
        .insertReturning(
          _Stamped(row, {
            'created_at': now,
            'updated_at': now,
          }, overrideInner: false),
        );
  }

  /// Live row by id, or null when missing or soft-deleted.
  Future<D?> byId(String id) =>
      (_live()..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<D?> watchById(String id) =>
      (_live()..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Every live row, oldest first (UUID v7 ids sort by creation).
  Future<List<D>> all() =>
      (_live()..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Stream<List<D>> watchAll() =>
      (_live()..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  /// Writes the present fields of [changes] and bumps `updatedAt`.
  /// Returns false when the row is missing or soft-deleted.
  Future<bool> update(String id, Insertable<D> changes) async {
    final count =
        await (db.update(table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(_Stamped(changes, {'updated_at': DateTime.now()}));
    return count > 0;
  }

  /// Soft delete: the row stays for sync and history but disappears from
  /// every read of this repository.
  Future<bool> softDelete(String id) async {
    final now = DateTime.now();
    final count =
        await (db.update(table)
              ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
            .write(_Stamped<D>(null, {'deleted_at': now, 'updated_at': now}));
    return count > 0;
  }
}

/// Adds timestamp columns to an update without knowing the companion type.
class _Stamped<D> implements Insertable<D> {
  _Stamped(this.inner, this.stamps, {this.overrideInner = true});

  final Insertable<D>? inner;
  final Map<String, DateTime> stamps;

  /// When false, the stamps only fill columns [inner] leaves absent.
  final bool overrideInner;

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final own = {
      for (final e in stamps.entries) e.key: Variable<DateTime>(e.value),
    };
    final theirs = inner?.toColumns(nullToAbsent) ?? const {};
    return overrideInner ? {...theirs, ...own} : {...own, ...theirs};
  }
}
