import '../../core/db/app_database.dart';
import '../catalog/localized_text.dart';
import '../methods/variable_def.dart';
import 'pour_guide.dart';

/// What a guided brew step asks you to do.
enum BrewStepKind {
  /// The first pour, when more water follows after a wait.
  bloom,

  /// Any other pour.
  pour,

  /// Open the Switch valve, no water.
  openValve,

  /// Close the Switch valve, no water.
  closeValve,

  /// Stir, no water.
  stir,

  /// Swirl, no water.
  swirl,
}

/// One step of a guided brew: when it starts, the water it adds and the
/// scale reading to stop at.
class BrewStep {
  const BrewStep({
    required this.kind,
    required this.atS,
    this.addG = 0,
    this.toG,
    this.valve,
    this.label,
    this.agitation,
  });

  final BrewStepKind kind;

  /// Start time, in seconds from the first pour.
  final int atS;

  /// Water added in this step; 0 without a pour.
  final double addG;

  /// Scale reading at the end of the step (cumulative water), null
  /// without a pour.
  final double? toG;

  /// Switch valve state during the step.
  final Valve? valve;

  /// The recipe's name for the step, if it has one.
  final LocalizedText? label;

  /// Agitation to do after pouring: `swirl`, `stir` or `swirl_and_stir`.
  final String? agitation;

  bool get pours => toG != null && addG > 0;
}

/// The steps of one brew, resolved to grams and seconds for its dose and
/// water.
class BrewPlan {
  const BrewPlan({
    required this.doseG,
    required this.waterG,
    required this.steps,
    this.targetS,
  });

  final double doseG;
  final double waterG;
  final List<BrewStep> steps;

  /// When the brew should be done (the target total time), if set.
  final int? targetS;
}

/// Spacing between pours when the brew has no target time.
const defaultPourSpacingS = 30;

/// Bloom wait when the form has bloom water but no bloom time.
const defaultBloomS = 40;

/// Drawdown left at the end when the form doesn't say.
const defaultDrawdownS = 60;

/// The guided steps for a brew of [values] on a form of [variables], or
/// null when the method has no pours to guide (espresso, café, a custom
/// method without bloom, pour or phase fields).
///
/// A Switch-style phase list is used as the form has it, with the
/// [recipe]'s phase names and actions while its phases line up.
/// Otherwise, with a [recipe] whose structure still matches the form
/// (same pour count and bloom time), its phases are rescaled to the form's dose, water and bloom
/// water, keeping the recipe's timings. Else the steps are built from the
/// form: the bloom, then the rest split in equal pours spaced up to the
/// target time minus the drawdown.
BrewPlan? brewPlanFor({
  required List<VariableDef> variables,
  required Map<String, Object?> values,
  Recipe? recipe,
}) {
  num? numOf(String? key) => key == null ? null : values[key] as num?;
  final dose = numOf(_keyOf(variables, 'dose'))?.toDouble();
  final water = numOf(_keyOf(variables, 'water'))?.toDouble();
  if (dose == null || water == null || dose <= 0 || water <= 0) return null;
  final target = numOf(_keyOf(variables, 'time'))?.round();
  final agitation = switch (values['agitation']) {
    final String a when a != 'none' => a,
    _ => null,
  };

  final phaseList = variables
      .where((v) => v.type == VarType.phaseList)
      .firstOrNull;
  final keys = {for (final v in variables) v.key};
  final List<BrewStep> steps;
  final template = recipe == null ? null : parsePhases(recipe.phasesJson);
  if (phaseList != null) {
    final phases = _roundPhases(values[phaseList.key]);
    final fromForm = _fromValvePhases(phases, dose, water, agitation);
    final named = template?.where((p) => p.valve != null).toList();
    final guide = named == null || named.isEmpty
        ? null
        : PourGuide.resolve(
            ratio: water / dose,
            waterG: water,
            doseG: dose,
            phases: named,
          );
    // The form's water and times, with the recipe's names and actions
    // while its phases still line up.
    steps = guide == null || !_sameStructure(guide.valvePhases(), phases)
        ? fromForm
        : [
            for (final (i, s) in fromForm.indexed)
              BrewStep(
                kind: s.pours ? s.kind : _actionKind(named![i].action, s.valve),
                atS: s.atS,
                addG: s.addG,
                toG: s.toG,
                valve: s.valve,
                label: named![i].label,
                agitation: s.agitation,
              ),
          ];
  } else if (keys.contains('bloom_water_g') || keys.contains('pour_count')) {
    final bloomG = (values['bloom_water_g'] as num?)?.toDouble();
    final bloomS = (values['bloom_time_s'] as num?)?.round();
    final count = (values['pour_count'] as num?)?.round();
    steps =
        (template == null || template.any((p) => p.valve != null)
            ? null
            : _fromTemplate(
                template,
                dose: dose,
                water: water,
                bloomG: bloomG,
                agitation: agitation,
                matches: (guide) =>
                    (count == null || count == guide.pourCountAfterBloom) &&
                    (bloomS == null ||
                        guide.bloomTimeS == null ||
                        bloomS == guide.bloomTimeS),
              )) ??
        _fromForm(
          water: water,
          bloomG: bloomG,
          bloomS: bloomS,
          count: count,
          targetS: target,
          drawdownS: (values['drawdown_time_s'] as num?)?.round(),
          agitation: agitation,
        );
  } else {
    return null;
  }
  if (steps.isEmpty) return null;
  return BrewPlan(doseG: dose, waterG: water, steps: steps, targetS: target);
}

