import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/cups/cup_values.dart';
import 'package:dial/domain/cups/prefill.dart';
import 'package:dial/domain/recipes/pour_guide.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';
import '../methods/method_fixtures.dart';

Recipe recipe(String code) {
  final seed = seedCatalog().recipes.firstWhere((r) => r.code == code);
  return Recipe(
    id: 'r-$code',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    code: code,
    methodId: seed.method,
    name: seed.label.en,
    ratio: seed.ratio,
    doseG: seed.doseG,
    targetTimeMinS: seed.targetTime?.min,
    targetTimeMaxS: seed.targetTime?.max,
    agitation: seed.agitation,
    phasesJson: jsonEncode(seed.phases),
  );
}

Cup cupFrom(CupDraft d, {String id = 'c1'}) {
  final c = d.toCompanion();
  return Cup(
    id: id,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    kind: d.kind,
    bagId: d.bagId,
    methodId: d.methodId,
    brewedAt: d.brewedAt,
    doseG: c.doseG.value,
    waterOrYieldG: c.waterOrYieldG.value,
    targetOutG: c.targetOutG.value,
    targetTimeS: c.targetTimeS.value,
    grinderId: c.grinderId.value,
    grindSetting: c.grindSetting.value,
    tempC: c.tempC.value,
    tempLevel: c.tempLevel.value,
    totalTimeS: c.totalTimeS.value,
    paperId: c.paperId.value,
    waterId: c.waterId.value,
    valuesJson: c.valuesJson.value,
    drinkType: c.drinkType.value,
    milkType: c.milkType.value,
    milkG: c.milkG.value,
    flags: 0,
    excluded: false,
  );
}

