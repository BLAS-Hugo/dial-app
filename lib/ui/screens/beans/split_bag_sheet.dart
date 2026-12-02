import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../../data/repositories/bags_repository.dart';
import '../../../domain/bags/bag_stock.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/inputs/quick_number_sheet.dart';
import '../../components/inputs/step_math.dart';
import '../../components/inputs/value_tile.dart';

/// Split part of a bag into a sibling bag, frozen by default.
Future<void> showSplitBag(
  BuildContext context, {
  required String bagId,
  required BagStock stock,
}) => showDialSheet<void>(
  context,
  builder: (_) => SplitBagSheet(bagId: bagId, stock: stock),
);

/// Whole grams that can move: at least 1, leaving at least 1 behind.
int maxSplitG(BagStock stock) =>
    (stock.remainingG.floor() - 1).clamp(1, 1 << 30);

/// Half the bag, in whole grams.
int defaultSplitG(BagStock stock) =>
    (stock.remainingG / 2).floor().clamp(1, maxSplitG(stock));

class SplitBagSheet extends StatefulWidget {
  const SplitBagSheet({super.key, required this.bagId, required this.stock});

  final String bagId;
  final BagStock stock;

  @override
  State<SplitBagSheet> createState() => _SplitBagSheetState();
}

class _SplitBagSheetState extends State<SplitBagSheet> {
  late int _grams = defaultSplitG(widget.stock);
  bool _freeze = true;
  bool _saving = false;

  Future<void> _pickGrams() async {
    final l10n = AppLocalizations.of(context);
    final v = await showQuickNumberSheet(
      context,
      value: _grams.toDouble(),
      spec: QuickNumberSpec(
        label: l10n.splitGrams,
        unit: 'g',
        range: StepRange(
          min: 1,
          max: maxSplitG(widget.stock).toDouble(),
          step: 1,
        ),
        steps: const [1, 10],
      ),
    );
    if (v != null) setState(() => _grams = v.round());
  }

  Future<void> _split() async {
    setState(() => _saving = true);
    await getIt<BagsRepository>().split(
      widget.bagId,
      grams: _grams,
      freeze: _freeze,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = widget.stock.remainingG - _grams;
    String g(double v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 1);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DialSpace.l,
        DialSpace.s,
        DialSpace.l,
        DialSpace.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.splitBagTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: DialSpace.s),
          Text(
            l10n.splitBagHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DialSpace.l),
          ValueTile(
            key: const ValueKey('split-grams'),
            label: l10n.splitGrams,
            value: '$_grams',
            unit: 'g',
            helper: l10n.gramsLeft(g(left), widget.stock.initialG.round()),
            onTap: _pickGrams,
          ),
          const SizedBox(height: DialSpace.s),
          SwitchListTile(
            key: const ValueKey('split-freeze'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.splitFreeze),
            value: _freeze,
            onChanged: (v) => setState(() => _freeze = v),
          ),
          const SizedBox(height: DialSpace.l),
          FilledButton(
            key: const ValueKey('split-confirm'),
            onPressed: _saving ? null : _split,
            child: Text(l10n.splitConfirm),
          ),
        ],
      ),
    );
  }
}
