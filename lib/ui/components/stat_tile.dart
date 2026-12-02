import 'package:material_ui/material_ui.dart';

import '../../theme/dial_text.dart';
import '../../theme/dial_tokens.dart';

/// One number with its label, and an optional line under it.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
  });

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      container: true,
      label: label,
      value: caption == null ? value : '$value, $caption',
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(DialSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: muted),
              const SizedBox(height: DialSpace.xs),
              Text(value, style: theme.textTheme.headlineSmall?.tabular),
              if (caption != null) Text(caption!, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}
