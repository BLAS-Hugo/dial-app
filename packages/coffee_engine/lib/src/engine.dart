import 'config.dart';
import 'hit_rates.dart';
import 'model.dart';

/// Layer 1 of the dial-in: rules read the latest cups of one bag on one
/// method and offer one to three options, each changing one variable, each
/// with its reason and confidence.
///
/// - The recipe first: when the brew missed its target (yield past or
///   short of it, time far off for the yield reached), that measured miss
///   is diagnosed before the tasting, and the tasting only refines it. No
///   option pushes further in the direction the brew already overshot.
/// - Flags and guided attributes are read together: a taste flag wins
///   over the attributes, a strength flag over the body score.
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

  /// What [cup] tastes like, or null when it says nothing to fix.
  Diagnosis? diagnose(EngineCup cup) {
    final f = cup.flags;
    final fromAttributes = _fromAttributes(cup.attributes);

    // Taste: a taste flag decides, even when it says "uneven" (sour and
    // bitter at once, which no single direction fixes).
    const tasteFlags = {
      TasteFlag.sour,
      TasteFlag.bitter,
      TasteFlag.astringent,
      TasteFlag.flat,
    };
    final Taste? taste;
    var uneven = false;
    if (f.any(tasteFlags.contains)) {
      final sour = f.contains(TasteFlag.sour);
      final bitter = f.contains(TasteFlag.bitter);
      uneven = sour && bitter && !f.contains(TasteFlag.astringent);
      taste = f.contains(TasteFlag.astringent)
          ? Taste.astringent
          : uneven
          ? null
          : sour
          ? Taste.sour
          : bitter
          ? Taste.bitter
          : Taste.flat;
    } else {
      taste = fromAttributes.taste;
      uneven = fromAttributes.uneven;
    }

    // Strength: a strength flag decides, else the body score.
    final light = f.contains(TasteFlag.light);
    final heavy = f.contains(TasteFlag.heavy);
    final Strength? strength = light || heavy
        ? (light == heavy ? null : (light ? Strength.light : Strength.heavy))
        : fromAttributes.strength;

    if (taste != null) return Diagnosis(taste, strength);
    if (uneven || strength == null) return null;
    return Diagnosis(Taste.balanced, strength);
  }

  ({Taste? taste, Strength? strength, bool uneven}) _fromAttributes(
    Map<String, double> a,
  ) {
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
    final astringent = atLeast('astringency', 'astringency');
    final taste = astringent
        ? Taste.astringent
        : sour && bitter
        ? null
        : sour
        ? Taste.sour
        : bitter
        ? Taste.bitter
        : null;
    return (taste: taste, strength: strength, uneven: sour && bitter);
  }

  /// How [brew] missed its recipe, or null when it hit it (or has no
  /// target to compare with).
  ///
  /// Yield: espresso only, the actual against the target, past
  /// [EngineConfig.yieldTolerance]. Time: the target time scaled to the
  /// yield actually reached (a 36 g target in 28 s run to 45 g is
  /// expected around 35 s), past [EngineConfig.timeTolerance].
  Deviation? deviationOf(Brew brew, BrewFamily family) {
    final out = brew.outG;
    final target = family == BrewFamily.espresso ? brew.targetOutG : null;
    var yieldOff = 0;
    double scale = 1;
    if (out != null && target != null && target > 0) {
      scale = out / target;
      final off = scale - 1;
      if (off > config.yieldTolerance) yieldOff = 1;
      if (off < -config.yieldTolerance) yieldOff = -1;
    }
    var flowOff = 0;
    int? expected;
    final time = brew.timeS;
    final targetTime = brew.targetTimeS;
    if (time != null && targetTime != null && targetTime > 0) {
      expected = (targetTime * scale).round();
      final off = time / expected - 1;
      if (off > config.timeTolerance) flowOff = 1;
      if (off < -config.timeTolerance) flowOff = -1;
    }
    if (yieldOff == 0 && flowOff == 0) return null;
    return Deviation(
      yieldOff: yieldOff,
      flowOff: flowOff,
      actualOutG: out,
      targetOutG: target,
      actualTimeS: time,
      expectedTimeS: expected,
    );
  }

  /// +1 when a taste reads over-extracted, -1 under, 0 when it says
  /// nothing about extraction.
  static int tasteExtraction(Taste t) => switch (t) {
    Taste.bitter || Taste.astringent => 1,
    Taste.sour || Taste.flat => -1,
    Taste.balanced => 0,
  };

  /// +1 when a step extracts more, -1 less, 0 when it doesn't move it.
  static int stepExtraction(RuleStep step) =>
      switch ((step.variable, step.direction)) {
        (Variable.grind, 'finer') ||
        (Variable.ratio, 'wider') ||
        (Variable.yieldG, 'longer') ||
        (Variable.dose, 'lower') ||
        (Variable.temperature, 'hotter') => 1,
        (Variable.grind, 'coarser') ||
        (Variable.ratio, 'tighter') ||
        (Variable.yieldG, 'shorter') ||
        (Variable.dose, 'higher') ||
        (Variable.temperature, 'cooler') ||
        (Variable.agitation, _) => -1,
        _ => 0,
      };

  List<EngineOption> suggest(EngineInput input) {
    final cups = usable(input);
    if (cups.isEmpty) return const [];
    final latest = cups.last;
    final age = input.effectiveAgeDays;
    final multi = input.changedVariables > 1;
    final diagnosis = diagnose(latest);
    final deviation = deviationOf(latest.brew, input.family);

    if (diagnosis == null && deviation == null) {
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

    final worse = worsenedDirections(cups);
    final avoided = <({Variable variable, int direction})>[];
    final options = <EngineOption>[];
    bool taken(Variable v) => options.any((o) => o.variable == v);

    // 1. The recipe: fix what the brew measurably missed.
    if (deviation != null) {
      final taste = diagnosis == null ? 0 : tasteExtraction(diagnosis.taste);
      final agrees = taste != 0 && taste == deviation.extraction;
      final disagrees = taste != 0 && taste == -deviation.extraction;
      final confidence = agrees
          ? Confidence.consistent
          : disagrees
          ? Confidence.tentative
          : Confidence.likely;
      Reason reason(String ruleId) => Reason(
        ruleId: ruleId,
        multiChange: multi,
        deviation: deviation,
        taste: agrees ? diagnosis!.ruleId : null,
      );
      // The flow first: a slow or fast shot is the grind's doing, and it
      // is often why the yield ran off too (a shot restarted to reach
      // its weight). Stopping at the target is in your hands either way.
      if (deviation.flowOff != 0) {
        final step = RuleStep(
          Variable.grind,
          deviation.flowOff > 0 ? 'coarser' : 'finer',
        );
        final change = _change(step, latest.brew, input);
        if (change != null) {
          final key = (variable: Variable.grind, direction: change.direction);
          if (worse.contains(key)) {
            avoided.add(key);
          } else {
            options.add(
              EngineOption(
                variable: Variable.grind,
                direction: change.direction,
                towards: step.direction,
                from: change.from,
                to: change.to,
                reason: reason(
                  deviation.flowOff > 0 ? 'slow_flow' : 'fast_flow',
                ),
                confidence: confidence,
              ),
            );
          }
        }
      }
      if (deviation.yieldOff != 0) {
        options.add(
          EngineOption(
            variable: Variable.yieldG,
            direction: -deviation.yieldOff,
            towards: 'target',
            from: deviation.actualOutG,
            to: deviation.targetOutG,
            reason: reason(
              deviation.yieldOff > 0
                  ? 'yield_over_target'
                  : 'yield_under_target',
            ),
            confidence: confidence,
          ),
        );
      }
    }
    final fixes = options.length;

    // 2. The tasting refines it, never against the measured miss.
    if (diagnosis != null) {
      final streak = _streak(cups, (c) => diagnose(c) == diagnosis);
      final confidence = _confidence(streak, multi);
      final overshoot = deviation?.extraction ?? 0;
      for (final step in config.stepsFor(diagnosis, input.family)) {
        if (overshoot != 0 && stepExtraction(step) == overshoot) continue;
        if (step.variable == Variable.yieldG &&
            (deviation?.yieldOff ?? 0) != 0) {
          continue;
        }
        if (taken(step.variable)) continue;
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
    }

    // Stale beans need finer grinding: put that first, after the fixes.
    if (age != null && age > config.staleDays) {
      final i = options.indexWhere((o) => o.reason.ageDays != null);
      if (i > fixes) options.insert(fixes, options.removeAt(i));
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
              cups: diagnosis == null
                  ? 1
                  : _streak(cups, (c) => diagnose(c) == diagnosis),
              multiChange: multi,
              avoided: avoided,
            ),
            confidence: Confidence.likely,
          ),
        );
      }
    }

    // A very fresh bag may just need to rest: say so first, after the
    // fixes (a missed recipe is not the bag's fault).
    if (age != null &&
        age < config.restDays &&
        options.every((o) => o.variable != Variable.rest)) {
      options.insert(
        fixes,
        EngineOption(
          variable: Variable.rest,
          reason: Reason(
            ruleId: 'rest',
            cups: diagnosis == null
                ? 1
                : _streak(cups, (c) => diagnose(c) == diagnosis),
            ageDays: age,
          ),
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
    final water = sign(a.recipeOutG, b.recipeOutG);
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
        return to == brew.recipeOutG
            ? null
            : (direction: d, from: brew.recipeOutG, to: to.toDouble());
      case Variable.dose:
        final from = brew.doseG;
        if (from == null) return null;
        final d = step.direction == 'lower' ? -1 : 1;
        return (direction: d, from: from, to: _r1(from + d * config.doseStepG));
      case Variable.yieldG:
        final from = brew.recipeOutG;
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
