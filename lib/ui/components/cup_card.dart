import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/di.dart';
import '../../data/repositories/cups_repository.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';
import '../screens/log/log_cup_sheet.dart' show methodLabel;
import 'bean_rating.dart';
import 'tasting/flavour_chip.dart';

/// Title of a journal entry: the bean, else the café, else the drink.
String entryTitle(BuildContext context, JournalEntry e) {
  final locale = Localizations.localeOf(context);
  if (e.bean != null) return e.bean!.name;
  if (e.venue != null) return e.venue!.name;
  for (final d in getIt<SeedCatalog>().drinkTypes) {
    if (d.code == e.cup.drinkType) return d.label.of(locale);
  }
  return e.method == null
      ? AppLocalizations.of(context).logCup
      : methodLabel(e.method!, locale);
}

/// Roaster or café, then the method.
String entrySubtitle(BuildContext context, JournalEntry e) {
  final locale = Localizations.localeOf(context);
  final venueIsTitle = e.bean == null && e.venue != null;
  return [
    e.roaster?.name,
    if (!venueIsTitle) e.venue?.name,
    if (e.method != null) methodLabel(e.method!, locale),
  ].nonNulls.join(' · ');
}

String entryDate(BuildContext context, DateTime at) {
  final tag = Localizations.localeOf(context).toLanguageTag();
  return '${DateFormat.MMMd(tag).format(at)}, ${DateFormat.Hm(tag).format(at)}';
}

/// One cup in the journal: what, where, when, rating, flags and flavours.
class CupCard extends StatelessWidget {
  const CupCard({super.key, required this.entry, this.onTap});

  final JournalEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final catalog = getIt<SeedCatalog>();
    final cup = entry.cup;
    final flags = CupFlag.decode(cup.flags);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: DialSpace.s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DialSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entryTitle(context, entry),
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(entryDate(context, cup.brewedAt), style: muted),
                ],
              ),
              const SizedBox(height: DialSpace.xs),
              Text(entrySubtitle(context, entry), style: muted),
              if (cup.grade != null ||
                  flags.isNotEmpty ||
                  entry.flavours.isNotEmpty ||
                  cup.excluded) ...[
                const SizedBox(height: DialSpace.s),
                Wrap(
                  spacing: DialSpace.s,
                  runSpacing: DialSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (cup.grade != null) BeanRating(value: cup.grade!),
                    for (final f in catalog.quickFlags)
                      if (flags.any((x) => x.code == f.code))
                        Text(
                          f.label.of(locale),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: DialTokens.of(context).flag,
                          ),
                        ),
                    for (final code in entry.flavours)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 4,
                            backgroundColor: flavourColour(
                              context,
                              catalog.flavours,
                              code,
                            ),
                          ),
                          const SizedBox(width: DialSpace.xs),
                          Text(
                            catalog.flavours
                                    .pathOf(code)
                                    ?.leaf
                                    .label
                                    .of(locale) ??
                                code,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    if (cup.excluded)
                      Text(
                        l10n.excludedBadge,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.outline,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
