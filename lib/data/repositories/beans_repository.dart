import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import 'syncable_repository.dart';

class BeansRepository extends SyncableRepository<$BeansTable, Bean> {
  BeansRepository(AppDatabase db) : super(db, db.beans);

  Future<List<Bean>> byRoaster(String roasterId) =>
      (db.select(db.beans)
            ..where((t) => t.roasterId.equals(roasterId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  Future<Set<String>> countries(String beanId) async => {
    for (final r in await (db.select(
      db.beanCountries,
    )..where((t) => t.beanId.equals(beanId))).get())
      r.code,
  };

  Future<Set<String>> varieties(String beanId) async => {
    for (final r in await (db.select(
      db.beanVarieties,
    )..where((t) => t.beanId.equals(beanId))).get())
      r.code,
  };

  Future<Set<String>> roasterNotes(String beanId) async => {
    for (final r in await (db.select(
      db.beanRoasterNotes,
    )..where((t) => t.beanId.equals(beanId))).get())
      r.flavour,
  };

  /// Replaces the bean's countries, varieties and/or roaster notes. Only the
  /// sets that are passed change. Bumps the bean's `updatedAt`.
  Future<void> setTags(
    String beanId, {
    Set<String>? countries,
    Set<String>? varieties,
    Set<String>? roasterNotes,
  }) => db.transaction(() async {
    if (countries != null) {
      await (db.delete(
        db.beanCountries,
      )..where((t) => t.beanId.equals(beanId))).go();
      await db.batch(
        (b) => b.insertAll(db.beanCountries, [
          for (final c in countries)
            BeanCountriesCompanion.insert(beanId: beanId, code: c),
        ]),
      );
    }
    if (varieties != null) {
      await (db.delete(
        db.beanVarieties,
      )..where((t) => t.beanId.equals(beanId))).go();
      await db.batch(
        (b) => b.insertAll(db.beanVarieties, [
          for (final v in varieties)
            BeanVarietiesCompanion.insert(beanId: beanId, code: v),
        ]),
      );
    }
    if (roasterNotes != null) {
      await (db.delete(
        db.beanRoasterNotes,
      )..where((t) => t.beanId.equals(beanId))).go();
      await db.batch(
        (b) => b.insertAll(db.beanRoasterNotes, [
          for (final f in roasterNotes)
            BeanRoasterNotesCompanion.insert(beanId: beanId, flavour: f),
        ]),
      );
    }
    await update(beanId, const BeansCompanion());
  });
}
