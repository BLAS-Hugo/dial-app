import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/beans/bean_draft.dart';
import 'roasters_repository.dart';
import 'syncable_repository.dart';

class BeansRepository extends SyncableRepository<$BeansTable, Bean> {
  BeansRepository(AppDatabase db) : super(db, db.beans);

  Future<List<Bean>> byRoaster(String roasterId) =>
      (db.select(db.beans)
            ..where((t) => t.roasterId.equals(roasterId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();

  /// Live beans with their roaster name, filtered, by roaster then name.
  /// Search matches bean name, roaster name, region and farm.
  Stream<List<BeanListItem>> watchList([
    BeanFilter filter = const BeanFilter(),
  ]) {
    final q = filter.query.trim().toLowerCase();
    final query =
        db.select(db.beans).join([
            innerJoin(
              db.roasters,
              db.roasters.id.equalsExp(db.beans.roasterId),
            ),
          ])
          ..where(db.beans.deletedAt.isNull())
          ..orderBy([
            OrderingTerm.asc(db.roasters.name.lower()),
            OrderingTerm.asc(db.beans.name.lower()),
          ]);
    if (q.isNotEmpty) {
      query.where(
        db.beans.name.lower().contains(q) |
            db.roasters.name.lower().contains(q) |
            db.beans.region.lower().contains(q) |
            db.beans.farm.lower().contains(q),
      );
    }
    if (filter.staplesOnly) query.where(db.beans.staple.equals(true));
    if (filter.decafOnly) query.where(db.beans.decaf.equals(true));
    if (filter.roastIntent case final intent?) {
      query.where(db.beans.roastIntent.equalsValue(intent));
    }
    return query.watch().asyncMap((rows) async {
      final ids = [for (final r in rows) r.readTable(db.beans).id];
      final countryRows = await (db.select(
        db.beanCountries,
      )..where((t) => t.beanId.isIn(ids))).get();
      final byBean = <String, Set<String>>{};
      for (final c in countryRows) {
        (byBean[c.beanId] ??= {}).add(c.code);
      }
      return [
        for (final r in rows)
          BeanListItem(
            r.readTable(db.beans),
            r.readTable(db.roasters).name,
            byBean[r.readTable(db.beans).id] ?? const {},
          ),
      ];
    });
  }

  /// Regions already typed on your beans, most used first, optionally only
  /// for beans from [country]. Feeds the learned region picklist.
  Future<List<String>> learnedRegions({String? country, String prefix = ''}) =>
      _learned(db.beans.region, country: country, prefix: prefix);

  /// Farms already typed on your beans, most used first.
  Future<List<String>> learnedFarms({String? country, String prefix = ''}) =>
      _learned(db.beans.farm, country: country, prefix: prefix);

  Future<List<String>> _learned(
    GeneratedColumn<String> column, {
    String? country,
    required String prefix,
  }) async {
    final uses = column.count();
    final query = db.selectOnly(db.beans)
      ..addColumns([column, uses])
      ..where(db.beans.deletedAt.isNull() & column.isNotNull())
      ..groupBy([column])
      ..orderBy([OrderingTerm.desc(uses), OrderingTerm.asc(column)]);
    if (prefix.trim().isNotEmpty) {
      query.where(column.lower().like('${prefix.trim().toLowerCase()}%'));
    }
    if (country != null) {
      query.where(
        existsQuery(
          db.select(db.beanCountries)..where(
            (t) => t.beanId.equalsExp(db.beans.id) & t.code.equals(country),
          ),
        ),
      );
    }
    return [for (final row in await query.get()) row.read(column)!];
  }

  /// Saves a bean from the form: creates the roaster if it is new, then
  /// the bean and its tags, in one transaction. Returns the bean id.
  Future<String> save(
    BeanDraft draft, {
    required RoastersRepository roasters,
    String? beanId,
  }) => db.transaction(() async {
    final roasterId = switch (draft.roaster!) {
      ExistingRoaster(:final id) => id,
      NewRoaster(:final name) => (await roasters.create(name: name)).id,
    };
    final row = draft.toCompanion(roasterId);
    final id = beanId ?? (await insert(row)).id;
    if (beanId != null) await update(beanId, row);
    await setTags(
      id,
      countries: draft.countries,
      varieties: draft.varieties,
      roasterNotes: draft.roasterNotes,
    );
    return id;
  });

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

/// A bean with its roaster's name, for lists and search.
class BeanListItem {
  const BeanListItem(this.bean, this.roasterName, this.countries);

  final Bean bean;
  final String roasterName;

  /// ISO codes, in no particular order.
  final Set<String> countries;
}

/// Filters for the beans list. All conditions must match.
class BeanFilter {
  const BeanFilter({
    this.query = '',
    this.staplesOnly = false,
    this.decafOnly = false,
    this.roastIntent,
  });

  final String query;
  final bool staplesOnly;
  final bool decafOnly;
  final RoastIntent? roastIntent;

  bool get isEmpty =>
      query.trim().isEmpty && !staplesOnly && !decafOnly && roastIntent == null;
}
