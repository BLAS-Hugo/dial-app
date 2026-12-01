import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/data/services/last_dose_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late LastDoseService service;
  late BagsRepository bags;
  late Bean bean;

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    service = getIt<LastDoseService>();
    bags = getIt<BagsRepository>();
    final r = await getIt<RoastersRepository>().create(name: 'R');
    bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'B'),
    );
  });
  tearDown(() => getIt.reset());

  Future<Bag> bagWith(int grams) => bags.create(
    beanId: bean.id,
    roastDate: DateTime(2026, 11, 20),
    initialWeightG: grams,
  );

  Future<void> log(Bag bag, String method, Map<String, Object?> values) async {
    final m = (await getIt<MethodsRepository>().byCode(method))!;
    await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: m.id,
        brewedAt: DateTime(2026, 11, 25),
        values: values,
        variables: parseVariables(jsonDecode(m.variablesJson) as List),
      ),
    );
  }

  Future<Bag> reload(Bag b) async => (await bags.byId(b.id))!;

  test('38 g left after a 15 g V60 cup at 1:16: the 3 options', () async {
    var bag = await bagWith(53);
    await log(bag, 'v60', {'dose_g': 15.0, 'water_g': 240.0});
    bag = await reload(bag);
    final plan = (await service.planFor(bag))!;
    expect(plan.method.code, 'v60');
    expect(plan.remainingG, 38);
    expect(
      [for (final o in plan.options) (o.cups, o.doseG, o.waterG, o.leftoverG)],
      [(2, 19.0, 304.0, 0.0), (3, 12.7, 203.0, 0.0), (2, 15.0, 240.0, 8.0)],
    );
  });

  test('espresso: shots left and spare grams', () async {
    var bag = await bagWith(56);
    await log(bag, 'espresso', {'dose_g': 18.0, 'yield_g': 36.0, 'time_s': 28});
    bag = await reload(bag);
    final plan = (await service.planFor(bag))!;
    expect(plan.options.single.cups, 2);
    expect(plan.options.single.leftoverG, 2);
  });

  test('nothing for a full, sealed or never-brewed bag', () async {
    final sealed = await bagWith(30);
    expect(await service.planFor(sealed), isNull);
    var full = await bagWith(250);
    await log(full, 'v60', {'dose_g': 15.0, 'water_g': 240.0});
    full = await reload(full);
    expect(await service.planFor(full), isNull);
  });
}
