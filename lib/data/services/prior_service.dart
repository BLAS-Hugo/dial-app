import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/beans/similarity.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../domain/cups/start_points.dart';

/// Grade a past cup needs to stand for its bean when the bean has no
/// best recipe yet.
const priorMinGrade = 3.5;

/// Starting recipes for new bags, from the most similar past beans.
class PriorService {
  PriorService(this.db, this.catalog);

  final AppDatabase db;
  final SeedCatalog catalog;

  /// Facts of every live bean, by id.
  Future<Map<String, BeanFacts>> beanFacts() async {
    final beans = await (db.select(
      db.beans,
    )..where((t) => t.deletedAt.isNull())).get();
    Map<String, Set<String>> tags(List<(String, String)> pairs) {
      final out = <String, Set<String>>{};
      for (final (bean, code) in pairs) {
        (out[bean] ??= {}).add(code);
      }
      return out;
    }

    final countries = tags([
      for (final r in await db.select(db.beanCountries).get())
        (r.beanId, r.code),
    ]);
    final varieties = tags([
      for (final r in await db.select(db.beanVarieties).get())
        (r.beanId, r.code),
    ]);
    String? family(String? process) => process == null
        ? null
        : catalog.processes.where((p) => p.code == process).firstOrNull?.group;
    return {
      for (final b in beans)
        b.id: BeanFacts(
          id: b.id,
          roasterId: b.roasterId,
          process: b.process,
          processFamily: family(b.process),
          roastStep: b.roastStep,
          countries: countries[b.id] ?? const {},
          varieties: varieties[b.id] ?? const {},
          decaf: b.decaf,
        ),
    };
  }

  /// Each past bean's reference cup on [methodId]: its best recipe, else
  /// its best graded cup from [priorMinGrade] up. Cups of [exceptBagId]
  /// are left out.
  Future<Map<String, Cup>> referenceCups(
    String methodId, {
    String? exceptBagId,
  }) async {
    final rows =
        await (db.select(db.cups).join([
              innerJoin(db.bags, db.bags.id.equalsExp(db.cups.bagId)),
            ])..where(
              db.cups.methodId.equals(methodId) &
                  db.cups.deletedAt.isNull() &
                  db.cups.excluded.equals(false) &
                  db.cups.kind.equalsValue(CupKind.home),
            ))
            .get();
    final byBean = <String, List<Cup>>{};
    for (final r in rows) {
      final bag = r.readTable(db.bags);
      if (bag.id == exceptBagId) continue;
      (byBean[bag.beanId] ??= []).add(r.readTable(db.cups));
    }
    final out = <String, Cup>{};
    for (final MapEntry(key: bean, value: cups) in byBean.entries) {
      if (bestRecipe(cups) case final best?) {
        out[bean] = best.cup;
        continue;
      }
      final graded =
          [
            for (final c in cups)
              if ((c.grade ?? 0) >= priorMinGrade) c,
          ]..sort((a, b) {
            final g = b.grade!.compareTo(a.grade!);
            return g != 0 ? g : b.brewedAt.compareTo(a.brewedAt);
          });
      if (graded.isNotEmpty) out[bean] = graded.first;
    }
    return out;
  }

  /// A starting recipe for [bag] on [methodId], or null when the bag
  /// already has cups on it or no past bean is similar enough. Defaults
  /// are the method's usual start (its recipe), which the result is
  /// shrunk towards.
  Future<PriorRecipe?> startFor(
    Bag bag,
    String methodId, {
    double? defaultDoseG,
    double? defaultOutG,
    int? defaultGrind,
    double? defaultTempC,
    String? grinderId,
  }) async {
    final own =
        await (db.select(db.cups)
              ..where(
                (t) =>
                    t.bagId.equals(bag.id) &
                    t.methodId.equals(methodId) &
                    t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    if (own.isNotEmpty) return null;
    final facts = await beanFacts();
    final me = facts[bag.beanId];
    if (me == null) return null;
    final refs = [
      for (final MapEntry(key: beanId, value: cup) in (await referenceCups(
        methodId,
        exceptBagId: bag.id,
      )).entries)
        if (facts[beanId] case final other?)
          PriorRef(
            beanId: beanId,
            cupId: cup.id,
            similarity: beanSimilarity(me, other),
            doseG: cup.doseG,
            outG: cup.waterOrYieldG,
            grinderId: cup.grinderId,
            grind: cup.grindSetting,
            tempC: cup.tempC,
          ),
    ];
    return priorRecipe(
      refs,
      defaultDoseG: defaultDoseG,
      defaultOutG: defaultOutG,
      defaultGrind: defaultGrind,
      defaultTempC: defaultTempC,
      grinderId: grinderId,
    );
  }
}
