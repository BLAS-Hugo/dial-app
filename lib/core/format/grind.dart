/// Grinder setting notation for stepped grinders: `rotation.click`.
///
/// A KINGrinder K6 has 60 clicks per rotation, so 80 clicks is `1.20`.
/// Clicks are what we store; this is only display and parsing.
class GrindNotation {
  const GrindNotation({required this.clicksPerRotation})
    : assert(clicksPerRotation > 0);

  final int clicksPerRotation;

  int get _clickDigits => (clicksPerRotation - 1).toString().length;

  String format(int clicks) {
    final rotations = clicks ~/ clicksPerRotation;
    final rest = clicks % clicksPerRotation;
    return '$rotations.${rest.toString().padLeft(_clickDigits, '0')}';
  }

  /// Parses `1.20`, `1.2` (read as 1 rotation 20 clicks), `1` or `0.05`.
  /// Returns null when the click part is out of range.
  int? parse(String input) {
    final text = input.trim().replaceAll(',', '.');
    final match = RegExp(r'^(\d+)(?:\.(\d*))?$').firstMatch(text);
    if (match == null) return null;
    final rotations = int.parse(match.group(1)!);
    var clickText = match.group(2) ?? '';
    if (clickText.isEmpty) return rotations * clicksPerRotation;
    if (clickText.length > _clickDigits) return null;
    clickText = clickText.padRight(_clickDigits, '0');
    final clicks = int.parse(clickText);
    if (clicks >= clicksPerRotation) return null;
    return rotations * clicksPerRotation + clicks;
  }
}
