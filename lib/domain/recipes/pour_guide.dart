import 'dart:convert';

import '../../core/db/app_database.dart';
import '../catalog/localized_text.dart';

/// Where a phase pours to, relative to the brew so a recipe rescales with
/// any total (`pourTo` in `recipes.json`). Targets are cumulative.
sealed class PourTarget {
  const PourTarget();

  static PourTarget? fromJson(Object? json) => switch (json) {
    {'doseX': final num x} => DoseMultiple(x.toDouble()),
    {'pct': final num pct} => PercentOfTotal(pct.toDouble()),
    _ => null,
  };

  /// Cumulative grams for a brew of [doseG] and [waterG].
  double resolve({required double doseG, required double waterG});
}

/// `{doseX: 2}`: twice the dose, the usual bloom.
class DoseMultiple extends PourTarget {
  const DoseMultiple(this.x);
  final double x;

  @override
  double resolve({required double doseG, required double waterG}) => x * doseG;
}

/// `{pct: 40}`: 40 % of the total water.
class PercentOfTotal extends PourTarget {
  const PercentOfTotal(this.pct);
  final double pct;

  @override
  double resolve({required double doseG, required double waterG}) =>
      waterG * pct / 100;
}

/// Switch valve state during a phase.
enum Valve {
  open('open'),
  closed('closed');

  const Valve(this.code);
  final String code;

  static Valve? parse(Object? code) => switch (code) {
    'open' => open,
    'closed' => closed,
    _ => null,
  };
}

/// One phase of a recipe template, as stored in `phasesJson`.
class RecipePhase {
  const RecipePhase({
    required this.key,
    this.label,
    this.atS = 0,
    this.pourTo,
    this.valve,
    this.action,
  });

  factory RecipePhase.fromJson(Map<String, dynamic> json) => RecipePhase(
    key: json['key'] as String,
    label: json['label'] == null ? null : LocalizedText.fromJson(json['label']),
    atS: (json['atS'] as num?)?.round() ?? 0,
    pourTo: PourTarget.fromJson(json['pourTo']),
    valve: Valve.parse(json['valve']),
    action: json['action'] as String?,
  );

  final String key;
  final LocalizedText? label;

  /// Target start time, in seconds from the first pour.
  final int atS;

  /// Null for an action without a pour (stir, open the valve).
  final PourTarget? pourTo;
  final Valve? valve;

  /// `open_valve`, `close_valve`, `swirl`, `stir`.
  final String? action;

  bool get pours => pourTo != null;
}

/// Parses a recipe's `phasesJson`.
List<RecipePhase> parsePhases(String phasesJson) => [
  for (final p in (jsonDecode(phasesJson) as List).cast<Map<String, dynamic>>())
    RecipePhase.fromJson(p),
];

/// A phase resolved to grams for one brew.
class GuidePhase {
  const GuidePhase({
    required this.phase,
    required this.toG,
    required this.pourG,
  });

  final RecipePhase phase;

  /// Scale reading at the end of this phase (cumulative water).
  final double toG;

  /// Water added in this phase; 0 for an action.
  final double pourG;

  String get key => phase.key;
  int get atS => phase.atS;
  Valve? get valve => phase.valve;
  String? get action => phase.action;
  bool get pours => phase.pours;
}

/// A recipe resolved for one brew: the dose, the water (or yield), and
/// every phase in grams and seconds.
class PourGuide {
  const PourGuide({
    required this.doseG,
    required this.waterG,
    required this.ratio,
    this.phases = const [],
    this.targetTimeMinS,
    this.targetTimeMaxS,
  });

  /// Filter: pick the total water and the ratio, the dose follows.
  /// Espresso and other fixed-dose recipes: pass [doseG] instead.
  ///
  /// Phase targets are rounded to the gram, never go backwards and never
  /// pass the total, so the last pour always lands on [waterG].
  factory PourGuide.resolve({
    required double ratio,
    double? waterG,
    double? doseG,
    List<RecipePhase> phases = const [],
    int? targetTimeMinS,
    int? targetTimeMaxS,
  }) {
    assert(ratio > 0, 'ratio must be positive');
    assert(waterG != null || doseG != null, 'needs a total or a dose');
    final water = waterG ?? doseG! * ratio;
    final dose = doseG ?? water / ratio;
    var previous = 0.0;
    final resolved = <GuidePhase>[];
    for (final p in phases) {
      var to = previous;
      if (p.pourTo case final target?) {
        to = target
            .resolve(doseG: dose, waterG: water)
            .roundToDouble()
            .clamp(previous, water.roundToDouble())
            .toDouble();
      }
      resolved.add(GuidePhase(phase: p, toG: to, pourG: to - previous));
      previous = to;
    }
    return PourGuide(
      doseG: _round(dose, 1),
      waterG: _round(water, 1),
      ratio: ratio,
      phases: resolved,
      targetTimeMinS: targetTimeMinS,
      targetTimeMaxS: targetTimeMaxS,
    );
  }

  /// [recipe] at its own dose (fixed-dose recipes) or at [waterG].
  factory PourGuide.forRecipe(
    Recipe recipe, {
    double? waterG,
    double? doseG,
    double? ratio,
  }) => PourGuide.resolve(
    ratio: ratio ?? recipe.ratio,
    waterG: doseG == null ? waterG : null,
    doseG: doseG ?? (waterG == null ? recipe.doseG : null),
    phases: parsePhases(recipe.phasesJson),
    targetTimeMinS: recipe.targetTimeMinS,
    targetTimeMaxS: recipe.targetTimeMaxS,
  );

  final double doseG;

  /// Total water for filter, beverage yield for espresso.
  final double waterG;
  final double ratio;
  final List<GuidePhase> phases;
  final int? targetTimeMinS;
  final int? targetTimeMaxS;

  /// The phases that add water.
  Iterable<GuidePhase> get pours => phases.where((p) => p.pours);

  /// End of the brew on the chart: the target time, or a little after the
  /// last phase starts.
  int get endS {
    final last = phases.isEmpty ? 0 : phases.last.atS;
    final target = targetTimeMaxS ?? 0;
    return target > last ? target : last + 30;
  }

  /// Middle of the target window, if any.
  int? get targetTimeS => targetTimeMinS == null
      ? null
      : ((targetTimeMinS! + (targetTimeMaxS ?? targetTimeMinS!)) / 2).round();

  /// Bloom water: the first pour, when another pour follows it.
  double? get bloomG {
    final p = pours.toList();
    return p.length < 2 ? null : p.first.toG;
  }

  /// Bloom time: from the first pour to the second.
  int? get bloomTimeS {
    final p = pours.toList();
    return p.length < 2 ? null : p[1].atS - p.first.atS;
  }

  /// Pours after the bloom (all pours when there is no bloom).
  int get pourCountAfterBloom {
    final n = pours.length;
    return n < 2 ? n : n - 1;
  }

  /// Switch phases as phase-list form values: valve, scale reading and
  /// start time. Phases without a valve (pour-over) are left out.
  List<Map<String, Object?>> valvePhases() => [
    for (final p in phases)
      if (p.valve case final valve?)
        {'valve': valve.code, if (p.pours) 'water_to_g': p.toG, 'at_s': p.atS},
  ];

  static double _round(double v, int decimals) =>
      double.parse(v.toStringAsFixed(decimals));
}
