import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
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
    Map<String, Object?> actuals = const {},
    Map<String, double> attributes = const {},
  }) => getIt<CupLogService>().log(
    CupDraft(
      kind: CupKind.home,
      bagId: bag.id,
      methodId: method.id,
      brewedAt: DateTime(2026, 11, 20, 8, minute++),
      values: values,
      actuals: actuals,
      variables: parseVariables(jsonDecode(method.variablesJson) as List),
      tasting: Tasting(flags: flags, grade: grade, attributes: attributes),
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
    expect(input.includeMilk, isFalse);
    expect(await service.forCup(cup), isEmpty);
  });

  test(
    'with the milk setting on, a good flat white keeps the recipe',
    () async {
      getIt<SettingsStore>().adviseMilkDrinks.value = true;
      final ninja = await addPreset('ninja_luxe_cafe');
      final cup = await log(espresso, {
        'dose_g': 18.0,
        'yield_g': 36.0,
        'time_s': 28,
        'grinder': ninja.id,
        'grind_setting': 12,
        'drink_type': 'flat_white',
        'milk_type': 'oat',
        'milk_g': 150.0,
      }, grade: 4.5);
      final input = (await service.inputFor(cup))!;
      expect(input.includeMilk, isTrue);
      expect((await service.forCup(cup)).single.variable, Variable.keep);
    },
  );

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

  group('outcome tracking', () {
    Future<Cup> follow(Suggestion s, {double? grade}) =>
        getIt<CupLogService>().log(
          CupDraft(
            kind: CupKind.home,
            bagId: bag.id,
            methodId: v60.id,
            brewedAt: DateTime(2026, 11, 21, 8, minute++),
            startKind: StartKind.suggestion,
            startRefId: s.id,
            values: v60Values(grind: 96),
            variables: parseVariables(jsonDecode(v60.variablesJson) as List),
            tasting: Tasting(grade: grade),
          ),
        );

    test(
      'a cup that follows a suggestion records better, same or worse',
      () async {
        final repo = getIt<SuggestionsRepository>();
        final before = await log(
          v60,
          v60Values(),
          flags: {CupFlag.sour},
          grade: 3,
        );
        final s = await service.choose(
          before,
          (await service.forCup(before)).first,
        );
        expect(
          await repo.pendingAfter(
            bagId: bag.id,
            methodId: v60.id,
            afterCupId: before.id,
          ),
          isNotNull,
        );

        final after = await follow(s, grade: 3.5);
        var row = (await repo.byId(s.id))!;
        expect(row.followedByCupId, after.id);
        expect(row.outcome, SuggestionOutcome.better);
        expect(
          await repo.pendingAfter(
            bagId: bag.id,
            methodId: v60.id,
            afterCupId: before.id,
          ),
          isNull,
        );

        // Editing the grade re-derives it.
        await getIt<CupLogService>().edit(
          after.id,
          CupDraft(
            kind: CupKind.home,
            bagId: bag.id,
            methodId: v60.id,
            brewedAt: after.brewedAt,
            startKind: StartKind.suggestion,
            startRefId: s.id,
            values: v60Values(grind: 96),
            variables: parseVariables(jsonDecode(v60.variablesJson) as List),
            tasting: const Tasting(grade: 2.5),
          ),
        );
        row = (await repo.byId(s.id))!;
        expect(row.outcome, SuggestionOutcome.worse);

        // Deleting the cup frees the suggestion again.
        await getIt<CupLogService>().delete(after.id);
        row = (await repo.byId(s.id))!;
        expect(row.followedByCupId, isNull);
        expect(row.outcome, isNull);
      },
    );

    test('no outcome until both cups are graded', () async {
      final before = await log(v60, v60Values(), flags: {CupFlag.sour});
      final s = await service.choose(
        before,
        (await service.forCup(before)).first,
      );
      await follow(s, grade: 4);
      final row = (await getIt<SuggestionsRepository>().byId(s.id))!;
      expect(row.followedByCupId, isNotNull);
      expect(row.outcome, isNull);
    });

    test('the gate metric: 20 followed, more than half better', () async {
      final repo = getIt<SuggestionsRepository>();
      expect(gateMet(await repo.gate()), isFalse);
      for (var i = 0; i < 20; i++) {
        final before = await log(
          v60,
          v60Values(),
          flags: {CupFlag.sour},
          grade: 3,
        );
        final s = await service.choose(
          before,
          (await service.forCup(before)).first,
        );
        await follow(s, grade: i < 11 ? 3.5 : 2.5);
      }
      final gate = await repo.gate();
      expect(gate, (followed: 20, better: 11));
      expect(gateMet(gate), isTrue);
      expect(gateMet((followed: 20, better: 10)), isFalse);
      expect(gateMet((followed: 19, better: 19)), isFalse);
    });

    Future<void> followGrind(int times, {required bool better}) async {
      for (var i = 0; i < times; i++) {
        final before = await log(
          v60,
          v60Values(),
          flags: {CupFlag.sour},
          grade: 3,
        );
        final grind = (await service.forCup(before))
            .firstWhere((o) => o.variable == Variable.grind);
        final s = await service.choose(before, grind);
        await follow(s, grade: better ? 3.5 : 2.5);
      }
    }

    test('hit rates count followed options with an outcome, by kind', () async {
      final repo = getIt<SuggestionsRepository>();
      expect(await repo.hitRates(), isEmpty);
      await followGrind(2, better: true);
      await followGrind(1, better: false);
      // Chosen but never followed: not counted.
      final open = await log(v60, v60Values(), flags: {CupFlag.sour});
      await service.choose(open, (await service.forCup(open)).first);
      expect(await repo.hitRates(), {
        'sour/grind/finer': (followed: 3, better: 2),
      });
    });

    test(
      'an option that kept failing drops a level and down the list',
      () async {
        await addPreset('gooseneck_precise');
        await followGrind(3, better: false);
        final cup = await log(
          v60,
          {...v60Values(), 'temp_c': 92.0},
          flags: {CupFlag.sour},
        );
        final input = (await service.inputFor(cup))!;
        expect(
          input.hitRates['sour/grind/finer'],
          const HitRate(followed: 3, better: 0),
        );
        final options = await service.forCup(cup);
        expect(options.map((o) => o.variable), [
          Variable.temperature,
          Variable.grind,
        ]);
        final plain = getIt<CoffeeEngine>().suggest(
          EngineInput(
            family: input.family,
            cups: input.cups,
            gear: input.gear,
            effectiveAgeDays: input.effectiveAgeDays,
          ),
        );
        expect(plain.map((o) => o.variable), [
          Variable.grind,
          Variable.temperature,
        ]);
        final grind = options.last;
        expect(grind.hitRate, const HitRate(followed: 3, better: 0));
        expect(grind.confidence.index, plain.first.confidence.index - 1);
      },
    );

    test('an option that usually works gains a level', () async {
      await followGrind(3, better: true);
      // Several things changed: the engine alone says tentative.
      final cup = await log(v60, v60Values(), flags: {CupFlag.sour});
      final input = (await service.inputFor(cup, changedVariables: 2))!;
      final plain = getIt<CoffeeEngine>().suggest(
        EngineInput(
          family: input.family,
          cups: input.cups,
          gear: input.gear,
          effectiveAgeDays: input.effectiveAgeDays,
          changedVariables: 2,
        ),
      );
      final option = (await service.forCup(cup, changedVariables: 2)).first;
      expect(option.hitRate, const HitRate(followed: 3, better: 3));
      expect(option.confidence.index, plain.first.confidence.index + 1);
    });

    test(
      'the latest cup changing several things lowers the confidence',
      () async {
        await log(v60, v60Values(), flags: {CupFlag.sour, CupFlag.light});
        final cup = await log(
          v60,
          v60Values(),
          flags: {CupFlag.sour, CupFlag.light},
        );
        final options = await service.forCup(cup, changedVariables: 2);
        expect(options.first.confidence, Confidence.tentative);
        expect(options.first.reason.multiChange, isTrue);
      },
    );
  });

  group('regression: 2 December, Classic 1:2 run long on the K6', () {
    // Recipe 18 g → 36 g in 25–32 s; pulled 45 g in 36 s at 0.32. Tasted
    // bitter 4.5, body 2, astringency 3, flagged heavy. The app used to
    // store 45 g as the recipe and say "longer shot".
    Future<Cup> morning() async {
      await addPreset('ninja_luxe_cafe');
      return log(
        espresso,
        {
          'dose_g': 18.0,
          'yield_g': 36.0,
          'time_s': 29,
          'grinder': k6.id,
          'grind_setting': 32,
          'temp_level': 'medium',
          'drink_type': 'espresso',
        },
        actuals: const {'yield_g': 45.0, 'time_s': 36},
        flags: {CupFlag.heavy},
        grade: 2.5,
        attributes: const {
          'sweetness': 2,
          'acidity': 1.5,
          'bitterness': 4.5,
          'body': 2,
          'astringency': 3,
        },
      );
    }

    test('the recipe and the result are stored apart', () async {
      final cup = await morning();
      expect(cup.doseG, 18);
      expect(cup.targetOutG, 36);
      expect(cup.waterOrYieldG, 45);
      expect(cup.targetTimeS, 29);
      expect(cup.totalTimeS, 36);
    });

    test('the engine sees target and actual', () async {
      final input = (await service.inputFor(await morning()))!;
      final brew = input.cups.single.brew;
      expect(brew.outG, 45);
      expect(brew.targetOutG, 36);
      expect(brew.ratio, 2);
      expect(brew.actualRatio, 2.5);
    });

    test('first: stop at 36 g; never a longer shot', () async {
      final options = await service.forCup(await morning());
      expect(options.first.variable, Variable.yieldG);
      expect(options.first.towards, 'target');
      expect(options.first.to, 36);
      expect(options.first.confidence, Confidence.consistent);
      expect(
        options.where((o) => o.variable == Variable.yieldG && o.direction > 0),
        isEmpty,
      );
      expect(
        options.any(
          (o) => o.variable == Variable.grind && o.towards == 'coarser',
        ),
        isTrue,
      );
    });
  });
}
