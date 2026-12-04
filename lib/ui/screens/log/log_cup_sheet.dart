import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:signals/signals_flutter.dart';

import 'package:coffee_engine/coffee_engine.dart' show Brew, BrewFamily;

import '../../../core/db/app_database.dart';
import '../../../core/format/duration.dart';
import '../../../data/services/suggestion_service.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../core/di.dart';
import '../../../core/screen_awake_gateway.dart';
import '../../../core/settings/settings_store.dart';
import '../../../domain/catalog/catalog_item.dart';
import '../../../domain/catalog/localized_text.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/cups/cup_values.dart';
import '../../../domain/recipes/pour_guide.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_text.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/brew_steps_list.dart';
import '../../components/catalog_picker.dart';
import '../../components/inputs/bean_rating_input.dart';
import '../../components/inputs/attribute_scale.dart';
import '../../components/inputs/chips.dart';
import '../../components/inputs/more_section.dart';
import '../../components/inputs/step_header.dart';
import '../../components/inputs/value_tile.dart';
import '../../components/method_form/method_form_view.dart';
import '../../components/method_form/variable_display.dart';
import '../../components/tasting/compare_panel.dart';
import '../../components/suggestion_card.dart';
import '../recipes/pour_guide_screen.dart' show recipeLabel;
import '../../components/tasting/flavour_picker.dart';
import 'log_cup_controller.dart';

/// Opens the log flow as a full-height sheet. Returns the saved cup.
///
/// With [from], starts at the brew step from that cup: [edit] saves over
/// it, otherwise it logs the same recipe again. With [brew], starts at the
/// brew step from a pour guide.
Future<Cup?> showLogCup(
  BuildContext context, {
  Cup? from,
  bool edit = false,
  ({Recipe recipe, PourGuide guide})? brew,
  StartKind startAs = StartKind.last,
  LastDoseStart? lastDose,
  String? bagId,
  DateTime Function()? clock,
}) => showDialSheet<Cup>(
  context,
  builder: (_) => LogCupSheet(
    from: from,
    edit: edit,
    brew: brew,
    startAs: startAs,
    lastDose: lastDose,
    bagId: bagId,
    clock: clock,
  ),
);

/// A last-dose option to brew: bag, method, dose and water (or yield).
typedef LastDoseStart = ({
  String bagId,
  String methodId,
  double doseG,
  double outG,
});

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
  const LogCupSheet({
    super.key,
    this.from,
    this.edit = false,
    this.brew,
    this.startAs = StartKind.last,
    this.lastDose,
    this.bagId,
    this.clock,
  });

  /// Cup to edit or duplicate.
  final Cup? from;
  final bool edit;

  /// Recipe and guide to brew with.
  final ({Recipe recipe, PourGuide guide})? brew;

  /// How a duplicate of [from] is recorded: `last`, or `best`.
  final StartKind startAs;

  /// A last-dose split to brew.
  final LastDoseStart? lastDose;

  /// Opens on this bag and its last method (links, quick actions).
  final String? bagId;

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
    final from = widget.from;
    final brew = widget.brew;
    unawaited(switch ((from, brew)) {
      (final Cup cup, _) => c.startFrom(
        cup,
        edit: widget.edit,
        as: widget.startAs,
      ),
      (null, (:final recipe, :final guide)?) => c.startFromGuide(recipe, guide),
      _ => switch (widget.lastDose) {
        (:final bagId, :final methodId, :final doseG, :final outG)? =>
          c.startLastDose(
            bagId: bagId,
            methodId: methodId,
            doseG: doseG,
            outG: outG,
          ),
        null => switch (widget.bagId) {
          final String id => c.startForBag(id),
          null => c.load(),
        },
      },
    });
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
    // With suggestions, the sheet stays open on them until Done.
    if (c.step.value != LogCupController.savedStep) {
      Navigator.of(context).pop(cup);
    }
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: 0.94,
    child: SignalBuilder(
      builder: (context) => c.loading.value
          ? const Center(child: CircularProgressIndicator.adaptive())
          : switch (c.step.value) {
              LogCupController.whatStep => _WhatStep(c: c),
              LogCupController.recipeStep => _BrewStep(c: c),
              LogCupController.guideStep => _GuideStep(c: c),
              LogCupController.resultStep => _ResultStep(c: c),
              LogCupController.tasteStep => _TasteStep(c: c, onSave: _save),
              _ => _SavedStep(c: c),
            },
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
        StepHeader(
          current: 1,
          total: c.totalSteps.value,
          title: l10n.logStepWhat,
        ),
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
                        '${l10n.daysOffRoast(bag.ageDays(DateTime.now()))}',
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

/// Steps 2 to 4: back, header, scrolling body, one button at the bottom.
class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.c,
    required this.title,
    required this.children,
    required this.button,
  });

  final LogCupController c;
  final String title;
  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) => Column(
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
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: c.back,
                ),
                const SizedBox(width: DialSpace.s),
                Expanded(
                  child: StepHeader(
                    current: c.stepNumber.value,
                    total: c.totalSteps.value,
                    title: title,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DialSpace.l),
            ...children,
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
          child: button,
        ),
      ),
    ],
  );
}

