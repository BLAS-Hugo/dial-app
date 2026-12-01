import 'package:coffee_engine/coffee_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

String _g(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

/// Under a bag with fewer than 3 doses left: the ways to finish it with no
/// leftover, as chips that open the log with that dose and water.
class LastDosesBanner extends StatelessWidget {
  const LastDosesBanner({
    super.key,
    required this.method,
    required this.options,
    required this.espresso,
    this.onPick,
  });

  /// Method label.
  final String method;
  final List<LastDoseOption> options;
  final bool espresso;
  final ValueChanged<LastDoseOption>? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String label(LastDoseOption o) {
      if (espresso) return l10n.lastDoseShots(o.cups, _g(o.leftoverG));
      if (o.asUsual) {
        return l10n.lastDoseUsual(o.cups, _g(o.doseG), _g(o.leftoverG));
      }
      return l10n.lastDoseSplit(o.cups, _g(o.doseG));
    }

    String detail(LastDoseOption o) => [
      espresso
          ? l10n.lastDoseYield(_g(o.waterG))
          : l10n.lastDoseWater(_g(o.waterG)),
      if (o.grindHint > 0) l10n.grindHintCoarser,
      if (o.grindHint < 0) l10n.grindHintFiner,
    ].join(' · ');

    return Container(
      key: const ValueKey('last-doses'),
      padding: const EdgeInsets.all(DialSpace.m),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(DialRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.scale_outlined, size: 18, color: scheme.secondary),
              const SizedBox(width: DialSpace.s),
              Expanded(
                child: Text(
                  l10n.lastDosesTitle(method),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: DialSpace.s),
          Wrap(
            spacing: DialSpace.s,
            runSpacing: DialSpace.s,
            children: [
              for (final (i, o) in options.indexed)
                ActionChip(
                  key: ValueKey('last-dose-$i'),
                  label: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label(o)),
                      Text(
                        detail(o),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  onPressed: onPick == null ? null : () => onPick!(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
