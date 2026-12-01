import 'variable_def.dart';

/// What you can add to a method yourself.
enum CustomVarType { number, choice, yesNo }

/// One option of a choice you added: [code] stays when you rename it, so
/// logged cups keep their value.
typedef CustomOption = ({String? code, String label});

/// A variable you add to a method (C4): a number with a unit, a choice or
/// a yes/no. Stored in `variablesJson` like the built-in ones, with
/// `"custom": true` so a seed update keeps it.
class CustomVariableDraft {
  const CustomVariableDraft({
    this.key,
    this.label = '',
    this.type = CustomVarType.number,
    this.unit = '',
    this.min,
    this.max,
    this.step = 1,
    this.options = const [],
  });

  /// Reads a variable written by [toJson].
  factory CustomVariableDraft.fromJson(Map<String, dynamic> json) {
    final label = json['label'];
    return CustomVariableDraft(
      key: json['key'] as String,
      label: label is Map ? label['en'] as String : '${json['key']}',
      type: switch (json['type']) {
        'choice' => CustomVarType.choice,
        'bool' => CustomVarType.yesNo,
        _ => CustomVarType.number,
      },
      unit: json['unit'] as String? ?? '',
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      step: (json['step'] as num?)?.toDouble() ?? 1,
      options: [
        for (final o
            in (json['options'] as List? ?? const [])
                .cast<Map<String, dynamic>>())
          (
            code: o['code'] as String,
            label: (o['label'] as Map)['en'] as String,
          ),
      ],
    );
  }

  /// Null until saved; then fixed, so renaming keeps the logged values.
  final String? key;
  final String label;
  final CustomVarType type;
  final String unit;
  final double? min;
  final double? max;

  /// Number precision: 1, 0.5 or 0.1.
  final double step;
  final List<CustomOption> options;

  CustomVariableDraft copyWith({
    String? label,
    CustomVarType? type,
    String? unit,
    double? Function()? min,
    double? Function()? max,
    double? step,
    List<CustomOption>? options,
  }) => CustomVariableDraft(
    key: key,
    label: label ?? this.label,
    type: type ?? this.type,
    unit: unit ?? this.unit,
    min: min == null ? this.min : min(),
    max: max == null ? this.max : max(),
    step: step ?? this.step,
    options: options ?? this.options,
  );

  /// Field → error code: `label` (`required`, `taken`), `range`
  /// (min not below max) and `options` (`few`: fewer than 2,
  /// `duplicate`). [takenLabels] are the method's other variables'
  /// labels, any case.
  Map<String, String> validate({Iterable<String> takenLabels = const []}) {
    final errors = <String, String>{};
    final name = label.trim();
    if (name.isEmpty) {
      errors['label'] = 'required';
    } else if (takenLabels.any((l) => l.toLowerCase() == name.toLowerCase())) {
      errors['label'] = 'taken';
    }
    if (type == CustomVarType.number &&
        min != null &&
        max != null &&
        min! >= max!) {
      errors['range'] = 'range';
    }
    if (type == CustomVarType.choice) {
      final names = [
        for (final o in options)
          if (o.label.trim().isNotEmpty) o.label.trim().toLowerCase(),
      ];
      if (names.length < 2) {
        errors['options'] = 'few';
      } else if (names.toSet().length != names.length) {
        errors['options'] = 'duplicate';
      }
    }
    return errors;
  }

  /// The `variablesJson` entry, keyed [key] (or [newKey] for a new one).
  /// Empty options are dropped and new ones get a code from their label.
  Map<String, Object?> toJson({String? newKey}) {
    final k = key ?? newKey!;
    final name = label.trim();
    final codes = <String>{
      for (final o in options)
        if (o.code != null) o.code!,
    };
    final choices = <Map<String, Object?>>[];
    for (final o in options) {
      final text = o.label.trim();
      if (text.isEmpty) continue;
      final code = o.code ?? uniqueCode(slug(text), codes);
      codes.add(code);
      choices.add({
        'code': code,
        'label': {'en': text, 'fr': text},
      });
    }
    return {
      'key': k,
      'label': {'en': name, 'fr': name},
      'type': switch (type) {
        CustomVarType.number => 'number',
        CustomVarType.choice => 'choice',
        CustomVarType.yesNo => 'bool',
      },
      if (type == CustomVarType.number) ...{
        if (unit.trim().isNotEmpty) 'unit': unit.trim(),
        'min': ?min,
        'max': ?max,
        'step': step,
      },
      if (type == CustomVarType.choice) 'options': choices,
      'required': false,
      'role': 'none',
      'section': 'recipe',
      'custom': true,
    };
  }
}

/// `Brew ratio (bypass)` → `brew_ratio_bypass`; `x` when nothing is left.
String slug(String label) {
  final s = label
      .toLowerCase()
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll(RegExp('[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return s.isEmpty ? 'x' : s;
}

/// [base], or `base_2`, `base_3`... whichever is not in [taken].
String uniqueCode(String base, Set<String> taken) {
  if (!taken.contains(base)) return base;
  var i = 2;
  while (taken.contains('${base}_$i')) {
    i++;
  }
  return '${base}_$i';
}

/// Key of a new variable labelled [label]: `my_` plus its slug, so it
/// never clashes with a built-in key, now or in a later seed.
String customKey(String label, Iterable<String> takenKeys) =>
    uniqueCode('my_${slug(label)}', takenKeys.toSet());

/// Whether a `variablesJson` entry is one you added.
bool isCustomVariable(Map<String, dynamic> json) => json['custom'] == true;

/// A seed update of a built-in method: the new seed [seed] variables, then
/// the ones you added to [current] whose keys the seed doesn't use.
List<Map<String, dynamic>> mergeSeedVariables(
  List<Map<String, dynamic>> seed,
  List<Map<String, dynamic>> current,
) {
  final keys = {for (final v in seed) v['key']};
  return [
    ...seed,
    for (final v in current)
      if (isCustomVariable(v) && !keys.contains(v['key'])) v,
  ];
}

/// A cup's `valuesJson` after its method changed from [before] to
/// [after]: values of variables you removed are dropped, and so are
/// values that no longer fit (a removed choice option, a number turned
/// yes/no...). Built-in values are never touched.
Map<String, Object?> migrateValues(
  Map<String, Object?> values,
  List<VariableDef> before,
  List<VariableDef> after,
) {
  final had = {for (final v in before) v.key: v};
  final now = {for (final v in after) v.key: v};
  final out = <String, Object?>{};
  for (final MapEntry(:key, :value) in values.entries) {
    final def = now[key];
    if (def == null) {
      // Unknown before too: not ours to drop.
      if (!had.containsKey(key)) out[key] = value;
      continue;
    }
    final fits = switch (def.type) {
      VarType.choice when def.options.isNotEmpty => def.options.any(
        (o) => o.code == value,
      ),
      VarType.boolean => value is bool,
      VarType.number || VarType.integer || VarType.duration => value is num,
      _ => true,
    };
    if (fits || value == null) out[key] = value;
  }
  return out;
}

/// Whether [migrateValues] changes [values].
bool migrationDrops(
  Map<String, Object?> values,
  List<VariableDef> before,
  List<VariableDef> after,
) => migrateValues(values, before, after).length != values.length;
