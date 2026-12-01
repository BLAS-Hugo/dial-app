import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../domain/flavour_family.dart';

/// Spacing on a 4 pt grid.
abstract final class DialSpace {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Corner radii.
abstract final class DialRadius {
  static const chip = 12.0;
  static const button = 16.0;
  static const card = 18.0;
  static const sheet = 24.0;
}

/// Minimum touch target (iOS 44 pt, applied on both platforms).
const double kDialMinTarget = 44;

/// Brand roles Material 3 has no slot for.
@immutable
class DialTokens extends ThemeExtension<DialTokens> {
  const DialTokens({
    required this.rating,
    required this.ratingEmpty,
    required this.flag,
    required this.onFlag,
    required this.positive,
    required this.positiveContainer,
    required this.stockOk,
    required this.stockLow,
    required this.flavour,
    required this.roast,
    required this.motion,
  });

  /// Filled rating beans.
  final Color rating;

  /// Empty rating beans.
  final Color ratingEmpty;

  /// Taste flags (sour, bitter, light, heavy) chip background and text.
  final Color flag;
  final Color onFlag;

  /// Good news: suggestions, "keep this recipe".
  final Color positive;
  final Color positiveContainer;

  /// Stock bar fill when plenty is left / when the bag is running low.
  final Color stockOk;
  final Color stockLow;

  /// One muted hue per flavour family.
  final Map<FlavourFamily, Color> flavour;

  /// Roast ramp, one colour per seed roast step (very_light 1 .. dark 6).
  /// Index with `roast[value - 1]`.
  final List<Color> roast;

  /// Default duration for UI transitions.
  final Duration motion;

  static DialTokens of(BuildContext context) =>
      Theme.of(context).extension<DialTokens>()!;

  static final light = DialTokens(
    rating: const Color(0xFFB57A12),
    ratingEmpty: const Color(0xFFE2D3BF),
    flag: const Color(0xFFF6D9CC),
    onFlag: const Color(0xFF2A1A12),
    positive: const Color(0xFF4F6E4B),
    positiveContainer: const Color(0xFFDDE8D6),
    stockOk: const Color(0xFF4F6E4B),
    stockLow: const Color(0xFFB0452A),
    flavour: const {
      FlavourFamily.fruity: Color(0xFFB5473A),
      FlavourFamily.floral: Color(0xFF9C5A8C),
      FlavourFamily.sweet: Color(0xFFC08A2E),
      FlavourFamily.nuttyCocoa: Color(0xFF7A4E2D),
      FlavourFamily.spice: Color(0xFFA3542A),
      FlavourFamily.roasted: Color(0xFF4E3A2E),
      FlavourFamily.greenVegetal: Color(0xFF5F7F3A),
      FlavourFamily.sourFermented: Color(0xFF8A8A1F),
      FlavourFamily.other: Color(0xFF7A6E66),
    },
    roast: const [
      Color(0xFFD9B98C),
      Color(0xFFC49563),
      Color(0xFFA6713F),
      Color(0xFF85532B),
      Color(0xFF603A1E),
      Color(0xFF3D2414),
    ],
    motion: const Duration(milliseconds: 220),
  );

  static final dark = DialTokens(
    rating: const Color(0xFFE3B04B),
    ratingEmpty: const Color(0xFF3A2D24),
    flag: const Color(0xFF4A2619),
    onFlag: const Color(0xFFF3E7D8),
    positive: const Color(0xFF94B68F),
    positiveContainer: const Color(0xFF24321F),
    stockOk: const Color(0xFF94B68F),
    stockLow: const Color(0xFFE5825D),
    flavour: const {
      FlavourFamily.fruity: Color(0xFFE07B6E),
      FlavourFamily.floral: Color(0xFFD59BC8),
      FlavourFamily.sweet: Color(0xFFE8BA62),
      FlavourFamily.nuttyCocoa: Color(0xFFC49A74),
      FlavourFamily.spice: Color(0xFFDB8B5A),
      FlavourFamily.roasted: Color(0xFFA89080),
      FlavourFamily.greenVegetal: Color(0xFFA3C27A),
      FlavourFamily.sourFermented: Color(0xFFCFCB63),
      FlavourFamily.other: Color(0xFFB3A79D),
    },
    roast: const [
      Color(0xFFE8CFA6),
      Color(0xFFD6AE7C),
      Color(0xFFBF8D58),
      Color(0xFFA0703F),
      Color(0xFF80552E),
      Color(0xFF5F3E22),
    ],
    motion: const Duration(milliseconds: 220),
  );

  @override
  DialTokens copyWith({
    Color? rating,
    Color? ratingEmpty,
    Color? flag,
    Color? onFlag,
    Color? positive,
    Color? positiveContainer,
    Color? stockOk,
    Color? stockLow,
    Map<FlavourFamily, Color>? flavour,
    List<Color>? roast,
    Duration? motion,
  }) {
    return DialTokens(
      rating: rating ?? this.rating,
      ratingEmpty: ratingEmpty ?? this.ratingEmpty,
      flag: flag ?? this.flag,
      onFlag: onFlag ?? this.onFlag,
      positive: positive ?? this.positive,
      positiveContainer: positiveContainer ?? this.positiveContainer,
      stockOk: stockOk ?? this.stockOk,
      stockLow: stockLow ?? this.stockLow,
      flavour: flavour ?? this.flavour,
      roast: roast ?? this.roast,
      motion: motion ?? this.motion,
    );
  }

  @override
  DialTokens lerp(covariant DialTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return DialTokens(
      rating: c(rating, other.rating),
      ratingEmpty: c(ratingEmpty, other.ratingEmpty),
      flag: c(flag, other.flag),
      onFlag: c(onFlag, other.onFlag),
      positive: c(positive, other.positive),
      positiveContainer: c(positiveContainer, other.positiveContainer),
      stockOk: c(stockOk, other.stockOk),
      stockLow: c(stockLow, other.stockLow),
      flavour: {
        for (final f in FlavourFamily.values)
          f: c(flavour[f]!, other.flavour[f]!),
      },
      roast: [
        for (var i = 0; i < roast.length; i++) c(roast[i], other.roast[i]),
      ],
      motion: Duration(
        milliseconds: lerpDouble(
          motion.inMilliseconds,
          other.motion.inMilliseconds,
          t,
        )!.round(),
      ),
    );
  }
}
