import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_text.dart';
import '../../../theme/dial_tokens.dart';
import 'step_math.dart';

/// One guided-tasting attribute (sweetness, acidity...), 1 to 5 in 0.5
/// steps. Starts unset, which is not the same as 3: the first touch sets a
/// value, "Clear" goes back to unset.
class AttributeScale extends StatelessWidget {
  const AttributeScale({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.anchors = const {},
    this.range = const StepRange(min: 1, max: 5, step: 0.5),
  });

  final String label;
  final double? value;
  final ValueChanged<double?> onChanged;

  /// Description of some scale points (1, 3, 5), shown under the slider
  /// for the nearest one.
  final Map<int, String> anchors;
  final StepRange range;

  String? _anchorFor(double v) {
    if (anchors.isEmpty) return null;
    final nearest = anchors.keys.reduce(
      (a, b) => (a - v).abs() <= (b - v).abs() ? a : b,
    );
    return anchors[nearest];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final v = value;
    final divisions = ((range.max - range.min) / range.step).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
            Text(
              v == null ? l10n.notRated : range.format(v),
              style: v == null
                  ? theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    )
                  : DialTextStyles.value(context).copyWith(fontSize: 18),
            ),
            if (v != null)
              IconButton(
                tooltip: l10n.clear,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => onChanged(null),
              ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            // Unset: a quiet track, no thumb colour.
            activeTrackColor: v == null ? scheme.outlineVariant : null,
            thumbColor: v == null ? scheme.outlineVariant : null,
          ),
          child: Slider.adaptive(
            value: v ?? (range.min + range.max) / 2,
            min: range.min,
            max: range.max,
            divisions: divisions,
            // A tap on the resting thumb of an unset scale changes nothing,
            // so the first touch also counts as setting the middle value.
            onChangeStart: v == null ? (x) => onChanged(range.snap(x)) : null,
            semanticFormatterCallback: (x) =>
                v == null ? l10n.notRated : range.format(x),
            onChanged: (x) {
              final snapped = range.snap(x);
              if (snapped != v) DialHaptics.tick();
              onChanged(snapped);
            },
          ),
        ),
        if (v == null ? null : _anchorFor(v) case final anchor?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DialSpace.s),
            child: Text(
              anchor,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
