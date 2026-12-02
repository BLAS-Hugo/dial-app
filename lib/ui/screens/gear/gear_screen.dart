import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../core/settings/settings_store.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/gear/gear_capabilities.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import 'add_gear_sheet.dart';
import 'gear_form_screen.dart';
import '../methods/methods_screen.dart';
import '../recipes/recipes_screen.dart';
import '../settings/data_actions.dart';

/// Your gear, grouped by type, then app settings.
class GearScreen extends StatelessWidget {
  const GearScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: pagePadding(context),
      children: [
        Text(l10n.navGear, style: text.displaySmall),
        const SizedBox(height: DialSpace.l),
        const _GearList(),
        const SizedBox(height: DialSpace.s),
        FilledButton.tonalIcon(
          onPressed: () => showAddGear(context),
          icon: const Icon(Icons.add),
          label: Text(l10n.addGear),
        ),
        const SizedBox(height: DialSpace.xl),
        ListTile(
          key: const ValueKey('open-recipes'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.water_drop_outlined),
          title: Text(l10n.recipesTitle),
          subtitle: Text(l10n.recipesHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openRecipes(context),
        ),
        ListTile(
          key: const ValueKey('open-methods'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.tune),
          title: Text(l10n.methodsTitle),
          subtitle: Text(l10n.methodsHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openMethods(context),
        ),
        const SizedBox(height: DialSpace.xxl),
        Text(l10n.settingsTitle, style: text.headlineSmall),
        const SizedBox(height: DialSpace.l),
        const _Settings(),
      ],
    );
  }
}

class _GearList extends StatelessWidget {
  const _GearList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = getIt<SeedCatalog>();
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    return StreamBuilder<List<GearItem>>(
      stream: getIt<GearRepository>().watchAll(),
      builder: (context, snap) {
        final items = snap.data ?? const <GearItem>[];
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: DialSpace.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.noGearTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: DialSpace.xs),
                Text(
                  l10n.noGearBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }
        final byType = <GearType, List<GearItem>>{};
        for (final g in items) {
          (byType[g.type] ??= []).add(g);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final type in GearType.values)
              if (byType[type] case final list?) ...[
                Padding(
                  padding: const EdgeInsets.only(top: DialSpace.s),
                  child: Text(
                    SeedCatalog.labelIn(
                          catalog.gearTypes,
                          type.code,
                        )?.of(locale) ??
                        type.code,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final g in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(g.name),
                    subtitle: _subtitle(context, g),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        openGearForm(context, GearDraft.fromRow(g), id: g.id),
                  ),
              ],
          ],
        );
      },
    );
  }

  Widget? _subtitle(BuildContext context, GearItem g) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final caps = GearCapabilities.decode(g.capabilitiesJson);
    final catalog = getIt<SeedCatalog>();
    final parts = <String>[
      if (g.clicksPerRotation case final c?) l10n.clicksPerRotationValue(c),
      if (CapabilityRules.hasTempControl(g.type))
        SeedCatalog.labelIn(
              catalog.tempControls,
              caps.tempControl.code,
            )?.of(locale) ??
            '',
      if (caps.builtInGrinder case final b?) l10n.builtInGrinder(b.min, b.max),
    ].where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? null : Text(parts.join(' · '));
  }
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = getIt<SettingsStore>();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        SignalBuilder(
          builder: (context) => SwitchListTile.adaptive(
            key: const ValueKey('advise-milk-drinks'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.adviseMilkDrinks),
            subtitle: Text(l10n.adviseMilkDrinksHint),
            value: settings.adviseMilkDrinks.value,
            onChanged: (v) => settings.adviseMilkDrinks.value = v,
          ),
        ),
        const SizedBox(height: DialSpace.xl),
        const DataSettings(),
      ],
    );
  }
}
