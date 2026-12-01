import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';

/// Top of each log-a-cup step: "Step 2 of 4", a title and progress dashes.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.current,
    required this.total,
    required this.title,
  }) : assert(current >= 1 && current <= total);

  final int current;
  final int total;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 1; i <= total; i++) ...[
              if (i > 1) const SizedBox(width: DialSpace.xs),
              Expanded(
                child: AnimatedContainer(
                  duration: DialTokens.of(context).motion,
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= current
                        ? scheme.primary
                        : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: DialSpace.m),
        Text(
          AppLocalizations.of(context).stepOf(current, total),
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineSmall),
        ),
      ],
    );
  }
}
