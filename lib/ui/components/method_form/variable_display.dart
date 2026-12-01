import 'package:material_ui/material_ui.dart';

import '../../../core/format/duration.dart';
import '../../../domain/methods/method_form.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../inputs/step_math.dart';

/// Read-only text of a variable's value, as the form shows it: grind in
/// the grinder's notation, times as m:ss, choices and gear by name.
/// Null when there is nothing to show.
String? displayVariable(
  BuildContext context,
  MethodForm form,
  VariableDef v,
  Map<String, Object?> values,
) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  final value = values[v.key];
  switch (v.type) {
    case VarType.computed:
      final x = form.computed(v, values);
      return x == null ? null : formatComputed(v.display, x);
    case VarType.number || VarType.integer || VarType.duration:
      if (value is! num) return null;
      if (v.type == VarType.duration) return formatSeconds(value.round());
      if (v.role == 'grind' && v.unitFromGear) {
        final notation = form.grindNotation(values);
        if (notation != null) return notation.format(value.round());
        final unit = form.grindUnit(values);
        return unit == null || unit == 'setting'
            ? '${value.round()}'
            : '${value.round()} $unit';
      }
      final text = StepRange(
        min: 0,
        max: 1,
        step: v.step ?? 1,
      ).format(value.toDouble());
      return v.unit == null ? text : '$text ${v.unit}';
    case VarType.choice:
      for (final o in form.optionsFor(v, values)) {
        if (o.code == value) return o.label.of(locale);
      }
      return value as String?;
    case VarType.boolean:
      return value == null ? null : (value == true ? l10n.yes : l10n.no);
    case VarType.gearRef:
      return form.gearById(value)?.name;
    case VarType.phaseList:
      final n = (value as List?)?.length ?? 0;
      return n == 0 ? null : l10n.phaseCount(n);
  }
}
