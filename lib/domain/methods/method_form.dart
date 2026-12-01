import 'dart:convert';

import '../../core/db/app_database.dart';
import '../../core/format/grind.dart';
import '../catalog/catalog_item.dart';
import '../catalog/localized_text.dart';
import '../catalog/seed_catalog.dart';
import '../gear/gear_capabilities.dart';
import 'variable_def.dart';

/// A piece of gear with its parsed capabilities.
class SelectedGear {
  SelectedGear(this.item)
    : caps = GearCapabilities.decode(item.capabilitiesJson);

  final GearItem item;
  final GearCapabilities caps;

  GearType get type => item.type;
}

/// What a method form depends on: the selected gear and the catalog.
class FormContext {
  const FormContext({
    required this.catalog,
    this.kettle,
    this.machine,
    this.grinder,
  });

  final SeedCatalog catalog;
  final SelectedGear? kettle;
  final SelectedGear? machine;
  final SelectedGear? grinder;

  /// The heat source of a method: the kettle for filter, the machine for
  /// espresso (`heatSource` in `methods.json`).
  SelectedGear? heatSource(String? kind) =>
      kind == 'machine' ? machine : kettle;
}

/// Evaluates `showIf` conditions against the gear and current values.
///
/// Grammar: `cond (&& cond)*`, where `cond` is `path`, `!path` or
/// `path == value`. Paths: `heatSource.tempControl`,
/// `machine.<flag>`, `grinder.<flag>`, `<variable>.milk` (the selected
/// drink type has milk), or a plain variable key (truthy when set).
class ShowIf {
  const ShowIf(this.ctx, this.values, {this.heatSourceKind});

  final FormContext ctx;
  final Map<String, Object?> values;
  final String? heatSourceKind;

  bool call(String? expression) {
    if (expression == null || expression.trim().isEmpty) return true;
    return expression.split('&&').every((c) => _cond(c.trim()));
  }

  bool _cond(String c) {
    if (c.startsWith('!')) return !_cond(c.substring(1).trim());
    final eq = c.split('==');
    if (eq.length == 2) {
      return _value(eq[0].trim())?.toString() == eq[1].trim();
    }
    final v = _value(c);
    return v != null && v != false && v != '' && v != 0;
  }

  Object? _value(String path) {
    final dot = path.indexOf('.');
    final head = dot < 0 ? path : path.substring(0, dot);
    final tail = dot < 0 ? null : path.substring(dot + 1);
    final gear = switch (head) {
      'heatSource' => ctx.heatSource(heatSourceKind),
      'machine' => ctx.machine,
      'grinder' => ctx.grinder,
      'kettle' => ctx.kettle,
      _ => null,
    };
    if (gear != null ||
        const {'heatSource', 'machine', 'grinder', 'kettle'}.contains(head)) {
      if (gear == null || tail == null) return gear;
      return _capability(gear, tail);
    }
    final value = values[head];
    if (tail == null) return value;
    if (tail == 'milk' && value is String) {
      for (final d in ctx.catalog.drinkTypes) {
        if (d.code == value) return d.milk;
      }
      return false;
    }
    return null;
  }

  Object? _capability(SelectedGear g, String name) {
    final c = g.caps;
    return switch (name) {
      'tempControl' => CapabilityRules.temperatureField(g.type, c).code,
      'frother' => c.frother,
      'preinfusionControl' => c.preinfusionControl,
      'pressureControl' => c.pressureControl,
      'autoTimer' => c.autoTimer,
      'builtInGrinder' => c.builtInGrinder != null,
      _ => c.extra[name],
    };
  }
}

/// Evaluates `a op b` with `+ - * /` over numbers and variable keys.
double? evaluate(String expression, Map<String, Object?> values) {
  final m = RegExp(r'^\s*([\w.]+)\s*([+\-*/])\s*([\w.]+)\s*$')
      .firstMatch(expression);
  double? operand(String s) =>
      double.tryParse(s) ??
      (values[s] is num ? (values[s]! as num).toDouble() : null);
  if (m == null) return operand(expression.trim());
  final a = operand(m.group(1)!);
  final b = operand(m.group(3)!);
  if (a == null || b == null) return null;
  return switch (m.group(2)) {
    '+' => a + b,
    '-' => a - b,
    '*' => a * b,
    '/' => b == 0 ? null : a / b,
    _ => null,
  };
}

/// Renders `1:{value:0.0}` with [value].
String formatComputed(String? display, double value) {
  final template = display ?? '{value:0.0}';
  return template.replaceAllMapped(RegExp(r'\{value(?::0\.(0*))?\}'), (m) {
    final decimals = m.group(1)?.length ?? 0;
    return value.toStringAsFixed(decimals);
  });
}

/// Heat source of a method kind: the machine for espresso, the kettle
/// for filter, nothing for café cups.
String? heatSourceFor(MethodKind kind) => switch (kind) {
  MethodKind.espresso => 'machine',
  MethodKind.cafe => null,
  _ => 'kettle',
};

/// The form logic for one method, independent of widgets.
class MethodForm {
  MethodForm({
    required this.variables,
    required this.catalog,
    this.gear = const [],
    this.heatSourceKind,
  });

  /// Built from a stored method definition.
  factory MethodForm.fromDefinition(
    MethodDefinition method, {
    required SeedCatalog catalog,
    List<GearItem> gear = const [],
  }) => MethodForm(
    variables: parseVariables(jsonDecode(method.variablesJson) as List),
    catalog: catalog,
    gear: gear,
    heatSourceKind: heatSourceFor(method.kind),
  );

  final List<VariableDef> variables;
  final SeedCatalog catalog;

  /// The user's gear: gearRef options and the capabilities `showIf` reads.
  final List<GearItem> gear;

