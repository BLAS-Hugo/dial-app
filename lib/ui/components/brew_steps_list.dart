import 'package:material_ui/material_ui.dart';

import '../../core/format/duration.dart';
import '../../domain/recipes/brew_plan.dart';
import '../../domain/recipes/pour_guide.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_text.dart';
import '../../theme/dial_tokens.dart';

/// Name of [plan]'s step [index]: the recipe's own name, else "Bloom",
/// "Pour 2", "Open the valve"…
String brewStepTitle(BuildContext context, BrewPlan plan, int index) {
  final l10n = AppLocalizations.of(context);
  final step = plan.steps[index];
  if (step.label case final label?) {
    return label.of(Localizations.localeOf(context));
  }
  return switch (step.kind) {
    BrewStepKind.bloom => l10n.brewStepBloom,
    BrewStepKind.pour => l10n.brewStepPour(
      '${plan.steps.take(index + 1).where((s) => s.kind == BrewStepKind.pour).length}',
    ),
    BrewStepKind.openValve => l10n.brewOpenValve,
    BrewStepKind.closeValve => l10n.brewCloseValve,
    BrewStepKind.stir => l10n.brewStir,
    BrewStepKind.swirl => l10n.brewSwirl,
  };
}

String _grams(double g) =>
    g == g.roundToDouble() ? '${g.round()}' : g.toStringAsFixed(1);

/// The steps of a guided brew: start time, name, water to add and the
/// scale reading to stop at, the valve and the agitation.
class BrewStepsList extends StatelessWidget {
  const BrewStepsList({super.key, required this.plan});

  final BrewPlan plan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, _) in plan.steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: DialSpace.s),
          child: _StepRow(key: ValueKey('brew-step-$i'), plan: plan, index: i),
        ),
    ],
  );
}

class _StepRow extends StatelessWidget {
  const _StepRow({super.key, required this.plan, required this.index});

  final BrewPlan plan;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final step = plan.steps[index];
    final details = [
      if (step.valve case final valve?)
        valve == Valve.open ? l10n.brewValveOpen : l10n.brewValveClosed,
      if (step.agitation case final a?)
        switch (a) {
          'stir' => l10n.brewStir,
          'swirl_and_stir' => l10n.brewSwirlAndStir,
          _ => l10n.brewSwirl,
        },
    ];
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DialSpace.m,
        vertical: DialSpace.m,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(DialRadius.card),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              formatSeconds(step.atS),
              style: theme.textTheme.titleSmall?.tabular.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brewStepTitle(context, plan, index),
                  style: theme.textTheme.titleMedium,
                ),
                if (details.isNotEmpty)
                  Text(
                    details.join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (step.pours)
            Text(
              l10n.brewPourTo(_grams(step.addG), _grams(step.toG!)),
              key: ValueKey('brew-step-$index-water'),
              style: theme.textTheme.titleMedium?.tabular.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
