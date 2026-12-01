import 'package:material_ui/material_ui.dart';

import '../../../domain/methods/method_form.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';
import 'method_form_view.dart';

/// Edits a `phaseList` (the Switch's valve phases): one card per phase
/// with its `phaseFields`, add and remove.
class PhaseEditor extends StatelessWidget {
  const PhaseEditor({
    super.key,
    required this.def,
    required this.form,
    required this.values,
    required this.phases,
    required this.onChanged,
  });

  final VariableDef def;
  final MethodForm form;
  final Map<String, Object?> values;
  final List<Map<String, Object?>> phases;
  final ValueChanged<Object?> onChanged;

  void _set(int index, Map<String, Object?> phase) =>
      onChanged([...phases]..[index] = phase);

  /// A new phase repeats the last valve position.
  Map<String, Object?> _newPhase() => {
    for (final f in def.phaseFields)
      if (f.defaultValue != null) f.key: f.defaultValue,
    if (phases.isNotEmpty && phases.last['valve'] != null)
      'valve': phases.last['valve'],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(def.label.of(locale), style: theme.textTheme.titleSmall),
        const SizedBox(height: DialSpace.s),
        for (var i = 0; i < phases.length; i++)
          Card(
            key: ValueKey('phase-$i'),
            margin: const EdgeInsets.only(bottom: DialSpace.s),
            child: Padding(
              padding: const EdgeInsets.all(DialSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.phaseNumber(i + 1),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.removePhase,
                        icon: const Icon(Icons.close),
                        onPressed: () => onChanged([...phases]..removeAt(i)),
                      ),
                    ],
                  ),
                  for (final f in def.phaseFields) ...[
                    VariableField(
                      key: ValueKey('phase-$i-${f.key}'),
                      def: f,
                      form: form,
                      values: values,
                      value: phases[i][f.key],
                      onChanged: (v) => _set(i, {...phases[i], f.key: v}),
                    ),
                    const SizedBox(height: DialSpace.s),
                  ],
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          key: const ValueKey('add-phase'),
          icon: const Icon(Icons.add),
          label: Text(l10n.addPhase),
          onPressed: () => onChanged([...phases, _newPhase()]),
        ),
      ],
    );
  }
}
