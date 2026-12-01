import 'package:dial/domain/flavour_family.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:dial/theme/dial_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', DialTheme.light),
    ('dark', DialTheme.dark),
  ]) {
    group(name, () {
      final s = theme.colorScheme;
      final t = theme.extension<DialTokens>()!;

      test('every flavour family has a colour', () {
        expect(t.flavour.keys.toSet(), FlavourFamily.values.toSet());
      });

      test('roast ramp has 6 steps, light to dark', () {
        expect(t.roast, hasLength(6));
        for (var i = 1; i < 6; i++) {
          expect(
            t.roast[i].computeLuminance(),
            lessThan(t.roast[i - 1].computeLuminance()),
          );
        }
      });

      test('text roles meet WCAG AA (4.5:1)', () {
        expect(_contrast(s.onSurface, s.surface), greaterThan(4.5));
        expect(_contrast(s.onSurfaceVariant, s.surface), greaterThan(4.5));
        expect(
          _contrast(s.onSurfaceVariant, s.surfaceContainerLow),
          greaterThan(4.5),
        );
        expect(_contrast(s.onPrimary, s.primary), greaterThan(4.5));
        expect(_contrast(t.onFlag, t.flag), greaterThan(4.5));
      });

      test('lerp is total', () {
        final other = name == 'light' ? DialTokens.dark : DialTokens.light;
        expect(t.lerp(other, 0.5).flavour.length, FlavourFamily.values.length);
      });
    });
  }
}
