import 'config.dart';
import 'hit_rates.dart';
import 'model.dart';

/// Layer 1 of the dial-in: rules read the latest cups of one bag on one
/// method and offer one to three options, each changing one variable, each
/// with its reason and confidence.
///
/// - Flags first, attributes when a cup has none.
/// - Only variables the gear can change (no temperature on a basic kettle).
/// - Never a direction that already made this bag worse; "back to best"
///   instead.
/// - Age-aware: rest a very fresh bag first, grind finer first when stale.
/// - Milk drinks only count when they carry a flag (or [EngineInput.includeMilk]).
class CoffeeEngine {
  CoffeeEngine([EngineConfig? config])
    : config = config ?? EngineConfig.fromJson(defaultEngineConfig);

  final EngineConfig config;

  static const maxOptions = 3;

  /// The cups the rules may read, oldest first.
  List<EngineCup> usable(EngineInput input) => [
    for (final c in input.cups)
      if (!c.excluded && (!c.milk || input.includeMilk || c.flags.isNotEmpty))
        c,
  ];

  /// What [cup] says, or null when it says nothing to fix.
  Diagnosis? diagnose(EngineCup cup) {
    final f = cup.flags;
    Strength? strength;
    if (f.contains(TasteFlag.light) != f.contains(TasteFlag.heavy)) {
      strength = f.contains(TasteFlag.light) ? Strength.light : Strength.heavy;
    }
    if (f.isNotEmpty) {
      final sour = f.contains(TasteFlag.sour);
      final bitter = f.contains(TasteFlag.bitter);
      final taste = f.contains(TasteFlag.astringent)
          ? Taste.astringent
          : sour && bitter
          // Both at once is uneven extraction: no single direction fixes it.
          ? null
          : sour
          ? Taste.sour
          : bitter
          ? Taste.bitter
          : f.contains(TasteFlag.flat)
          ? Taste.flat
          : strength != null
          ? Taste.balanced
          : null;
      return taste == null ? null : Diagnosis(taste, strength);
    }
    return _fromAttributes(cup.attributes);
  }

  Diagnosis? _fromAttributes(Map<String, double> a) {
    final t = config.attributes;
    bool atLeast(String attr, String key) =>
        (a[attr] ?? double.negativeInfinity) >= t[key]!;
    bool atMost(String attr, String key) =>
        (a[attr] ?? double.infinity) <= t[key]!;
    final strength = atMost('body', 'lightBody')
        ? Strength.light
        : atLeast('body', 'heavyBody')
        ? Strength.heavy
        : null;
    final sour =
        atLeast('acidity', 'sourAcidity') ||
        (atLeast('acidity', 'sourAcidityWithLowSweetness') &&
            atMost('sweetness', 'lowSweetness'));
    final bitter = atLeast('bitterness', 'bitterness');
    final taste = atLeast('astringency', 'astringency')
        ? Taste.astringent
        : sour && bitter
        ? null
        : sour
        ? Taste.sour
        : bitter
        ? Taste.bitter
        : strength != null
        ? Taste.balanced
        : null;
    return taste == null ? null : Diagnosis(taste, strength);
  }