  /// `kettle` or `machine`, from the method definition.
  final String? heatSourceKind;

  GearItem? gearById(Object? id) {
    for (final g in gear) {
      if (g.id == id) return g;
    }
    return null;
  }

  GearItem? _firstOf(GearType type) {
    for (final g in gear) {
      if (g.type == type) return g;
    }
    return null;
  }

  /// Gear the conditions read: the selected grinder, the machine (the
  /// selected grinder when it is a machine, else the first machine) and
  /// the first kettle.
  FormContext contextFor(Map<String, Object?> values) {
    final grinder = gearById(values['grinder']);
    final machine = grinder?.type == GearType.espressoMachine
        ? grinder
        : _firstOf(GearType.espressoMachine);
    final kettle = _firstOf(GearType.kettle);
    return FormContext(
      catalog: catalog,
      grinder: grinder == null ? null : SelectedGear(grinder),
      machine: machine == null ? null : SelectedGear(machine),
      kettle: kettle == null ? null : SelectedGear(kettle),
    );
  }

  /// Range of the grind setting for the selected grinder: the built-in
  /// grinder's settings, `maxSetting`, or ten rotations of clicks.
  ({int min, int max}) grindRange(Map<String, Object?> values) {
    final g = gearById(values['grinder']);
    if (g == null) return (min: 0, max: 999);
    final built = GearCapabilities.decode(g.capabilitiesJson).builtInGrinder;
    if (built != null) return (min: built.min, max: built.max);
    if (g.maxSetting case final max?) return (min: 0, max: max);
    return (min: 0, max: (g.clicksPerRotation ?? 100) * 10);
  }

  ShowIf _show(Map<String, Object?> values) =>
      ShowIf(contextFor(values), values, heatSourceKind: heatSourceKind);

  /// Gear a gearRef variable can pick.
  List<GearItem> gearOptions(VariableDef v) => [
    for (final g in gear)
      if (v.gearTypes.contains(g.type.code)) g,
  ];

  /// Grind notation of the selected grinder (`rotation.click`), if any.
  GrindNotation? grindNotation(Map<String, Object?> values) {
    final g = gearById(values['grinder']);
    return g == null ? null : GearDraft.fromRow(g).notation;
  }

  /// Unit of a grind setting: `clicks`, or `setting` for numbered and
  /// built-in grinders.
  String? grindUnit(Map<String, Object?> values) {
    final g = gearById(values['grinder']);
    if (g == null) return null;
    final caps = GearCapabilities.decode(g.capabilitiesJson);
    if (g.type == GearType.espressoMachine ||
        caps.grinderAdjustment != GrinderAdjustment.stepped) {
      return 'setting';
    }
    return null;
  }

  /// Variables to show for the current gear and values.
  List<VariableDef> visible(Map<String, Object?> values) {
    final show = _show(values);
    return [
      for (final v in variables)
        if (show(v.showIf)) v,
    ];
  }

  /// Starting values: each `default`, then each `defaultExpression`.
  Map<String, Object?> defaults() {
    final values = <String, Object?>{
      for (final v in variables)
        if (v.defaultValue != null) v.key: _coerce(v, v.defaultValue),
    };
    for (final v in variables) {
      if (v.defaultExpression case final e?) {
        final x = evaluate(e, values);
        if (x != null) values[v.key] = _coerce(v, x);
      }
    }
    return values;
  }

  Object? _coerce(VariableDef v, Object? value) => switch (v.type) {
    VarType.integer || VarType.duration => (value as num?)?.round(),
    VarType.number => (value as num?)?.toDouble(),
    _ => value,
  };

  /// Value of a computed variable, e.g. the ratio.
  double? computed(VariableDef v, Map<String, Object?> values) =>
      v.expression == null ? null : evaluate(v.expression!, values);

  /// Options of a choice variable: inline, or from the catalog/gear.
  List<CatalogItem> optionsFor(
    VariableDef v, [
    Map<String, Object?> values = const {},
  ]) {
    if (v.options.isNotEmpty) return v.options;
    final ctx = contextFor(values);
    final machine = ctx.machine?.caps;
    final heat = ctx.heatSource(heatSourceKind)?.caps;
    return switch (v.optionsSource) {
      'drinks.drinkTypes' => ctx.catalog.drinkTypes,
      'drinks.milkTypes' => ctx.catalog.milkTypes,
      'drinks.frotherSettings' => ctx.catalog.frotherSettings,
      'heatSource.tempLevels' => [
        for (final l in heat?.tempLevels ?? const <TempLevel>[])
          CatalogItem(code: l.code, label: l.label),
      ],
      'machine.baskets' => [
        for (final b in (machine?.extra['baskets'] as List? ?? const []))
          CatalogItem(code: '$b', label: LocalizedText.same('$b')),
      ],
      _ => const [],
    };
  }

  /// Errors by key for visible variables: `required` or `range`.
  Map<String, String> validate(Map<String, Object?> values) {
    final errors = <String, String>{};
    for (final v in visible(values)) {
      if (v.type == VarType.computed) continue;
      final value = values[v.key];
      final missing =
          value == null ||
          (value is String && value.isEmpty) ||
          (value is List && value.isEmpty);
      if (missing) {
        // A choice with no options available cannot be required.
        final noOptions =
            v.type == VarType.choice && optionsFor(v, values).isEmpty;
        // Neither can gear the user does not own yet.
        final noGear = v.type == VarType.gearRef && gearOptions(v).isEmpty;
        if (v.required && !noOptions && !noGear) errors[v.key] = 'required';
        continue;
      }
      if (v.isNumeric && value is num) {
        if ((v.min != null && value < v.min!) ||
            (v.max != null && value > v.max!)) {
          errors[v.key] = 'range';
        }
      }
    }
    return errors;
  }
}
