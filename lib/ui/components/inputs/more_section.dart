import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';

/// Opt-in depth: collapsed by default, says how many fields inside are
/// already set so nothing hides silently.
class MoreSection extends StatefulWidget {
  const MoreSection({
    super.key,
    required this.child,
    this.setCount = 0,
    this.initiallyExpanded = false,
    this.title,
  });

  final Widget child;

  /// Fields inside that already hold a value.
  final int setCount;
  final bool initiallyExpanded;

  /// Overrides "More".
  final String? title;

  @override
  State<MoreSection> createState() => _MoreSectionState();
}

class _MoreSectionState extends State<MoreSection> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final motion = DialTokens.of(context).motion;
    final title = _open
        ? l10n.less
        : widget.title ??
              (widget.setCount > 0
                  ? l10n.moreCount(widget.setCount)
                  : l10n.more);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(DialRadius.button),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kDialMinTarget),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: motion,
                    child: Icon(
                      Icons.expand_more,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: motion,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: DialSpace.s),
                  child: widget.child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
