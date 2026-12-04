import 'package:dial/domain/recipes/brew_plan.dart';
import 'package:dial/domain/recipes/pour_guide.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';
import '../cups/prefill_test.dart' show recipe;
import '../methods/method_fixtures.dart';

void main() {
  final catalog = seedCatalog();
  final v60 = formFor(catalog, 'v60').variables;
  final switchVars = formFor(catalog, 'switch').variables;

  List<int> times(BrewPlan p) => [for (final s in p.steps) s.atS];
  List<double?> scale(BrewPlan p) => [for (final s in p.steps) s.toG];
  List<BrewStepKind> kinds(BrewPlan p) => [for (final s in p.steps) s.kind];

  group('from a recipe', () {
    test('double bloom rescales to the form dose and water', () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'bloom_water_g': 30.0,
          'bloom_time_s': 45,
          'pour_count': 2,
          'total_time_s': 210,
          'agitation': 'swirl',
        },
        recipe: recipe('v60_double_bloom_single_pour'),
      )!;
      expect(kinds(p), [
        BrewStepKind.bloom,
        BrewStepKind.pour,
        BrewStepKind.pour,
      ]);
      expect(times(p), [0, 45, 90]);
      expect(scale(p), [30, 60, 250]);
      expect([for (final s in p.steps) s.addG], [30, 30, 190]);
      expect(p.steps.first.label?.en, 'Bloom 1');
      // Agitation on the bloom and after the last pour only.
      expect([for (final s in p.steps) s.agitation], ['swirl', null, 'swirl']);
      expect(p.targetS, 210);
    });

    test('the bloom water on the form wins over the recipe', () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'bloom_water_g': 45.0,
          'bloom_time_s': 40,
          'pour_count': 1,
        },
        recipe: recipe('v60_bloom_one_pour'),
      )!;
      expect(scale(p), [45, 250]);
      expect(times(p), [0, 40]);
    });

    test('4:6 keeps its five pours and timings', () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 20.0,
          'water_g': 300.0,
          'bloom_water_g': 50.0,
          'bloom_time_s': 45,
          'pour_count': 4,
          'total_time_s': 210,
        },
        recipe: recipe('v60_4_6'),
      )!;
      expect(times(p), [0, 45, 90, 130, 160]);
      expect(scale(p), [50, 120, 180, 240, 300]);
    });

    test("Hoffmann's ultimate V60 ends on its stir, with its names", () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 30.0,
          'water_g': 500.0,
          'bloom_water_g': 60.0,
          'bloom_time_s': 45,
          'pour_count': 2,
          'total_time_s': 210,
          'agitation': 'swirl_and_stir',
        },
        recipe: recipe('v60_hoffmann_ultimate'),
      )!;
      expect(kinds(p), [
        BrewStepKind.bloom,
        BrewStepKind.pour,
        BrewStepKind.pour,
        BrewStepKind.stir,
      ]);
      expect(scale(p), [60, 300, 500, null]);
      expect(times(p), [0, 45, 75, 105]);
      expect(p.steps.last.label?.en, 'Stir once each way, then swirl');
    });

    test('a changed pour count drops the recipe for the form', () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'bloom_water_g': 30.0,
          'bloom_time_s': 45,
          'pour_count': 3,
          'total_time_s': 210,
          'drawdown_time_s': 60,
        },
        recipe: recipe('v60_double_bloom_single_pour'),
      )!;
      expect(p.steps.length, 4);
      expect(p.steps.first.label, isNull);
    });
  });

  group('from the form', () {
    test('equal pours spread up to target minus drawdown', () {
      final p = brewPlanFor(
        variables: v60,
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'bloom_water_g': 30.0,
          'bloom_time_s': 40,
          'pour_count': 2,
          'total_time_s': 180,
        },
      )!;
      // Window 40 s → 120 s (180 − 60 default drawdown), two pours.
      expect(kinds(p), [
        BrewStepKind.bloom,
        BrewStepKind.pour,
        BrewStepKind.pour,
      ]);
      expect(times(p), [0, 40, 80]);
      expect(scale(p), [30, 140, 250]);
    });

    test('without bloom water, all the water goes in the pours', () {
      final p = brewPlanFor(
        variables: v60,
        values: {'dose_g': 15.0, 'water_g': 250.0, 'pour_count': 2},
      )!;
      expect(kinds(p), [BrewStepKind.pour, BrewStepKind.pour]);
      expect(times(p), [0, defaultPourSpacingS]);
      expect(scale(p), [125, 250]);
      expect(p.targetS, isNull);
    });

    test('no plan without a dose or water', () {
      expect(brewPlanFor(variables: v60, values: {'dose_g': 15.0}), isNull);
    });
  });

  group('Switch', () {
    final phases = [
      {'valve': 'open', 'water_to_g': 30.0, 'at_s': 0},
      {'valve': 'closed', 'water_to_g': 240.0, 'at_s': 30},
      {'valve': 'open', 'at_s': 120},
    ];

    test('form phases with the recipe names and actions', () {
      final p = brewPlanFor(
        variables: switchVars,
        values: {
          'dose_g': 15.0,
          'water_g': 240.0,
          'total_time_s': 180,
          'phases': phases,
        },
        recipe: recipe('switch_open_bloom_closed_open'),
      )!;
      expect(kinds(p), [
        BrewStepKind.bloom,
        BrewStepKind.pour,
        BrewStepKind.openValve,
      ]);
      expect(times(p), [0, 30, 120]);
      expect(scale(p), [30, 240, null]);
      expect(
        [for (final s in p.steps) s.valve],
        [Valve.open, Valve.closed, Valve.open],
      );
      expect(p.steps[1].label?.en, isNotNull);
    });

    test('Gong Fu: three steeps with the recipe names', () {
      final recipePhases = PourGuide.forRecipe(
        recipe('switch_hedrick_gong_fu'),
        waterG: 250,
      ).valvePhases();
      final p = brewPlanFor(
        variables: switchVars,
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'total_time_s': 340,
          'phases': recipePhases,
        },
        recipe: recipe('switch_hedrick_gong_fu'),
      )!;
      expect(kinds(p), [
        BrewStepKind.pour,
        BrewStepKind.stir,
        BrewStepKind.openValve,
        BrewStepKind.pour,
        BrewStepKind.stir,
        BrewStepKind.openValve,
        BrewStepKind.pour,
        BrewStepKind.stir,
        BrewStepKind.openValve,
      ]);
      expect(times(p), [0, 15, 90, 110, 125, 190, 210, 225, 290]);
      expect(p.steps.first.label?.en, 'Water first (75 °C)');
      expect(p.steps[3].label?.en, 'Close, pour (90 °C)');
      expect(p.steps[3].valve, Valve.closed);
    });

    test(
      'without a recipe, a waterless phase that keeps the valve is a stir',
      () {
        final p = brewPlanFor(
          variables: switchVars,
          values: {
            'dose_g': 15.0,
            'water_g': 240.0,
            'phases': [
              {'valve': 'closed', 'water_to_g': 240.0, 'at_s': 0},
              {'valve': 'closed', 'at_s': 30},
              {'valve': 'open', 'at_s': 120},
            ],
          },
        )!;
        expect(kinds(p), [
          BrewStepKind.pour,
          BrewStepKind.stir,
          BrewStepKind.openValve,
        ]);
        expect(p.steps.every((s) => s.label == null), isTrue);
      },
    );
  });

  test('espresso has nothing to guide', () {
    final espresso = formFor(catalog, 'espresso').variables;
    expect(
      brewPlanFor(
        variables: espresso,
        values: {'dose_g': 18.0, 'yield_g': 36.0},
      ),
      isNull,
    );
  });
}
