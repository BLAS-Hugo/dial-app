import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/gear/gear_capabilities.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';

/// Opens the gear form. With [id] it edits that row, otherwise it adds.
Future<void> openGearForm(
  BuildContext context,
  GearDraft draft, {
  String? id,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => GearFormScreen(draft: draft, id: id),
  ),
);

class GearFormScreen extends StatefulWidget {
  const GearFormScreen({super.key, required this.draft, this.id});

  final GearDraft draft;
  final String? id;

  @override
  State<GearFormScreen> createState() => _GearFormScreenState();
}

class _GearFormScreenState extends State<GearFormScreen> {
  late GearDraft _draft = widget.draft;
  late final _name = TextEditingController(text: widget.draft.name);
  late final _clicks = TextEditingController(
    text: widget.draft.clicksPerRotation?.toString() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _clicks.dispose();
    super.dispose();
  }

  void _update(GearDraft d) => setState(() {
    _draft = d;
    _error = null;
  });

  Future<void> _save() async {
    final draft = _draft.copyWith(name: _name.text);
    final error = draft.validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final repo = getIt<GearRepository>();
    final row = draft.toCompanion();
    if (widget.id == null) {
      await repo.insert(row);
    } else {
      await repo.update(widget.id!, row);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await getIt<GearRepository>().softDelete(widget.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = getIt<SeedCatalog>();
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final caps = _draft.capabilities;
    final type = _draft.type;

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: DialSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.labelMedium),
          const SizedBox(height: DialSpace.s),
          child,
        ],
      ),
    );

    Widget choice<T>({
      required List<({T value, String label})> options,
      required T selected,
      required ValueChanged<T> onSelected,
    }) => Wrap(
      spacing: DialSpace.s,
      runSpacing: DialSpace.s,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o.label),
            selected: o.value == selected,
            onSelected: (_) => onSelected(o.value),
          ),
      ],
    );

    final notation = _draft.notation;
    const previewClicks = 80;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? l10n.addGear : l10n.editGear),
        actions: [
          if (widget.id != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: pagePadding(context),
        children: [
          TextField(
            controller: _name,
            autofocus: widget.draft.name.isEmpty,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.gearName,
              errorText: _error == 'name' ? l10n.nameRequired : null,
            ),
            onChanged: (_) {
              if (_error == 'name') setState(() => _error = null);
            },
          ),
          if (widget.draft.presetCode == null && widget.id == null)
            section(
              l10n.gearType,
              choice<GearType>(
                options: [
                  for (final t in GearType.values)
                    (
                      value: t,
                      label:
                          SeedCatalog.labelIn(
                            catalog.gearTypes,
                            t.code,
                          )?.of(locale) ??
                          t.code,
                    ),
                ],
                selected: type,
                onSelected: (t) =>
                    _update(GearDraft.blank(t).copyWith(name: _name.text)),
              ),
            ),
          if (CapabilityRules.hasGrinderAdjustment(type))
            section(
              l10n.grinderAdjustment,
              choice<GrinderAdjustment>(
                options: [
                  for (final a in GrinderAdjustment.values)
                    (
                      value: a,
                      label:
                          SeedCatalog.labelIn(
                            catalog.grinderAdjustments,
                            a.code,
                          )?.of(locale) ??
                          a.code,
                    ),
                ],
                selected: caps.grinderAdjustment ?? GrinderAdjustment.stepped,
                onSelected: (a) => _update(
                  _draft.copyWith(
                    capabilities: caps.copyWith(grinderAdjustment: a),
                  ),
                ),
              ),
            ),
          if (type == GearType.grinder &&
              caps.grinderAdjustment == GrinderAdjustment.stepped)
            Padding(
              padding: const EdgeInsets.only(top: DialSpace.l),
              child: TextField(
                key: const ValueKey('clicks-per-rotation'),
                controller: _clicks,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.clicksPerRotation,
                  errorText: _error == 'clicksPerRotation'
                      ? l10n.clicksRequired
                      : null,
                  helperText: notation == null
                      ? null
                      : l10n.grindPreview(
                          previewClicks,
                          notation.format(previewClicks),
                        ),
                ),
                onChanged: (v) => _update(
                  GearDraft(
                    type: _draft.type,
                    name: _draft.name,
                    presetCode: _draft.presetCode,
                    capabilities: _draft.capabilities,
                    clicksPerRotation: int.tryParse(v),
                    maxSetting: _draft.maxSetting,
                  ),
                ),
              ),
            ),
          if (CapabilityRules.hasTempControl(type))
            section(
              l10n.temperatureControl,
              choice<TempControl>(
                options: [
                  for (final c in TempControl.values)
                    if (c != TempControl.levels || caps.tempLevels.isNotEmpty)
                      (
                        value: c,
                        label:
                            SeedCatalog.labelIn(
                              catalog.tempControls,
                              c.code,
                            )?.of(locale) ??
                            c.code,
                      ),
                ],
                selected: caps.tempControl,
                onSelected: (c) => _update(
                  _draft.copyWith(capabilities: caps.copyWith(tempControl: c)),
                ),
              ),
            ),
          if (caps.builtInGrinder case final b?)
            Padding(
              padding: const EdgeInsets.only(top: DialSpace.l),
              child: Text(l10n.builtInGrinder(b.min, b.max)),
            ),
          if (CapabilityRules.hasMachineFlags(type)) ...[
            const SizedBox(height: DialSpace.l),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.frother),
              value: caps.frother,
              onChanged: (v) => _update(
                _draft.copyWith(capabilities: caps.copyWith(frother: v)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.preinfusionControl),
              value: caps.preinfusionControl,
              onChanged: (v) => _update(
                _draft.copyWith(
                  capabilities: caps.copyWith(preinfusionControl: v),
                ),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.pressureControl),
              value: caps.pressureControl,
              onChanged: (v) => _update(
                _draft.copyWith(
                  capabilities: caps.copyWith(pressureControl: v),
                ),
              ),
            ),
          ],
          if (CapabilityRules.hasAutoTimer(type))
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.autoTimer),
              value: caps.autoTimer,
              onChanged: (v) => _update(
                _draft.copyWith(capabilities: caps.copyWith(autoTimer: v)),
              ),
            ),
          const SizedBox(height: DialSpace.xxl),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
