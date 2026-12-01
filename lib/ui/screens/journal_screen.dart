import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../components/empty_state.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key, required this.onLogCup});

  final VoidCallback onLogCup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyState(
      title: l10n.emptyJournalTitle,
      body: l10n.emptyJournalBody,
      primaryLabel: l10n.addBag,
      onPrimary: () {},
      secondaryLabel: l10n.logCafeCup,
      onSecondary: onLogCup,
      tertiaryLabel: l10n.importBackup,
      onTertiary: () {},
    );
  }
}
