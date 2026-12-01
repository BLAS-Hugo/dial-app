import 'package:material_ui/material_ui.dart';
import 'package:signals/signals.dart';

/// App-wide preferences. In memory for now; persisted to drift once the
/// settings table lands.
class SettingsStore {
  /// Follows the system by default, user can force light or dark.
  final themeMode = signal(
    ThemeMode.system,
    options: const SignalOptions(name: 'themeMode'),
  );

  /// null follows the device language (FR or EN).
  final locale = signal<Locale?>(
    null,
    options: const SignalOptions(name: 'locale'),
  );

  /// Full 8-attribute tasting instead of the quick rating + flags.
  final guidedTasting = signal(
    false,
    options: const SignalOptions(name: 'guidedTasting'),
  );

  void dispose() {
    themeMode.dispose();
    locale.dispose();
    guidedTasting.dispose();
  }
}
