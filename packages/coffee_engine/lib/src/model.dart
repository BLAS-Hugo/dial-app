import 'hit_rates.dart';

/// Quick tasting flags, by the same codes as the app's `CupFlag`.
enum TasteFlag {
  sour('sour'),
  bitter('bitter'),
  light('light'),
  heavy('heavy'),
  astringent('astringent'),
  flat('flat');

  const TasteFlag(this.code);
  final String code;

  static TasteFlag? parse(String code) {
    for (final f in values) {
      if (f.code == code) return f;
    }
    return null;
  }
}

/// Filter (V60, Switch) or espresso: the rule table has one column each.
enum BrewFamily { filter, espresso }

/// What an option changes.
enum Variable {
  /// Grind setting, in the grinder's own units (clicks or settings).
  grind,

  /// Water / dose for filter; the dose stays, the water moves.
  ratio,

  /// Dose in grams; the water stays.
  dose,

  /// Espresso beverage weight in grams.
  yieldG,

  /// Temperature: one level, or a few °C on a precise kettle.
  temperature,

  /// Less agitation: stir → swirl → none.
  agitation,

  /// Wait a few days before the next cup of this bag.
  rest,

  /// Brew the best cup's recipe again.
  backToBest,

  /// Nothing to change.
  keep,
}

/// How a brew missed its recipe, measured rather than tasted.
class Deviation {
  const Deviation({
    this.yieldOff = 0,
    this.flowOff = 0,
    this.actualOutG,
    this.targetOutG,
    this.actualTimeS,
    this.expectedTimeS,
  });

  /// +1 when the yield ran past its target, -1 when it stopped short.
  final int yieldOff;

  /// +1 when the brew ran slower than its target time (at the yield it
  /// reached), -1 when it ran faster.
  final int flowOff;

  final double? actualOutG;
  final double? targetOutG;
  final int? actualTimeS;

  /// The target time scaled to the yield actually reached.
  final int? expectedTimeS;

  bool get any => yieldOff != 0 || flowOff != 0;

  /// Over-extraction signals (long, slow) say +1, under-extraction -1, 0
  /// when they disagree or there are none.
  int get extraction {
    final s = yieldOff + flowOff;
    return s == 0 ? 0 : s.sign;
  }

  @override
  String toString() => 'Deviation(yield $yieldOff, flow $flowOff)';
}

/// How the engine reads the tasting of a cup.
enum Taste { sour, bitter, astringent, flat, balanced }

enum Strength { light, heavy }

/// What a cup says, as a rule key: `sour+light`, `bitter`, `balanced+heavy`.
class Diagnosis {
  const Diagnosis(this.taste, [this.strength]);

  final Taste taste;
  final Strength? strength;

  String get ruleId =>
      strength == null ? taste.name : '${taste.name}+${strength!.name}';

  @override
  bool operator ==(Object other) =>
      other is Diagnosis && other.taste == taste && other.strength == strength;

  @override
  int get hashCode => Object.hash(taste, strength);

  @override
  String toString() => ruleId;
}

/// A brewed recipe, as the engine sees it. Null means not recorded.
class Brew {
  const Brew({
    this.grindSetting,
    this.doseG,
    this.outG,
    this.tempC,
    this.tempLevel,
    this.agitation,
    this.timeS,
    this.targetOutG,
    this.targetTimeS,
  });

  final int? grindSetting;
  final double? doseG;

  /// Water for filter, beverage yield for espresso.
  final double? outG;
  final double? tempC;

  /// Level code (`low`, `medium`, `high`) on level-based machines.
  final String? tempLevel;

  /// `none`, `swirl`, `stir`, `swirl_and_stir`.
  final String? agitation;

  /// What the brew actually did: the shot or total time.
  final int? timeS;

  /// The recipe's target yield (espresso) when it differs from what was
  /// recorded as [outG], the actual. Null on filter, where the water is
  /// the recipe, and on cups logged before targets existed.
  final double? targetOutG;

  /// The recipe's target time. Null when the recipe has none.
  final int? targetTimeS;

  /// The yield or water the recipe asked for: the target, else the actual.
  double? get recipeOutG => targetOutG ?? outG;

  /// The recipe's ratio (target yield or water over dose).
  double? get ratio => doseG == null || recipeOutG == null || doseG == 0
      ? null
      : recipeOutG! / doseG!;

  /// The ratio actually brewed.
  double? get actualRatio =>
      doseG == null || outG == null || doseG == 0 ? null : outG! / doseG!;

  Object? valueOf(Variable v) => switch (v) {
    Variable.grind => grindSetting,
    Variable.ratio => ratio,
    Variable.dose => doseG,
    Variable.yieldG => recipeOutG,
    Variable.temperature => tempLevel ?? tempC,
    Variable.agitation => agitation,
    _ => null,
  };
}

/// One logged cup of the bag and method being dialled in.
class EngineCup {
  const EngineCup({
    required this.id,
    required this.brewedAt,
    this.brew = const Brew(),
    this.grade,
    this.flags = const {},
    this.attributes = const {},
    this.milk = false,
    this.excluded = false,
  });