class _BrewStep extends StatelessWidget {
  const _BrewStep({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  // Reads signals: rebuilt by the SignalBuilder above when they change.
  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return _StepScaffold(
      c: c,
      title: methodLabel(c.method.value!, locale),
      button: FilledButton(
        key: const ValueKey('log-next'),
        onPressed: () => unawaited(c.next()),
        child: Text(l10n.next),
      ),
      children: [
        if (c.isCafe.value) ...[
          _VenueField(c: c),
          const SizedBox(height: DialSpace.l),
        ],
        if (!c.isCafe.value && c.starts.value.length > 1) ...[
          _StartBar(c: c),
          const SizedBox(height: DialSpace.l),
        ],
        MethodFormView(
          form: c.form.value!,
          values: c.values.value,
          errors: c.errors.value,
          changed: c.changed.value,
          onChanged: c.setValue,
          // The recipe step sets targets; the result step records actuals.
          labelFor: (v) => !isResult(v)
              ? null
              : (v.role == 'yield' ? l10n.targetYield : l10n.targetTime),
        ),
      ],
    );
  }
}

/// Step 3: the pours of the recipe, to follow on the scale's own timer:
/// dose and grind, then each step's start time, water to add and scale
/// reading. Read-only; the screen stays on while it is open.
class _GuideStep extends StatefulWidget {
  const _GuideStep({required this.c});

  final LogCupController c;

  @override
  State<_GuideStep> createState() => _GuideStepState();
}

class _GuideStepState extends State<_GuideStep> {
  @override
  void initState() {
    super.initState();
    unawaited(getIt<ScreenAwakeGateway>().keepOn());
  }

