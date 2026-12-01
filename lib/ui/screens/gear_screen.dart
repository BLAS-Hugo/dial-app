import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import '../../core/di.dart';
import '../../core/settings/settings_store.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

/// Gear and settings. Only preferences for now; gear arrives in A5.
class GearScreen extends StatelessWidget {
  const GearScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = getIt<SettingsStore>();
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(DialSpace.l),
      children: [
        Text(l10n.navGear, style: text.displaySmall),
        const SizedBox(height: DialSpace.xl),
        Text(l10n.settingsAppearance, style: text.labelMedium),
        const SizedBox(height: DialSpace.s),
        SignalBuilder(
          builder: (context) => SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
            ],
            selected: {settings.themeMode.value},
            onSelectionChanged: (s) => settings.themeMode.value = s.first,
          ),
        ),
        const SizedBox(height: DialSpace.xl),
        Text(l10n.settingsLanguage, style: text.labelMedium),
        const SizedBox(height: DialSpace.s),
        SignalBuilder(
          builder: (context) => SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: '', label: Text(l10n.languageSystem)),
              const ButtonSegment(value: 'en', label: Text('English')),
              const ButtonSegment(value: 'fr', label: Text('Français')),
            ],
            selected: {settings.locale.value?.languageCode ?? ''},
            onSelectionChanged: (s) => settings.locale.value = s.first.isEmpty
                ? null
                : Locale(s.first),
          ),
        ),
        const SizedBox(height: DialSpace.xl),
        Text(l10n.settingsTasting, style: text.labelMedium),
        SignalBuilder(
          builder: (context) => SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.guidedTasting),
            subtitle: Text(l10n.guidedTastingHint),
            value: settings.guidedTasting.value,
            onChanged: (v) => settings.guidedTasting.value = v,
          ),
        ),
      ],
    );
  }
}
