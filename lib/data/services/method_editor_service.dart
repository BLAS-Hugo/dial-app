import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/methods/custom_variables.dart';
import '../../domain/methods/variable_def.dart';

/// What a new method starts from: the filter or the espresso fields.
enum MethodBase { filter, espresso }

/// Filter fields a new method keeps from the V60: the recipe, gear,
/// temperature, agitation and time, not the V60's pours.
const _filterKeys = {
  'dose_g',
  'water_g',
  'ratio',
  'grinder',
  'grind_setting',
  'temp_c',
  'temp_level',
  'agitation',
  'total_time_s',
  'paper',
  'water',
};

/// Creates methods and saves the variables you add to them (C4). Saving
/// also migrates the logged cups of the method, see [migrateValues].
class MethodEditorService {
  MethodEditorService(this.db);

  final AppDatabase db;

  static List<Map<String, dynamic>> variablesOf(MethodDefinition m) =>
      (jsonDecode(m.variablesJson) as List).cast<Map<String, dynamic>>();

  /// The variables you added to [m].
  static List<CustomVariableDraft> customOf(MethodDefinition m) => [
    for (final v in variablesOf(m))
      if (isCustomVariable(v)) CustomVariableDraft.fromJson(v),
  ];

  /// A new method named [name] with the fields of [base] and [variables].
  Future<MethodDefinition> create({
    required String name,
    required MethodBase base,
    List<CustomVariableDraft> variables = const [],
  }) async {
    final source =
        await (db.select(db.methodDefinitions)..where(
              (t) =>
                  t.code.equals(base == MethodBase.filter ? 'v60' : 'espresso'),
            ))
            .getSingle();
    final fields = [
      for (final v in variablesOf(source))
        if (base == MethodBase.espresso || _filterKeys.contains(v['key'])) v,
    ];
    return db
        .into(db.methodDefinitions)
        .insertReturning(
          MethodDefinitionsCompanion.insert(
            kind: base == MethodBase.espresso
                ? MethodKind.espresso
                : MethodKind.custom,
            customName: Value(name.trim()),
            variablesJson: jsonEncode(_withCustom(fields, variables)),
          ),
        );
  }

  /// [fields] without the custom ones, then [variables] (new ones get a
  /// key).
  static List<Map<String, Object?>> _withCustom(
    List<Map<String, dynamic>> fields,
    List<CustomVariableDraft> variables,
  ) {
    final kept = [
      for (final v in fields)
        if (!isCustomVariable(v)) v,
    ];
    final keys = {for (final v in fields) v['key'] as String};
    final added = <Map<String, Object?>>[];
    for (final d in variables) {
      final key = d.key ?? customKey(d.label, keys);
      keys.add(key);
      added.add(d.toJson(newKey: key));
    }
    return [...kept, ...added];
  }

  /// Cups of [methodId] that would lose a value if its custom variables
  /// became [variables].
  Future<int> affectedCups(
    String methodId,
    List<CustomVariableDraft> variables,
  ) async {
    final (before, after) = await _defs(methodId, variables);
    var n = 0;
    for (final c in await _cups(methodId)) {
      if (migrationDrops(_values(c), before, after)) n++;
    }
    return n;
  }

  /// Saves [variables] as the custom variables of [methodId] (and its new
  /// [name], for your own methods), and migrates its cups.
  Future<void> save(
    String methodId,
    List<CustomVariableDraft> variables, {
    String? name,
  }) => db.transaction(() async {
    final m = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.id.equals(methodId))).getSingle();
    final json = _withCustom(variablesOf(m), variables);
    final before = parseVariables(variablesOf(m));
    final after = parseVariables(json);
    final now = DateTime.now();
    await (db.update(
      db.methodDefinitions,
    )..where((t) => t.id.equals(methodId))).write(
      MethodDefinitionsCompanion(
        variablesJson: Value(jsonEncode(json)),
        customName: name == null || m.code != null
            ? const Value.absent()
            : Value(name.trim()),
        updatedAt: Value(now),
      ),
    );
    for (final c in await _cups(methodId)) {
      final values = _values(c);
      if (!migrationDrops(values, before, after)) continue;
      await (db.update(db.cups)..where((t) => t.id.equals(c.id))).write(
        CupsCompanion(
          valuesJson: Value(jsonEncode(migrateValues(values, before, after))),
          updatedAt: Value(now),
        ),
      );
    }
  });

  Future<(List<VariableDef>, List<VariableDef>)> _defs(
    String methodId,
    List<CustomVariableDraft> variables,
  ) async {
    final m = await (db.select(
      db.methodDefinitions,
    )..where((t) => t.id.equals(methodId))).getSingle();
    return (
      parseVariables(variablesOf(m)),
      parseVariables(_withCustom(variablesOf(m), variables)),
    );
  }

  Future<List<Cup>> _cups(String methodId) =>
      (db.select(db.cups)..where(
            (t) =>
                t.methodId.equals(methodId) &
                t.deletedAt.isNull() &
                t.valuesJson.isNotNull(),
          ))
          .get();

  static Map<String, Object?> _values(Cup c) =>
      (jsonDecode(c.valuesJson!) as Map).cast<String, Object?>();
}
