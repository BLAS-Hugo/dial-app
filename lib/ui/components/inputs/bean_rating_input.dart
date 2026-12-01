import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../bean_rating.dart';
import 'step_math.dart';

/// Overall rating as five beans. Tap or drag across them; the value snaps
/// to [step]. Null means "not rated yet", never a default.
class BeanRatingInput extends StatefulWidget {
  const BeanRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.step = 0.25,
    this.min = 0.25,
    this.beanSize = 40,
  });

  final double? value;
  final ValueChanged<double?> onChanged;

  /// 0.25 or 0.5; the seed's `grade.step`.
  final double step;

  /// Lowest value a touch can give (a touch always rates something).
  final double min;
  final double beanSize;

  @override
  State<BeanRatingInput> createState() => _BeanRatingInputState();
}

class _BeanRatingInputState extends State<BeanRatingInput> {
  static const _beans = 5;
  static const _gap = 2.0;

  StepRange get _range => StepRange(min: widget.min, max: 5, step: widget.step);

  /// Value under a horizontal position: rounds up so touching the left
  /// edge of a bean already counts a step of it.
  double valueAt(double dx) {
    final width = _beans * (widget.beanSize + _gap);
    final raw = (dx / width * _beans).clamp(0.0, _beans.toDouble());
    final steps = (raw / widget.step).ceilToDouble();
    return _range.clamp(roundTo(steps * widget.step, _range.decimals));
  }

  void _set(double v) {
    if (v == widget.value) return;
    DialHaptics.tick();
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = widget.value;
    final label = v == null
        ? l10n.notRated
        : l10n.ratingLabel(
            _range.format(v).replaceFirst(RegExp(r'\.?0+$'), ''),
          );
    return Semantics(
      slider: true,
      label: l10n.ratingInputHint,
      value: label,
      increasedValue: _range.format(_range.nudge(v ?? 0, widget.step)),
      decreasedValue: v == null
          ? null
          : _range.format(_range.nudge(v, -widget.step)),
      onIncrease: () => _set(_range.nudge(v ?? 0, widget.step)),
      onDecrease: v == null ? null : () => _set(_range.nudge(v, -widget.step)),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _set(valueAt(d.localPosition.dx)),
        onHorizontalDragStart: (d) => _set(valueAt(d.localPosition.dx)),
        onHorizontalDragUpdate: (d) => _set(valueAt(d.localPosition.dx)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: BeanRating(value: v ?? 0, size: widget.beanSize),
        ),
      ),
    );
  }
}
