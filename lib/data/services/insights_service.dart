import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/insights/insights.dart';

/// Reads every cup with its bean's facts for the Insights tab.
class InsightsService {
  InsightsService(this.db);

  final AppDatabase db;

  /// Live cups with bean, roaster, process, roast step, countries and
  /// varieties. A home cup's bean comes from its bag.
  Future<List<InsightCup>> cups() async {
    final beanId = coalesce([db.bags.beanId, db.cups.beanId]);
    final rows = await (db.select(db.cups).join([
      leftOuterJoin(db.bags, db.bags.id.equalsExp(db.cups.bagId)),
      leftOuterJoin(db.beans, db.beans.id.equalsExp(beanId)),
    ])..where(db.cups.deletedAt.isNull())).get();
    Map<String, Set<String>> codes(List<(String, String)> pairs) {
      final out = <String, Set<String>>{};
      for (final (bean, code) in pairs) {
        (out[bean] ??= {}).add(code);
      }
      return out;
    }

    final countries = codes([
      for (final r in await db.select(db.beanCountries).get())
        (r.beanId, r.code),
    ]);
    final varieties = codes([
      for (final r in await db.select(db.beanVarieties).get())
        (r.beanId, r.code),
    ]);
    return [
      for (final r in rows)
        if (r.readTableOrNull(db.beans) case final bean)
          InsightCup(
            r.readTable(db.cups),
            beanId: bean?.id,
            roasterId: bean?.roasterId,
            process: bean?.process,
            roastStep: bean?.roastStep,
            countries: countries[bean?.id] ?? const {},
            varieties: varieties[bean?.id] ?? const {},
          ),
    ];
  }

  Future<Insights> load({DateTime? now}) async =>
      computeInsights(await cups(), now: now ?? DateTime.now());

  /// The stats with the names the screen shows.
  Future<InsightsView> view({DateTime? now}) async {
    Map<String, T> byId<T>(List<T> rows, String Function(T) id) => {
      for (final r in rows) id(r): r,
    };
    return InsightsView(
      insights: await load(now: now),
      roasters: byId(await db.select(db.roasters).get(), (r) => r.id),
      beans: byId(await db.select(db.beans).get(), (b) => b.id),
      methods: byId(await db.select(db.methodDefinitions).get(), (m) => m.id),
      gear: byId(await db.select(db.gear).get(), (g) => g.id),
    );
  }

  /// Recomputed whenever a cup, bag, bean or roaster changes.
  Stream<InsightsView> watch({DateTime Function()? clock}) => db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          db.cups,
          db.bags,
          db.beans,
          db.roasters,
          db.beanCountries,
          db.beanVarieties,
        ]),
      )
      .asyncMap((_) => view(now: clock?.call()))
      .transform(_startWith(() => view(now: clock?.call())));
}

/// [Insights] and the rows its ids point to.
class InsightsView {
  const InsightsView({
    required this.insights,
    required this.roasters,
    required this.beans,
    required this.methods,
    required this.gear,
  });

  final Insights insights;
  final Map<String, Roaster> roasters;
  final Map<String, Bean> beans;
  final Map<String, MethodDefinition> methods;
  final Map<String, GearItem> gear;
}

StreamTransformer<T, T> _startWith<T>(Future<T> Function() first) =>
    StreamTransformer.fromBind((stream) async* {
      yield await first();
      yield* stream;
    });
