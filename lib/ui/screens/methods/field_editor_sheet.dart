import 'package:material_ui/material_ui.dart';

import '../../../domain/methods/custom_variables.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';

/// Edits one of your fields; returns it, or null when dismissed.
Future<CustomVariableDraft?> showFieldEditor(
  BuildContext context, {
  required CustomVariableDraft draft,
  Iterable<String> takenLabels = const [],
}) => showDialSheet<CustomVariableDraft>(
  context,
  builder: (_) => FieldEditorSheet(draft: draft, takenLabels: takenLabels),
);

class FieldEditorSheet extends StatefulWidget {
  const FieldEditorSheet({
    super.key,
    required this.draft,
    this.takenLabels = const [],
  });

  final CustomVariableDraft draft;
  final Iterable<String> takenLabels;

  @override
  State<FieldEditorSheet> createState() => _FieldEditorSheetState();
}

class _FieldEditorSheetState extends State<FieldEditorSheet> {
  late CustomVariableDraft _draft = widget.draft;
  late final _label = TextEditingController(text: widget.draft.label);
  late final _unit = TextEditingController(text: widget.draft.unit);
  late final _min = TextEditingController(text: _num(widget.draft.min));
  late final _max = TextEditingController(text: _num(widget.draft.max));
  late final List<TextEditingController> _options = [
    for (final o in widget.draft.options) TextEditingController(text: o.label),
    if (widget.draft.options.isEmpty) ...[
      TextEditingController(),
      TextEditingController(),
    ],
  ];

  /// Codes of the options being edited, null for new ones.
  late final List<String?> _codes = [
    for (final o in widget.draft.options) o.code,
    if (widget.draft.options.isEmpty) ...[null, null],
  ];
  Map<String, String> _errors = const {};

  static String _num(double? v) =>
      v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');

  static double? _parse(String t) =>
      double.tryParse(t.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [_label, _unit, _min, _max, ..._options]) {
      c.dispose();
    }
    super.dispose();
  }

  CustomVariableDraft _current() => _draft.copyWith(
    label: _label.text,
    unit: _unit.text,
    min: () => _parse(_min.text),
    max: () => _parse(_max.text),
    options: [
      for (final (i, c) in _options.indexed) (code: _codes[i], label: c.text),
    ],
  );

  void _save() {
    final d = _current();
    final errors = d.validate(takenLabels: widget.takenLabels);
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    Navigator.of(context).pop(d);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final type = _draft.type;
    String? labelError() => switch (_errors['label']) {
      'required' => l10n.nameRequired,
      'taken' => l10n.labelTaken,
      _ => null,
    };
    String? optionsError() => switch (_errors['options']) {
      'few' => l10n.optionsFew,
      'duplicate' => l10n.optionsDuplicate,
      _ => null,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DialSpace.l,
          0,
          DialSpace.l,
          DialSpace.l,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.draft.label.isEmpty ? l10n.addField : l10n.editField,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: DialSpace.l),
            TextField(
              key: const ValueKey('field-label'),
              controller: _label,
              autofocus: widget.draft.label.isEmpty,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.fieldLabel,
                errorText: labelError(),
              ),
            ),
            const SizedBox(height: DialSpace.l),
            // The type is fixed once saved: logged values stay readable.
            if (widget.draft.key == null) ...[
              Wrap(
                spacing: DialSpace.s,
                runSpacing: DialSpace.s,
                children: [
                  for (final (t, label) in [
                    (CustomVarType.number, l10n.fieldTypeNumber),
                    (CustomVarType.choice, l10n.fieldTypeChoice),
                    (CustomVarType.yesNo, l10n.fieldTypeYesNo),
                  ])
                    ChoiceChip(
                      key: ValueKey('field-type-${t.name}'),
                      label: Text(label),
                      selected: type == t,
                      onSelected: (_) => setState(() {
                        _draft = _draft.copyWith(type: t);
                        _errors = const {};
                      }),
                    ),
                ],
              ),
              const SizedBox(height: DialSpace.l),
            ],
            if (type == CustomVarType.number) ...[
              TextField(
                key: const ValueKey('field-unit'),
                controller: _unit,
                decoration: InputDecoration(labelText: l10n.fieldUnit),
              ),
              const SizedBox(height: DialSpace.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (key, c, label) in [
                    ('field-min', _min, l10n.fieldMin),
                    ('field-max', _max, l10n.fieldMax),
                  ]) ...[
                    if (key == 'field-max') const SizedBox(width: DialSpace.l),
                    Expanded(
                      child: TextField(
                        key: ValueKey(key),
                        controller: c,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: InputDecoration(
                          labelText: label,
                          errorText:
                              key == 'field-max' && _errors['range'] != null
                              ? l10n.rangeInvalid
                              : null,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: DialSpace.l),
              Text(l10n.fieldStep, style: theme.textTheme.labelMedium),
              const SizedBox(height: DialSpace.s),
              Wrap(
                spacing: DialSpace.s,
                runSpacing: DialSpace.s,
                children: [
                  for (final s in const [1.0, 0.5, 0.1])
                    ChoiceChip(
                      key: ValueKey('field-step-$s'),
                      label: Text(_num(s)),
                      selected: _draft.step == s,
                      onSelected: (_) =>
                          setState(() => _draft = _draft.copyWith(step: s)),
                    ),
                ],
              ),
            ],
            if (type == CustomVarType.choice) ...[
              Text(l10n.fieldOptions, style: theme.textTheme.labelMedium),
              for (final (i, c) in _options.indexed) ...[
                const SizedBox(height: DialSpace.m),
                TextField(
                  key: ValueKey('field-option-$i'),
                  controller: c,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l10n.optionN(i + 1)),
                ),
              ],
              if (optionsError() case final e?)
                Padding(
                  padding: const EdgeInsets.only(top: DialSpace.s),
                  child: Text(
                    e,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('field-add-option'),
                  onPressed: () => setState(() {
                    _options.add(TextEditingController());
                    _codes.add(null);
                  }),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addOption),
                ),
              ),
            ],
            const SizedBox(height: DialSpace.xl),
            FilledButton(
              key: const ValueKey('field-save'),
              onPressed: _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
