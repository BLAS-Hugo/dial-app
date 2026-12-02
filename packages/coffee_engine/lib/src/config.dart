import 'model.dart';

/// One option of a rule: a variable and a direction word.
class RuleStep {
  const RuleStep(this.variable, this.direction);

  /// Parses `grind:finer`, `ratio:tighter`, `temperature:hotter`...
  factory RuleStep.parse(String spec) {
    final [name, word] = spec.split(':');
    final variable = switch (name) {
      'grind' => Variable.grind,
      'ratio' => Variable.ratio,
      'dose' => Variable.dose,
      'yield' => Variable.yieldG,
      'temperature' => Variable.temperature,
      'agitation' => Variable.agitation,
      'rest' => Variable.rest,
      _ => throw FormatException('Unknown rule variable "$name"'),
    };
    return RuleStep(variable, word);
  }

  final Variable variable;

  /// `finer`, `coarser`, `tighter`, `wider`, `lower`, `higher`, `longer`,
  /// `shorter`, `hotter`, `cooler`, `less`, `wait`.
  final String direction;
}

/// The rule table and its tuning, read from a JSON-shaped map so it can be
/// changed without touching the engine. [defaultEngineConfig] is the one
/// the app ships.
class EngineConfig {
  EngineConfig.fromJson(Map<String, Object?> json)
    : restDays = json['restDays'] as int,
      staleDays = json['staleDays'] as int,
      keepGrade = (json['keepGrade'] as num).toDouble(),
      ratioStep = _step(json, 'ratio'),
      doseStepG = _step(json, 'doseG'),
      yieldStepG = _step(json, 'yieldG'),
      tempStepC = _step(json, 'tempC'),
      waterRoundG = _step(json, 'waterRoundG'),
      yieldTolerance = ((json['deviation'] as Map)['yieldTolerance'] as num)
          .toDouble(),
      timeTolerance = ((json['deviation'] as Map)['timeTolerance'] as num)
          .toDouble(),
      attributes = {
        for (final e in (json['attributes'] as Map).entries)
          e.key as String: (e.value as num).toDouble(),
      },
      rules = {
        for (final e in (json['rules'] as Map).entries)
          e.key as String: {
            for (final f in (e.value as Map).entries)
              BrewFamily.values.byName(f.key as String): [
                for (final s in f.value as List) RuleStep.parse(s as String),
              ],
          },
      };

  static double _step(Map<String, Object?> json, String key) =>
      ((json['steps'] as Map)[key] as num).toDouble();

  /// Under this effective age, the first option is "let it rest".
  final int restDays;

  /// Over this effective age, finer grinding comes first.
  final int staleDays;

  /// A cup with no flags at or above this grade is a keeper.
  final double keepGrade;

  final double ratioStep;
  final double doseStepG;
  final double yieldStepG;
  final double tempStepC;

  /// Filter water is rounded to this many grams.
  final double waterRoundG;

  /// How far, as a fraction of the target, the actual yield may land
  /// before it counts as missing the recipe.
  final double yieldTolerance;

  /// The same for the time, against the target time scaled to the yield
  /// reached.
  final double timeTolerance;

  /// Attribute thresholds, read alongside the flags.
  final Map<String, double> attributes;

  /// Options per diagnosis and family, best first.
  final Map<String, Map<BrewFamily, List<RuleStep>>> rules;

  /// Options for [d]: its exact rule, else the taste alone.
  List<RuleStep> stepsFor(Diagnosis d, BrewFamily family) =>
      rules[d.ruleId]?[family] ?? rules[d.taste.name]?[family] ?? const [];
}

/// Common starting points, not laws: tune them to your palate.
const defaultEngineConfig = <String, Object?>{
  'restDays': 5,
  'staleDays': 42,
  'keepGrade': 4.0,
  'steps': {
    'ratio': 0.5,
    'doseG': 0.5,
    'yieldG': 4,
    'tempC': 2,
    'waterRoundG': 5,
  },
  // A brew that misses its recipe is diagnosed before the tasting: 36 g
  // targeted and 45 g pulled is 25 % over, past this 10 %.
  'deviation': {'yieldTolerance': 0.1, 'timeTolerance': 0.15},
  // Acidity this high and sweetness this low reads sour,
  // and so on.
  'attributes': {
    'sourAcidity': 4.5,
    'sourAcidityWithLowSweetness': 4,
    'lowSweetness': 2,
    'bitterness': 4,
    'astringency': 4,
    'lightBody': 2,
    'heavyBody': 4.5,
  },
  'rules': {
    'sour+light': {
      'filter': ['grind:finer', 'ratio:tighter'],
      'espresso': ['grind:finer', 'yield:longer', 'temperature:hotter'],
    },
    'sour+heavy': {
      'filter': ['grind:finer', 'dose:lower'],
      'espresso': ['yield:longer', 'temperature:hotter'],
    },
    'sour': {
      'filter': ['grind:finer', 'temperature:hotter'],
      'espresso': ['grind:finer', 'temperature:hotter'],
    },
    'bitter+heavy': {
      'filter': ['grind:coarser', 'ratio:wider'],
      'espresso': ['grind:coarser', 'yield:shorter'],
    },
    'bitter+light': {
      'filter': ['grind:coarser', 'dose:higher'],
      'espresso': ['grind:coarser', 'temperature:cooler'],
    },
    'bitter': {
      'filter': ['grind:coarser', 'temperature:cooler'],
      'espresso': ['grind:coarser', 'temperature:cooler'],
    },
    'astringent': {
      'filter': ['grind:coarser', 'agitation:less'],
      'espresso': ['grind:coarser'],
    },
    'flat': {
      'filter': ['grind:finer', 'rest:wait'],
      'espresso': ['grind:finer', 'temperature:hotter'],
    },
    'balanced+light': {
      'filter': ['ratio:tighter'],
      'espresso': ['yield:shorter'],
    },
    'balanced+heavy': {
      'filter': ['ratio:wider'],
      'espresso': ['yield:longer'],
    },
  },
};
