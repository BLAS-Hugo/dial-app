import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/gear/gear_capabilities.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import 'gear_form_screen.dart';

/// Preset list grouped by type, plus "Start from scratch" per type.
/// Picking one opens the prefilled form.
Future<void> showAddGear(BuildContext context) async {
  final draft = await showDialSheet<GearDraft>(
    context,
    builder: (context) => const AddGearSheet(),
  );
  if (draft != null && context.mounted) await openGearForm(context, draft);
}

class AddGearSheet extends StatelessWidget {
  const AddGearSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = getIt<SeedCatalog>();
    final locale = Localizations.localeOf(context);
    final french = locale.languageCode == 'fr';
    final theme = Theme.of(context);
    const converter = CodeConverter(GearType.values);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          DialSpace.l,
          0,
          DialSpace.l,
          DialSpace.xl,
        ),
        children: [
          Text(l10n.addGear, style: theme.textTheme.headlineSmall),
          const SizedBox(height: DialSpace.s),
          for (final type in catalog.gearTypes) ...[
            Padding(
              padding: const EdgeInsets.only(top: DialSpace.l),
              child: Text(
                type.label.of(locale),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final p in catalog.gearPresets.where(
              (p) => p.type == type.code,
            ))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.name.of(locale)),
                trailing: const Icon(Icons.add),
                onTap: () =>
                    Navigator.of(context)
                        .pop(GearDraft.fromPreset(p, french: french)),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.blankGear),
              onTap: () =>
                  Navigator.of(context)
                      .pop(GearDraft.blank(converter.fromSql(type.code))),
            ),
          ],
        ],
      ),
    );
  }
}
