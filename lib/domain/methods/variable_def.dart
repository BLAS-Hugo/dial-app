import '../catalog/catalog_item.dart';
import '../catalog/localized_text.dart';

enum VarType {
  number,
  integer,
  choice,
  boolean,
  duration,
  gearRef,
  phaseList,
  computed;

  static VarType parse(String s) => switch (s) {
    'number' => number,
    'integer' => integer,
    'choice' => choice,
    'bool' => boolean,
    'duration' => duration,
    'gearRef' => gearRef,
    'phaseList' => phaseList,
    'computed' => computed,
    _ => throw FormatException('Unknown variable type "$s"'),
  };
}

/// One field of a brew method, as declared in `methods.json`
/// (`variableDefFormat`). The form renders it without knowing the method.
class VariableDef {
  const VariableDef({
    required this.key,
    required this.label,
    required this.type,
    this.unit,
    this.min,
    this.max,
    this.step,
    this.defaultValue,
    this.defaultExpression,
    this.options = const [],
    this.optionsSource,
    this.required = false,
    this.role = 'none',
    this.column,
    this.showIf,
    this.section = 'recipe',
    this.gearTypes = const [],
    this.unitFromGear = false,
    this.rememberLast = false,
    this.expression,
    this.display,
    this.phaseFields = const [],
  });

  factory VariableDef.fromJson(Map<String, dynamic> json) {
    final options = json['options'];
    return VariableDef(
      key: json['key'] as String,
      label: json['label'] == null
          ? LocalizedText.same(json['key'] as String)
          : LocalizedText.fromJson(json['label']),
      type: VarType.parse(json['type'] as String),
      unit: json['unit'] as String?,
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      step: (json['step'] as num?)?.toDouble(),
      defaultValue: json['default'],
      defaultExpression: json['defaultExpression'] as String?,
      options: options is List
          ? [
              for (final o in options.cast<Map<String, dynamic>>())
                CatalogItem.fromJson(o),
            ]
          : const [],
      optionsSource: options is String ? options : null,
      required: json['required'] as bool? ?? false,
      role: json['role'] as String? ?? 'none',
      column: json['column'] as String?,
      showIf: json['showIf'] as String?,
      section: json['section'] as String? ?? 'recipe',
      gearTypes: [...?(json['gearTypes'] as List?)?.cast<String>()],
      unitFromGear: json['unitFromGear'] as bool? ?? false,
      rememberLast: json['rememberLast'] as bool? ?? false,
      expression: json['expression'] as String?,
      display: json['display'] as String?,
      phaseFields: [
        for (final f
            in (json['phaseFields'] as List? ?? const [])
                .cast<Map<String, dynamic>>())
          VariableDef.fromJson(f),
      ],
    );
  }

  final String key;
  final LocalizedText label;
  final VarType type;
  final String? unit;
  final double? min;
  final double? max;
  final double? step;
  final Object? defaultValue;

  /// e.g. `dose_g * 2`, evaluated against the other values.
  final String? defaultExpression;

  /// Inline options.
  final List<CatalogItem> options;

  /// Options from elsewhere: `drinks.drinkTypes`, `heatSource.tempLevels`,
  /// `machine.baskets`...
  final String? optionsSource;
  final bool required;

  /// dose, water, yield, grind, temp, time, ratio, agitation, none.
  final String role;

  /// Typed `cups` column, or null for `valuesJson`.
  final String? column;

  /// Capability condition, see `ShowIf`.
  final String? showIf;

  /// `recipe` or `milk`.
  final String section;

  /// gearRef: which gear types can be picked.
  final List<String> gearTypes;

  /// Grind: unit and notation come from the selected grinder.
  final bool unitFromGear;

  /// Preselect the last value used (paper, water, basket).
  final bool rememberLast;

  /// computed: e.g. `water_g / dose_g`.
  final String? expression;

  /// computed: e.g. `1:{value:0.0}`.
  final String? display;

  /// phaseList: the fields of each phase.
  final List<VariableDef> phaseFields;

  bool get isNumeric =>
      type == VarType.number ||
      type == VarType.integer ||
      type == VarType.duration;

  /// Brew tiles in the 2x2 grid: the core recipe roles.
  bool get isCore =>
      const {'dose', 'water', 'yield', 'grind', 'time'}.contains(role);
}

/// Parses a method definition's `variablesJson` list.
List<VariableDef> parseVariables(List<dynamic> json) => [
  for (final v in json.cast<Map<String, dynamic>>()) VariableDef.fromJson(v),
];
