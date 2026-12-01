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
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late CupLogService log;
  late StockRepository stock;
  late Bag bag;
  late Bag otherBag;
  late MethodDefinition v60;
  late List<VariableDef> vars;

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    log = getIt<CupLogService>();
    stock = getIt<StockRepository>();
    final roaster = await getIt<RoastersRepository>().create(name: 'R');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'B'),
    );
    final bags = getIt<BagsRepository>();
    bag = await bags.create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    otherBag = await bags.create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 21),
      initialWeightG: 250,
    );
    v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    vars = parseVariables(jsonDecode(v60.variablesJson) as List);
  });
  tearDown(() => getIt.reset());

  CupDraft v60Cup({
    double dose = 15,
    String? bagId,
    Map<String, Object?>? extra,
    Tasting tasting = const Tasting(),
  }) => CupDraft(
    tasting: tasting,
    kind: CupKind.home,
    bagId: bagId ?? bag.id,
    methodId: v60.id,
    brewedAt: DateTime(2026, 12, 1, 8),
    startKind: StartKind.blank,
    variables: vars,
    values: {
      'dose_g': dose,
      'water_g': 250.0,
      'grind_setting': 100,
      'total_time_s': 180,
      'bloom_time_s': 40,
      'agitation': 'swirl',
      ...?extra,
    },
  );

  test('saving a home cup deducts the dose and opens the bag', () async {
    final cup = await log.log(v60Cup());
    expect(await stock.remainingG(bag.id), 235);
    expect(
      (await getIt<BagsRepository>().byId(bag.id))!.status,
      BagStatus.open,
    );
    expect(cup.doseG, 15);
    expect(cup.waterOrYieldG, 250);
    expect(cup.grindSetting, 100);
    expect(cup.totalTimeS, 180);
    expect(jsonDecode(cup.valuesJson!), {
      'bloom_time_s': 40,
      'agitation': 'swirl',
    });
  });

  test('editing re-books the stock, deleting restores it', () async {
    final cup = await log.log(v60Cup());
    await log.edit(cup.id, v60Cup(dose: 18));
    expect(await stock.remainingG(bag.id), 232);

    await log.edit(cup.id, v60Cup(dose: 18, bagId: otherBag.id));
    expect(await stock.remainingG(bag.id), 250);
    expect(await stock.remainingG(otherBag.id), 232);

    await log.delete(cup.id);
    expect(await stock.remainingG(otherBag.id), 250);
    expect(await getIt<CupsRepository>().byId(cup.id), isNull);
  });

  test('an edit clears values the user removed', () async {
    final cup = await log.log(v60Cup(extra: {'temp_c': 94.0}));
    expect(cup.tempC, 94);
    final edited = await log.edit(cup.id, v60Cup());
    expect(edited.tempC, isNull);
  });

  test('café cups never touch stock', () async {
    final venue = await getIt<VenuesRepository>().findOrCreate('Café Kitsuné');
    await log.log(
      CupDraft(
        kind: CupKind.cafe,
        venueId: venue.id,
        brewedAt: DateTime(2026, 12, 1),
        values: const {'drink_type': 'flat_white'},
        variables: parseVariables(
          getIt<SeedCatalog>().methods
              .firstWhere((m) => m.code == 'cafe')
              .variables,
        ),
      ),
    );
    expect(await stock.byBag(bag.id), hasLength(1));
    expect(await stock.remainingG(bag.id), 250);
    final cups = await getIt<CupsRepository>().all();
    expect(cups.single.drinkType, 'flat_white');
    expect(
      (await getIt<VenuesRepository>().findOrCreate(' café kitsuné ')).id,
      venue.id,
    );
  });

  test('last cups by bag and method', () async {
    final cupsRepo = getIt<CupsRepository>();
    await log.log(v60Cup());
    final later = await log.log(
      CupDraft(
        kind: CupKind.home,
        bagId: otherBag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 12, 2),
        variables: vars,
        values: const {'dose_g': 16.0},
      ),
    );
    expect(
      (await cupsRepo.lastFor(bagId: bag.id, methodId: v60.id))!.doseG,
      15,
    );
    expect((await cupsRepo.lastForMethod(v60.id))!.id, later.id);
  });

  test('methods for logging skip café; default recipe is the first', () async {
    final catalog = getIt<SeedCatalog>();
    final methods = await getIt<MethodsRepository>().forLogging(
      seedOrder: [for (final m in catalog.methods) m.code],
    );
    expect(methods.map((m) => m.code), ['v60', 'switch', 'espresso']);
    final recipe = await getIt<RecipesRepository>().defaultFor(
      v60.id,
      seedOrder: [for (final r in catalog.recipes) r.code],
    );
    expect(recipe!.code, 'v60_double_bloom_single_pour');
  });

  test('tasting, flags and flavours are saved and replaced on edit', () async {
    final cupsRepo = getIt<CupsRepository>();
    final cup = await log.log(
      v60Cup(
        tasting: const Tasting(
          grade: 4.25,
          flags: {CupFlag.sour},
          flavours: {'blueberry', 'jasmine', 'cocoa'},
        ).withAttribute('acidity', 4),
      ),
    );
    expect(cup.grade, 4.25);
    expect(cup.flags, CupFlag.sour.bit);
    expect(cup.acidity, 4);
    expect(cup.sweetness, isNull);
    expect(await cupsRepo.flavours(cup.id), {'blueberry', 'jasmine', 'cocoa'});

    final edited = await log.edit(
      cup.id,
      v60Cup(tasting: const Tasting(flavours: {'cocoa'})),
    );
    expect(edited.grade, isNull);
    expect(edited.acidity, isNull);
    expect(await cupsRepo.flavours(cup.id), {'cocoa'});
  });

  test('recent flavours: most used first', () async {
    await log.log(v60Cup(tasting: const Tasting(flavours: {'cocoa', 'plum'})));
    await log.log(v60Cup(tasting: const Tasting(flavours: {'cocoa'})));
    expect(await getIt<CupsRepository>().recentFlavours(), ['cocoa', 'plum']);
  });
}
