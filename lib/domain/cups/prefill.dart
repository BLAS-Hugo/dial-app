import 'dart:convert';

import '../../core/db/app_database.dart';
import '../gear/gear_capabilities.dart';
import '../methods/method_form.dart';
import '../methods/variable_def.dart';
import '../recipes/pour_guide.dart';
import 'cup_values.dart';

/// Starting values of the brew step and where they came from.
class Prefill {
  const Prefill(this.values, this.start, {this.startRefId});

  final Map<String, Object?> values;
  final StartKind start;

  /// Cup or recipe id the values came from.
  final String? startRefId;
}

/// Snaps [value] to [step] from zero.
double _snap(double value, double? step) {
  if (step == null || step <= 0) return value;
  final n = (value / step).round() * step;
  return double.parse(n.toStringAsFixed(6));
}

/// Builds the brew step's starting values:
///
/// 1. with a [guide] ("Brew with this recipe"), the pour guide's dose,
///    water, time, bloom and phases for [recipe];
/// 2. otherwise the last cup of this bag with this method, as is;
/// 3. otherwise method defaults shaped by [recipe] (ratio, time,
///    agitation, bloom and pour count, Switch phases), the grinder and `rememberLast` values of
///    the last cup with this method, the last paper and water, and the
///    grinder's seeded setting for the method family.
Prefill prefill({
  required MethodForm form,
  required MethodKind kind,
  Cup? lastSameBag,
  Cup? lastSameMethod,
  Recipe? recipe,
  PourGuide? guide,
  String? lastPaperId,
  String? lastWaterId,
}) {
  assert(guide == null || recipe != null, 'a guide needs its recipe');
  final vars = form.variables;
  final values = form.defaults();
  if (lastSameBag != null && guide == null) {
    values.addAll(valuesFromCup(lastSameBag, vars));
    return Prefill(values, StartKind.last, startRefId: lastSameBag.id);
  }

  if (recipe != null && guide != null) {
    _applyGuide(values, vars, recipe, guide);
  } else if (recipe != null) {
    final dose = byRole(vars, 'dose');
    if (dose != null && recipe.doseG != null) values[dose.key] = recipe.doseG;
    final doseG = (values[dose?.key] as num?)?.toDouble();
    final out = byRole(vars, 'water') ?? byRole(vars, 'yield');
    if (out != null && doseG != null) {
      values[out.key] = _snap(doseG * recipe.ratio, out.step);
    }
    final time = byRole(vars, 'time');
    if (time != null && recipe.targetTimeMinS != null) {
      final max = recipe.targetTimeMaxS ?? recipe.targetTimeMinS!;
      values[time.key] = ((recipe.targetTimeMinS! + max) / 2).round();
    }
    final agitation = byRole(vars, 'agitation');
    if (agitation != null && recipe.agitation != null) {
      values[agitation.key] = recipe.agitation;
    }
    final water = (values[out?.key] as num?)?.toDouble();
    for (final v in vars.where((v) => v.type == VarType.phaseList)) {
      values[v.key] = resolveValvePhases(recipe.phasesJson, doseG, water);
    }
    if (doseG != null && water != null && doseG > 0) {
      _applyBloom(
        values,
        vars,
        PourGuide.resolve(
          ratio: water / doseG,
          waterG: water,
          doseG: doseG,
          phases: parsePhases(recipe.phasesJson),
        ),
      );
    }
  }

  if (lastSameMethod != null) {
    final last = valuesFromCup(lastSameMethod, vars);
    for (final v in vars) {
      if ((v.rememberLast || v.key == 'grinder') && last[v.key] != null) {
        values[v.key] = last[v.key];
      }
    }
    if (last['grinder'] == values['grinder'] && last['grind_setting'] != null) {
      values['grind_setting'] = last['grind_setting'];
    }
  }

  for (final v in vars.where((v) => v.type == VarType.gearRef)) {
    final options = form.gearOptions(v);
    final ids = {for (final g in options) g.id};
    final remembered = switch (v.column) {
      'paperId' => lastPaperId,
      'waterId' => lastWaterId,
      _ => null,
    };
    if (values[v.key] == null && ids.contains(remembered)) {
      values[v.key] = remembered;
    }
    if (!ids.contains(values[v.key])) values.remove(v.key);
    if (values[v.key] == null && v.required && options.isNotEmpty) {
      values[v.key] = _preferredGrinder(options, kind).id;
    }
  }

  if (values['grind_setting'] == null) {
    final grinder = form.gearById(values['grinder']);
    if (grinder != null) {
      final family = kind == MethodKind.espresso ? 'espresso' : 'filter';
      final seeded = grinderDefault(
        GearCapabilities.decode(grinder.capabilitiesJson),
        family,
      );
      if (seeded != null) values['grind_setting'] = seeded;
    }
  }

  return Prefill(
    values,
    recipe == null ? StartKind.blank : StartKind.recipe,
    startRefId: recipe?.id,
  );
}

