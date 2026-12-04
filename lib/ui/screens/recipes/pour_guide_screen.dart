import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../core/format/duration.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/recipes/pour_guide.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/inputs/quick_number_sheet.dart';
import '../../components/inputs/step_math.dart';
import '../../components/inputs/value_tile.dart';
import '../../components/pour_chart.dart';
import '../log/log_cup_sheet.dart';
import 'pour_guide_controller.dart';

/// The seed template [r] comes from, null for your own recipes.
RecipeSeed? recipeSeed(Recipe r) {
  if (r.code == null) return null;
  for (final s in getIt<SeedCatalog>().recipes) {
    if (s.code == r.code) return s;
  }
  return null;
}

/// Label of a recipe: the seed label for templates, its name else.
String recipeLabel(Recipe r, Locale locale) =>
    recipeSeed(r)?.label.of(locale) ?? r.name;

/// Description of a seeded template, if it has one.
String? recipeDescription(Recipe r, Locale locale) =>
    recipeSeed(r)?.description?.of(locale);

/// "92 °C", or "75 → 90 °C" when the recipe changes temperature.
String formatTemps(List<double> temps) {
  final distinct = <double>[];
  for (final t in temps) {
    if (distinct.isEmpty || distinct.last != t) distinct.add(t);
  }
  return '${distinct.map((t) => t.toStringAsFixed(t % 1 == 0 ? 0 : 1)).join(' → ')} °C';
}

Future<void> openPourGuide(
  BuildContext context,
  Recipe recipe,
  MethodDefinition method,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => PourGuideScreen(recipe: recipe, method: method),
  ),
);

/// Ratio and total pickers, the pour chart and the phase list of one
/// recipe, and "Brew with this recipe" into the log flow.
class PourGuideScreen extends StatefulWidget {
  const PourGuideScreen({
    super.key,
    required this.recipe,
    required this.method,
  });

  final Recipe recipe;
  final MethodDefinition method;

  @override
  State<PourGuideScreen> createState() => _PourGuideScreenState();
}

class _PourGuideScreenState extends State<PourGuideScreen> {
  late final seed = recipeSeed(widget.recipe);
  late final c = PourGuideController(
    widget.recipe,
    widget.method,
    waterG: seed?.original?.waterG,
  );

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _pickRatio() async {
    final l10n = AppLocalizations.of(context);
    final v = await showQuickNumberSheet(
      context,
      spec: QuickNumberSpec(
        label: l10n.guideRatio,
        range: c.fixedDose
            ? const StepRange(min: 1, max: 5, step: 0.1)
            : const StepRange(min: 8, max: 25, step: 0.1),
        steps: const [0.1, 1],
        format: (v) => '1:${v.toStringAsFixed(1)}',
      ),
      value: c.ratio.value,
    );
    if (v != null) c.ratio.value = v;
  }

  Future<void> _pickTotal() async {
    final l10n = AppLocalizations.of(context);
    final v = await showQuickNumberSheet(
      context,
      spec: c.fixedDose
          ? QuickNumberSpec(
              label: l10n.guideDose,
              range: const StepRange(min: 5, max: 40, step: 0.1),
              steps: const [0.1, 1],
              unit: 'g',
            )
          : QuickNumberSpec(
              label: l10n.guideTotal,
              range: const StepRange(min: 50, max: 1000, step: 5),
              steps: const [5, 50],
              unit: 'g',
            ),
      value: c.total.value,
    );
    if (v != null) c.total.value = v;
  }

