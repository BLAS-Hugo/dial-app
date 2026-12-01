import 'package:material_ui/material_ui.dart';

const _serif = 'Fraunces';
const _sans = 'Inter';

/// Fraunces for screen titles and bean names, Inter for everything else.
TextTheme dialTextTheme(ColorScheme scheme) {
  TextStyle serif(double size, {double height = 1.15}) => TextStyle(
    fontFamily: _serif,
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: height,
    letterSpacing: -0.2,
    color: scheme.onSurface,
  );
  TextStyle sans(double size, FontWeight w, {Color? color, double h = 1.4}) =>
      TextStyle(
        fontFamily: _sans,
        fontSize: size,
        fontWeight: w,
        height: h,
        color: color ?? scheme.onSurface,
      );

  return TextTheme(
    displayLarge: serif(48, height: 1.05),
    displayMedium: serif(40, height: 1.05),
    displaySmall: serif(32, height: 1.1),
    headlineLarge: serif(30),
    headlineMedium: serif(28),
    headlineSmall: serif(24),
    titleLarge: serif(22),
    titleMedium: sans(16, FontWeight.w600),
    titleSmall: sans(14, FontWeight.w600),
    bodyLarge: sans(16, FontWeight.w400, h: 1.5),
    bodyMedium: sans(14, FontWeight.w400, h: 1.45),
    bodySmall: sans(12, FontWeight.w400, color: scheme.onSurfaceVariant),
    labelLarge: sans(14, FontWeight.w600),
    labelMedium: sans(13, FontWeight.w600, color: scheme.onSurfaceVariant),
    labelSmall: sans(11, FontWeight.w500, color: scheme.onSurfaceVariant),
  );
}

/// Styles for brew values (grams, clicks, times): tabular figures so digits
/// do not jump while stepping.
extension DialNumericText on TextStyle {
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

abstract final class DialTextStyles {
  /// Big value inside a value tile or the number sheet.
  static TextStyle value(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!
          .copyWith(fontFamily: _sans, fontWeight: FontWeight.w600)
          .tabular;
}
