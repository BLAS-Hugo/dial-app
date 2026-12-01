import 'package:coffee_engine/coffee_engine.dart';
import 'package:test/test.dart';

void main() {
  test('38 g at 15 g 1:16 gives the 3 documented options', () {
    final o = lastDoses(
      remainingG: 38,
      usualDoseG: 15,
      ratio: 16,
      family: BrewFamily.filter,
    );
    expect(o, hasLength(3));
    expect(
      (o[0].cups, o[0].doseG, o[0].waterG, o[0].leftoverG),
      (2, 19.0, 304.0, 0.0),
    );
    expect(o[0].grindHint, 1, reason: 'bigger dose, a touch coarser');
    expect(
      (o[1].cups, o[1].doseG, o[1].waterG, o[1].leftoverG),
      (3, 12.7, 203.0, 0.0),
    );
    expect(o[1].grindHint, -1);
    expect(o[2].asUsual, isTrue);
    expect(
      (o[2].cups, o[2].doseG, o[2].waterG, o[2].leftoverG),
      (2, 15.0, 240.0, 8.0),
    );
  });

  test('espresso: the basket fixes the dose, "2 shots left, 2 g spare"', () {
    final o = lastDoses(
      remainingG: 38,
      usualDoseG: 18,
      ratio: 2,
      family: BrewFamily.espresso,
    );
    expect(o.single.asUsual, isTrue);
    expect(o.single.cups, 2);
    expect(o.single.leftoverG, 2);
    expect(o.single.waterG, 36);
  });

  test('quiet with 3 doses or more, or less than one minimum dose', () {
    List<LastDoseOption> at(double g) => lastDoses(
      remainingG: g,
      usualDoseG: 15,
      ratio: 16,
      family: BrewFamily.filter,
    );
    expect(at(45), isEmpty);
    expect(at(100), isEmpty);
    expect(at(4), isEmpty);
    expect(at(44.9), isNotEmpty);
  });

  test('splits stay inside the method dose range', () {
    final o = lastDoses(
      remainingG: 19,
      usualDoseG: 17,
      ratio: 16,
      family: BrewFamily.filter,
      minDoseG: 10,
    );
    // 1 × 19 g fits; 2 × 9.5 g is under the 10 g minimum. 2 g left as usual.
    expect(o.map((x) => (x.cups, x.doseG)), [(1, 19.0), (1, 17.0)]);
    expect(o.last.asUsual, isTrue);
  });

  test('no "as usual" when it leaves nothing', () {
    final o = lastDoses(
      remainingG: 30,
      usualDoseG: 15,
      ratio: 16,
      family: BrewFamily.filter,
    );
    expect(o.where((x) => x.asUsual), isEmpty);
    expect(o.first.cups, 2);
    expect(o.first.grindHint, 0);
  });

  test('less than one usual dose: one cup with all of it', () {
    final o = lastDoses(
      remainingG: 11,
      usualDoseG: 15,
      ratio: 16,
      family: BrewFamily.filter,
    );
    expect(o.map((x) => (x.cups, x.doseG, x.waterG)), [(1, 11.0, 176.0)]);
    expect(
      lastDoses(
        remainingG: 11,
        usualDoseG: 18,
        ratio: 2,
        family: BrewFamily.espresso,
      ),
      isEmpty,
    );
  });
}
