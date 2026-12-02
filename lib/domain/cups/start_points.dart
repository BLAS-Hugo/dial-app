import 'dart:convert';

import '../../core/db/app_database.dart';
import '../methods/variable_def.dart';
import 'cup_values.dart';

/// Two cups brewed with the same recipe: same grinder and setting, dose,
/// water or target yield, and temperature. Time, the actual yield and
/// tasting are outcomes.
bool sameRecipe(Cup a, Cup b) {
  bool close(double? x, double? y, double tolerance) =>
      x == null || y == null ? x == y : (x - y).abs() <= tolerance;
  return a.grinderId == b.grinderId &&
      a.grindSetting == b.grindSetting &&
      close(a.doseG, b.doseG, 0.05) &&
      close(
        a.targetOutG ?? a.waterOrYieldG,
        b.targetOutG ?? b.waterOrYieldG,
        0.5,
      ) &&
      close(a.tempC, b.tempC, 0.5) &&
      a.tempLevel == b.tempLevel;
}

/// A recipe that earned its place: brewed at least twice, best average.
class BestRecipe {
  const BestRecipe({
    required this.cup,
    required this.cups,
    required this.meanGrade,
  });

  /// The most recent cup brewed with it.
  final Cup cup;

  /// How many graded cups used it.
  final int cups;
  final double meanGrade;
}

/// Minimum cups at one recipe before it can be the best.
const bestRecipeMinCups = 2;

/// The best recipe among [cups] (one bag and method, or one bean): the
/// recipe with the highest mean grade over at least [bestRecipeMinCups]
/// graded, non-excluded cups. Ties go to the most recent. Null when no
/// recipe has been brewed often enough.
BestRecipe? bestRecipe(Iterable<Cup> cups) {
  final graded = [
    for (final c in cups)
      if (!c.excluded && c.grade != null && c.deletedAt == null) c,
  ]..sort((a, b) => a.brewedAt.compareTo(b.brewedAt));
  final groups = <List<Cup>>[];
  for (final c in graded) {
    final group = groups.where((g) => sameRecipe(g.first, c)).firstOrNull;
    if (group == null) {
      groups.add([c]);
    } else {
      group.add(c);
    }
  }
  BestRecipe? best;
  for (final g in groups) {
    if (g.length < bestRecipeMinCups) continue;
    final mean = g.map((c) => c.grade!).reduce((a, b) => a + b) / g.length;
    final latest = g.last;
    if (best == null ||
        mean > best.meanGrade ||
        (mean == best.meanGrade &&
            !latest.brewedAt.isBefore(best.cup.brewedAt))) {
      best = BestRecipe(cup: latest, cups: g.length, meanGrade: mean);
    }
  }
  return best;
}

/// Variables that are results of a brew, not choices: a different value
/// is not a change of recipe.
bool isOutcome(VariableDef v) => v.role == 'time' || v.key == 'drawdown_time_s';

bool _same(Object? a, Object? b) {
  if (a is num && b is num) return (a - b).abs() < 1e-6;
  if (a is List && b is List) {
    return jsonEncode(a) == jsonEncode(b);
  }
  return a == b;
}

/// Keys of the variables whose value differs between [start] and
/// [current]. Computed ones are left out.
Set<String> changedKeys(
  Map<String, Object?> start,
  Map<String, Object?> current,
  List<VariableDef> variables,
) => {
  for (final v in variables)
    if (v.type != VarType.computed && !_same(start[v.key], current[v.key]))
      v.key,
};

/// Recipe changes that count for the multi-variable warning: outcomes
/// such as the total time don't.
int recipeChanges(Set<String> changed, List<VariableDef> variables) =>
    variables.where((v) => changed.contains(v.key) && !isOutcome(v)).length;

/// How the cup after a followed suggestion compared to the one before.
/// Null until both are graded.
SuggestionOutcome? outcomeOf(double? before, double? after) {
  if (before == null || after == null) return null;
  if ((after - before).abs() < 1e-9) return SuggestionOutcome.same;
  return after > before ? SuggestionOutcome.better : SuggestionOutcome.worse;
}

/// Form values of [base] with a suggestion's change applied. [payload] is
/// the stored option (`variable`, `to`).
Map<String, Object?> applySuggestion(
  Map<String, Object?> base,
  Map<String, dynamic> payload,
  List<VariableDef> variables,
) {
  final values = {...base};
  final to = payload['to'];
  VariableDef? key(String role) => byRole(variables, role);
  final target = switch (payload['variable']) {
    'grind' => key('grind'),
    'ratio' => key('water'),
    'dose' => key('dose'),
    'yieldG' => key('yield') ?? key('water'),
    'temperature' =>
      to is String
          ? variables.where((v) => v.key == 'temp_level').firstOrNull
          : variables.where((v) => v.key == 'temp_c').firstOrNull,
    'agitation' => key('agitation'),
    _ => null,
  };
  if (target != null && to != null) {
    values[target.key] = switch (target.type) {
      VarType.integer || VarType.duration => (to as num).round(),
      VarType.number => (to as num).toDouble(),
      _ => to,
    };
  }
  return values;
}
