import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/methods/method_form.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';
import 'method_fixtures.dart';

void main() {
  final catalog = seedCatalog();
  final k6 = gearFromPreset(catalog, 'kingrinder_k6');
  final ninja = gearFromPreset(catalog, 'ninja_luxe_cafe');
  final basicKettle = gearFromPreset(catalog, 'basic_kettle');
  final gooseneck = gearFromPreset(catalog, 'gooseneck_precise');

  group('VariableDef', () {
    test('parses every seed method', () {
      for (final m in catalog.methods) {
        final vars = parseVariables(m.variables);
        expect(vars, isNotEmpty, reason: m.code);
        expect(keys(vars).length, vars.length, reason: '${m.code} keys');
      }
    });

    test('reads inline and referenced options', () {
      final v60 = formFor(catalog, 'v60');
      final agitation = v60.variables.firstWhere((v) => v.key == 'agitation');
      expect(agitation.options.map((o) => o.code), contains('swirl'));
      final espresso = formFor(catalog, 'espresso');
      final drink = espresso.variables.firstWhere((v) => v.key == 'drink_type');
      expect(drink.optionsSource, 'drinks.drinkTypes');
      expect(drink.section, 'milk');
    });

    test('rejects an unknown type', () {
      expect(
        () => VariableDef.fromJson({'key': 'x', 'type': 'colour'}),
        throwsFormatException,
      );
    });
  });

  group('showIf', () {
    test('a basic kettle hides the temperature', () {
      final form = formFor(catalog, 'v60', gear: [k6, basicKettle]);
      final shown = keys(form.visible(form.defaults()));
      expect(shown, isNot(contains('temp_c')));
      expect(shown, isNot(contains('temp_level')));
    });

    test('a precise kettle shows °C', () {
      final form = formFor(catalog, 'v60', gear: [k6, gooseneck]);
      expect(keys(form.visible(form.defaults())), contains('temp_c'));
    });

    test('the Ninja shows levels, preinfusion stays hidden', () {
      final form = formFor(catalog, 'espresso', gear: [ninja]);
      final values = {...form.defaults(), 'grinder': ninja.id};
      final shown = keys(form.visible(values));
      expect(shown, contains('temp_level'));
      expect(shown, isNot(contains('temp_c')));
      expect(shown, isNot(contains('preinfusion_s')));
      final levels = form.optionsFor(
        form.variables.firstWhere((v) => v.key == 'temp_level'),
        values,
      );
      expect(levels.map((l) => l.code), ['low', 'medium', 'high']);
    });

    test('milk fields follow the drink, frother needs the machine', () {
      final form = formFor(catalog, 'espresso', gear: [ninja]);
      final espresso = keys(form.visible(form.defaults()));
      expect(espresso, isNot(contains('milk_type')));
      final latte = keys(
        form.visible({...form.defaults(), 'drink_type': 'latte'}),
      );
      expect(latte, containsAll(['milk_type', 'milk_g', 'frother_setting']));

      final noMachine = formFor(catalog, 'espresso');
      final bare = keys(
        noMachine.visible({...noMachine.defaults(), 'drink_type': 'latte'}),
      );
      expect(bare, contains('milk_type'));
      expect(bare, isNot(contains('frother_setting')));
    });

    test('grammar: negation, equality and plain values', () {
      final form = formFor(catalog, 'v60', gear: [gooseneck]);
      final show = ShowIf(form.contextFor(const {}), const {
        'a': 2,
        'b': '',
        'c': 'x',
      }, heatSourceKind: 'kettle');
      expect(show(null), isTrue);
      expect(show('a'), isTrue);
      expect(show('b'), isFalse);
      expect(show('!b'), isTrue);
      expect(show('c == x && a'), isTrue);
      expect(show('c == y'), isFalse);
      expect(show('machine.frother'), isFalse);
      expect(show('heatSource.tempControl == precise'), isTrue);
    });
  });

  group('defaults and computed', () {
    test('defaultExpression uses the other defaults', () {
      final form = formFor(catalog, 'v60');
      final values = form.defaults();
      expect(values['dose_g'], 15.0);
      expect(values['bloom_water_g'], 30.0);
      expect(values['bloom_time_s'], 40);
      expect(values['agitation'], 'swirl');
    });

    test('ratio is water over dose', () {
      final form = formFor(catalog, 'v60');
      final ratio = form.variables.firstWhere((v) => v.key == 'ratio');
      final value = form.computed(ratio, {'dose_g': 15.0, 'water_g': 250.0})!;
      expect(formatComputed(ratio.display, value), '1:16.7');
      expect(form.computed(ratio, {'dose_g': 0.0, 'water_g': 250.0}), isNull);
      expect(form.computed(ratio, {'water_g': 250.0}), isNull);
    });

    test('espresso ratio uses the yield', () {
      final form = formFor(catalog, 'espresso');
      final ratio = form.variables.firstWhere((v) => v.key == 'ratio');
      expect(
        formatComputed(ratio.display, form.computed(ratio, form.defaults())!),
        '1:2.0',
      );
    });

    test('evaluate handles the four operators', () {
      expect(evaluate('a + 1', {'a': 2}), 3);
      expect(evaluate('a - 1', {'a': 2}), 1);
      expect(evaluate('a * b', {'a': 2, 'b': 4}), 8);
      expect(evaluate('a / 4', {'a': 2}), 0.5);
      expect(evaluate('12', const {}), 12);
      expect(evaluate('a ^ 2', {'a': 2}), isNull);
    });
  });

  group('validation', () {
    test('defaults leave the grinder, grind and time to fill', () {
      final form = formFor(catalog, 'v60', gear: [k6]);
      final errors = form.validate(form.defaults());
      expect(errors, {
        'grinder': 'required',
        'grind_setting': 'required',
        'total_time_s': 'required',
      });
    });

    test('out of range values are flagged', () {
      final form = formFor(catalog, 'v60', gear: [k6]);
      final errors = form.validate({
        ...form.defaults(),
        'grinder': k6.id,
        'grind_setting': 80,
        'total_time_s': 180,
        'dose_g': 100.0,
      });
      expect(errors, {'dose_g': 'range'});
    });

    test('hidden fields are not validated', () {
      final form = formFor(catalog, 'v60', gear: [k6, basicKettle]);
      final errors = form.validate({
        ...form.defaults(),
        'grinder': k6.id,
        'grind_setting': 80,
        'total_time_s': 180,
        'temp_c': 20.0,
      });
      expect(errors, isEmpty);
    });
  });

  group('gear', () {
    test('gearRef options filter by type', () {
      final form = formFor(catalog, 'espresso', gear: [k6, ninja, basicKettle]);
      final grinder = form.variables.firstWhere((v) => v.key == 'grinder');
      expect(form.gearOptions(grinder).map((g) => g.id), [k6.id, ninja.id]);
    });

    test('grind notation and unit follow the grinder', () {
      final form = formFor(catalog, 'espresso', gear: [k6, ninja]);
      expect(form.grindNotation({'grinder': k6.id})!.format(100), '1.40');
      expect(form.grindUnit({'grinder': k6.id}), isNull);
      expect(form.grindNotation({'grinder': ninja.id}), isNull);
      expect(form.grindUnit({'grinder': ninja.id}), 'setting');
    });

    test('baskets come from the machine', () {
      final form = formFor(catalog, 'espresso', gear: [ninja]);
      final basket = form.variables.firstWhere((v) => v.key == 'basket');
      expect(form.optionsFor(basket).map((b) => b.code), ['double', 'luxe']);
    });

    test('heat source by kind', () {
      expect(heatSourceFor(MethodKind.espresso), 'machine');
      expect(heatSourceFor(MethodKind.pourOver), 'kettle');
      expect(heatSourceFor(MethodKind.cafe), isNull);
    });
  });

  test('a new variable in the JSON needs no Dart change', () {
    final seed = catalog.methods.firstWhere((m) => m.code == 'v60');
    final form = formFor(
      catalog,
      'v60',
      variables: [
        ...seed.variables,
        {
          'key': 'brewer_temp',
          'label': {'en': 'Preheat', 'fr': 'Préchauffe'},
          'type': 'bool',
          'default': true,
        },
      ],
    );
    final v = form.variables.last;
    expect(v.type, VarType.boolean);
    expect(form.defaults()['brewer_temp'], true);
    expect(keys(form.visible(form.defaults())), contains('brewer_temp'));
  });
}