/// Writes a resolved pour guide into the form values.
void _applyGuide(
  Map<String, Object?> values,
  List<VariableDef> vars,
  Recipe recipe,
  PourGuide guide,
) {
  final dose = byRole(vars, 'dose');
  if (dose != null) values[dose.key] = _snap(guide.doseG, dose.step);
  final out = byRole(vars, 'water') ?? byRole(vars, 'yield');
  if (out != null) values[out.key] = guide.waterG;
  final time = byRole(vars, 'time');
  if (time != null && guide.targetTimeS != null) {
    values[time.key] = guide.targetTimeS;
  }
  final agitation = byRole(vars, 'agitation');
  if (agitation != null && recipe.agitation != null) {
    values[agitation.key] = recipe.agitation;
  }
  _applyBloom(values, vars, guide);
  for (final v in vars.where((v) => v.type == VarType.phaseList)) {
    values[v.key] = guide.valvePhases();
  }
}

/// Writes a guide's bloom water and time and its pour count, for the
/// methods that have those fields (pour-over).
void _applyBloom(
  Map<String, Object?> values,
  List<VariableDef> vars,
  PourGuide guide,
) {
  final keys = {for (final v in vars) v.key};
  if (keys.contains('bloom_water_g')) values['bloom_water_g'] = guide.bloomG;
  if (keys.contains('bloom_time_s')) values['bloom_time_s'] = guide.bloomTimeS;
  if (keys.contains('pour_count') && guide.pours.isNotEmpty) {
    values['pour_count'] = guide.pourCountAfterBloom;
  }
}

/// Espresso prefers a machine with a built-in grinder, filter a grinder.
GearItem _preferredGrinder(List<GearItem> options, MethodKind kind) {
  final want = kind == MethodKind.espresso
      ? GearType.espressoMachine
      : GearType.grinder;
  return options.firstWhere((g) => g.type == want, orElse: () => options.first);
}

/// Switch phases of a recipe as form values: valve, absolute water and
/// start time. Phases without a valve (pour-over) are dropped.
List<Map<String, Object?>> resolveValvePhases(
  String phasesJson,
  double? doseG,
  double? waterG,
) {
  final phases = (jsonDecode(phasesJson) as List).cast<Map<String, dynamic>>();
  double? pourTo(Map<String, dynamic>? p) => switch (p) {
    {'doseX': final num x} when doseG != null => x * doseG,
    {'pct': final num pct} when waterG != null => waterG * pct / 100,
    _ => null,
  };
  return [
    for (final p in phases)
      if (p['valve'] case final String valve)
        {
          'valve': valve,
          if (pourTo(p['pourTo'] as Map<String, dynamic>?) case final g?)
            'water_to_g': _snap(g, 5),
          if (p['atS'] case final num at) 'at_s': at.round(),
        },
  ];
}
