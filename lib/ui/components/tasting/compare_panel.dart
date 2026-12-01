import 'package:material_ui/material_ui.dart';

import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/tasting/tasting.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';

/// Your flavours next to the roaster's notes: what you both found, what
/// you didn't taste, and what only you noticed.
class ComparePanel extends StatelessWidget {
  const ComparePanel({
    super.key,
    required this.taxonomy,
    required this.roasterNotes,
    required this.mine,
  });

  final FlavourTaxonomy taxonomy;
  final Set<String> roasterNotes;
  final Set<String> mine;

  @override
  Widget build(BuildContext context) {
    if (roasterNotes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final c = compareFlavours(taxonomy, roasterNotes, mine);
    String names(List<String> codes) => codes
        .map((code) => taxonomy.pathOf(code)?.leaf.label.of(locale) ?? code)
        .join(', ');
    Widget line(String label, List<String> codes, IconData icon) => Padding(
      padding: const EdgeInsets.only(top: DialSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: DialSpace.s),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: codes.isEmpty ? '—' : names(codes)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return Card(
      key: const ValueKey('compare-panel'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(DialSpace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.compareTitle, style: theme.textTheme.titleSmall),
            line(l10n.compareMatched, c.matched, Icons.check),
            line(l10n.compareMissed, c.missed, Icons.remove),
            line(l10n.compareExtra, c.extra, Icons.add),
          ],
        ),
      ),
    );
  }
}
