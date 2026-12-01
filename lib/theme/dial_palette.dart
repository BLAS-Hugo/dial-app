import 'package:material_ui/material_ui.dart';

/// Raw brand colours. Widgets never read these directly: use
/// `Theme.of(context).colorScheme` or `DialTokens.of(context)`.
abstract final class DialPalette {
  // Light: cream paper, espresso ink, terracotta.
  static const cream = Color(0xFFF5EDE1);
  static const paper = Color(0xFFFFF9F1);
  static const espresso = Color(0xFF2A1A12);
  static const terracotta = Color(0xFFB0452A);
  static const crema = Color(0xFFB57A12);
  static const sage = Color(0xFF4F6E4B);

  // Dark: roasted bean, warm ember.
  static const roasted = Color(0xFF17110D);
  static const ember = Color(0xFFE5825D);
  static const cremaNight = Color(0xFFE3B04B);
  static const sageNight = Color(0xFF94B68F);
}

/// Hand-written schemes. `ColorScheme.fromSeed` desaturates terracotta into
/// salmon, so every role is set explicitly.
const lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: DialPalette.terracotta,
  onPrimary: Color(0xFFFFF7EE),
  primaryContainer: Color(0xFFF6D9CC),
  onPrimaryContainer: Color(0xFF4A1A0C),
  secondary: DialPalette.sage,
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFDDE8D6),
  onSecondaryContainer: Color(0xFF1C2B1A),
  tertiary: DialPalette.crema,
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFF5E1B8),
  onTertiaryContainer: Color(0xFF3D2800),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: DialPalette.cream,
  onSurface: DialPalette.espresso,
  onSurfaceVariant: Color(0xFF6B5647),
  surfaceDim: Color(0xFFE6DACA),
  surfaceBright: Color(0xFFFFFBF6),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: DialPalette.paper,
  surfaceContainer: Color(0xFFF2E8DA),
  surfaceContainerHigh: Color(0xFFEFE3D2),
  surfaceContainerHighest: Color(0xFFE9DCC9),
  outline: Color(0xFF9C8574),
  outlineVariant: Color(0xFFE2D3BF),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF3A2B22),
  onInverseSurface: Color(0xFFF5EDE1),
  inversePrimary: DialPalette.ember,
  surfaceTint: Colors.transparent,
);

const darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: DialPalette.ember,
  onPrimary: Color(0xFF1E120C),
  primaryContainer: Color(0xFF4A2619),
  onPrimaryContainer: Color(0xFFFFD9CB),
  secondary: DialPalette.sageNight,
  onSecondary: Color(0xFF10200E),
  secondaryContainer: Color(0xFF24321F),
  onSecondaryContainer: Color(0xFFDDE8D6),
  tertiary: DialPalette.cremaNight,
  onTertiary: Color(0xFF2A1C00),
  tertiaryContainer: Color(0xFF4A3505),
  onTertiaryContainer: Color(0xFFF5E1B8),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: DialPalette.roasted,
  onSurface: Color(0xFFF3E7D8),
  onSurfaceVariant: Color(0xFFB9A593),
  surfaceDim: Color(0xFF120D0A),
  surfaceBright: Color(0xFF3A2D24),
  surfaceContainerLowest: Color(0xFF120D0A),
  surfaceContainerLow: Color(0xFF221913),
  surfaceContainer: Color(0xFF281E18),
  surfaceContainerHigh: Color(0xFF2D221B),
  surfaceContainerHighest: Color(0xFF382B22),
  outline: Color(0xFF7D6A5C),
  outlineVariant: Color(0xFF3A2D24),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFF3E7D8),
  onInverseSurface: Color(0xFF2A1A12),
  inversePrimary: DialPalette.terracotta,
  surfaceTint: Colors.transparent,
);