  @override
  void dispose() {
    unawaited(getIt<ScreenAwakeGateway>().release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = widget.c;
    final plan = c.brewPlan.value;
    final form = c.form.value!;
    final summary = [
      for (final role in const ['dose', 'water', 'ratio', 'grind'])
        if (byRole(form.variables, role) case final v?)
          ?displayVariable(context, form, v, c.values.value),
    ];
    return _StepScaffold(
      c: c,
      title: l10n.logStepBrew,
      button: FilledButton(
        key: const ValueKey('log-next'),
        onPressed: () => unawaited(c.next()),
        child: Text(l10n.next),
      ),
      children: [
        if (summary.isNotEmpty) ...[
          Text(
            summary.join(' · '),
            key: const ValueKey('brew-summary'),
            style: theme.textTheme.bodyMedium?.tabular.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DialSpace.l),
        ],
        if (plan != null)
          BrewStepsList(key: const ValueKey('brew-steps'), plan: plan),
        if (plan?.targetS case final target?)
          Padding(
            padding: const EdgeInsets.only(top: DialSpace.s),
            child: Row(
              children: [
                Icon(Icons.flag_outlined, size: 18, color: scheme.secondary),
                const SizedBox(width: DialSpace.s),
                Text(
                  l10n.brewFinishBy(formatSeconds(target)),
                  key: const ValueKey('brew-finish'),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Step 4: what the brew actually did, against the recipe's targets. The
/// live line under the tiles says how far off it ran.
class _ResultStep extends StatelessWidget {
  const _ResultStep({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final form = c.form.value!;
    final values = c.values.value;
    final actuals = c.measured.value;
    final entered = c.actuals.value;
    final results = c.results.value;
    String target(VariableDef v) => switch (values[v.key]) {
      null => '—',
      final num t when v.type == VarType.duration => formatSeconds(t.round()),
      final num t => '${_grams(t)} ${v.unit ?? ''}'.trim(),
      final other => '$other',
    };
    final lines = resultLines(
      l10n,
      results: results,
      targets: values,
      actuals: actuals,
      doseG: (values[byRole(form.variables, 'dose')?.key] as num?)?.toDouble(),
      family: c.method.value?.kind == MethodKind.espresso
          ? BrewFamily.espresso
          : BrewFamily.filter,
    );
    return _StepScaffold(
      c: c,
      title: l10n.logStepResult,
      button: FilledButton(
        key: const ValueKey('log-next'),
        onPressed: () => unawaited(c.next()),
        child: Text(l10n.next),
      ),
      children: [
        Text(
          l10n.logResultHint,
          key: const ValueKey('result-hint'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DialSpace.l),
        for (final (i, v) in results.indexed) ...[
          if (i > 0) const SizedBox(height: DialSpace.m),
          KeyedSubtree(
            key: ValueKey('actual-${v.key}'),
            child: VariableField(
              def: v,
              form: form,
              values: {...values, ...actuals},
              value: actuals[v.key],
              label: v.role == 'yield' ? l10n.actualYield : l10n.actualTime,
              note: l10n.targetNote(target(v)),
              highlighted:
                  entered[v.key] != null && entered[v.key] != values[v.key],
              error: c.actualErrors.value[v.key],
              onChanged: (x) => c.setActual(v.key, x),
            ),
          ),
        ],
        if (lines.isNotEmpty) ...[
          const SizedBox(height: DialSpace.l),
          for (final (text, off) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: DialSpace.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    off ? Icons.warning_amber_rounded : Icons.check_circle,
                    size: 18,
                    color: off
                        ? theme.colorScheme.tertiary
                        : theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: DialSpace.s),
                  Expanded(
                    child: Text(
                      text,
                      key: ValueKey(off ? 'result-off' : 'result-on'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

String _grams(num v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// How the actual result compares with the recipe, as short lines with
/// whether each is off target. Empty until something is measured. The
/// same tolerances as the suggestion engine.
List<(String, bool)> resultLines(
  AppLocalizations l10n, {
  required List<VariableDef> results,
  required Map<String, Object?> targets,
  required Map<String, Object?> actuals,
  required BrewFamily family,
  double? doseG,
}) {
  num? of(Map<String, Object?> m, String role) {
    final v = results.where((v) => v.role == role).firstOrNull;
    return v == null ? null : m[v.key] as num?;
  }

  final out = of(actuals, 'yield');
  final time = of(actuals, 'time');
  if (out == null && time == null) return const [];
  final brew = Brew(
    doseG: doseG,
    outG: out?.toDouble() ?? of(targets, 'yield')?.toDouble(),
    timeS: time?.round(),
    targetOutG: of(targets, 'yield')?.toDouble(),
    targetTimeS: of(targets, 'time')?.round(),
  );
  final d = getIt<SuggestionService>().engine.deviationOf(brew, family);
  if (d == null) return [(l10n.resultOnTarget, false)];
  String ratio(double g) =>
      doseG == null || doseG == 0 ? '?' : (g / doseG).toStringAsFixed(1);
  return [
    if (d.yieldOff != 0)
      (
        (d.yieldOff > 0 ? l10n.resultYieldOver : l10n.resultYieldUnder)(
          _grams((d.actualOutG! - d.targetOutG!).abs()),
          ratio(d.actualOutG!),
          ratio(d.targetOutG!),
        ),
        true,
      ),
    if (d.flowOff != 0)
      (
        (d.flowOff > 0 ? l10n.resultSlow : l10n.resultFast)(
          formatSeconds(d.actualTimeS!),
          formatSeconds(d.expectedTimeS!),
        ),
        true,
      ),
  ];
}

class _TasteStep extends StatelessWidget {
  const _TasteStep({required this.c, required this.onSave});

  final LogCupController c;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final catalog = getIt<SeedCatalog>();
    final t = c.tasting.value;
    final guided = getIt<SettingsStore>().guidedTasting.value;
    Widget caption(String text) => Padding(
      padding: const EdgeInsets.only(bottom: DialSpace.s),
      child: Text(text, style: theme.textTheme.titleMedium),
    );
    return _StepScaffold(
      c: c,
      title: l10n.logStepTaste,
      button: FilledButton(
        key: const ValueKey('log-save'),
        onPressed: c.saving.value ? null : onSave,
        child: Text(l10n.save),
      ),
      children: [
        caption(catalog.grade.label.of(locale)),
        BeanRatingInput(
          key: const ValueKey('taste-grade'),
          value: t.grade,
          step: catalog.grade.step,
          min: catalog.grade.min,
          onChanged: (v) => c.setTasting(t.copyWith(grade: Value(v))),
        ),
        const SizedBox(height: DialSpace.l),
        caption(l10n.tasteFlags),
        Wrap(
          spacing: DialSpace.s,
          runSpacing: DialSpace.s,
          children: [
            for (final f in catalog.quickFlags)
              FlagChip(
                key: ValueKey('flag-${f.code}'),
                label: f.label.of(locale),
                tooltip: f.hint?.of(locale),
                selected: t.flags.contains(_flag(f.code)),
                onChanged: (_) => c.setTasting(t.toggleFlag(_flag(f.code))),
              ),
          ],
        ),
        const SizedBox(height: DialSpace.l),
        FlavourPicker(
          taxonomy: catalog.flavours,
          selected: t.flavours,
          roasterNotes: c.roasterNotes.value,
          recent: c.recentFlavours.value,
          onToggle: (code) => c.setTasting(c.tasting.value.toggleFlavour(code)),
        ),
        if (c.roasterNotes.value.isNotEmpty && t.flavours.isNotEmpty) ...[
          const SizedBox(height: DialSpace.m),
          ComparePanel(
            taxonomy: catalog.flavours,
            roasterNotes: c.roasterNotes.value,
            mine: t.flavours,
          ),
        ],
        const SizedBox(height: DialSpace.l),
        MoreSection(
          key: ValueKey('guided-$guided'),
          title: l10n.guidedTasting,
          initiallyExpanded: guided,
          setCount: t.attributes.length,
          child: Column(
            children: [
              for (final a in catalog.attributes)
                Padding(
                  padding: const EdgeInsets.only(bottom: DialSpace.m),
                  child: AttributeScale(
                    key: ValueKey('attr-${a.column}'),
                    label: a.label.of(locale),
                    value: t.attributes[a.column],
                    anchors: {
                      for (final e in a.anchors.entries)
                        e.key: e.value.of(locale),
                    },
                    onChanged: (v) => c.setTasting(
                      c.tasting.value.withAttribute(a.column, v),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: DialSpace.m),
        TextFormField(
          key: const ValueKey('taste-notes'),
          initialValue: t.notes,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.cupNotes),
          onChanged: (v) =>
              c.setTasting(c.tasting.value.copyWith(notes: Value(v))),
        ),
      ],
    );
  }

  static CupFlag _flag(String code) =>
      CupFlag.values.firstWhere((f) => f.code == code);
}

/// Where the brew starts: best, last, recipe, suggestion or blank. The
/// line under the chips says what the start is; a warning shows when the
/// brew changes more than one thing from it.
class _StartBar extends StatelessWidget {
  const _StartBar({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final current = c.start.value;
    String label(StartKind k) => switch (k) {
      StartKind.best => l10n.startBest,
      StartKind.last => l10n.startLast,
      StartKind.recipe => l10n.startRecipe,
      StartKind.suggestion => l10n.startSuggestion,
      StartKind.similar => l10n.startSimilar,
      StartKind.blank => l10n.startBlank,
    };
    IconData icon(StartKind k) => switch (k) {
      StartKind.best => Icons.star_outline,
      StartKind.last => Icons.history,
      StartKind.recipe => Icons.menu_book_outlined,
      StartKind.suggestion => Icons.tips_and_updates_outlined,
      StartKind.similar => Icons.auto_awesome_outlined,
      StartKind.blank => Icons.crop_square,
    };
    final hint = switch (current) {
      StartOption(kind: StartKind.best, :final best?) => l10n.startBestHint(
        formatGrade(best.meanGrade),
        best.cups,
      ),
      StartOption(kind: StartKind.last) => l10n.startLastHint,
      StartOption(kind: StartKind.recipe, :final recipe?) => recipeLabel(
        recipe,
        locale,
      ),
      StartOption(kind: StartKind.suggestion, :final payload?) => optionTitle(
        l10n,
        optionFromPayload(payload, ''),
        OptionFormat(
          grind: (v) =>
              c.form.value!.grindNotation(c.values.value)?.format(v) ?? '$v',
          doseG:
              (c.values.value[byRole(c.form.value!.variables, 'dose')?.key]
                      as num?)
                  ?.toDouble(),
        ),
      ),
      StartOption(kind: StartKind.similar, :final similarTo) =>
        l10n.startSimilarHint(similarTo.join(', ')),
      StartOption(kind: StartKind.blank) => l10n.startBlankHint,
      _ => null,
    };
    final count = c.changeCount.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DialSpace.s,
          runSpacing: DialSpace.s,
          children: [
            for (final s in c.starts.value)
              ChoiceChip(
                key: ValueKey('start-${s.kind.code}'),
                avatar: Icon(icon(s.kind), size: 18),
                label: Text(label(s.kind)),
                selected: current?.kind == s.kind,
                onSelected: (_) => c.useStart(s),
              ),
          ],
        ),
        if (hint != null) ...[
          const SizedBox(height: DialSpace.s),
          Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  key: const ValueKey('start-hint'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (current?.kind == StartKind.recipe)
                TextButton(
                  key: const ValueKey('choose-recipe'),
                  onPressed: () => unawaited(_chooseRecipe(context)),
                  child: Text(l10n.chooseRecipe),
                ),
            ],
          ),
        ],
        if (count > 1) ...[
          const SizedBox(height: DialSpace.s),
          Row(
            key: const ValueKey('multi-change-warning'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: theme.colorScheme.tertiary,
              ),
              const SizedBox(width: DialSpace.s),
              Expanded(
                child: Text(
                  l10n.multiChange(count),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _chooseRecipe(BuildContext context) async {
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    final list = await c.recipes();
    if (!context.mounted) return;
    final picked = await showCatalogPicker(
      context,
      title: l10n.chooseRecipe,
      selected: {?c.start.value?.recipe?.id},
      items: [
        for (final r in list)
          CatalogItem(
            code: r.id,
            label: LocalizedText.same(recipeLabel(r, locale)),
          ),
      ],
    );
    if (picked == null || picked.isEmpty) return;
    await c.useRecipe(list.firstWhere((r) => r.id == picked.first));
  }
}

/// A grade as beans show it: `4`, `4.5`, `4.25`.
String formatGrade(double g) {
  final text = g.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// After saving: the engine's options for the next cup. Tap one to make
/// it the next start point, then Done.
class _SavedStep extends StatelessWidget {
  const _SavedStep({required this.c});

  final LogCupController c;

  @override
  Widget build(BuildContext context) =>
      SignalBuilder(builder: (context) => _build(context));

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final catalog = getIt<SeedCatalog>();
    final form = c.form.value!;
    final values = c.values.value;
    final notation = form.grindNotation(values);
    final agitation = form.variables.where((v) => v.role == 'agitation');
    final tempLevel = form.variables
        .where((v) => v.key == 'temp_level')
        .firstOrNull;
    String? label(Iterable<CatalogItem> items, String code) =>
        items.where((i) => i.code == code).firstOrNull?.label.of(locale);
    final format = OptionFormat(
      grind: (v) => notation?.format(v) ?? '$v',
      level: (code) => tempLevel == null
          ? code
          : label(form.optionsFor(tempLevel, values), code) ?? code,
      agitation: (code) => agitation.isEmpty
          ? code
          : label(form.optionsFor(agitation.first, values), code) ?? code,
      doseG: c.saved.value?.doseG,
    );
    final chosen = c.chosen.value;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              DialSpace.l,
              DialSpace.s,
              DialSpace.l,
              DialSpace.l,
            ),
            children: [
              Text(l10n.cupLogged, style: theme.textTheme.headlineSmall),
              const SizedBox(height: DialSpace.xs),
              Text(
                chosen == null ? l10n.suggestNext : l10n.suggestChosen,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DialSpace.l),
              for (final (i, o) in c.options.value.indexed) ...[
                SuggestionCard(
                  key: ValueKey('suggestion-$i'),
                  title: optionTitle(l10n, o, format),
                  reason: optionReason(l10n, o, catalog, locale),
                  confidence: optionConfidence(l10n, o),
                  selected: chosen == i,
                  onTap: () => unawaited(c.choose(i)),
                ),
                const SizedBox(height: DialSpace.m),
              ],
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
              key: const ValueKey('log-done'),
              onPressed: () => Navigator.of(context).pop(c.saved.value),
              child: Text(l10n.done),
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