String? _keyOf(List<VariableDef> variables, String role) =>
    variables.where((v) => v.role == role).firstOrNull?.key;

/// Phase values with the water rounded the way a guide rounds it, for
/// comparing a form's phases with a recipe's.
List<Map<String, Object?>> _roundPhases(Object? phases) => [
  if (phases is List)
    for (final p in phases.whereType<Map<Object?, Object?>>())
      {
        'valve': p['valve'],
        if (p['water_to_g'] case final num g) 'water_to_g': g.toDouble(),
        'at_s': (p['at_s'] as num?)?.round() ?? 0,
      },
];

/// Same valves at the same times: the water may differ (the form snaps
/// it to 5 g, and you may have changed it).
bool _sameStructure(
  List<Map<String, Object?>> a,
  List<Map<String, Object?>> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i]['valve'] != b[i]['valve'] || a[i]['at_s'] != b[i]['at_s']) {
      return false;
    }
    if ((a[i]['water_to_g'] == null) != (b[i]['water_to_g'] == null)) {
      return false;
    }
  }
  return true;
}

/// [template] rescaled to [dose] and [water], or null when [matches]
/// says the form no longer has the recipe's structure. [bloomG] replaces
/// the bloom pour when the recipe has one.
List<BrewStep>? _fromTemplate(
  List<RecipePhase> template, {
  required double dose,
  required double water,
  required double? bloomG,
  required String? agitation,
  required bool Function(PourGuide guide) matches,
}) {
  final guide = PourGuide.resolve(
    ratio: water / dose,
    waterG: water,
    doseG: dose,
    phases: template,
  );
  if (!matches(guide)) return null;
  final hasBloom = guide.bloomG != null;
  final firstPour = guide.phases.indexWhere((p) => p.pours);
  final lastPour = guide.phases.lastIndexWhere((p) => p.pours);
  final steps = <BrewStep>[];
  var previous = 0.0;
  for (final (i, p) in guide.phases.indexed) {
    if (p.pours) {
      var to = p.toG;
      if (i == firstPour && hasBloom && bloomG != null && bloomG > 0) {
        to = bloomG.roundToDouble().clamp(previous, water).toDouble();
      }
      to = to < previous ? previous : to;
      steps.add(
        BrewStep(
          kind: i == firstPour && hasBloom
              ? BrewStepKind.bloom
              : BrewStepKind.pour,
          atS: p.atS,
          addG: to - previous,
          toG: to,
          valve: p.valve,
          label: p.phase.label,
          agitation: i == firstPour || i == lastPour ? agitation : null,
        ),
      );
      previous = to;
    } else {
      steps.add(
        BrewStep(
          kind: _actionKind(p.action, p.valve),
          atS: p.atS,
          valve: p.valve,
          label: p.phase.label,
        ),
      );
    }
  }
  return steps;
}

