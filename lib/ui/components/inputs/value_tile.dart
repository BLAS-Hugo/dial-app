import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_text.dart';
import '../../../theme/dial_tokens.dart';

/// One brew value in the 2x2 grid: label, big tabular value, unit and an
/// optional helper line (e.g. raw clicks under `1.20`). Tap to edit.
class ValueTile extends StatelessWidget {
  const ValueTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.helper,
    this.onTap,
  });

  final String label;

  /// Formatted value; null shows the empty state.
  final String? value;
  final String? unit;
  final String? helper;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = AppLocalizations.of(context);
    final empty = value == null;
    return Semantics(
      button: onTap != null,
      label: label,
      value: empty ? l10n.emptyValue : [value, unit].nonNulls.join(' '),
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DialRadius.card),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 88),
            child: Padding(
              padding: const EdgeInsets.all(DialSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: DialSpace.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          empty ? '—' : value!,
                          style: DialTextStyles.value(context).copyWith(
                            color: empty ? scheme.onSurfaceVariant : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (unit != null && !empty) ...[
                        const SizedBox(width: DialSpace.xs),
                        Text(
                          unit!,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (helper != null)
                    Text(
                      helper!,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
