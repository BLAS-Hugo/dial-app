import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/beans/bean_draft.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';

void main() {
  late SeedCatalog catalog;
  setUpAll(() => catalog = seedCatalog());

  const minimal = BeanDraft(
    roaster: NewRoaster('Belleville'),
    name: 'Kenya Gatomboya',
  );

  group('validation', () {
    test('roaster and name are enough', () {
      expect(minimal.validate(), isEmpty);
    });

    test('missing roaster and blank name', () {
      expect(const BeanDraft(name: '  ').validate(), [
        BeanField.roaster,
        BeanField.name,
      ]);
      expect(const BeanDraft(roaster: NewRoaster(' '), name: 'x').validate(), [
        BeanField.roaster,
      ]);
    });

    test('Agtron and roast step bounds', () {
      expect(minimal.copyWith(agtron: const Value(151)).validate(), [
        BeanField.agtron,
      ]);
      expect(minimal.copyWith(roastStep: const Value(7)).validate(), [
        BeanField.roastStep,
      ]);
    });
  });

  group('Agtron → roast step', () {
    test('picks the step whose range holds the reading', () {
      final d = minimal.withAgtron(95, catalog);
      expect(d.agtron, 95);
      expect(d.roastStep, 1);
      final dark = minimal.withAgtron(30, catalog);
      expect(dark.roastStep, greaterThanOrEqualTo(5));
    });

    test('every reading 0..150 maps to some step', () {
      for (var a = 0; a <= 150; a += 5) {
        expect(catalog.roastStepForAgtron(a), isNotNull, reason: '$a');
      }
    });

    test('keeps a hand-picked step', () {
      final d = minimal
          .copyWith(roastStep: const Value(4))
          .withAgtron(95, catalog, keepStep: true);
      expect(d.roastStep, 4);
      expect(d.agtron, 95);
    });

    test('clearing Agtron keeps the step', () {
      final d = minimal.withAgtron(95, catalog).withAgtron(null, catalog);
      expect(d.agtron, isNull);
      expect(d.roastStep, 1);
    });
  });

  test('detailCount counts optional fields that hold a value', () {
    expect(minimal.detailCount, 0);
    final d = minimal.copyWith(
      countries: {'KE'},
      region: const Value('Nyeri'),
      decaf: true,
      roasterNotes: {'blackcurrant'},
    );
    expect(d.detailCount, 4);
  });

  test('toCompanion trims and nulls blank text, drops decaf method', () {
    final c = minimal
        .copyWith(
          name: '  Kenya  ',
          region: const Value('   '),
          farm: const Value(' Gatomboya '),
          decafMethod: const Value('swiss_water'),
          roastIntent: const Value(RoastIntent.filter),
        )
        .toCompanion('r1');
    expect(c.name.value, 'Kenya');
    expect(c.region.value, isNull);
    expect(c.farm.value, 'Gatomboya');
    expect(c.decafMethod.value, isNull, reason: 'not decaf');
    expect(c.roastIntent.value, RoastIntent.filter);
  });
}