void main() {
  final catalog = seedCatalog();
  final k6 = gearFromPreset(catalog, 'kingrinder_k6');
  final ninja = gearFromPreset(catalog, 'ninja_luxe_cafe');
  final paper = gearFromPreset(catalog, 'cafec_abaca');
  final water = gearFromPreset(catalog, 'filtered_water');

  test('cup values round-trip through typed columns and JSON', () {
    final form = formFor(catalog, 'switch', gear: [k6]);
    final values = <String, Object?>{
      'dose_g': 15.0,
      'water_g': 240.0,
      'grinder': k6.id,
      'grind_setting': 95,
      'total_time_s': 180,
      'agitation': 'stir',
      'phases': [
        {'valve': 'closed', 'water_to_g': 240.0, 'at_s': 0},
      ],
    };
    final cup = cupFrom(
      CupDraft(
        kind: CupKind.home,
        brewedAt: DateTime(2026),
        values: values,
        variables: form.variables,
      ),
    );
    expect(cup.grinderId, k6.id);
    expect(valuesFromCup(cup, form.variables), values);
  });

  group('recipe and result', () {
    final form = formFor(catalog, 'espresso', gear: [k6]);
    const recipe = {
      'dose_g': 18.0,
      'yield_g': 36.0,
      'time_s': 29,
      'grind_setting': 32,
      'drink_type': 'espresso',
    };

    test('result variables: espresso yield and time, filter time', () {
      expect(
        {
          for (final v in form.variables)
            if (isResult(v)) v.key,
        },
        {'yield_g', 'time_s'},
      );
      expect(
        {
          for (final v in formFor(catalog, 'v60', gear: [k6]).variables)
            if (isResult(v)) v.key,
        },
        {'total_time_s'},
      );
    });

    test('targets and actuals land in their own columns', () {
      final cup = cupFrom(
        CupDraft(
          kind: CupKind.home,
          brewedAt: DateTime(2026),
          values: recipe,
          actuals: const {'yield_g': 45.0, 'time_s': 36},
          variables: form.variables,
        ),
      );
      expect(cup.targetOutG, 36);
      expect(cup.waterOrYieldG, 45);
      expect(cup.targetTimeS, 29);
      expect(cup.totalTimeS, 36);
      // The recipe comes back with its targets, never the 45 g.
      expect(valuesFromCup(cup, form.variables), recipe);
      expect(actualsFromCup(cup, form.variables), {
        'yield_g': 45.0,
        'time_s': 36,
      });
    });

    test('no result recorded: the brew is taken as on target', () {
      final cup = cupFrom(
        CupDraft(
          kind: CupKind.home,
          brewedAt: DateTime(2026),
          values: recipe,
          variables: form.variables,
        ),
      );
      expect(cup.waterOrYieldG, 36);
      expect(cup.targetOutG, 36);
      expect(cup.totalTimeS, 29);
    });

    test('filter water is the recipe: no target column', () {
      final v60 = formFor(catalog, 'v60', gear: [k6]);
      final cup = cupFrom(
        CupDraft(
          kind: CupKind.home,
          brewedAt: DateTime(2026),
          values: const {'dose_g': 15.0, 'water_g': 250.0, 'total_time_s': 210},
          actuals: const {'total_time_s': 240},
          variables: v60.variables,
        ),
      );
      expect(cup.waterOrYieldG, 250);
      expect(cup.targetOutG, isNull);
      expect(cup.targetTimeS, 210);
      expect(cup.totalTimeS, 240);
    });

    test('cups from before targets read back as they were', () {
      final legacy = cupFrom(
        CupDraft(
          kind: CupKind.home,
          brewedAt: DateTime(2026),
          values: recipe,
          variables: form.variables,
        ),
      ).copyWith(targetOutG: const Value(null), targetTimeS: const Value(null));
      expect(valuesFromCup(legacy, form.variables)['yield_g'], 36.0);
    });
  });

  group('prefill', () {
    test('V60 first cup: recipe, K6 filter default, remembered gear', () {
      final form = formFor(catalog, 'v60', gear: [k6, paper, water]);
      final p = prefill(
        form: form,
        kind: MethodKind.pourOver,
        recipe: recipe('v60_double_bloom_single_pour'),
        lastPaperId: paper.id,
        lastWaterId: 'gone',
      );
      expect(p.start, StartKind.recipe);
      expect(p.startRefId, 'r-v60_double_bloom_single_pour');
      expect(p.values['dose_g'], 15.0);
      expect(p.values['water_g'], 250.0);
      expect(p.values['total_time_s'], 210);
      expect(p.values['agitation'], 'swirl');
      // The recipe's bloom and pours, for the pour steps.
      expect(p.values['bloom_water_g'], 30.0);
      expect(p.values['bloom_time_s'], 45);
      expect(p.values['pour_count'], 2);
      expect(p.values['grinder'], k6.id);
      expect(p.values['grind_setting'], 100);
      expect(p.values['paper'], paper.id);
      expect(p.values.containsKey('water'), isFalse);
      expect(form.validate(p.values), isEmpty);
    });

    test('espresso prefers the machine and uses the recipe window', () {
      final form = formFor(catalog, 'espresso', gear: [k6, ninja]);
      final p = prefill(
        form: form,
        kind: MethodKind.espresso,
        recipe: recipe('espresso_classic'),
      );
      expect(p.values['grinder'], ninja.id);
      expect(p.values['dose_g'], 18.0);
      expect(p.values['yield_g'], 36.0);
      expect(p.values['time_s'], 29);
      expect(p.values.containsKey('grind_setting'), isFalse);
    });

    test('Switch phases resolve from the recipe', () {
      final form = formFor(catalog, 'switch', gear: [k6]);
      final p = prefill(
        form: form,
        kind: MethodKind.hybrid,
        recipe: recipe('switch_closed_steep_open'),
      );
      expect(p.values['phases'], [
        {'valve': 'closed', 'water_to_g': 240.0, 'at_s': 0},
        {'valve': 'closed', 'at_s': 30},
        {'valve': 'open', 'at_s': 120},
      ]);
      expect(form.validate(p.values), isEmpty);
    });

    test('the last cup of this bag and method wins', () {
      final form = formFor(catalog, 'v60', gear: [k6]);
      final last = cupFrom(
        CupDraft(
          kind: CupKind.home,
          bagId: 'b',
          brewedAt: DateTime(2026),
          variables: form.variables,
          values: {
            'dose_g': 16.5,
            'water_g': 270.0,
            'grinder': k6.id,
            'grind_setting': 88,
            'total_time_s': 195,
          },
        ),
      );
      final p = prefill(
        form: form,
        kind: MethodKind.pourOver,
        lastSameBag: last,
        recipe: recipe('v60_bloom_one_pour'),
      );
      expect(p.start, StartKind.last);
      expect(p.startRefId, 'c1');
      expect(p.values['dose_g'], 16.5);
      expect(p.values['grind_setting'], 88);
      expect(p.values['total_time_s'], 195);
    });

    test('a pour guide beats the last cup and carries its values', () {
      final form = formFor(catalog, 'v60', gear: [k6]);
      final last = cupFrom(
        CupDraft(
          kind: CupKind.home,
          bagId: 'b',
          brewedAt: DateTime(2026),
          variables: form.variables,
          values: {'dose_g': 16.5, 'water_g': 270.0, 'grinder': k6.id},
        ),
      );
      final r = recipe('v60_double_bloom_single_pour');
      final p = prefill(
        form: form,
        kind: MethodKind.pourOver,
        lastSameBag: last,
        lastSameMethod: last,
        recipe: r,
        guide: PourGuide.forRecipe(r, waterG: 500),
      );
      expect(p.start, StartKind.recipe);
      expect(p.startRefId, r.id);
      expect(p.values['dose_g'], 29.9);
      expect(p.values['water_g'], 500);
      expect(p.values['bloom_water_g'], 60);
      expect(p.values['bloom_time_s'], 45);
      expect(p.values['pour_count'], 2);
      expect(p.values['total_time_s'], 210);
      expect(p.values['agitation'], 'swirl');
      expect(p.values['grinder'], k6.id);
    });

    test('a Switch guide writes its valve phases', () {
      final form = formFor(catalog, 'switch', gear: [k6]);
      final r = recipe('switch_pour_over_then_steep');
      final p = prefill(
        form: form,
        kind: MethodKind.hybrid,
        recipe: r,
        guide: PourGuide.forRecipe(r, waterG: 300),
      );
      expect(p.values['water_g'], 300);
      expect(p.values['phases'], [
        {'valve': 'open', 'water_to_g': 38.0, 'at_s': 0},
        {'valve': 'open', 'water_to_g': 180.0, 'at_s': 40},
        {'valve': 'closed', 'water_to_g': 300.0, 'at_s': 70},
        {'valve': 'open', 'at_s': 120},
      ]);
    });

    test('another bag keeps the grinder and its setting, not the dose', () {
      final form = formFor(catalog, 'v60', gear: [k6, paper]);
      final last = cupFrom(
        CupDraft(
          kind: CupKind.home,
          brewedAt: DateTime(2026),
          variables: form.variables,
          values: {
            'dose_g': 20.0,
            'grinder': k6.id,
            'grind_setting': 90,
            'paper': paper.id,
          },
        ),
      );
      final p = prefill(
        form: form,
        kind: MethodKind.pourOver,
        lastSameMethod: last,
      );
      expect(p.start, StartKind.blank);
      expect(p.values['dose_g'], 15.0);
      expect(p.values['grind_setting'], 90);
      expect(p.values['paper'], paper.id);
    });
  });
}
