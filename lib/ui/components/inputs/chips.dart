import 'package:material_ui/material_ui.dart';

import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';

/// Brew method choice (V60, Switch, Espresso, Café). Picking one moves the
/// log flow on, so it is a big single-tap target.
class MethodChip extends StatelessWidget {
  const MethodChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 20,
        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
      ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(
        horizontal: DialSpace.m,
        vertical: DialSpace.s,
      ),
      selectedColor: scheme.primary,
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DialRadius.chip),
      ),
      onSelected: (_) {
        DialHaptics.tick();
        onSelected();
      },
    );
  }
}

/// Quick taste flag (sour, bitter, light, heavy...). Toggles.
class FlagChip extends StatelessWidget {
  const FlagChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onChanged,
    this.tooltip,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  /// Hint from `tasting.json`, e.g. "Sharp, unripe, makes you pucker".
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = DialTokens.of(context);
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      tooltip: tooltip,
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      selectedColor: tokens.flag,
      labelStyle: TextStyle(
        color: selected ? tokens.onFlag : scheme.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? tokens.flag : scheme.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DialRadius.chip),
      ),
      onSelected: (v) {
        DialHaptics.tick();
        onChanged(v);
      },
    );
  }
}
