import 'package:material_ui/material_ui.dart';

import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/flavour_family.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';

/// Colour of a flavour code's family.
Color flavourColour(BuildContext context, FlavourTaxonomy t, String code) {
  final family = t.pathOf(code)?.family.code ?? 'other';
  return DialTokens.of(context).flavour[FlavourFamily.fromId(family)]!;
}

/// A flavour you can toggle, with its family colour as a dot.
class FlavourChip extends StatelessWidget {
  const FlavourChip({
    super.key,
    required this.label,
    required this.colour,
    required this.selected,
    required this.onTap,
    this.dashed = false,
  });

  final String label;
  final Color colour;
  final bool selected;
  final VoidCallback onTap;

  /// A suggestion (roaster note) not confirmed yet: dashed outline.
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chip = FilterChip(
      avatar: CircleAvatar(backgroundColor: colour, radius: 6),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      selectedColor: colour.withValues(alpha: 0.25),
      side: dashed
          ? BorderSide.none
          : BorderSide(color: selected ? colour : scheme.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DialRadius.chip),
      ),
      onSelected: (_) {
        DialHaptics.tick();
        onTap();
      },
    );
    if (!dashed) return chip;
    return CustomPaint(
      foregroundPainter: _DashedBorder(colour: scheme.outline),
      child: chip,
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.colour});

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    // The chip sits inside the padded tap target: inset to its outline.
    final inset = (size.height - 32) / 2;
    final rect = Rect.fromLTWH(
      1,
      inset.clamp(0, size.height / 2) + 0.5,
      size.width - 2,
      size.height - 2 * inset.clamp(0, size.height / 2) - 1,
    );
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(DialRadius.chip)),
      );
    final paint = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.colour != colour;
}
