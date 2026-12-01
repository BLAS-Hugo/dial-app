import 'package:material_ui/material_ui.dart';

import '../../theme/dial_tokens.dart';

/// Shared empty state: one illustration style, one primary action,
/// optional secondary and tertiary ways out.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tertiaryLabel,
    this.onTertiary,
  });

  final String title;
  final String body;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? tertiaryLabel;
  final VoidCallback? onTertiary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: DialSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _CupIllustration(),
            const SizedBox(height: DialSpace.l),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DialSpace.s),
            Text(
              body,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (primaryLabel != null) ...[
              const SizedBox(height: DialSpace.xl),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel!)),
            ],
            if (secondaryLabel != null) ...[
              const SizedBox(height: DialSpace.s),
              FilledButton.tonal(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
            if (tertiaryLabel != null) ...[
              const SizedBox(height: DialSpace.xs),
              TextButton(onPressed: onTertiary, child: Text(tertiaryLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _CupIllustration extends StatelessWidget {
  const _CupIllustration();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 140,
        child: CustomPaint(
          painter: _CupPainter(
            cup: scheme.primary,
            rim: Color.lerp(scheme.primary, scheme.onPrimary, 0.25)!,
            steam: scheme.onSurfaceVariant.withValues(alpha: 0.55),
            saucer: scheme.surfaceContainerHigh,
          ),
        ),
      ),
    );
  }
}

class _CupPainter extends CustomPainter {
  _CupPainter({
    required this.cup,
    required this.rim,
    required this.steam,
    required this.saucer,
  });

  final Color cup;
  final Color rim;
  final Color steam;
  final Color saucer;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 160;
    canvas.scale(s);
    canvas.drawOval(
      const Rect.fromLTWH(26, 123, 108, 18),
      Paint()..color = saucer,
    );
    final body = Path()
      ..moveTo(40, 72)
      ..lineTo(110, 72)
      ..lineTo(110, 100)
      ..arcToPoint(const Offset(80, 130), radius: const Radius.circular(30))
      ..lineTo(70, 130)
      ..arcToPoint(const Offset(40, 100), radius: const Radius.circular(30))
      ..close();
    canvas.drawPath(body, Paint()..color = cup);
    canvas.drawRect(const Rect.fromLTWH(40, 72, 70, 8), Paint()..color = rim);
    final handle = Paint()
      ..color = cup
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    canvas.drawArc(
      const Rect.fromLTWH(104, 82, 24, 24),
      -1.57,
      3.14,
      false,
      handle,
    );
    final steamPaint = Paint()
      ..color = steam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (final x in [62.0, 78.0, 94.0]) {
      final p = Path()
        ..moveTo(x, 58)
        ..cubicTo(x - 6, 50, x + 6, 46, x, 36);
      canvas.drawPath(p, steamPaint);
    }
  }

  @override
  bool shouldRepaint(_CupPainter old) =>
      old.cup != cup || old.steam != steam || old.saucer != saucer;
}
