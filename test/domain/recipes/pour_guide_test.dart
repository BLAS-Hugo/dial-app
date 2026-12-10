import 'package:dial/domain/recipes/pour_guide.dart';
import 'package:dial/ui/components/pour_chart.dart';
import 'package:flutter_test/flutter_test.dart';

import '../cups/prefill_test.dart' show recipe;

void main() {
  group('PourGuide.resolve', () {
    test('double bloom at 500 g and 1:16.7 resolves to 60/120/500 g', () {
      final g = PourGuide.forRecipe(
        recipe('v60_double_bloom_single_pour'),
        waterG: 500,
      );
      expect(g.ratio, 16.7);
      expect(g.doseG, 29.9);
      expect(g.waterG, 500);
      expect([for (final p in g.phases) p.toG], [60, 120, 500]);
      expect([for (final p in g.phases) p.pourG], [60, 60, 380]);
      expect([for (final p in g.phases) p.atS], [0, 45, 90]);
      expect(g.bloomG, 60);
      expect(g.bloomTimeS, 45);
      expect(g.pourCountAfterBloom, 2);
      expect(g.targetTimeS, 210);
    });

    test('rescales with the ratio and the total', () {
      final r = recipe('v60_double_bloom_single_pour');
      final g = PourGuide.forRecipe(r, waterG: 250, ratio: 16);
      expect(g.doseG, 15.6);
      expect([for (final p in g.phases) p.toG], [31, 63, 250]);
    });

    test('percentage pours land on the total (4:6)', () {
      final g = PourGuide.forRecipe(recipe('v60_4_6'), waterG: 300);
      // Kasuya's published 20 g / 300 g: 50, 120, 180, 240, 300.
      expect([for (final p in g.phases) p.toG], [50, 120, 180, 240, 300]);
      expect([for (final p in g.phases) p.atS], [0, 45, 90, 130, 160]);
      expect(g.doseG, 20);
      expect(g.bloomG, 50);
      expect(g.pourCountAfterBloom, 4);
    });

    test('named recipes at their published water hit the published pours', () {
      final hoffmann = PourGuide.forRecipe(
        recipe('v60_hoffmann_ultimate'),
        waterG: 500,
      );
      expect(hoffmann.doseG, 29.9);
      expect([for (final p in hoffmann.phases) p.toG], [60, 300, 500, 500]);
      expect(hoffmann.phases.last.action, 'stir');

      final oneCup = PourGuide.forRecipe(
        recipe('v60_hoffmann_1cup'),
        waterG: 250,
      );
      expect(
        [for (final p in oneCup.phases) p.toG],
        [50, 100, 150, 200, 250, 250],
      );
      expect(oneCup.bloomTimeS, 45);

      final hedrick = PourGuide.forRecipe(
        recipe('v60_hedrick_one_and_done'),
        waterG: 225,
      );
      expect(hedrick.doseG, 15);
      expect([for (final p in hedrick.phases) p.toG], [45, 90, 225]);
    });

    test('Switch named recipes keep their valves and steeps', () {
      final gongFu = PourGuide.forRecipe(
        recipe('switch_hedrick_gong_fu'),
        waterG: 250,
      );
      expect([for (final p in gongFu.pours) p.toG], [50, 150, 250]);
      expect(gongFu.valvePhases().first, {
        'valve': 'closed',
        'water_to_g': 50.0,
        'at_s': 0,
      });
      expect(gongFu.valvePhases().last, {'valve': 'open', 'at_s': 290});

      final fukahori = PourGuide.forRecipe(
        recipe('switch_fukahori'),
        waterG: 200,
      );
      expect(fukahori.doseG, 14);
      expect(fukahori.valvePhases(), [
        {'valve': 'closed', 'water_to_g': 50.0, 'at_s': 0},
        {'valve': 'open', 'water_to_g': 200.0, 'at_s': 30},
      ]);
    });

    test('Switch valve phases: actions keep the water and carry the valve', () {
      final g = PourGuide.forRecipe(
        recipe('switch_open_bloom_closed_open'),
        waterG: 240,
      );
      expect(
        [for (final p in g.phases) p.valve],
        [Valve.open, Valve.closed, Valve.open],
      );
      expect([for (final p in g.phases) p.toG], [30, 240, 240]);
      expect(g.phases.last.pourG, 0);
      expect(g.phases.last.action, 'open_valve');
      expect(g.valvePhases(), [
        {'valve': 'open', 'water_to_g': 30.0, 'at_s': 0},
        {'valve': 'closed', 'water_to_g': 240.0, 'at_s': 30},
        {'valve': 'open', 'at_s': 120},
      ]);
    });

    test('closed steep: one fill, then stir and release without water', () {
      final g = PourGuide.forRecipe(
        recipe('switch_closed_steep_open'),
        waterG: 240,
      );
      expect(g.pours, hasLength(1));
      expect(g.bloomG, isNull);
      expect(g.pourCountAfterBloom, 1);
      expect(g.phases[1].action, 'stir');
      expect(g.phases[1].valve, Valve.closed);
    });

    test('espresso: the dose is fixed and the yield follows the ratio', () {
      final r = recipe('espresso_classic');
      final g = PourGuide.forRecipe(r);
      expect(g.doseG, 18);
      expect(g.waterG, 36);
      expect(g.phases, isEmpty);
      expect(g.targetTimeS, 29);
      final bigger = PourGuide.forRecipe(r, doseG: 20, ratio: 2.5);
      expect(bigger.waterG, 50);
    });

    test('a bloom bigger than the total is capped and never goes back', () {
      final g = PourGuide.resolve(
        ratio: 2,
        waterG: 40,
        phases: const [
          RecipePhase(key: 'a', pourTo: DoseMultiple(3)),
          RecipePhase(key: 'b', atS: 10, pourTo: PercentOfTotal(20)),
          RecipePhase(key: 'c', atS: 20, pourTo: PercentOfTotal(100)),
        ],
      );
      expect([for (final p in g.phases) p.toG], [40, 40, 40]);
      expect([for (final p in g.phases) p.pourG], [40, 0, 0]);
    });
  });

  group('chartSegments', () {
    test('pours rise, waits stay flat, and the curve ends at the target', () {
      final g = PourGuide.forRecipe(
        recipe('v60_double_bloom_single_pour'),
        waterG: 500,
      );
      final segs = chartSegments(g);
      expect(segs.first.pouring, isTrue);
      expect(segs.first.from, (s: 0.0, g: 0.0));
      expect(segs.first.to, (s: 10.0, g: 60.0));
      expect(segs[1].pouring, isFalse);
      expect(segs[1].to, (s: 45.0, g: 60.0));
      expect(segs.last.pouring, isFalse);
      expect(segs.last.to, (s: 210.0, g: 500.0));
      // The 380 g main pour is cut short by nothing, so it takes 63 s.
      final main = segs.lastWhere((s) => s.pouring);
      expect(main.to.s, closeTo(90 + 380 / pourRateGPerS, 0.001));
    });

    test('a pour never runs past the next phase', () {
      final g = PourGuide.resolve(
        ratio: 10,
        waterG: 300,
        phases: const [
          RecipePhase(key: 'a', pourTo: PercentOfTotal(100)),
          RecipePhase(key: 'b', atS: 20, action: 'stir'),
        ],
      );
      expect(chartSegments(g).first.to.s, 20);
    });
  });
}
