import 'dart:convert';

import 'package:signals/signals.dart';

import '../../../core/db/app_database.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../domain/recipes/pour_guide.dart';

/// State of the pour guide: the ratio and either the total water (filter
/// recipes scale) or the dose (fixed-dose recipes such as espresso).
class PourGuideController {
  PourGuideController(this.recipe, MethodDefinition method)
    : fixedDose = recipe.doseG != null {
    ratio = signal(recipe.ratio);
    total = signal(
      fixedDose ? recipe.doseG! : (_defaultWater(method) ?? 250).toDouble(),
    );
    guide = computed(
      () => fixedDose
          ? PourGuide.forRecipe(recipe, doseG: total.value, ratio: ratio.value)
          : PourGuide.forRecipe(
              recipe,
              waterG: total.value,
              ratio: ratio.value,
            ),
    );
  }

  final Recipe recipe;

  /// True when [total] is the dose rather than the water.
  final bool fixedDose;

  late final Signal<double> ratio;
  late final Signal<double> total;
  late final Computed<PourGuide> guide;

  static num? _defaultWater(MethodDefinition method) {
    final vars = parseVariables(jsonDecode(method.variablesJson) as List);
    for (final v in vars) {
      if (v.role == 'water') return v.defaultValue as num?;
    }
    return null;
  }

  void dispose() {
    guide.dispose();
    ratio.dispose();
    total.dispose();
  }
}
