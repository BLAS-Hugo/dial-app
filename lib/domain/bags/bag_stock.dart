import '../../core/db/app_database.dart';

/// Dose assumed before a bag has any cup, in grams.
const defaultDoseG = 15.0;

/// Stock of one bag, derived from its ledger. Never stored.
class BagStock {
  const BagStock({
    required this.initialG,
    required this.remainingG,
    this.typicalDoseG = defaultDoseG,
    this.lowStockDoses = 2,
  });

  final double initialG;

  /// Sum of the bag's live ledger entries.
  final double remainingG;

  /// Average dose of the bag's recent cups, or [defaultDoseG].
  final double typicalDoseG;

  /// The bean's warning threshold, in doses.
  final int lowStockDoses;

  /// 0..1 for the stock bar.
  double get fraction =>
      initialG <= 0 ? 0 : (remainingG / initialG).clamp(0, 1).toDouble();

  /// Whole doses left at the typical dose.
  int get dosesLeft => typicalDoseG <= 0
      ? 0
      : (remainingG / typicalDoseG).floor().clamp(0, 1 << 30);

  bool get isEmpty => remainingG < 0.5;

  /// Low when fewer than [lowStockDoses] doses are left (but not empty).
  bool get isLow => !isEmpty && remainingG < lowStockDoses * typicalDoseG;

  /// Ledger delta that makes stock match a weighed amount of beans.
  double correctionFor(double weighedG) =>
      ((weighedG - remainingG) * 10).roundToDouble() / 10;
}

/// What the bag card shows, from status and stock.
enum BagCardState { sealed, open, low, frozen, finished }

BagCardState cardState(BagStatus status, BagStock stock) => switch (status) {
  BagStatus.finished => BagCardState.finished,
  BagStatus.frozen => BagCardState.frozen,
  BagStatus.sealed => BagCardState.sealed,
  BagStatus.open when stock.isEmpty || stock.isLow => BagCardState.low,
  BagStatus.open => BagCardState.open,
};

/// Days since roast, not counting time spent in the freezer (frozen
/// coffee barely ages). Whole days, never negative.
int daysOffRoast(
  DateTime roastDate,
  DateTime now, {
  List<FreezePeriod> freezes = const [],
}) {
  final age = now.difference(roastDate) - frozenFor(freezes, now);
  return age.isNegative ? 0 : age.inDays;
}

/// Time spent in the freezer up to [now]; an open period counts until
/// [now]. Overlapping periods (a split copies its parent's) count once.
Duration frozenFor(List<FreezePeriod> freezes, DateTime now) {
  final spans = [
    for (final f in freezes)
      if (f.frozenAt.isBefore(now))
        (
          f.frozenAt,
          (f.thawedAt == null || f.thawedAt!.isAfter(now)) ? now : f.thawedAt!,
        ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  var total = Duration.zero;
  DateTime? end;
  for (final (from, to) in spans) {
    final start = end != null && from.isBefore(end) ? end : from;
    if (to.isAfter(start)) {
      total += to.difference(start);
      end = to;
    }
  }
  return total;
}

/// Average of the last [take] doses, or [defaultDoseG] without cups.
double typicalDose(Iterable<double> recentDoses, {int take = 5}) {
  final doses = recentDoses.where((d) => d > 0).take(take).toList();
  if (doses.isEmpty) return defaultDoseG;
  return doses.reduce((a, b) => a + b) / doses.length;
}