BrewStepKind _actionKind(String? action, Valve? valve) => switch (action) {
  'open_valve' => BrewStepKind.openValve,
  'close_valve' => BrewStepKind.closeValve,
  'swirl' => BrewStepKind.swirl,
  'stir' => BrewStepKind.stir,
  _ => valve == Valve.closed ? BrewStepKind.closeValve : BrewStepKind.openValve,
};

/// Switch phases from the form: valve, scale reading, start time. A phase
/// without water that keeps the valve as it was is a stir.
List<BrewStep> _fromValvePhases(
  List<Map<String, Object?>> phases,
  double dose,
  double water,
  String? agitation,
) {
  final list = [...phases]
    ..sort((a, b) => (a['at_s']! as int).compareTo(b['at_s']! as int));
  final pours = list.where((p) => p['water_to_g'] != null).length;
  final steps = <BrewStep>[];
  var previous = 0.0;
  Valve? valveBefore;
  var poured = 0;
  for (final p in list) {
    final valve = Valve.parse(p['valve']);
    final at = p['at_s']! as int;
    if (p['water_to_g'] case final double g) {
      final to = g.clamp(previous, water).toDouble();
      final bloom = poured == 0 && pours > 1 && to <= dose * 3;
      poured++;
      steps.add(
        BrewStep(
          kind: bloom ? BrewStepKind.bloom : BrewStepKind.pour,
          atS: at,
          addG: to - previous,
          toG: to,
          valve: valve,
          agitation: bloom || poured == pours ? agitation : null,
        ),
      );
      previous = to;
    } else {
      steps.add(
        BrewStep(
          kind: valve == valveBefore || valve == null
              ? BrewStepKind.stir
              : valve == Valve.open
              ? BrewStepKind.openValve
              : BrewStepKind.closeValve,
          atS: at,
          valve: valve,
        ),
      );
    }
    valveBefore = valve;
  }
  return steps;
}

/// Pour-over steps from the form alone: bloom, then [count] equal pours.
List<BrewStep> _fromForm({
  required double water,
  required double? bloomG,
  required int? bloomS,
  required int? count,
  required int? targetS,
  required int? drawdownS,
  required String? agitation,
}) {
  final bloom = bloomG != null && bloomG > 0 && bloomG < water
      ? bloomG.roundToDouble()
      : null;
  final pours = (count ?? 1).clamp(1, 20);
  final start = bloom == null ? 0 : (bloomS ?? defaultBloomS);
  // With a bloom, the first pour starts when it ends; spread the others
  // up to the end of the pouring window.
  final windowEnd = targetS == null
      ? null
      : targetS - (drawdownS ?? defaultDrawdownS);
  final spacing = switch (windowEnd) {
    final end? when pours > 1 && end > start => _roundTo(
      (end - start) / pours,
      5,
    ).clamp(10, 120),
    _ => defaultPourSpacingS,
  };
  final steps = <BrewStep>[
    if (bloom != null)
      BrewStep(
        kind: BrewStepKind.bloom,
        atS: 0,
        addG: bloom,
        toG: bloom,
        agitation: agitation,
      ),
  ];
  final base = bloom ?? 0;
  var previous = base;
  for (var i = 1; i <= pours; i++) {
    final to = i == pours
        ? water.roundToDouble()
        : (base + (water - base) * i / pours).roundToDouble();
    steps.add(
      BrewStep(
        kind: BrewStepKind.pour,
        atS: start + (i - 1) * spacing,
        addG: to - previous,
        toG: to,
        agitation: i == pours ? agitation : null,
      ),
    );
    previous = to;
  }
  return steps;
}

int _roundTo(double v, int step) => (v / step).round() * step;
