import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../../data/repositories/bags_repository.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/inputs/adaptive_date_picker.dart';
import '../../components/inputs/quick_number_sheet.dart';
import '../../components/inputs/step_math.dart';

/// Weight chips (150 / 250 / 500 / 1000 g, or any value) and roast date.
Future<void> showAddBag(
  BuildContext context, {
  required String beanId,
  int initialWeightG = 250,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => AddBagSheet(beanId: beanId, initialWeightG: initialWeightG),
);

class AddBagSheet extends StatefulWidget {
  const AddBagSheet({
    super.key,
    required this.beanId,
    this.initialWeightG = 250,
    this.now,
  });

  final String beanId;
  final int initialWeightG;

  /// Clock for tests.
  final DateTime? now;

  @override
  State<AddBagSheet> createState() => _AddBagSheetState();
}

class _AddBagSheetState extends State<AddBagSheet> {
  static const _presets = [150, 250, 500, 1000];
  late int _weight = widget.initialWeightG;
  late DateTime _roastDate = DateUtils.dateOnly(widget.now ?? DateTime.now());

  Future<void> _custom() async {
    final l10n = AppLocalizations.of(context);
    final v = await showQuickNumberSheet(
      context,
      value: _weight.toDouble(),
      spec: QuickNumberSpec(
        label: l10n.bagWeight,
        unit: 'g',
        range: const StepRange(min: 10, max: 5000, step: 1),
        steps: const [10, 50],
      ),
    );
    if (v != null) setState(() => _weight = v.round());
  }

  Future<void> _save() async {
    await getIt<BagsRepository>().create(
      beanId: widget.beanId,
      roastDate: _roastDate,
      initialWeightG: _weight,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = widget.now ?? DateTime.now();
    final custom = !_presets.contains(_weight);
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
          Text(l10n.addBagTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: DialSpace.l),
          Text(l10n.bagWeight, style: theme.textTheme.labelMedium),
          const SizedBox(height: DialSpace.s),
          Wrap(
            spacing: DialSpace.s,
            runSpacing: DialSpace.s,
            children: [
              for (final g in _presets)
                ChoiceChip(
                  label: Text('$g g'),
                  selected: _weight == g,
                  onSelected: (_) => setState(() => _weight = g),
                ),
              ChoiceChip(
                key: const ValueKey('bag-weight-custom'),
                label: Text(custom ? '$_weight g' : '…'),
                selected: custom,
                onSelected: (_) => _custom(),
              ),
            ],
          ),
          const SizedBox(height: DialSpace.m),
          AdaptiveDateField(
            label: l10n.roastDate,
            value: _roastDate,
            first: DateTime(now.year - 2),
            last: now,
            onChanged: (d) => setState(() => _roastDate = d),
          ),
          const SizedBox(height: DialSpace.l),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
