import 'package:dial/ui/components/inputs/step_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decimalsOf', () {
    test('counts significant decimals', () {
      expect(decimalsOf(1), 0);
      expect(decimalsOf(5), 0);
      expect(decimalsOf(0.1), 1);
      expect(decimalsOf(0.5), 1);
      expect(decimalsOf(0.25), 2);
    });
  });

  group('StepRange', () {
    const dose = StepRange(min: 5, max: 40, step: 0.1);
    const grind = StepRange(min: 0, max: 180, step: 1);
    const rating = StepRange(min: 0.25, max: 5, step: 0.25);

    test('clamps to the bounds', () {
      expect(dose.clamp(2), 5);
      expect(dose.clamp(41), 40);
      expect(dose.clamp(15.5), 15.5);
    });

    test('snaps without float noise', () {
      expect(dose.snap(15.04), 15.0);
      expect(dose.snap(15.05), 15.1);
      expect(dose.nudge(0.1 + 0.2 + 14.7, 0), 15.0);
      expect(rating.snap(3.8), 3.75);
      expect(rating.snap(3.88), 4.0);
    });

    test('nudges by any step and stays in range', () {
      expect(dose.nudge(15, 0.1), 15.1);
      expect(dose.nudge(15, -1), 14);
      expect(dose.nudge(39.95, 1), 40);
      expect(dose.nudge(5.05, -1), 5);
      expect(grind.nudge(80, 4), 84);
      expect(grind.nudge(0, -1), 0);
    });

    test('many small nudges add up exactly', () {
      var v = 15.0;
      for (var i = 0; i < 30; i++) {
        v = dose.nudge(v, 0.1);
      }
      expect(v, 18.0);
    });

    test('format follows the grid', () {
      expect(dose.format(15), '15.0');
      expect(grind.format(80), '80');
      expect(rating.format(3.5), '3.50');
    });
  });

  group('repeatDelay', () {
    test('speeds up then floors', () {
      expect(repeatDelay(0), const Duration(milliseconds: 400));
      expect(repeatDelay(1) < repeatDelay(0), isTrue);
      expect(repeatDelay(100), const Duration(milliseconds: 50));
    });
  });

  group('applyNumpadKey', () {
    String type(String keys, {int decimals = 1}) => keys
        .split('')
        .fold('', (t, k) => applyNumpadKey(t, k, maxDecimals: decimals));

    test('digits, dot and backspace', () {
      expect(type('15.5'), '15.5');
      expect(type('.5'), '0.5');
      expect(type('1..5'), '1.5');
      expect(applyNumpadKey('15.5', '⌫', maxDecimals: 1), '15.');
      expect(applyNumpadKey('', '⌫', maxDecimals: 1), '');
    });

    test('caps decimals and drops leading zeros', () {
      expect(type('15.55'), '15.5');
      expect(type('15.5', decimals: 0), '155');
      expect(type('05'), '5');
      expect(type('1.205', decimals: 2), '1.20');
    });

    test('caps the length', () {
      expect(type('123456789', decimals: 0), '1234567');
    });
  });
}
