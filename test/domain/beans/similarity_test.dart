import 'package:dial/domain/beans/similarity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const kenya = BeanFacts(
    id: 'kenya',
    roasterId: 'belleville',
    process: 'washed',
    processFamily: 'washed',
    roastStep: 2,
    countries: {'KE'},
    varieties: {'sl28', 'sl34'},
  );

  group('beanSimilarity', () {
    test('a bean is itself', () {
      expect(beanSimilarity(kenya, kenya), 1);
    });

    test('everything in common is 1, whatever the id', () {
      const twin = BeanFacts(
        id: 'other',
        roasterId: 'belleville',
        process: 'washed',
        processFamily: 'washed',
        roastStep: 2,
        countries: {'KE'},
        varieties: {'sl28', 'sl34'},
      );
      expect(beanSimilarity(kenya, twin), closeTo(1, 1e-9));
    });

    test('each feature by its weight', () {
      // Another roaster's washed Kenya one step darker, SL28 only:
      // roast 0.3 × 0.8, process 0.25 × 1, country 0.2 × 1,
      // variety 0.1 × 1/2, roaster 0.15 × 0 = 0.74 of 1.
      const other = BeanFacts(
        id: 'b',
        roasterId: 'lomi',
        process: 'washed',
        processFamily: 'washed',
        roastStep: 3,
        countries: {'KE'},
        varieties: {'sl28'},
      );
      expect(beanSimilarity(kenya, other), closeTo(0.74, 1e-9));
    });

    test('same process family scores 0.6 of the process weight', () {
      const a = BeanFacts(
        id: 'a',
        process: 'anaerobic_natural',
        processFamily: 'natural',
        roastStep: 2,
      );
      const b = BeanFacts(
        id: 'b',
        process: 'natural',
        processFamily: 'natural',
        roastStep: 2,
      );
      // Known: roast 0.3 × 1 + process 0.25 × 0.6 = 0.45 of 1.
      expect(beanSimilarity(a, b), closeTo(0.45, 1e-9));
    });

    test('blends overlap by Jaccard', () {
      const blend = BeanFacts(id: 'b', countries: {'KE', 'ET', 'CO'});
      const k = BeanFacts(id: 'k', countries: {'KE'});
      // Country only: 0.2 × 1/3.
      expect(beanSimilarity(blend, k), closeTo(0.2 / 3, 1e-9));
    });

    test('little known means little similar', () {
      const a = BeanFacts(id: 'a', roasterId: 'r');
      const b = BeanFacts(id: 'b', roasterId: 'r');
      expect(beanSimilarity(a, b), closeTo(0.15, 1e-9));
      expect(beanSimilarity(a, const BeanFacts(id: 'c')), 0);
    });

    test('decaf against caf halves it', () {
      const decaf = BeanFacts(
        id: 'd',
        roasterId: 'belleville',
        process: 'washed',
        processFamily: 'washed',
        roastStep: 2,
        countries: {'KE'},
        varieties: {'sl28', 'sl34'},
        decaf: true,
      );
      expect(beanSimilarity(kenya, decaf), closeTo(0.5, 1e-9));
    });
  });

  group('priorRecipe', () {
    PriorRef ref(
      double s, {
      double dose = 18,
      double out = 270,
      String grinder = 'k6',
      int grind = 90,
      double? temp,
      String id = 'x',
    }) => PriorRef(
      beanId: id,
      cupId: 'cup-$id',
      similarity: s,
      doseG: dose,
      outG: out,
      grinderId: grinder,
      grind: grind,
      tempC: temp,
    );

    test('one perfect match moves half way from the default', () {
      final p = priorRecipe(
        [ref(1)],
        defaultDoseG: 15,
        defaultOutG: 250,
        defaultGrind: 100,
        grinderId: 'k6',
      )!;
      // k = 1 / (1 + 1) = 0.5.
      expect(p.weight, 0.5);
      expect(p.doseG, closeTo(16.5, 1e-9));
      // Ratio 16.67 → 15 halves to 15.83; 16.5 × 15.83 = 261.25.
      expect(p.outG, 261);
      expect(p.grind, 95);
      expect(p.refs.single.cupId, 'cup-x');
    });

    test('three close matches mostly decide', () {
      final p = priorRecipe(
        [ref(0.9, id: 'a'), ref(0.9, id: 'b'), ref(0.9, id: 'c')],
        defaultDoseG: 15,
        defaultOutG: 250,
      )!;
      // k = 2.7 / 3.7.
      expect(p.weight, closeTo(2.7 / 3.7, 1e-9));
      expect(p.doseG, closeTo(17.2, 1e-9));
    });

    test('only the 3 most similar, and none under the threshold', () {
      final p = priorRecipe(
        [
          ref(0.5, id: 'low', dose: 30),
          ref(0.9, id: 'a'),
          ref(0.8, id: 'b'),
          ref(0.7, id: 'c'),
          ref(0.3, id: 'weak', dose: 40),
        ],
        defaultDoseG: 15,
        defaultOutG: 250,
      )!;
      expect(p.refs.map((r) => r.beanId), ['a', 'b', 'c']);
      expect(priorRecipe([ref(0.39)], defaultDoseG: 15), isNull);
      expect(priorRecipe(const [], defaultDoseG: 15), isNull);
    });

    test("other grinders' numbers are left out of the grind", () {
      final p = priorRecipe(
        [ref(1, grinder: 'comandante', grind: 25)],
        defaultDoseG: 15,
        defaultOutG: 250,
        defaultGrind: 100,
        grinderId: 'k6',
      )!;
      expect(p.grind, 100);
      expect(p.doseG, closeTo(16.5, 1e-9));
    });

    test('without a default, the weighted mean', () {
      final p = priorRecipe([
        ref(1, dose: 18, out: 36, temp: 93, id: 'a'),
        ref(0.5, dose: 15, out: 30, temp: 90, id: 'b'),
      ])!;
      expect(p.doseG, closeTo(17, 1e-9));
      // Ratio 2 everywhere; yields under 100 g round to 0.5 g.
      expect(p.outG, 34);
      expect(p.tempC, 92);
    });
  });
}
