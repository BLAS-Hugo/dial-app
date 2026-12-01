import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_text.dart';
import '../../../theme/dial_tokens.dart';
import 'step_math.dart';

/// What a [QuickNumberSheet] edits.
class QuickNumberSpec {
  const QuickNumberSpec({
    required this.label,
    required this.range,
    required this.steps,
    this.unit,
    this.format,
    this.parse,
    this.helper,
    this.typedDecimals,
  });

  final String label;
  final StepRange range;

  /// Stepper sizes, smallest first: one −/+ pair each (e.g. 0.1 g and 1 g).
  final List<double> steps;
  final String? unit;

  /// Display text (e.g. `GrindNotation.format`). Defaults to the range.
  final String Function(double value)? format;

  /// Reads typed text back (e.g. `GrindNotation.parse`). Defaults to a
  /// plain number with `.` or `,`.
  final double? Function(String text)? parse;

  /// Helper line under the value (e.g. "80 clicks").
  final String Function(double value)? helper;

  /// Decimals the numpad accepts. Defaults to the range's decimals.
  final int? typedDecimals;

  String display(double v) => format?.call(v) ?? range.format(v);

  double? read(String text) =>
      parse?.call(text) ?? double.tryParse(text.replaceAll(',', '.'));
}

/// Opens the number sheet. Returns the new value, or null when dismissed.
Future<double?> showQuickNumberSheet(
  BuildContext context, {
  required QuickNumberSpec spec,
  required double value,
}) => showDialSheet<double>(
  context,
  builder: (context) => QuickNumberSheet(
    spec: spec,
    initial: value,
    onDone: (v) => Navigator.of(context).pop(v),
  ),
);

/// Steppers with long-press repeat for nudging, and a numpad for exact
/// values. Every change ticks the haptics.
class QuickNumberSheet extends StatefulWidget {
  const QuickNumberSheet({
    super.key,
    required this.spec,
    required this.initial,
    required this.onDone,
  });

  final QuickNumberSpec spec;
  final double initial;
  final ValueChanged<double> onDone;

  @override
  State<QuickNumberSheet> createState() => _QuickNumberSheetState();
}

class _QuickNumberSheetState extends State<QuickNumberSheet> {
  late double _value = widget.spec.range.snap(widget.initial);
  bool _typing = false;
  String _typed = '';
  bool _invalid = false;

  QuickNumberSpec get spec => widget.spec;

  void _nudge(double delta) {
    final next = spec.range.nudge(_value, delta);
    if (next == _value) return;
    setState(() => _value = next);
    DialHaptics.tick();
  }

  void _key(String key) {
    setState(() {
      _typed = applyNumpadKey(
        _typed,
        key,
        maxDecimals: spec.typedDecimals ?? spec.range.decimals,
      );
      _invalid = false;
    });
    DialHaptics.tick();
  }

  void _done() {
    if (!_typing || _typed.isEmpty) {
      widget.onDone(_value);
      return;
    }
    final typed = spec.read(_typed);
    if (typed == null || typed < spec.range.min || typed > spec.range.max) {
      setState(() => _invalid = true);
      return;
    }
    widget.onDone(spec.range.snap(typed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = _typing
        ? (_typed.isEmpty ? '' : _typed)
        : spec.display(_value);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DialSpace.l,
        DialSpace.s,
        DialSpace.l,
        DialSpace.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(spec.label, style: theme.textTheme.titleMedium),
          const SizedBox(height: DialSpace.m),
          Semantics(
            liveRegion: true,
            label: spec.label,
            value: [shown, spec.unit].nonNulls.join(' '),
            excludeSemantics: true,
            child: InkWell(
              key: const ValueKey('quick-number-value'),
              borderRadius: BorderRadius.circular(DialRadius.button),
              onTap: () => setState(() {
                _typing = !_typing;
                _typed = '';
                _invalid = false;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: DialSpace.s),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _typing && _typed.isEmpty ? '…' : shown,
                      style: DialTextStyles.value(context).copyWith(
                        fontSize: 44,
                        color: _invalid ? scheme.error : null,
                      ),
                    ),
                    if (spec.unit != null) ...[
                      const SizedBox(width: DialSpace.s),
                      Text(spec.unit!, style: theme.textTheme.titleMedium),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Text(
            _invalid
                ? l10n.outOfRange(
                    spec.display(spec.range.min),
                    spec.display(spec.range.max),
                  )
                : _typing
                ? l10n.useSteppers
                : spec.helper?.call(_value) ?? l10n.typeValue,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _invalid ? scheme.error : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DialSpace.l),
          if (_typing)
            _Numpad(
              onKey: _key,
              allowDot: (spec.typedDecimals ?? spec.range.decimals) > 0,
            )
          else
            for (final step in spec.steps.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: DialSpace.s),
                child: Row(
                  children: [
                    Expanded(
                      child: RepeatButton(
                        icon: Icons.remove,
                        label: spec.range.format(step),
                        semanticLabel: l10n.decrease(spec.range.format(step)),
                        onStep: () => _nudge(-step),
                      ),
                    ),
                    const SizedBox(width: DialSpace.s),
                    Expanded(
                      child: RepeatButton(
                        icon: Icons.add,
                        label: spec.range.format(step),
                        semanticLabel: l10n.increase(spec.range.format(step)),
                        onStep: () => _nudge(step),
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: DialSpace.s),
          FilledButton(onPressed: _done, child: Text(l10n.done)),
        ],
      ),
    );
  }
}

/// Tonal stepper button. Tap steps once; holding repeats, faster and
/// faster (see [repeatDelay]).
class RepeatButton extends StatefulWidget {
  const RepeatButton({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onStep,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onStep;

  @override
  State<RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<RepeatButton> {
  Timer? _timer;
  int _tick = 0;

  void _schedule() {
    _timer = Timer(repeatDelay(_tick), () {
      _tick++;
      widget.onStep();
      _schedule();
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _tick = 0;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onLongPressStart: (_) {
          widget.onStep();
          _schedule();
        },
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(DialRadius.chip),
          child: InkWell(
            borderRadius: BorderRadius.circular(DialRadius.chip),
            onTap: widget.onStep,
            child: SizedBox(
              height: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: 20),
                  const SizedBox(width: DialSpace.xs),
                  Text(
                    widget.label,
                    style: Theme.of(context).textTheme.titleMedium?.tabular,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Numpad extends StatelessWidget {
  const _Numpad({required this.onKey, required this.allowDot});

  final ValueChanged<String> onKey;
  final bool allowDot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: DialSpace.s),
            child: Row(
              children: [
                for (final (i, key) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: DialSpace.s),
                  Expanded(
                    child: Opacity(
                      opacity: key == '.' && !allowDot ? 0 : 1,
                      child: Material(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(DialRadius.chip),
                        child: InkWell(
                          key: ValueKey('numpad-$key'),
                          borderRadius: BorderRadius.circular(DialRadius.chip),
                          onTap: key == '.' && !allowDot
                              ? null
                              : () => onKey(key),
                          child: SizedBox(
                            height: 52,
                            child: Center(
                              child: key == '⌫'
                                  ? const Icon(Icons.backspace_outlined)
                                  : Text(
                                      key,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.tabular,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
