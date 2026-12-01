import 'package:material_ui/material_ui.dart';

import '../../domain/bags/bag_stock.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_text.dart';
import '../../theme/dial_tokens.dart';

/// Remaining stock as a bar: sage when fine, terracotta when low.
class StockBar extends StatelessWidget {
  const StockBar({super.key, required this.stock});

  final BagStock stock;

  @override
  Widget build(BuildContext context) {
    final tokens = DialTokens.of(context);
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.stockLabel,
      value: '${(stock.fraction * 100).round()}%',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: stock.fraction,
          minHeight: 8,
          backgroundColor: scheme.outlineVariant,
          color: stock.isLow || stock.isEmpty
              ? tokens.stockLow
              : tokens.stockOk,
        ),
      ),
    );
  }
}

/// One bag: roast age, state, stock and its actions.
class BagCard extends StatelessWidget {
  const BagCard({
    super.key,
    required this.roastDate,
    required this.daysOff,
    required this.state,
    required this.stock,
    this.actions = const [],
    this.footer,
    this.frozenDays,
    this.splitOff = false,
  });

  final DateTime roastDate;
  final int daysOff;
  final BagCardState state;
  final BagStock stock;

  /// Popup menu entries (open, weigh, freeze, finish...).
  final List<PopupMenuEntry<VoidCallback>> actions;

  /// Under the stock line, e.g. the last-dose options.
  final Widget? footer;

  /// Time spent in the freezer, left out of [daysOff]. Null when the bag
  /// was never frozen.
  final int? frozenDays;

  /// Split off another bag.
  final bool splitOff;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = DialTokens.of(context);
    final date = MaterialLocalizations.of(context).formatShortDate(roastDate);

    final (label, color) = switch (state) {
      BagCardState.sealed => (l10n.bagSealed, scheme.onSurfaceVariant),
      BagCardState.open => (l10n.bagOpen, tokens.positive),
      BagCardState.low => (l10n.bagLow, tokens.stockLow),
      BagCardState.frozen => (l10n.bagFrozen, scheme.secondary),
      BagCardState.finished => (l10n.bagFinished, scheme.onSurfaceVariant),
    };
    final grams = stock.remainingG.toStringAsFixed(
      stock.remainingG % 1 == 0 ? 0 : 1,
    );

    return Opacity(
      opacity: state == BagCardState.finished ? 0.6 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: DialSpace.m),
        child: Padding(
          padding: const EdgeInsets.all(DialSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.daysOffRoast(daysOff),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          [
                            date,
                            if (frozenDays case final d?) l10n.frozenDays(d),
                            if (splitOff) l10n.bagSplitOff,
                          ].join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StateChip(label: label, color: color),
                  if (actions.isNotEmpty)
                    PopupMenuButton<VoidCallback>(
                      itemBuilder: (_) => actions,
                      onSelected: (action) => action(),
                    ),
                ],
              ),
              if (state != BagCardState.finished) ...[
                const SizedBox(height: DialSpace.m),
                StockBar(stock: stock),
                const SizedBox(height: DialSpace.s),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gramsLeft(grams, stock.initialG.round()),
                        style: theme.textTheme.bodyMedium?.tabular,
                      ),
                    ),
                    Text(
                      l10n.dosesLeft(stock.dosesLeft),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (footer != null) ...[
                  const SizedBox(height: DialSpace.m),
                  footer!,
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: DialSpace.s,
      vertical: DialSpace.xs,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(DialRadius.chip),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
    ),
  );
}
