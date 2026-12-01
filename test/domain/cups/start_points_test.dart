import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/cups/start_points.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';
import '../methods/method_fixtures.dart';

var _n = 0;
Cup cup({
  int grind = 100,
  double dose = 15,
  double water = 250,
  double? grade,
  bool excluded = false,
  int? minute,
}) => Cup(
  id: 'c${++_n}',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  kind: CupKind.home,
  bagId: 'b',
  methodId: 'v60',
  brewedAt: DateTime(2026, 11, 20, 8, minute ?? _n),
  grinderId: 'k6',
  grindSetting: grind,
  doseG: dose,
  waterOrYieldG: water,
  grade: grade,
  flags: 0,
  excluded: excluded,
);

void main() {
  group('bestRecipe', () {
    test('needs 2 cups at the same recipe', () {
      expect(bestRecipe([cup(grade: 5)]), isNull);
      expect(bestRecipe([cup(grade: 5), cup(grind: 96, grade: 5)]), isNull);
      final a = cup(grade: 4);
      final b = cup(grade: 4.5);
      final best = bestRecipe([a, b])!;
      expect(best.cup.id, b.id, reason: 'the most recent cup of the recipe');
      expect(best.cups, 2);
      expect(best.meanGrade, 4.25);
    });

    test('the highest mean wins over a single great cup', () {
      final best = bestRecipe([
        cup(grade: 3.5),
        cup(grade: 3.5),
        cup(grind: 96, grade: 4),
        cup(grind: 96, grade: 4.5),
        cup(grind: 92, grade: 5),
      ])!;
      expect(best.cup.grindSetting, 96);
      expect(best.meanGrade, 4.25);
    });

    test('ties go to the most recent recipe', () {
      final best = bestRecipe([
        cup(grade: 4),
        cup(grade: 4),
        cup(grind: 96, grade: 4),
        cup(grind: 96, grade: 4),
      ])!;
      expect(best.cup.grindSetting, 96);
    });

    test('ungraded and excluded cups do not count', () {
      expect(
        bestRecipe([cup(grade: 4), cup(), cup(grade: 5, excluded: true)]),
        isNull,
      );
    });

    test('tiny dose and water noise is still the same recipe', () {
      expect(sameRecipe(cup(dose: 15), cup(dose: 15.04)), isTrue);
      expect(sameRecipe(cup(dose: 15), cup(dose: 15.1)), isFalse);
      expect(sameRecipe(cup(water: 250), cup(water: 255)), isFalse);
    });
  });

  group('changes', () {
    final catalog = seedCatalog();
    final vars = formFor(catalog, 'v60').variables;

    test('changed keys skip computed variables; outcomes do not count', () {
      final start = {'dose_g': 15.0, 'water_g': 250.0, 'total_time_s': 180};
      final changed = changedKeys(start, {
        'dose_g': 15.0,
        'water_g': 240.0,
        'total_time_s': 200,
      }, vars);
      expect(changed, {'water_g', 'total_time_s'});
      expect(recipeChanges(changed, vars), 1);
      expect(
        recipeChanges(
          changedKeys(start, {
            ...start,
            'dose_g': 16.0,
            'grind_setting': 96,
          }, vars),
          vars,
        ),
        2,
      );
    });

    test('numbers compare by value, lists by content', () {
      expect(changedKeys({'dose_g': 15}, {'dose_g': 15.0}, vars), isEmpty);
      final switchVars = formFor(catalog, 'switch').variables;
      final phases = [
        {'valve': 'open', 'at_s': 0},
      ];
      expect(
        changedKeys(
          {'phases': phases},
          {
            'phases': [
              {'valve': 'open', 'at_s': 0},
            ],
          },
          switchVars,
        ),
        isEmpty,
      );
    });
  });

  test('outcome derivation', () {
    expect(outcomeOf(3, 3.5), SuggestionOutcome.better);
    expect(outcomeOf(3.5, 3.5), SuggestionOutcome.same);
    expect(outcomeOf(4, 3), SuggestionOutcome.worse);
    expect(outcomeOf(null, 3), isNull);
    expect(outcomeOf(3, null), isNull);
  });

  group('applySuggestion', () {
    final catalog = seedCatalog();
    final v60 = formFor(catalog, 'v60').variables;
    final espresso = formFor(catalog, 'espresso').variables;
    final base = {'dose_g': 15.0, 'water_g': 250.0, 'grind_setting': 100};

    test('grind, ratio and dose land on their variables', () {
      expect(applySuggestion(base, {'variable': 'grind', 'to': 96}, v60), {
        ...base,
        'grind_setting': 96,
      });
      expect(applySuggestion(base, {'variable': 'ratio', 'to': 245}, v60), {
        ...base,
        'water_g': 245.0,
      });
      expect(applySuggestion(base, {'variable': 'dose', 'to': 14.5}, v60), {
        ...base,
        'dose_g': 14.5,
      });
      expect(
        applySuggestion(base, {'variable': 'agitation', 'to': 'none'}, v60),
        {...base, 'agitation': 'none'},
      );
    });

    test('espresso yield and temperature level', () {
      final shot = {'dose_g': 18.0, 'yield_g': 36.0, 'temp_level': 'medium'};
      expect(
        applySuggestion(shot, {'variable': 'yieldG', 'to': 40}, espresso),
        {...shot, 'yield_g': 40.0},
      );
      expect(
        applySuggestion(shot, {
          'variable': 'temperature',
          'to': 'high',
        }, espresso),
        {...shot, 'temp_level': 'high'},
      );
    });

    test('rest and keep change nothing', () {
      expect(applySuggestion(base, {'variable': 'rest'}, v60), base);
    });
  });
}
