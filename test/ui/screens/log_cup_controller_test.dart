import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:dial/ui/screens/log/log_cup_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late Bag bag;
  late Cup first;
  late StockRepository stock;
  late CupsRepository cups;
  final now = DateTime(2026, 12, 2, 9);

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    stock = getIt<StockRepository>();
    cups = getIt<CupsRepository>();
    final r = await getIt<RoastersRepository>().create(name: 'R');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
    );
    bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    first = await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 12, 1, 8),
        variables: parseVariables(jsonDecode(v60.variablesJson) as List),
        values: const {
          'dose_g': 16.0,
          'water_g': 260.0,
          'grind_setting': 90,
          'total_time_s': 200,
        },
        tasting: const Tasting(
          grade: 4.5,
          flags: {CupFlag.bitter},
          flavours: {'cocoa'},
        ),
      ),
    );
  });
  tearDown(() => getIt.reset());

  test('duplicate copies the recipe but not the tasting', () async {
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: false);
    expect(c.step.value, 2);
    expect(c.values.value['dose_g'], 16.0);
    expect(c.values.value['grind_setting'], 90);
    expect(c.tasting.value.isEmpty, isTrue);

    final again = (await c.save())!;
    expect(again.id, isNot(first.id));
    expect(again.brewedAt, now);
    expect(again.doseG, 16);
    expect(again.grade, isNull);
    expect(again.flags, 0);
    expect(again.startKind, StartKind.last);
    expect(again.startRefId, first.id);
    expect(await cups.flavours(again.id), isEmpty);
    expect(await stock.remainingG(bag.id), 250 - 32);
    c.dispose();
  });

  test('edit keeps the tasting and the date, re-books the dose', () async {
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: true);
    expect(c.tasting.value.grade, 4.5);
    expect(c.tasting.value.flavours, {'cocoa'});
    c.setValue('dose_g', 18.0);
    final edited = (await c.save())!;
    expect(edited.id, first.id);
    expect(edited.brewedAt, first.brewedAt);
    expect(edited.grade, 4.5);
    expect(await cups.flavours(first.id), {'cocoa'});
    expect(await stock.remainingG(bag.id), 232);
    expect(await cups.all(), hasLength(1));
    c.dispose();
  });

  test('a finished bag stays editable', () async {
    await getIt<BagsRepository>().finish(bag.id);
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: true);
    expect(c.selectedBag?.bag.id, bag.id);
    c.dispose();
  });

  test('journal entries carry bean, roaster, method and flavours', () async {
    final entries = await cups.watchEntries().first;
    final e = entries.single;
    expect(e.bean!.name, 'Kenya');
    expect(e.roaster!.name, 'R');
    expect(e.method!.code, 'v60');
    expect(e.flavours, {'cocoa'});

    await cups.setExcluded(first.id, excluded: true);
    expect((await cups.watchEntry(first.id).first)!.cup.excluded, isTrue);
    await getIt<CupLogService>().delete(first.id);
    expect(await cups.watchEntry(first.id).first, isNull);
  });
}
