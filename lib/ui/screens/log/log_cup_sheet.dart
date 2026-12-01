import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../domain/bags/bag_stock.dart';
import '../../../domain/catalog/catalog_item.dart';
import '../../../domain/catalog/localized_text.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/catalog_picker.dart';
import '../../components/inputs/chips.dart';
import '../../components/inputs/step_header.dart';
import '../../components/inputs/value_tile.dart';
import '../../components/method_form/method_form_view.dart';
import 'log_cup_controller.dart';

/// Opens the log flow as a full-height sheet. Returns the saved cup.
Future<Cup?> showLogCup(BuildContext context, {DateTime Function()? clock}) =>
    showDialSheet<Cup>(context, builder: (_) => LogCupSheet(clock: clock));

/// Label of a method: the seed label for built-ins, the custom name else.
String methodLabel(MethodDefinition m, Locale locale) {
  for (final s in getIt<SeedCatalog>().methods) {
    if (s.code == m.code) return s.label.of(locale);
  }
  return m.customName ?? m.code ?? '?';
}

IconData methodIcon(MethodDefinition m) => switch (m.kind) {
  MethodKind.pourOver => Icons.filter_alt_outlined,
  MethodKind.hybrid => Icons.toggle_on_outlined,
  MethodKind.espresso => Icons.coffee_maker_outlined,
  MethodKind.cafe => Icons.storefront_outlined,
  MethodKind.custom => Icons.science_outlined,
};

class LogCupSheet extends StatefulWidget {
  const LogCupSheet({super.key, this.clock});

  /// Clock for tests.
  final DateTime Function()? clock;

  @override
  State<LogCupSheet> createState() => _LogCupSheetState();
}

class _LogCupSheetState extends State<LogCupSheet> {
  late final c = LogCupController(clock: widget.clock);

  @override
  void initState() {
    super.initState();
    unawaited(c.load());
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cup = await c.save();
    if (cup == null || !mounted) return;
    unawaited(DialHaptics.confirm());
    Navigator.of(context).pop(cup);
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: 0.94,
    child: SignalBuilder(
      builder: (context) => c.loading.value
          ? const Center(child: CircularProgressIndicator.adaptive())
          : c.step.value == 1
          ? _WhatStep(c: c)
          : _BrewStep(c: c, onSave: _save),
    ),
  );
}

class _WhatStep extends StatelessWidget {
  const _WhatStep({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  // Reads signals: rebuilt by the SignalBuilder above when they change.
  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final bag = c.selectedBag;
    final cafe = c.cafeMethod;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DialSpace.l,
        0,
        DialSpace.l,
        DialSpace.xxl,
      ),
      children: [
        StepHeader(current: 1, total: 2, title: l10n.logStepWhat),
        const SizedBox(height: DialSpace.l),
        if (c.bags.value.isEmpty)
          Text(
            l10n.logNoBag,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          KeyedSubtree(
            key: const ValueKey('log-bag'),
            child: ValueTile(
              label: l10n.logBag,
              value: bag?.bean.name,
              helper: bag == null
                  ? null
                  : '${bag.roaster.name} · '
                        '${l10n.daysOffRoast(daysOffRoast(bag.bag.roastDate, DateTime.now()))}',
              onTap: c.bags.value.length < 2
                  ? null
                  : () => unawaited(_pickBag(context)),
            ),
          ),
        const SizedBox(height: DialSpace.xl),
        Text(l10n.logMethod, style: theme.textTheme.titleMedium),
        const SizedBox(height: DialSpace.s),
        Wrap(
          spacing: DialSpace.s,
          runSpacing: DialSpace.s,
          children: [
            for (final m in c.methods.value)
              MethodChip(
                key: ValueKey('method-${m.code ?? m.id}'),
                label: methodLabel(m, locale),
                icon: methodIcon(m),
                selected: c.method.value?.id == m.id,
                onSelected: () => unawaited(c.pickMethod(m)),
              ),
            if (cafe != null)
              MethodChip(
                key: const ValueKey('method-cafe'),
                label: methodLabel(cafe, locale),
                icon: methodIcon(cafe),
                selected: c.method.value?.id == cafe.id,
                onSelected: () => unawaited(c.pickMethod(cafe)),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickBag(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showCatalogPicker(
      context,
      title: l10n.logBag,
      selected: {?c.bagId.value},
      items: [
        for (final b in c.bags.value)
          CatalogItem(
            code: b.bag.id,
            label: LocalizedText.same(
              '${b.bean.name} · ${b.roaster.name} · '
              '${MaterialLocalizations.of(context).formatShortDate(b.bag.roastDate)}',
            ),
          ),
      ],
    );
    if (picked != null && picked.isNotEmpty) c.bagId.value = picked.first;
  }
}

class _BrewStep extends StatelessWidget {
  const _BrewStep({required this.c, required this.onSave});

  final LogCupController c;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  // Reads signals: rebuilt by the SignalBuilder above when they change.
  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final m = c.method.value!;
    final form = c.form.value!;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              DialSpace.l,
              0,
              DialSpace.l,
              DialSpace.l,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: c.back,
                  ),
                  const SizedBox(width: DialSpace.s),
                  Expanded(
                    child: StepHeader(
                      current: 2,
                      total: 2,
                      title: methodLabel(m, locale),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DialSpace.l),
              if (c.isCafe.value) ...[
                _VenueField(c: c),
                const SizedBox(height: DialSpace.l),
              ],
              MethodFormView(
                form: form,
                values: c.values.value,
                errors: c.errors.value,
                onChanged: c.setValue,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DialSpace.l,
              DialSpace.s,
              DialSpace.l,
              DialSpace.l,
            ),
            child: FilledButton(
              key: const ValueKey('log-save'),
              onPressed: c.saving.value ? null : onSave,
              child: Text(l10n.save),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the café cup was had: free text with known venues suggested.
class _VenueField extends StatelessWidget {
  const _VenueField({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Autocomplete<String>(
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return const [];
        return [
          for (final v in c.venues.value)
            if (v.name.toLowerCase().contains(q)) v.name,
        ];
      },
      onSelected: (name) => c.venueName.value = name,
      fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
        key: const ValueKey('log-venue'),
        controller: controller,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: l10n.logVenue),
        onChanged: (v) => c.venueName.value = v,
        onSubmitted: (_) => onSubmit(),
      ),
    );
  }
}