  List<EngineOption> suggest(EngineInput input) {
    final cups = usable(input);
    if (cups.isEmpty) return const [];
    final latest = cups.last;
    final age = input.effectiveAgeDays;
    final multi = input.changedVariables > 1;
    final diagnosis = diagnose(latest);

    if (diagnosis == null) {
      final keeper =
          latest.flags.isEmpty && (latest.grade ?? 0) >= config.keepGrade;
      if (!keeper) return const [];
      final streak = _streak(
        cups,
        (c) => c.flags.isEmpty && (c.grade ?? 0) >= config.keepGrade,
      );
      return applyHitRates([
        EngineOption(
          variable: Variable.keep,
          reason: Reason(ruleId: 'keep', cups: streak, multiChange: multi),
          confidence: _confidence(streak, multi),
        ),
      ], input.hitRates);
    }

    final streak = _streak(cups, (c) => diagnose(c) == diagnosis);
    final confidence = _confidence(streak, multi);
    final worse = worsenedDirections(cups);
    final avoided = <({Variable variable, int direction})>[];
    final options = <EngineOption>[];

    for (final step in config.stepsFor(diagnosis, input.family)) {
      final change = _change(step, latest.brew, input);
      if (change == null) continue;
      final key = (variable: step.variable, direction: change.direction);
      if (worse.contains(key)) {
        avoided.add(key);
        continue;
      }
      final stale =
          step.variable == Variable.grind &&
          change.direction == _finer(input.gear) &&
          age != null &&
          age > config.staleDays;
      options.add(
        EngineOption(
          variable: step.variable,
          direction: change.direction,
          towards: step.variable == Variable.rest ? null : step.direction,
          from: change.from,
          to: change.to,
          reason: Reason(
            ruleId: diagnosis.ruleId,
            cups: streak,
            ageDays: step.variable == Variable.rest || stale ? age : null,
            multiChange: multi,
          ),
          confidence: step.variable == Variable.rest
              ? Confidence.likely
              : confidence,
        ),
      );
    }

    // Stale beans need finer grinding: put that first.
    if (age != null && age > config.staleDays) {
      final i = options.indexWhere((o) => o.reason.ageDays != null);
      if (i > 0) options.insert(0, options.removeAt(i));
    }

    if (avoided.isNotEmpty) {
      final best = bestCup(cups, excluding: latest);
      if (best != null && (best.grade ?? 0) > (latest.grade ?? 0)) {
        options.add(
          EngineOption(
            variable: Variable.backToBest,
            cupId: best.id,
            reason: Reason(
              ruleId: 'back_to_best',
              cups: streak,
              multiChange: multi,
              avoided: avoided,
            ),
            confidence: Confidence.likely,
          ),
        );
      }
    }

    // A very fresh bag may just need to rest: say so first.
    if (age != null &&
        age < config.restDays &&
        options.every((o) => o.variable != Variable.rest)) {
      options.insert(
        0,
        EngineOption(
          variable: Variable.rest,
          reason: Reason(ruleId: 'rest', cups: streak, ageDays: age),
          confidence: Confidence.likely,
        ),
      );
    }

    return applyHitRates(options, input.hitRates).take(maxOptions).toList();
  }

  /// Highest-graded cup, the most recent on ties.
  EngineCup? bestCup(List<EngineCup> cups, {EngineCup? excluding}) {
    EngineCup? best;
    for (final c in cups) {
      if (identical(c, excluding) || c.grade == null) continue;
      if (best == null || c.grade! >= best.grade!) best = c;
    }
    return best;
  }

  /// Every (variable, direction) whose change was followed by a lower grade
  /// on the next cup of this bag.
  Set<({Variable variable, int direction})> worsenedDirections(
    List<EngineCup> cups,
  ) {
    final worse = <({Variable variable, int direction})>{};
    for (var i = 1; i < cups.length; i++) {
      final a = cups[i - 1];
      final b = cups[i];
      if (a.grade == null || b.grade == null || b.grade! >= a.grade!) continue;
      for (final (v, d) in changes(a.brew, b.brew)) {
        worse.add((variable: v, direction: d));
      }
    }
    return worse;
  }

  /// What moved between two brews, with the sign of each move.
  List<(Variable, int)> changes(Brew a, Brew b) {
    int? sign(num? x, num? y) => x == null || y == null || (y - x).abs() < 1e-9
        ? null
        : (y > x ? 1 : -1);
    final out = <(Variable, int)>[];
    if (sign(a.grindSetting, b.grindSetting) case final s?) {
      out.add((Variable.grind, s));
    }
    final dose = sign(a.doseG, b.doseG);
    if (dose != null) out.add((Variable.dose, dose));
    final water = sign(a.outG, b.outG);
    if (water != null) {
      out.add((Variable.yieldG, water));
      // Same dose, more water: a wider ratio.
      if (dose == null) out.add((Variable.ratio, water));
    }
    if (sign(a.tempC, b.tempC) case final s?) {
      out.add((Variable.temperature, s));
    }
    if (a.agitation != null &&
        b.agitation != null &&
        a.agitation != b.agitation) {
      out.add((
        Variable.agitation,
        _agitation.indexOf(b.agitation!) > _agitation.indexOf(a.agitation!)
            ? 1
            : -1,
      ));
    }
    return out;
  }

