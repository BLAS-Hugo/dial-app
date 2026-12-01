import 'dart:ui' show Locale;

import 'package:dial/domain/catalog/catalog_item.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import 'seed_files.dart';

void main() {
  late SeedCatalog catalog;
  setUpAll(() => catalog = seedCatalog());

  const en = Locale('en');
  const fr = Locale('fr', 'FR');

  test('countries: continents, popular flag, known regions', () {
    final et = catalog.countries.firstWhere((c) => c.code == 'ET');
    expect(et.label.of(fr), 'Éthiopie');
    expect(et.group, 'africa');
    expect(et.popular, isTrue);
    expect(et.regions, contains('Yirgacheffe'));
    expect(catalog.continents.map((c) => c.code), contains('africa'));
  });

  test('varieties: groups and aliases', () {
    final landrace = catalog.varieties.firstWhere(
      (v) => v.code == 'ethiopian_landrace',
    );
    expect(landrace.group, 'ethiopian_landrace');
    expect(landrace.matches('heirloom'), isTrue);
    expect(catalog.varietyGroups, isNotEmpty);
  });

  test('processing and roast: processes, steps and Agtron', () {
    final washed = catalog.processes.firstWhere((p) => p.code == 'washed');
    expect(washed.label.of(fr), 'Lavé');
    expect(washed.matches('wet process'), isTrue);
    expect(catalog.roastSteps.map((s) => s.value), [1, 2, 3, 4, 5, 6]);
    expect(catalog.roastStepForAgtron(95)?.code, 'very_light');
    expect(catalog.roastIntents.map((i) => i.code), [
      'filter',
      'omni',
      'espresso',
    ]);
    expect(catalog.decafMethods, isNotEmpty);
  });

  test('flavours: family → group → note', () {
    final groups = catalog.flavours.groupsOf('fruity');
    expect(groups.map((g) => g.code), contains('berry'));
    final berries = catalog.flavours.notesOf('berry');
    expect(berries.map((n) => n.code), contains('blackcurrant'));
    expect(catalog.labelOf('blackcurrant')?.fr, 'Cassis');
  });

  test('tasting: grade scale, 8 attributes with anchors, 6 flags', () {
    expect(catalog.grade.min, 1);
    expect(catalog.grade.max, 5);
    expect(catalog.attributes, hasLength(8));
    expect(catalog.attributes.first.anchors.keys, [1, 3, 5]);
    expect(catalog.quickFlags.map((f) => f.bit), [0, 1, 2, 3, 4, 5]);
    expect(catalog.quickFlags.first.direction, 'under_extracted');
  });

  test('gear: types and presets', () {
    final k6 = catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6');
    expect(k6.type, 'grinder');
    expect(k6.clicksPerRotation, 60);
    expect(
      (k6.json['defaults'] as Map<String, dynamic>)['espresso'],
      isA<int>(),
    );
    final switch03 = catalog.gearPresets.firstWhere(
      (p) => p.code == 'hario_switch_03',
    );
    expect(switch03.method, 'switch');
    expect(catalog.gearTypes, hasLength(7));
  });

  test('drinks: drink types know about milk', () {
    expect(catalog.drinkTypes.any((d) => d.milk), isTrue);
    expect(catalog.drinkTypes.any((d) => !d.milk), isTrue);
    expect(catalog.milkTypes, isNotEmpty);
    expect(catalog.frotherSettings, isNotEmpty);
  });

  test('methods: shared variable refs are resolved', () {
    final v60 = catalog.methods.firstWhere((m) => m.code == 'v60');
    expect(v60.kind, 'pour_over');
    expect(v60.variables.every((v) => !v.containsKey('ref')), isTrue);
    expect(v60.variables.map((v) => v['key']), contains('grind_setting'));
    expect(catalog.methods.map((m) => m.code), [
      'v60',
      'switch',
      'espresso',
      'cafe',
    ]);
  });

  test('recipes: phases, ratio and method codes', () {
    final methodCodes = catalog.methods.map((m) => m.code).toSet();
    for (final r in catalog.recipes) {
      expect(methodCodes, contains(r.method), reason: r.code);
      expect(r.ratio, greaterThan(1), reason: r.code);
      expect(r.targetTime, isNotNull, reason: r.code);
      expect(r.targetTime!.min, lessThanOrEqualTo(r.targetTime!.max));
      if (r.method == 'espresso') {
        expect(r.doseG, isNotNull, reason: r.code);
      } else {
        expect(r.phases, isNotEmpty, reason: r.code);
      }
    }
    final classic = catalog.recipes.firstWhere(
      (r) => r.code == 'espresso_classic',
    );
    expect(classic.targetTime, (min: 25, max: 32));
    expect(classic.doseG, 18);
    expect(catalog.versions.keys, containsAll(seedFiles));
  });

  test('a missing file is named in the error', () {
    final files = seedJson()..remove('recipes');
    expect(
      () => SeedCatalog.fromJson(files),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('recipes.json'),
        ),
      ),
    );
  });

  test('a malformed file is named in the error', () {
    final files = seedJson();
    files['tasting'] = {...files['tasting']!, 'attributes': 'nope'};
    expect(
      () => SeedCatalog.fromJson(files),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('tasting.json'),
        ),
      ),
    );
  });

  test('an unknown shared variable ref fails loudly', () {
    final files = seedJson();
    final methods = files['methods']!;
    final first = Map<String, dynamic>.of(
      (methods['methods'] as List).first as Map<String, dynamic>,
    );
    first['variables'] = [
      {'ref': 'does_not_exist'},
    ];
    files['methods'] = {
      ...methods,
      'methods': [first],
    };
    expect(() => SeedCatalog.fromJson(files), throwsFormatException);
  });

  group('search folding', () {
    test('ignores case and accents', () {
      expect(foldForSearch('  Éthiopie '), 'ethiopie');
      final et = catalog.countries.firstWhere((c) => c.code == 'ET');
      expect(et.matches('ETHIO'), isTrue);
      expect(et.matches('éthio'), isTrue);
      expect(et.matches(''), isTrue);
      expect(et.matches('kenya'), isFalse);
    });

    test('labels fall back to English outside French', () {
      final et = catalog.countries.firstWhere((c) => c.code == 'ET');
      expect(et.label.of(en), 'Ethiopia');
      expect(et.label.of(const Locale('de')), 'Ethiopia');
    });
  });
}
