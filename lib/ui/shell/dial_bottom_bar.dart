import 'package:material_ui/material_ui.dart';

import '../../theme/adaptive.dart';
import '../../theme/dial_tokens.dart';

class DialNavItem {
  const DialNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Bottom bar with two tabs on each side of a raised "log a cup" button.
/// Same widget on iOS and Android; only the press feedback differs.
class DialBottomBar extends StatelessWidget {
  const DialBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.onLog,
    required this.logLabel,
  }) : assert(items.length == 4);

  final List<DialNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onLog;
  final String logLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget tab(int i) => Expanded(
      child: _Tab(
        item: items[i],
        selected: i == selectedIndex,
        onTap: () {
          DialHaptics.tick();
          onSelected(i);
        },
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tab(0),
              tab(1),
              Expanded(
                child: Center(
                  child: _LogButton(onPressed: onLog, label: logLabel),
                ),
              ),
              tab(2),
              tab(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, required this.onTap});

  final DialNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        splashFactory: context.isCupertino ? NoSplash.splashFactory : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? item.selectedIcon : item.icon, color: color),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: theme.textTheme.labelSmall!.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogButton extends StatelessWidget {
  const _LogButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: scheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DialRadius.card),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(DialRadius.card),
            onTap: () {
              DialHaptics.tick();
              onPressed();
            },
            child: SizedBox.square(
              dimension: 52,
              child: Icon(Icons.add_rounded, color: scheme.onPrimary, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