  /// Agitation from gentlest to strongest.
  static const _agitation = ['none', 'swirl', 'stir', 'swirl_and_stir'];

  int _finer(EngineGear g) => g.finerIsLower ? -1 : 1;

  ({int direction, Object? from, Object? to})? _change(
    RuleStep step,
    Brew brew,
    EngineInput input,
  ) {
    final gear = input.gear;
    switch (step.variable) {
      case Variable.grind:
        final from = brew.grindSetting;
        final size = gear.grindStep;
        if (from == null || size == null) return null;
        final d = step.direction == 'finer' ? _finer(gear) : -_finer(gear);
        var to = from + d * size;
        if (gear.grindMin case final min?) to = to < min ? min : to;
        if (gear.grindMax case final max?) to = to > max ? max : to;
        return to == from ? null : (direction: d, from: from, to: to);
      case Variable.ratio:
        final dose = brew.doseG;
        final ratio = brew.ratio;
        if (dose == null || ratio == null) return null;
        final d = step.direction == 'tighter' ? -1 : 1;
        final r = config.waterRoundG;
        final to = ((dose * (ratio + d * config.ratioStep)) / r).round() * r;
        return to == brew.outG
            ? null
            : (direction: d, from: brew.outG, to: to.toDouble());
      case Variable.dose:
        final from = brew.doseG;
        if (from == null) return null;
        final d = step.direction == 'lower' ? -1 : 1;
        return (direction: d, from: from, to: _r1(from + d * config.doseStepG));
      case Variable.yieldG:
        final from = brew.outG;
        if (from == null) return null;
        final d = step.direction == 'shorter' ? -1 : 1;
        return (
          direction: d,
          from: from,
          to: _r1(from + d * config.yieldStepG),
        );
      case Variable.temperature:
        final d = step.direction == 'cooler' ? -1 : 1;
        switch (gear.tempControl) {
          case TempControl.none:
            return null;
          case TempControl.levels:
            final i = gear.tempLevels.indexOf(brew.tempLevel ?? '');
            final j = i + d;
            if (i < 0 || j < 0 || j >= gear.tempLevels.length) return null;
            return (direction: d, from: brew.tempLevel, to: gear.tempLevels[j]);
          case TempControl.precise:
            final from = brew.tempC;
            if (from == null) return null;
            final to = (from + d * config.tempStepC).clamp(40, 100).toDouble();
            return to == from ? null : (direction: d, from: from, to: to);
        }
      case Variable.agitation:
        final i = _agitation.indexOf(brew.agitation ?? 'none');
        if (i <= 0) return null;
        return (direction: -1, from: brew.agitation, to: _agitation[i - 1]);
      case Variable.rest:
        final age = input.effectiveAgeDays;
        if (age == null || age >= config.restDays) return null;
        return (direction: 0, from: null, to: null);
      case Variable.backToBest || Variable.keep:
        return null;
    }
  }

  static double _r1(double v) => (v * 10).roundToDouble() / 10;

  /// Consecutive cups from the newest that satisfy [test], at most 3.
  int _streak(List<EngineCup> cups, bool Function(EngineCup) test) {
    var n = 0;
    for (final c in cups.reversed) {
      if (!test(c) || n == 3) break;
      n++;
    }
    return n;
  }

  Confidence _confidence(int streak, bool multiChange) {
    final level = (streak.clamp(1, 3) - 1) - (multiChange ? 1 : 0);
    return Confidence.values[level.clamp(0, 2)];
  }
}
