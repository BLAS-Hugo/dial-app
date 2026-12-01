import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

/// Read-only rating shown as five coffee beans, filled to the nearest
/// quarter. The input version (drag in 0.25 steps) builds on this.
class BeanRating extends StatelessWidget {
  const BeanRating({super.key, required this.value, this.size = 16})
    : assert(value >= 0 && value <= 5);

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = DialTokens.of(context);
    final label = AppLocalizations.of(context)
        .ratingLabel(value.toStringAsFixed(value % 1 == 0 ? 0 : 2));
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: CustomPaint(
                size: Size.square(size),
                painter: _BeanPainter(
                  fill: (value - i).clamp(0, 1).toDouble(),
                  filled: tokens.rating,
                  empty: tokens.ratingEmpty,
                  crease: Theme.of(context).colorScheme.surfaceContainerLow,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BeanPainter extends CustomPainter {
  _BeanPainter({
    required this.fill,
    required this.filled,
    required this.empty,
    required this.crease,
  });

  /// 0..1, how much of this bean is filled (left to right).
  final double fill;
  final Color filled;
  final Color empty;
  final Color crease;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final oval = Rect.fromCenter(center: center, width: w * 0.62, height: h);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.52);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(oval, Paint()..color = empty);
    if (fill > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(oval.left, 0, oval.width * fill, h));
      canvas.drawOval(oval, Paint()..color = filled);
      canvas.restore();
    }
    final creasePath = Path()
      ..moveTo(center.dx, oval.top + h * 0.1)
      ..cubicTo(
        center.dx - w * 0.12,
        center.dy - h * 0.1,
        center.dx + w * 0.12,
        center.dy + h * 0.1,
        center.dx,
        oval.bottom - h * 0.1,
      );
    canvas.drawPath(
      creasePath,
      Paint()
        ..color = crease
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.07
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BeanPainter old) =>
      old.fill != fill || old.filled != filled || old.empty != empty;
}
