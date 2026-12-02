import 'package:material_ui/material_ui.dart';

import '../../data/repositories/bags_repository.dart';
import '../../domain/bags/bag_stock.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_text.dart';
import '../../theme/dial_tokens.dart';
import 'bag_card.dart';

/// A bag on home: bean, roaster, state and stock. Tap to log a cup from it.
class ShelfBagTile extends StatelessWidget {
  const ShelfBagTile({super.key, required this.item, required this.onTap});

  final ShelfBag item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = DialTokens.of(context);
    final stock = BagStock(
      initialG: item.bag.initialWeightG.toDouble(),
      remainingG: item.remainingG,
      lowStockDoses: item.bean.lowStockDoses,
    );
    final (state, colour) = switch (cardState(item.bag.status, stock)) {
      BagCardState.sealed => (l10n.bagSealed, scheme.onSurfaceVariant),
      BagCardState.low => (l10n.bagLow, tokens.stockLow),
      _ => (l10n.bagOpen, tokens.positive),
    };
    final grams = item.remainingG.toStringAsFixed(
      item.remainingG % 1 == 0 ? 0 : 1,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: DialSpace.m),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                          item.bean.name,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          item.roaster.name,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DialSpace.s),
                  Text(
                    state,
                    style: theme.textTheme.labelMedium?.copyWith(color: colour),
                  ),
                ],
              ),
              const SizedBox(height: DialSpace.m),
              StockBar(stock: stock),
              const SizedBox(height: DialSpace.s),
              Text(
                l10n.gramsLeft(grams, stock.initialG.round()),
                style: theme.textTheme.bodyMedium?.tabular,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
