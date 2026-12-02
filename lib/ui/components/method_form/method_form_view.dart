import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/format/duration.dart';
import '../../../domain/catalog/catalog_item.dart';
import '../../../domain/catalog/localized_text.dart';
import '../../../domain/methods/method_form.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';
import '../catalog_picker.dart';
import '../inputs/more_section.dart';
import '../inputs/quick_number_sheet.dart';
import '../inputs/step_math.dart';
import '../inputs/value_tile.dart';
import 'phase_editor.dart';

/// Called with a variable key and its new value (null clears it).
typedef FieldChanged = void Function(String key, Object? value);

/// Renders any method from its variable definitions: core recipe tiles
/// in a 2x2 grid, the ratio, gear and temperature, the milk section, and
/// everything else behind "More". Controlled: the parent owns [values].
class MethodFormView extends StatelessWidget {
  const MethodFormView({
    super.key,
    required this.form,
    required this.values,
    required this.onChanged,
    this.errors = const {},
    this.changed = const {},
    this.labelFor,
  });

  final MethodForm form;
  final Map<String, Object?> values;
  final FieldChanged onChanged;

  /// From [MethodForm.validate]: highlighted tiles.
  final Map<String, String> errors;

  /// Keys changed from the start point: their tiles are highlighted.
  final Set<String> changed;

  /// Overrides a variable's label (e.g. "Target yield"); null keeps it.
  final String? Function(VariableDef v)? labelFor;

  /// Shown above "More": the 2x2 tiles, temperature and required fields.
  static bool isPrimary(VariableDef v) =>
      v.isCore ||
      v.role == 'temp' ||
      v.type == VarType.computed ||
      (v.required && v.type != VarType.phaseList);

  @override
  Widget build(BuildContext context) {
    final visible = form.visible(values);
    final recipe = [
      for (final v in visible)
        if (v.section != 'milk') v,
    ];
    final milk = [
      for (final v in visible)
        if (v.section == 'milk') v,
    ];
    final core = [
      for (final v in recipe)
        if (v.isCore && v.isNumeric) v,
    ];
    final computed = [
      for (final v in recipe)
        if (v.type == VarType.computed) v,
    ];
    final primary = [
      for (final v in recipe)
        if (isPrimary(v) && !core.contains(v) && !computed.contains(v)) v,
    ];
    final more = [
      for (final v in recipe)
        if (!isPrimary(v)) v,
    ];

    Widget field(VariableDef v) => KeyedSubtree(
      key: ValueKey('field-${v.key}'),
      child: VariableField(
        def: v,
        form: form,
        values: values,
        error: errors[v.key],
        highlighted: changed.contains(v.key),
        label: labelFor?.call(v),
        onChanged: (value) => onChanged(v.key, value),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Grid(children: [for (final v in core) field(v)]),
        for (final v in computed)
          _ComputedLine(def: v, value: form.computed(v, values)),
        for (final v in primary) ...[
          const SizedBox(height: DialSpace.m),
          field(v),
        ],
        if (milk.isNotEmpty) ...[
          const SizedBox(height: DialSpace.l),
          for (final v in milk) ...[
            field(v),
            const SizedBox(height: DialSpace.m),
          ],
        ],
        if (more.isNotEmpty) ...[
          const SizedBox(height: DialSpace.m),
          MoreSection(
            setCount: more.where((v) => values[v.key] != null).length,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final v in more) ...[
                  field(v),
                  const SizedBox(height: DialSpace.m),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < children.length; i += 2)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : DialSpace.m),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: DialSpace.m),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
    ],
  );
}

class _ComputedLine extends StatelessWidget {
  const _ComputedLine({required this.def, required this.value});