  Future<void> _brew() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final cup = await showLogCup(
      context,
      brew: (recipe: widget.recipe, guide: c.guide.value),
    );
    if (cup != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final description = recipeDescription(widget.recipe, locale);
    return Scaffold(
      appBar: AppBar(title: Text(recipeLabel(widget.recipe, locale))),
      body: SignalBuilder(
        builder: (context) {
          final g = c.guide.value;
          return ListView(
            padding: pagePadding(context),
            children: [
              if (description != null) ...[
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: DialSpace.l),
              ],
              if (seed case RecipeSeed(:final source?, :final original)) ...[
                RecipeSourceCard(source: source, original: original),
                const SizedBox(height: DialSpace.l),
              ],
              Row(
                children: [
                  Expanded(
                    child: ValueTile(
                      key: const ValueKey('guide-ratio'),
                      label: l10n.guideRatio,
                      value: '1:${c.ratio.value.toStringAsFixed(1)}',
                      onTap: () => unawaited(_pickRatio()),
                    ),
                  ),
                  const SizedBox(width: DialSpace.m),
                  Expanded(
                    child: ValueTile(
                      key: const ValueKey('guide-total'),
                      label: c.fixedDose ? l10n.guideDose : l10n.guideTotal,
                      value: _grams(c.total.value),
                      unit: 'g',
                      helper: c.fixedDose
                          ? l10n.guideYieldIs(_grams(g.waterG))
                          : l10n.guideDoseIs(_grams(g.doseG)),
                      onTap: () => unawaited(_pickTotal()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DialSpace.xl),
              if (g.phases.isNotEmpty) ...[
                PourChart(key: const ValueKey('guide-chart'), guide: g),
                const SizedBox(height: DialSpace.l),
                for (final p in g.phases) _PhaseRow(phase: p),
              ] else if (g.targetTimeMinS != null)
                Text(
                  l10n.guideShotTime(
                    formatSeconds(g.targetTimeMinS!),
                    formatSeconds(g.targetTimeMaxS ?? g.targetTimeMinS!),
                  ),
                  style: theme.textTheme.titleMedium,
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DialSpace.l),
          child: FilledButton(
            key: const ValueKey('guide-brew'),
            onPressed: () => unawaited(_brew()),
            child: Text(l10n.brewWithRecipe),
          ),
        ),
      ),
    );
  }
}

/// Who published a named recipe, the recipe as published (dose, water,
/// temperature, grind) and where to find it. Warns when the recipe needs
/// a temperature-controlled kettle.
class RecipeSourceCard extends StatelessWidget {
  const RecipeSourceCard({super.key, required this.source, this.original});

  final RecipeSource source;
  final RecipeOriginal? original;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final o = original;
    return Container(
      key: const ValueKey('recipe-source'),
      padding: const EdgeInsets.all(DialSpace.m),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(DialRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.recipeBy(source.author), style: theme.textTheme.titleSmall),
          if (o != null) ...[
            const SizedBox(height: DialSpace.xs),
            Text(
              l10n.recipeAsPublished(
                _grams(o.doseG),
                _grams(o.waterG),
                formatTemps(o.tempsC),
              ),
              key: const ValueKey('recipe-as-published'),
              style: theme.textTheme.bodyMedium,
            ),
            if (o.grind case final grind?)
              Text(l10n.recipeGrind(grind.of(locale)), style: muted),
            if (o.needsTempControl) ...[
              const SizedBox(height: DialSpace.s),
              Row(
                key: const ValueKey('recipe-needs-temp-control'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.thermostat, size: 18, color: scheme.tertiary),
                  const SizedBox(width: DialSpace.s),
                  Expanded(
                    child: Text(
                      l10n.recipeNeedsTempControl,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: DialSpace.s),
          Text('${l10n.recipeSource} · ${source.title}', style: muted),
          SelectableText('${source.url}', style: muted),
          if (source.via case final via?) ...[
            Text(l10n.recipeTranscribedFrom, style: muted),
            SelectableText('$via', style: muted),
          ],
        ],
      ),
    );
  }
}

String _grams(double g) =>
    g == g.roundToDouble() ? '${g.round()}' : g.toStringAsFixed(1);

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.phase});

  final GuidePhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final label =
        phase.phase.label?.of(locale) ??
        _actionLabel(l10n, phase.action) ??
        phase.key;
    final detail = [
      if (phase.valve case final v?)
        v == Valve.open ? l10n.valveOpen : l10n.valveClosed,
      if (!phase.pours) ?_actionLabel(l10n, phase.action),
    ].join(' · ');
    return ListTile(
      key: ValueKey('phase-${phase.key}'),
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 44,
        child: Text(
          formatSeconds(phase.atS),
          style: theme.textTheme.labelMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      title: Text(label),
      subtitle: detail.isEmpty ? null : Text(detail),
      trailing: phase.pours
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.pourTo(_grams(phase.toG)),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '+${_grams(phase.pourG)} g',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            )
          : null,
    );
  }

  static String? _actionLabel(AppLocalizations l10n, String? action) =>
      switch (action) {
        'open_valve' => l10n.actionOpenValve,
        'close_valve' => l10n.actionCloseValve,
        'swirl' => l10n.actionSwirl,
        'stir' => l10n.actionStir,
        _ => null,
      };
}
