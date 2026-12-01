import 'dart:math' as math;

/// Number of decimals a step needs: 0.1 → 1, 0.25 → 2, 5 → 0.
int decimalsOf(double step) {
  final text = step.toString();
  if (text.contains('e')) return 10;
  final dot = text.indexOf('.');
  if (dot < 0) return 0;
  final frac = text.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '');
  return frac.length;
}

/// Rounds [value] to [decimals] places without float noise (0.1 + 0.2).
double roundTo(double value, int decimals) {
  final f = math.pow(10, decimals);
  return (value * f).roundToDouble() / f;
}

/// Bounds and grid for one numeric field.
class StepRange {
  const StepRange({required this.min, required this.max, required this.step})
    : assert(min <= max),
      assert(step > 0);

  final double min;
  final double max;

  /// Grid the value snaps to (e.g. 0.1 g, 1 click, 0.25 bean).
  final double step;

  int get decimals => decimalsOf(step);

  double clamp(double value) => value.clamp(min, max).toDouble();

  /// Nearest grid point from [min], clamped.
  double snap(double value) {
    final steps = ((value - min) / step).roundToDouble();
    return clamp(roundTo(min + steps * step, decimals));
  }

  /// [value] moved by [delta] (any multiple of the grid), snapped and
  /// clamped.
  double nudge(double value, double delta) =>
      snap(roundTo(value + delta, math.max(decimals, decimalsOf(delta.abs()))));

  /// Display text: no trailing ".0" for whole values on an integer grid.
  String format(double value) => value.toStringAsFixed(decimals);
}

/// Long-press repeat timing: starts slow, speeds up, floors at [fastest].
Duration repeatDelay(
  int tick, {
  Duration first = const Duration(milliseconds: 400),
  Duration fastest = const Duration(milliseconds: 50),
}) {
  final ms = first.inMilliseconds * math.pow(0.8, tick);
  return Duration(milliseconds: math.max(fastest.inMilliseconds, ms.round()));
}

/// Applies a typed numpad key to the current text. Returns the new text.
/// Keys are digits, `.`, and `⌫`. Caps the decimals at [maxDecimals].
String applyNumpadKey(String text, String key, {required int maxDecimals}) {
  if (key == '⌫') {
    return text.isEmpty ? text : text.substring(0, text.length - 1);
  }
  if (key == '.') {
    if (maxDecimals == 0 || text.contains('.')) return text;
    return text.isEmpty ? '0.' : '$text.';
  }
  final dot = text.indexOf('.');
  if (dot >= 0 && text.length - dot - 1 >= maxDecimals) return text;
  if (text == '0') return key;
  if (text.length >= 7) return text;
  return '$text$key';
}
