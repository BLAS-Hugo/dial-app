import 'dart:convert';

import '../../core/db/app_database.dart';
import '../gear/gear_capabilities.dart';
import '../methods/method_form.dart';
import '../methods/variable_def.dart';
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
/// 1. the last cup of this bag with this method, as is;
/// 2. otherwise method defaults shaped by [recipe] (ratio, time,
///    agitation, Switch phases), the grinder and `rememberLast` values of
///    the last cup with this method, the last paper and water, and the
///    grinder's seeded setting for the method family.
Prefill prefill({
  required MethodForm form,
  required MethodKind kind,
  Cup? lastSameBag,
  Cup? lastSameMethod,
  Recipe? recipe,
  String? lastPaperId,
  String? lastWaterId,
}) {
  final vars = form.variables;
  final values = form.defaults();
  if (lastSameBag != null) {
    values.addAll(valuesFromCup(lastSameBag, vars));
    return Prefill(values, StartKind.last, startRefId: lastSameBag.id);
  }

  if (recipe != null) {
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
    for (final v in vars.where((v) => v.type == VarType.phaseList)) {
      final water = (values[out?.key] as num?)?.toDouble();
      values[v.key] = resolveValvePhases(recipe.phasesJson, doseG, water);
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
