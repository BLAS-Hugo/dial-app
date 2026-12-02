import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../methods/variable_def.dart';

/// Typed `cups` columns a variable can map to (`column` in methods.json).
const cupColumns = {
  'doseG',
  'waterOrYieldG',
  'grinderId',
  'grindSetting',
  'tempC',
  'tempLevel',
  'totalTimeS',
  'paperId',
  'waterId',
  'drinkType',
  'milkType',
  'milkG',
};

double? _real(Object? v) => (v as num?)?.toDouble();
int? _int(Object? v) => (v as num?)?.round();
String? _text(Object? v) => v as String?;

/// A variable the brew produces rather than one you set: the espresso
/// yield and the brew time. The recipe gives its target; the result step
/// records what actually happened. Filter water is the recipe itself.
bool isResult(VariableDef v) =>
    (v.role == 'yield' && v.column == 'waterOrYieldG') ||
    (v.role == 'time' && v.column == 'totalTimeS');

/// Splits form values into typed cup columns and `valuesJson`. Every
/// typed column is written, null when absent, so an edit clears what the
/// user removed. Computed variables are not stored.
///
/// [values] is the recipe: for result variables ([isResult]) it holds the
/// target, stored in `targetOutG` / `targetTimeS`. [actuals] holds what
/// the brew did, stored in `waterOrYieldG` / `totalTimeS`; a result
/// variable missing from it is taken as on target.
CupsCompanion cupRecipeColumns(
  Map<String, Object?> values,
  List<VariableDef> variables, {
  Map<String, Object?> actuals = const {},
}) {
  final typed = <String, Object?>{};
  final extra = <String, Object?>{};
  Object? targetOut;
  Object? targetTime;
  for (final v in variables) {
    if (v.type == VarType.computed) continue;
    var value = values[v.key];
    if (isResult(v)) {
      if (v.role == 'yield') targetOut = value;
      if (v.role == 'time') targetTime = value;
      // No result recorded for it: the brew is taken as on target.
      if (actuals.containsKey(v.key)) value = actuals[v.key];
    }
    if (v.column case final c? when cupColumns.contains(c)) {
      typed[c] = value;
    } else if (value != null) {
      extra[v.key] = value;
    }
  }
  return CupsCompanion(
    doseG: Value(_real(typed['doseG'])),
    waterOrYieldG: Value(_real(typed['waterOrYieldG'])),
    targetOutG: Value(_real(targetOut)),
    targetTimeS: Value(_int(targetTime)),
    grinderId: Value(_text(typed['grinderId'])),
    grindSetting: Value(_int(typed['grindSetting'])),
    tempC: Value(_real(typed['tempC'])),
    tempLevel: Value(_text(typed['tempLevel'])),
    totalTimeS: Value(_int(typed['totalTimeS'])),
    paperId: Value(_text(typed['paperId'])),
    waterId: Value(_text(typed['waterId'])),
    drinkType: Value(_text(typed['drinkType'])),
    milkType: Value(_text(typed['milkType'])),
    milkG: Value(_real(typed['milkG'])),
    valuesJson: Value(extra.isEmpty ? null : jsonEncode(extra)),
  );
}

Object? _column(Cup cup, String column) => switch (column) {
  'doseG' => cup.doseG,
  'waterOrYieldG' => cup.waterOrYieldG,
  'grinderId' => cup.grinderId,
  'grindSetting' => cup.grindSetting,
  'tempC' => cup.tempC,
  'tempLevel' => cup.tempLevel,
  'totalTimeS' => cup.totalTimeS,
  'paperId' => cup.paperId,
  'waterId' => cup.waterId,
  'drinkType' => cup.drinkType,
  'milkType' => cup.milkType,
  'milkG' => cup.milkG,
  _ => null,
};

/// The recipe stored on [cup], keyed by variable: targets for result
/// variables (the actual on cups logged before targets existed). Missing
/// ones are left out so defaults can fill them.
Map<String, Object?> valuesFromCup(Cup cup, List<VariableDef> variables) {
  final extra = cup.valuesJson == null
      ? const <String, dynamic>{}
      : jsonDecode(cup.valuesJson!) as Map<String, dynamic>;
  final values = <String, Object?>{};
  for (final v in variables) {
    if (v.type == VarType.computed) continue;
    final typed = v.column != null && cupColumns.contains(v.column);
    final target = !isResult(v)
        ? null
        : (v.role == 'yield' ? cup.targetOutG : cup.targetTimeS);
    final value = target ?? (typed ? _column(cup, v.column!) : extra[v.key]);
    if (value != null) values[v.key] = value;
  }
  return values;
}

/// What the brew of [cup] actually did, for its result variables.
Map<String, Object?> actualsFromCup(Cup cup, List<VariableDef> variables) => {
  for (final v in variables)
    if (isResult(v)) v.key: ?_column(cup, v.column!),
};

/// Key of the variable with [role] (`dose`, `water`, `yield`, `time`...).
VariableDef? byRole(List<VariableDef> variables, String role) {
  for (final v in variables) {
    if (v.role == role) return v;
  }
  return null;
}
