import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:drift/drift.dart' show Value;

/// A small journal for the Insights tab, counted by hand:
///
/// - Belleville Kenya (washed, light, KE, SL28) on V60: 3 graded cups,
///   4, 4.5 at grind 100 and 5 at grind 96, 15 g each, November.
/// - Café Lomi Ethiopia (natural, very light, ET) on espresso: 3 and 3.5,
///   18 g each, October; one 18 g cup left out.
/// - A café cup graded 4.5, November.
///
/// Totals: 6 cups (5 home, 1 café), 81 g, 2 beans, 2 roasters, mean
/// 24.5 / 6. Roasters ranked: Belleville 4.5 (Lomi has 2 graded cups).
/// Brew again: Kenya on V60, 4.25 over 2 cups, then Ethiopia on
/// espresso, 3.25 over 2 cups.
Future<void> seedInsightsJournal({
  DateTime? november,
  DateTime? october,
}) async {
  final nov = november ?? DateTime(2026, 11, 10, 8);
  final oct = october ?? DateTime(2026, 10, 3, 8);
  final roasters = getIt<RoastersRepository>();
  final beans = getIt<BeansRepository>();
  final bags = getIt<BagsRepository>();
  final cups = getIt<CupsRepository>();
  final methods = getIt<MethodsRepository>();
  final v60 = (await methods.byCode('v60'))!;
  final espresso = (await methods.byCode('espresso'))!;

  Future<Bag> bagOf(String roaster, String name, BeansCompanion extra) async {
    final r = await roasters.create(name: roaster);
    final bean = await beans.insert(
      extra.copyWith(roasterId: Value(r.id), name: Value(name)),
    );
    return bags.create(
      beanId: bean.id,
      roastDate: DateTime(2026, 9, 1),
      initialWeightG: 250,
    );
  }

  final kenya = await bagOf(
    'Belleville',
    'Kenya',
    const BeansCompanion(process: Value('washed'), roastStep: Value(2)),
  );
  await beans.setTags(kenya.beanId, countries: {'KE'}, varieties: {'sl28'});
  final ethiopia = await bagOf(
    'Café Lomi',
    'Ethiopia',
    const BeansCompanion(process: Value('natural'), roastStep: Value(1)),
  );
  await beans.setTags(ethiopia.beanId, countries: {'ET'});

  var minute = 0;
  Future<void> home(
    Bag bag,
    MethodDefinition m,
    double dose,
    double? grade, {
    int grind = 100,
    DateTime? at,
    bool excluded = false,
  }) => cups.insert(
    CupsCompanion.insert(
      kind: CupKind.home,
      bagId: Value(bag.id),
      methodId: Value(m.id),
      brewedAt: (at ?? nov).add(Duration(minutes: minute++)),
      doseG: Value(dose),
      grindSetting: Value(grind),
      grade: Value(grade),
      excluded: Value(excluded),
    ),
  );

  await home(kenya, v60, 15, 4);
  await home(kenya, v60, 15, 4.5);
  await home(kenya, v60, 15, 5, grind: 96);
  await home(ethiopia, espresso, 18, 3, at: oct);
  await home(ethiopia, espresso, 18, 3.5, at: oct);
  await home(ethiopia, espresso, 18, 1, at: oct, excluded: true);
  await cups.insert(
    CupsCompanion.insert(
      kind: CupKind.cafe,
      brewedAt: nov.add(const Duration(hours: 3)),
      grade: const Value(4.5),
    ),
  );
}