  final String id;
  final DateTime brewedAt;
  final Brew brew;

  /// Overall grade, 0 to 5. Null when not rated.
  final double? grade;
  final Set<TasteFlag> flags;

  /// Guided attributes by name (`acidity`, `bitterness`, `body`...), 1–5.
  final Map<String, double> attributes;

  /// A milk drink: extraction advice ignores it unless it carries a flag.
  final bool milk;

  /// Left out of suggestions by the user.
  final bool excluded;
}

/// How temperature can be changed for this brew.
enum TempControl { none, levels, precise }

/// What the gear lets the engine change.
class EngineGear {
  const EngineGear({
    this.grindStep,
    this.grindMin,
    this.grindMax,
    this.finerIsLower = true,
    this.tempControl = TempControl.none,
    this.tempLevels = const [],
  });

  /// Settings per suggestion (K6: 4 clicks for filter, 2 for espresso;
  /// Ninja: 1). Null when the grind can't be changed.
  final int? grindStep;
  final int? grindMin;
  final int? grindMax;

  /// True for click counters and numbered dials where 1 is the finest.
  final bool finerIsLower;
  final TempControl tempControl;

  /// Level codes, coolest first.
  final List<String> tempLevels;
}

/// Everything the engine needs for one bag on one method.
class EngineInput {
  const EngineInput({
    required this.family,
    required this.cups,
    this.gear = const EngineGear(),
    this.effectiveAgeDays,
    this.includeMilk = false,
    this.changedVariables = 0,
    this.hitRates = const {},
  });

  final BrewFamily family;

  /// Oldest first.
  final List<EngineCup> cups;
  final EngineGear gear;

  /// Days off roast minus days frozen.
  final int? effectiveAgeDays;

  /// Read milk drinks without flags too.
  final bool includeMilk;

  /// How many variables the latest cup changed from its start point. More
  /// than one lowers the confidence: the effect can't be attributed.
  final int changedVariables;

  /// What following each kind of option did for you, by [optionKey].
  final Map<String, HitRate> hitRates;
}

enum Confidence { tentative, likely, consistent }

/// Why an option is offered.
class Reason {
  const Reason({
    required this.ruleId,
    this.cups = 1,
    this.ageDays,
    this.multiChange = false,
    this.avoided = const [],
    this.deviation,
    this.taste,
  });

  /// The diagnosis (`sour+light`), `keep`, `rest`, `back_to_best`, or a
  /// recipe deviation: `yield_over_target`, `yield_under_target`,
  /// `slow_flow`, `fast_flow`.
  final String ruleId;

  /// Consecutive recent cups that agree with the diagnosis.
  final int cups;

  /// Effective age, when it shaped the option.
  final int? ageDays;

  /// The latest cup changed several variables at once.
  final bool multiChange;

  /// Directions left out because they made this bag worse before.
  final List<({Variable variable, int direction})> avoided;

  /// What missed the recipe, on deviation options.
  final Deviation? deviation;

  /// The tasting diagnosis, when it agrees with a deviation option.
  final String? taste;
}

/// One suggested change for the next cup: always a single variable.
class EngineOption {
  const EngineOption({
    required this.variable,
    required this.reason,
    required this.confidence,
    this.direction = 0,
    this.towards,
    this.from,
    this.to,
    this.cupId,
    this.hitRate,
  });

  final Variable variable;

  /// +1 or -1 on the variable's own scale (grind setting, ratio, grams,
  /// level index, agitation strength); 0 for keep, rest and back to best.
  final int direction;

  /// The rule's word for it: `finer`, `coarser`, `tighter`, `wider`,
  /// `lower`, `higher`, `longer`, `shorter`, `hotter`, `cooler`, `less`.
  final String? towards;

  /// Current and suggested value: an int setting, grams, a ratio, a level
  /// code or an agitation code.
  final Object? from;
  final Object? to;

  /// Back to best: the cup to brew again.
  final String? cupId;

  final Reason reason;
  final Confidence confidence;

  /// What following this kind of option did for you, when known.
  final HitRate? hitRate;

  String get ruleId => reason.ruleId;

  /// The key its outcomes are counted under.
  String get key => optionKey(ruleId, variable.name, towards);

  EngineOption withHitRate(HitRate hit, Confidence confidence) => EngineOption(
    variable: variable,
    reason: reason,
    confidence: confidence,
    direction: direction,
    towards: towards,
    from: from,
    to: to,
    cupId: cupId,
    hitRate: hit,
  );

  Map<String, Object?> toJson() => {
    'variable': variable.name,
    'direction': direction,
    'towards': ?towards,
    'from': ?from,
    'to': ?to,
    'cupId': ?cupId,
    'confidence': confidence.name,
    if (hitRate case final h?)
      'hitRate': {'followed': h.followed, 'better': h.better},
  };

  @override
  String toString() => 'EngineOption(${variable.name} $from → $to, $ruleId)';
}