  final VariableDef def;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: DialSpace.s),
      child: Text(
        '${def.label.of(locale)} '
        '${value == null ? '—' : formatComputed(def.display, value!)}',
        key: ValueKey('computed-${def.key}'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// One variable, rendered from its type.
class VariableField extends StatelessWidget {
  const VariableField({
    super.key,
    required this.def,
    required this.form,
    required this.values,
    required this.onChanged,
    this.value,
    this.error,
    this.highlighted = false,
    this.label,
    this.note,
  });

  final VariableDef def;
  final MethodForm form;
  final Map<String, Object?> values;
  final ValueChanged<Object?> onChanged;

  /// Overrides `values[def.key]` (phase fields).
  final Object? value;
  final String? error;

  /// Changed from the start point.
  final bool highlighted;

  /// Replaces the variable's own label.
  final String? label;

  /// Helper line when there is no error (e.g. "Target 36 g").
  final String? note;

  Object? get _value => value ?? values[def.key];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final label = this.label ?? def.label.of(locale);
    final helper = error == null
        ? note
        : (error == 'required' ? l10n.fieldRequired : l10n.fieldOutOfRange);
    return switch (def.type) {
      VarType.number ||
      VarType.integer ||
      VarType.duration => _number(context, label, helper),
      VarType.choice => _ChoiceField(
        label: label,
        options: form.optionsFor(def, values),
        selected: _value as String?,
        required: def.required,
        helper: helper,
        highlighted: highlighted,
        onChanged: onChanged,
      ),
      VarType.boolean => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        value: _value == true,
        onChanged: onChanged,
      ),
      VarType.gearRef => _gear(context, label, helper),
      VarType.phaseList => PhaseEditor(
        def: def,
        form: form,
        values: values,
        phases: [
          for (final p in (_value as List? ?? const []))
            Map<String, Object?>.of(p as Map<String, Object?>),
        ],
        onChanged: onChanged,
      ),
      VarType.computed => _ComputedLine(
        def: def,
        value: form.computed(def, values),
      ),
    };
  }

  bool get _isGrind => def.role == 'grind' && def.unitFromGear;

  Widget _number(BuildContext context, String label, String? helper) {
    final v = _value as num?;
    final notation = _isGrind ? form.grindNotation(values) : null;
    final unit = _isGrind
        ? (notation == null ? form.grindUnit(values) ?? def.unit : null)
        : (def.type == VarType.duration ? null : def.unit);
    String format(double x) => switch (def.type) {
      VarType.duration => formatSeconds(x.round()),
      _ when notation != null => notation.format(x.round()),
      _ => StepRange(min: 0, max: 1, step: def.step ?? 1).format(x),
    };
    return ValueTile(
      label: label,
      value: v == null ? null : format(v.toDouble()),
      unit: unit,
      helper: helper,
      highlighted: highlighted,
      onTap: () => unawaited(_editNumber(context, label, unit, format)),
    );
  }

  Future<void> _editNumber(
    BuildContext context,
    String label,
    String? unit,
    String Function(double) format,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notation = _isGrind ? form.grindNotation(values) : null;
    final grind = _isGrind ? form.grindRange(values) : null;
    final step = def.step ?? 1;
    final range = StepRange(
      min: grind?.min.toDouble() ?? def.min ?? 0,
      max: grind?.max.toDouble() ?? def.max ?? 9999,
      step: step,
    );
    final current =
        (_value as num?)?.toDouble() ??
        (range.min <= 0 && range.max >= 0 ? range.clamp(0) : range.min);
    final result = await showQuickNumberSheet(
      context,
      value: current,
      spec: QuickNumberSpec(
        label: label,
        unit: unit,
        range: range,
        steps: _steps(step),
        format: format,
        parse: switch (def.type) {
          VarType.duration => (t) => parseSeconds(t)?.toDouble(),
          _ when notation != null => (t) => notation.parse(t)?.toDouble(),
          _ => null,
        },
        helper: notation == null ? null : (x) => l10n.grindClicks(x.round()),
      ),
    );
    if (result == null) return;
    onChanged(def.type == VarType.number ? result : result.round());
  }

  /// Two stepper sizes: the declared step and a coarse one.
  static List<double> _steps(double step) => [
    step,
    if (step < 1) 1 else if (step == 5) 30 else step * 10,
  ];

  Widget _gear(BuildContext context, String label, String? helper) {
    final l10n = AppLocalizations.of(context);
    final options = form.gearOptions(def);
    final selected = form.gearById(_value);
    return ValueTile(
      label: label,
      value: selected?.name,
      highlighted: highlighted,
      helper: helper ?? (options.isEmpty ? l10n.noGearOfType : null),
      onTap: options.isEmpty
          ? null
          : () async {
              final picked = await showCatalogPicker(
                context,
                title: label,
                selected: {?selected?.id},
                items: [
                  for (final g in options)
                    CatalogItem(code: g.id, label: LocalizedText.same(g.name)),
                ],
              );
              if (picked == null) return;
              final id = picked.isEmpty ? null : picked.first;
              // Tapping the selected optional gear clears it.
              onChanged(!def.required && id == selected?.id ? null : id);
            },
    );
  }
}

/// Chips for a short list, a picker tile for a long one.
class _ChoiceField extends StatelessWidget {
  const _ChoiceField({
    required this.label,
    required this.options,
    required this.selected,
    required this.required,
    required this.onChanged,
    this.helper,
    this.highlighted = false,
  });

  static const chipLimit = 6;

  final String label;
  final List<CatalogItem> options;
  final String? selected;
  final bool required;
  final ValueChanged<Object?> onChanged;
  final String? helper;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    if (options.isEmpty) return const SizedBox.shrink();
    if (options.length > chipLimit) {
      final current = options.where((o) => o.code == selected).firstOrNull;
      return ValueTile(
        label: label,
        value: current?.label.of(locale),
        helper: helper,
        highlighted: highlighted,
        onTap: () async {
          final picked = await showCatalogPicker(
            context,
            title: label,
            items: options,
            selected: {?selected},
          );
          if (picked != null && picked.isNotEmpty) onChanged(picked.first);
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          highlighted
              ? '$label · ${AppLocalizations.of(context).changedValue}'
              : label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: helper != null
                ? theme.colorScheme.error
                : highlighted
                ? theme.colorScheme.secondary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DialSpace.xs),
        Wrap(
          spacing: DialSpace.s,
          runSpacing: DialSpace.s,
          children: [
            for (final o in options)
              ChoiceChip(
                key: ValueKey('choice-${o.code}'),
                label: Text(o.label.of(locale)),
                selected: o.code == selected,
                onSelected: (on) {
                  if (on) {
                    onChanged(o.code);
                  } else if (!required) {
                    onChanged(null);
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}
