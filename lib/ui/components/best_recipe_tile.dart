import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../domain/cups/start_points.dart';
import '../../domain/gear/gear_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

/// The best recipe of a bag or bean on one method, with "Brew it".
class BestRecipeTile extends StatelessWidget {
  const BestRecipeTile({
    super.key,
    required this.best,
    required this.method,
    this.grinder,
    this.onBrew,
  });

  final BestRecipe best;

  /// Method label.
  final String method;

  /// The cup's grinder, for the grind notation.
  final GearItem? grinder;
  final VoidCallback? onBrew;

  /// `1.36 · 15 g → 250 g` from the cup's typed columns.
  static String summary(Cup cup, GearItem? grinder) {
    String g(double v) =>
        v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    final notation = grinder == null
        ? null
        : GearDraft.fromRow(grinder).notation;
    return [
      if (cup.grindSetting case final s?) notation?.format(s) ?? '$s',
      if (cup.doseG case final d?)
        switch (cup.targetOutG ?? cup.waterOrYieldG) {
          null => '${g(d)} g',
          final out => '${g(d)} g → ${g(out)} g',
        },
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mean = best.meanGrade
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DialRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DialSpace.l,
          DialSpace.m,
          DialSpace.s,
          DialSpace.m,
        ),
        child: Row(
          children: [
            Icon(Icons.star, color: scheme.tertiary),
            const SizedBox(width: DialSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.bestRecipeLine(method, mean, best.cups),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    summary(best.cup, grinder),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            if (onBrew != null)
              TextButton(onPressed: onBrew, child: Text(l10n.brewBest)),
          ],
        ),
      ),
    );
  }
}
