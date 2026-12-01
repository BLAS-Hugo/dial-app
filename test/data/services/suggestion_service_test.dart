import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/data/services/suggestion_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late SuggestionService service;
  late Bag bag;
  late MethodDefinition v60;
  late MethodDefinition espresso;
  late GearItem k6;

  Future<GearItem> addPreset(String code) {
    final catalog = getIt<SeedCatalog>();
    return getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == code),
        french: false,
      ).toCompanion(),
    );
  }

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    service = getIt<SuggestionService>();
    final roaster = await getIt<RoastersRepository>().create(name: 'R');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'B'),
    );
    bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 1),
      initialWeightG: 250,
    );
    v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    espresso = (await getIt<MethodsRepository>().byCode('espresso'))!;
    k6 = await addPreset('kingrinder_k6');
  });
  tearDown(() => getIt.reset());

  var minute = 0;
  Future<Cup> log(
    MethodDefinition method,
    Map<String, Object?> values, {
    Set<CupFlag> flags = const {},
    double? grade,
  }) => getIt<CupLogService>().log(
    CupDraft(
      kind: CupKind.home,
      bagId: bag.id,
      methodId: method.id,
      brewedAt: DateTime(2026, 11, 20, 8, minute++),
      values: values,
      variables: parseVariables(jsonDecode(method.variablesJson) as List),
      tasting: Tasting(flags: flags, grade: grade),
    ),
  );

  Map<String, Object?> v60Values({int grind = 100}) => {
    'dose_g': 15.0,
    'water_g': 250.0,
    'grinder': k6.id,
    'grind_setting': grind,
    'agitation': 'swirl',
  };

  test('two sour cups on the K6 lead to "grind finer" by 4 clicks', () async {
    await log(v60, v60Values(), flags: {CupFlag.sour, CupFlag.light});
    final cup = await log(
      v60,
      v60Values(),
      flags: {CupFlag.sour, CupFlag.light},
    );
    final options = await service.forCup(cup);
    expect(options.first.variable, Variable.grind);
    expect(options.first.towards, 'finer');
    expect(options.first.from, 100);
    expect(options.first.to, 96);
    expect(options.first.reason.cups, 2);
    expect(options.first.confidence, Confidence.likely);
  });

  test('a basic kettle never gets temperature advice', () async {
    await addPreset('basic_kettle');
    final cup = await log(v60, v60Values(), flags: {CupFlag.sour});
    final options = await service.forCup(cup);
    expect(options.map((o) => o.variable), [Variable.grind]);
  });

  test('a precise kettle does', () async {
    await addPreset('gooseneck_precise');
    final cup = await log(
      v60,
      {...v60Values(), 'temp_c': 92.0},
      flags: {CupFlag.sour},
    );
    final options = await service.forCup(cup);
    expect(options.map((o) => o.variable), [
      Variable.grind,
      Variable.temperature,
    ]);
    expect(options.last.to, 94);
  });

  test('the Ninja: built-in grinder settings and temperature levels', () async {
    final ninja = await addPreset('ninja_luxe_cafe');
    final cup = await log(
      espresso,
      {
        'dose_g': 18.0,
        'yield_g': 36.0,
        'time_s': 28,
        'grinder': ninja.id,
        'grind_setting': 12,
        'temp_level': 'medium',
        'drink_type': 'espresso',
      },
      flags: {CupFlag.sour, CupFlag.light},
    );
    final input = (await service.inputFor(cup))!;
    expect(input.family, BrewFamily.espresso);
    expect(input.gear.grindStep, 1);
    expect(input.gear.grindMax, 25);
    expect(input.gear.tempLevels, ['low', 'medium', 'high']);
    final options = await service.forCup(cup);
    expect(options.map((o) => o.to), [11, 40, 'high']);
  });

  test('a milk drink without flags gets nothing', () async {
    final ninja = await addPreset('ninja_luxe_cafe');
    final cup = await log(espresso, {
      'dose_g': 18.0,
      'yield_g': 36.0,
      'time_s': 28,
      'grinder': ninja.id,
      'grind_setting': 12,
      'drink_type': 'flat_white',
    }, grade: 2);
    final input = (await service.inputFor(cup))!;
    expect(input.cups.single.milk, isTrue);
    expect(await service.forCup(cup), isEmpty);
  });

  test('effective age leaves out frozen days', () async {
    final bags = getIt<BagsRepository>();
    await bags.freeze(bag.id, at: DateTime(2026, 11, 5));
    await bags.thaw(bag.id, at: DateTime(2026, 11, 15));
    final cup = await log(v60, v60Values(), flags: {CupFlag.sour});
    final input = (await service.inputFor(cup))!;
    // 19 days off roast, 10 of them frozen.
    expect(input.effectiveAgeDays, 9);
  });

  test('café cups and cups without a bag are not read', () async {
    final cafe = await getIt<CupLogService>().log(
      CupDraft(kind: CupKind.cafe, brewedAt: DateTime(2026, 11, 20)),
    );
    expect(await service.forCup(cafe), isEmpty);
  });

  test('only cups of this bag and method, up to the cup', () async {
    final first = await log(v60, v60Values(), flags: {CupFlag.bitter});
    await log(v60, v60Values(), flags: {CupFlag.sour});
    final input = (await service.inputFor(first))!;
    expect(input.cups.map((c) => c.id), [first.id]);
  });

  test('choosing an option records it; choosing again replaces it', () async {
    final cup = await log(v60, v60Values(), flags: {CupFlag.sour});
    final options = await service.forCup(cup);
    await service.choose(cup, options.first);
    final repo = getIt<SuggestionsRepository>();
    var rows = await repo.byBagAndMethod(bag.id, v60.id);
    expect(rows.single.ruleId, 'sour');
    final payload = jsonDecode(rows.single.payloadJson) as Map;
    expect(payload['variable'], 'grind');
    expect(payload['to'], 96);
    expect(payload['afterCupId'], cup.id);

    await service.choose(cup, options.first);
    rows = await repo.byBagAndMethod(bag.id, v60.id);
    expect(rows, hasLength(1));
  });
}
