import 'package:dial/core/format/grind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const k6 = GrindNotation(clicksPerRotation: 60);

  group('format', () {
    test('K6 filter and espresso settings', () {
      expect(k6.format(80), '1.20');
      expect(k6.format(30), '0.30');
      expect(k6.format(120), '2.00');
      expect(k6.format(65), '1.05');
    });

    test('single-digit click grinders', () {
      const g = GrindNotation(clicksPerRotation: 8);
      expect(g.format(10), '1.2');
    });
  });

  group('parse', () {
    test('round-trips format', () {
      for (var c = 0; c < 240; c++) {
        expect(k6.parse(k6.format(c)), c);
      }
    });

    test('accepts short and comma input', () {
      expect(k6.parse('1.2'), 80);
      expect(k6.parse('1,15'), 75);
      expect(k6.parse('2'), 120);
      expect(k6.parse('1.'), 60);
    });

    test('rejects out of range or junk', () {
      expect(k6.parse('1.60'), isNull);
      expect(k6.parse('1.234'), isNull);
      expect(k6.parse('abc'), isNull);
      expect(k6.parse(''), isNull);
    });
  });
}
