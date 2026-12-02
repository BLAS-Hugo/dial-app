import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/services/method_editor_service.dart';
import '../../../domain/methods/custom_variables.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../log/log_cup_sheet.dart';
import 'field_editor_sheet.dart';

/// Edits [method]'s own fields, or creates a method when it is null.
Future<void> openMethodEditor(BuildContext context, MethodDefinition? method) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MethodEditorScreen(method: method),
      ),
    );

class MethodEditorScreen extends StatefulWidget {
  const MethodEditorScreen({super.key, this.method});

  final MethodDefinition? method;

  @override
  State<MethodEditorScreen> createState() => _MethodEditorScreenState();
}

class _MethodEditorScreenState extends State<MethodEditorScreen> {
  late final _name = TextEditingController(
    text: widget.method?.customName ?? '',
  );
  late List<CustomVariableDraft> _fields = widget.method == null
      ? []
      : MethodEditorService.customOf(widget.method!);
  MethodBase _base = MethodBase.filter;
  bool _nameMissing = false;

  MethodDefinition? get _method => widget.method;
  bool get _named => _method == null || _method!.code == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Labels of the built-in fields, for the read-only summary and to keep
  /// your labels distinct.
  List<String> _builtInLabels(Locale locale) {
    final m = _method;
    if (m == null) return const [];
    return [
      for (final v in MethodEditorService.variablesOf(m))
        if (!isCustomVariable(v)) VariableDef.fromJson(v).label.of(locale),
    ];
  }

  Future<void> _editField(int? index) async {
    final locale = Localizations.localeOf(context);
    final taken = [
      ..._builtInLabels(locale),
      for (final (i, f) in _fields.indexed)
        if (i != index) f.label,
    ];
    final result = await showFieldEditor(
      context,
      draft: index == null ? const CustomVariableDraft() : _fields[index],
      takenLabels: taken,
    );
    if (result == null || !mounted) return;
    setState(() {
      _fields = [..._fields];
      if (index == null) {
        _fields.add(result);
      } else {
        _fields[index] = result;
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final service = getIt<MethodEditorService>();
    if (_named && _name.text.trim().isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final m = _method;
    if (m == null) {
      await service.create(name: _name.text, base: _base, variables: _fields);
    } else {
      final affected = await service.affectedCups(m.id, _fields);
      if (affected > 0 && mounted) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.migrateTitle),
            content: Text(l10n.migrateBody(affected)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const ValueKey('confirm-migrate'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.migrateConfirm),
              ),
            ],
          ),
        );
        if (ok != true) return;
      }
      await service.save(m.id, _fields, name: _named ? _name.text : null);
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _summary(AppLocalizations l10n, CustomVariableDraft f) =>
      switch (f.type) {
        CustomVarType.number =>
          f.unit.trim().isEmpty
              ? l10n.fieldTypeNumber
              : '${l10n.fieldTypeNumber} · ${f.unit.trim()}',
        CustomVarType.choice => [
          for (final o in f.options) o.label,
        ].join(' · '),
        CustomVarType.yesNo => l10n.fieldTypeYesNo,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final m = _method;
    final builtIn = _builtInLabels(locale);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          m == null
              ? l10n.newMethod
              : (_named ? l10n.editMethod : methodLabel(m, locale)),
        ),
      ),
      body: ListView(
        key: const ValueKey('method-editor'),
        padding: pagePadding(context),
        children: [
          if (_named)
            TextField(
              key: const ValueKey('method-name'),
              controller: _name,
              autofocus: m == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.methodName,
                errorText: _nameMissing ? l10n.nameRequired : null,
              ),
              onChanged: (_) {
                if (_nameMissing) setState(() => _nameMissing = false);
              },
            ),
          if (m == null) ...[
            const SizedBox(height: DialSpace.xl),
            Text(l10n.methodBase, style: theme.textTheme.labelMedium),
            const SizedBox(height: DialSpace.s),
            Wrap(
              spacing: DialSpace.s,
              children: [
                for (final (b, label) in [
                  (MethodBase.filter, l10n.baseFilter),
                  (MethodBase.espresso, l10n.baseEspresso),
                ])
                  ChoiceChip(
                    key: ValueKey('base-${b.name}'),
                    label: Text(label),
                    selected: _base == b,
                    onSelected: (_) => setState(() => _base = b),
                  ),
              ],
            ),
          ],
          if (builtIn.isNotEmpty) ...[
            const SizedBox(height: DialSpace.xl),
            Text(l10n.builtInFields, style: theme.textTheme.labelMedium),
            const SizedBox(height: DialSpace.s),
            Text(builtIn.join(', '), style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: DialSpace.xl),
          Text(l10n.yourFields, style: theme.textTheme.labelMedium),
          if (_fields.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: DialSpace.s),
              child: Text(
                l10n.noCustomFields,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          for (final (i, f) in _fields.indexed)
            ListTile(
              key: ValueKey('custom-field-$i'),
              contentPadding: EdgeInsets.zero,
              title: Text(f.label),
              subtitle: Text(_summary(l10n, f)),
              onTap: () => _editField(i),
              trailing: IconButton(
                key: ValueKey('remove-field-$i'),
                tooltip: l10n.removeField,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () =>
                    setState(() => _fields = [..._fields]..removeAt(i)),
              ),
            ),
          const SizedBox(height: DialSpace.s),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const ValueKey('add-field'),
              onPressed: () => _editField(null),
              icon: const Icon(Icons.add),
              label: Text(l10n.addField),
            ),
          ),
          const SizedBox(height: DialSpace.xxl),
          FilledButton(
            key: const ValueKey('method-save'),
            onPressed: _save,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
