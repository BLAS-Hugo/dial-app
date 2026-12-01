import 'model.dart';

/// One way to brew what is left in a bag.
class LastDoseOption {
  const LastDoseOption({
    required this.cups,
    required this.doseG,
    required this.waterG,
    required this.leftoverG,
    this.grindHint = 0,
    this.asUsual = false,
  });

  /// Cups (or shots) left with this split.
  final int cups;
  final double doseG;

  /// Water per cup for filter, yield per shot for espresso.
  final double waterG;

  /// Beans left over after these cups.
  final double leftoverG;

  /// A bigger dose usually wants a slightly coarser grind to keep the same
  /// brew time (+1), a smaller one finer (-1).
  final int grindHint;

  /// Your usual dose, with what it leaves behind.
  final bool asUsual;

  @override
  String toString() =>
      'LastDoseOption($cups × $doseG g, $waterG g, $leftoverG g left)';
}

/// Splits the last grams of a bag so nothing is left over.
///
/// Kicks in under [maxDoses] usual doses. For filter it offers equal
/// splits inside the method's dose range that keep the ratio (water
/// scales), then the usual dose with its leftover. For espresso the basket
/// fixes the dose, so it only says how many shots are left and what is
/// spare.
List<LastDoseOption> lastDoses({
  required double remainingG,
  required double usualDoseG,
  required double ratio,
  required BrewFamily family,
  double minDoseG = 5,
  double maxDoseG = 40,
  int maxDoses = 3,
  double grindHintThresholdG = 1,
}) {
  if (usualDoseG <= 0 || ratio <= 0) return const [];
  if (remainingG < minDoseG || remainingG >= maxDoses * usualDoseG) {
    return const [];
  }
  double r1(double v) => (v * 10).roundToDouble() / 10;
  final whole = (remainingG / usualDoseG).floor();
  final usual = LastDoseOption(
    cups: whole,
    doseG: usualDoseG,
    waterG: (usualDoseG * ratio).roundToDouble(),
    leftoverG: r1(remainingG - whole * usualDoseG),
    asUsual: true,
  );
  if (family == BrewFamily.espresso) {
    return whole == 0 ? const [] : [usual];
  }
  final options = <LastDoseOption>[];
  for (final cups in {if (whole > 0) whole, whole + 1}) {
    final dose = remainingG / cups;
    if (dose < minDoseG || dose > maxDoseG) continue;
    final diff = dose - usualDoseG;
    options.add(
      LastDoseOption(
        cups: cups,
        doseG: r1(dose),
        waterG: (r1(dose) * ratio).roundToDouble(),
        leftoverG: 0,
        grindHint: diff.abs() < grindHintThresholdG ? 0 : (diff > 0 ? 1 : -1),
      ),
    );
  }
  if (whole > 0 && usual.leftoverG >= 0.5) options.add(usual);
  return options;
}
