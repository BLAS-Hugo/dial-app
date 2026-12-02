import 'model.dart';

/// How often following one kind of option made the next cup better.
class HitRate {
  const HitRate({required this.followed, required this.better});

  /// Followed options with a known outcome.
  final int followed;

  /// Of those, how many made the next cup better.
  final int better;

  /// Success rate with a uniform prior (Laplace): 1 of 1 is 0.67, not 1,
  /// and an unknown option sits at 0.5.
  double get rate => (better + 1) / (followed + 2);

  @override
  bool operator ==(Object other) =>
      other is HitRate && other.followed == followed && other.better == better;

  @override
  int get hashCode => Object.hash(followed, better);

  @override
  String toString() => 'HitRate($better/$followed)';
}

/// Outcomes an option needs before its rate counts.
const minHitRateOutcomes = 3;

/// A rate from here up raises the confidence one level.
const hitRateUp = 0.6;

/// A rate from here down lowers it one level.
const hitRateDown = 0.35;

/// The key outcomes are counted under: the rule, the variable and its
/// direction word, e.g. `sour/grind/finer`.
String optionKey(String ruleId, String variable, String? towards) =>
    '$ruleId/$variable/${towards ?? ''}';

/// [options] with what you've seen of each: confidence one level up for
/// options that usually worked, one down for those that usually didn't
/// (once [minHitRateOutcomes] are known), then ranked by rate, best
/// first. Options fixing a recipe deviation stay first (a measured miss
/// outranks a habit), then a rest for a very fresh bag; "back to best"
/// stays last; ties keep the engine's order.
List<EngineOption> applyHitRates(
  List<EngineOption> options,
  Map<String, HitRate> rates,
) {
  if (rates.isEmpty) return options;
  EngineOption adjust(EngineOption o) {
    final hit = rates[o.key];
    if (hit == null || hit.followed < minHitRateOutcomes) {
      return hit == null ? o : o.withHitRate(hit, o.confidence);
    }
    final level =
        o.confidence.index +
        (hit.rate >= hitRateUp ? 1 : 0) -
        (hit.rate <= hitRateDown ? 1 : 0);
    return o.withHitRate(hit, Confidence.values[level.clamp(0, 2)]);
  }

  double score(EngineOption o) {
    final hit = o.hitRate;
    return hit == null || hit.followed < minHitRateOutcomes ? 0.5 : hit.rate;
  }

  final adjusted = [for (final o in options) adjust(o)];
  bool pinned(EngineOption o) =>
      o.reason.deviation != null || o.variable == Variable.rest;
  final head = [
    for (final o in adjusted)
      if (o.reason.deviation != null) o,
    for (final o in adjusted)
      if (o.reason.deviation == null && o.variable == Variable.rest) o,
  ];
  final tail = [
    for (final o in adjusted)
      if (o.variable == Variable.backToBest) o,
  ];
  final middle =
      [
        for (final (i, o) in adjusted.indexed)
          if (!pinned(o) && o.variable != Variable.backToBest) (i, o),
      ]..sort((a, b) {
        final s = score(b.$2).compareTo(score(a.$2));
        return s != 0 ? s : a.$1.compareTo(b.$1);
      });
  return [...head, for (final (_, o) in middle) o, ...tail];
}
