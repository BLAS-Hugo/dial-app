/// What makes two beans alike, for a new bag's starting recipe.
class BeanFacts {
  const BeanFacts({
    required this.id,
    this.roasterId,
    this.process,
    this.processFamily,
    this.roastStep,
    this.countries = const {},
    this.varieties = const {},
    this.decaf = false,
  });

  final String id;
  final String? roasterId;
  final String? process;

  /// `washed`, `natural`, `honey`... (the process's family).
  final String? processFamily;

  /// 1 (very light) to 6 (dark).
  final int? roastStep;
  final Set<String> countries;
  final Set<String> varieties;
  final bool decaf;
}

/// Feature weights. Roast and process change extraction the most.
const _roast = 0.3;
const _process = 0.25;
const _country = 0.2;
const _variety = 0.1;
const _roaster = 0.15;

/// Similarity of two beans, 0 (nothing in common) to 1 (same bean).
///
/// Each feature known on both sides scores 0..1 and counts with its
/// weight; unknown features drop out of the average, but the result is
/// scaled by how much was known (half the weight known caps it at 0.5),
/// so two beans with only a roaster in common never look alike. A
/// decaf/caf mismatch halves it.
double beanSimilarity(BeanFacts a, BeanFacts b) {
  if (a.id == b.id) return 1;
  var weight = 0.0;
  var score = 0.0;
  void add(double w, double s) {
    weight += w;
    score += w * s;
  }

  if (a.roastStep != null && b.roastStep != null) {
    add(_roast, 1 - (a.roastStep! - b.roastStep!).abs() / 5);
  }
  if (a.process != null && b.process != null) {
    add(
      _process,
      a.process == b.process
          ? 1
          : (a.processFamily != null && a.processFamily == b.processFamily
                ? 0.6
                : 0),
    );
  }
  if (a.countries.isNotEmpty && b.countries.isNotEmpty) {
    add(_country, _jaccard(a.countries, b.countries));
  }
  if (a.varieties.isNotEmpty && b.varieties.isNotEmpty) {
    add(_variety, _jaccard(a.varieties, b.varieties));
  }
  if (a.roasterId != null && b.roasterId != null) {
    add(_roaster, a.roasterId == b.roasterId ? 1 : 0);
  }
  if (weight == 0) return 0;
  const total = _roast + _process + _country + _variety + _roaster;
  final known = weight / total;
  final s = (score / weight) * known.clamp(0, 1);
  return a.decaf == b.decaf ? s : s / 2;
}

double _jaccard(Set<String> a, Set<String> b) =>
    a.intersection(b).length / a.union(b).length;

/// A past bean's reference cup on the method, with its similarity.
class PriorRef {
  const PriorRef({
    required this.beanId,
    required this.cupId,
    required this.similarity,
    this.doseG,
    this.outG,
    this.grinderId,
    this.grind,
    this.tempC,
  });

  final String beanId;
  final String cupId;
  final double similarity;
  final double? doseG;

  /// Water (filter) or yield (espresso).
  final double? outG;
  final String? grinderId;
  final int? grind;
  final double? tempC;
}

/// A starting recipe for a new bag, and the beans it came from.
class PriorRecipe {
  const PriorRecipe({
    required this.refs,
    required this.weight,
    this.doseG,
    this.outG,
    this.grind,
    this.tempC,
  });

  /// The most similar beans used, most similar first.
  final List<PriorRef> refs;

  /// How far the values moved from the default, 0..1.
  final double weight;
  final double? doseG;
  final double? outG;
  final int? grind;
  final double? tempC;
}

/// Beans below this similarity are not used.
const minPriorSimilarity = 0.4;

/// A starting recipe from the [maxRefs] most similar [refs], shrunk
/// towards the method default: each value moves from the default by
/// `Σs / (Σs + lambda)` of the way to the similarity-weighted mean, so
/// one middling match nudges and three close ones mostly decide. Grind
/// only reads cups from [grinderId] (other grinders' numbers mean
/// something else). Null when no bean is similar enough.
PriorRecipe? priorRecipe(
  Iterable<PriorRef> refs, {
  double? defaultDoseG,
  double? defaultOutG,
  int? defaultGrind,
  double? defaultTempC,
  String? grinderId,
  int maxRefs = 3,
  double lambda = 1,
  double minSimilarity = minPriorSimilarity,
}) {
  final used = [
    for (final r in refs)
      if (r.similarity >= minSimilarity) r,
  ]..sort((a, b) => b.similarity.compareTo(a.similarity));
  final top = used.take(maxRefs).toList();
  if (top.isEmpty) return null;

  /// Weighted mean of [value] over the refs that have it, shrunk from
  /// [fallback]; with no fallback the mean itself.
  (double?, double) blend(
    double? Function(PriorRef) value,
    double? fallback, {
    bool Function(PriorRef)? where,
  }) {
    var sw = 0.0;
    var sum = 0.0;
    for (final r in top) {
      final v = value(r);
      if (v == null || (where != null && !where(r))) continue;
      sw += r.similarity;
      sum += r.similarity * v;
    }
    if (sw == 0) return (fallback, 0);
    final mean = sum / sw;
    final k = sw / (sw + lambda);
    return (fallback == null ? mean : fallback + k * (mean - fallback), k);
  }

  final (dose, kDose) = blend((r) => r.doseG, defaultDoseG);
  final defaultRatio = defaultDoseG == null || defaultOutG == null
      ? null
      : defaultOutG / defaultDoseG;
  final (ratio, _) = blend(
    (r) => r.doseG == null || r.outG == null || r.doseG == 0
        ? null
        : r.outG! / r.doseG!,
    defaultRatio,
  );
  final (grind, _) = blend(
    (r) => r.grind?.toDouble(),
    defaultGrind?.toDouble(),
    where: (r) => grinderId != null && r.grinderId == grinderId,
  );
  final (temp, _) = blend((r) => r.tempC, defaultTempC);

  double round(double v, double step) => (v / step).round() * step;
  final roundedDose = dose == null ? null : round(dose, 0.1);
  final out = roundedDose == null || ratio == null ? null : roundedDose * ratio;
  return PriorRecipe(
    refs: top,
    weight: kDose,
    doseG: roundedDose,
    outG: out == null ? null : round(out, out >= 100 ? 1 : 0.5),
    grind: grind?.round(),
    tempC: temp == null ? null : round(temp, 0.5),
  );
}
