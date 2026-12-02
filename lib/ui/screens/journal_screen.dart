import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/di.dart';
import '../../data/repositories/cups_repository.dart';
import '../../data/services/cup_log_service.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/adaptive.dart';
import '../../theme/dial_tokens.dart';
import '../components/cup_card.dart';
import '../components/empty_state.dart';
import 'journal/cup_detail_screen.dart';
import 'log/log_cup_sheet.dart';

/// Every logged cup, newest first. Swipe right to log the same again,
/// left to delete.
class JournalScreen extends StatelessWidget {
  const JournalScreen({
    super.key,
    required this.onLogCup,
    this.onAddBag,
    this.onImport,
  });

  final VoidCallback onLogCup;
  final VoidCallback? onAddBag;
  final VoidCallback? onImport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return StreamBuilder<List<JournalEntry>>(
      stream: getIt<CupsRepository>().watchEntries(),
      builder: (context, snap) {
        final entries = snap.data;
        if (entries == null) return const SizedBox.shrink();
        if (entries.isEmpty) {
          return EmptyState(
            title: l10n.emptyJournalTitle,
            body: l10n.emptyJournalBody,
            primaryLabel: l10n.addBag,
            onPrimary: onAddBag ?? () {},
            secondaryLabel: l10n.logCafeCup,
            onSecondary: onLogCup,
            tertiaryLabel: l10n.importBackup,
            onTertiary: onImport ?? () {},
          );
        }
        return ListView(
          padding: pagePadding(context),
          children: [
            Text(l10n.navJournal, style: theme.textTheme.displaySmall),
            const SizedBox(height: DialSpace.m),
            for (final e in entries)
              Dismissible(
                key: ValueKey('cup-${e.cup.id}'),
                background: _SwipeBackground(
                  icon: Icons.repeat,
                  label: l10n.logSameAgain,
                  colour: theme.colorScheme.primaryContainer,
                  alignment: AlignmentDirectional.centerStart,
                ),
                secondaryBackground: _SwipeBackground(
                  icon: Icons.delete_outline,
                  label: l10n.delete,
                  colour: theme.colorScheme.errorContainer,
                  alignment: AlignmentDirectional.centerEnd,
                ),
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    unawaited(logAgain(context, e));
                    return false;
                  }
                  return confirmDeleteCup(context, e.cup.id);
                },
                child: CupCard(
                  entry: e,
                  onTap: () => openCupDetail(context, e.cup.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "Log the same again": the log sheet at the brew step, same recipe.
Future<void> logAgain(BuildContext context, JournalEntry e) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final cup = await showLogCup(context, from: e.cup);
  if (cup != null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
  }
}

/// Asks, then deletes the cup (its dose goes back). True when deleted.
Future<bool> confirmDeleteCup(BuildContext context, String cupId) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(l10n.deleteCupTitle),
      content: Text(l10n.deleteCupBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('confirm-delete'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  await getIt<CupLogService>().delete(cupId);
  messenger.showSnackBar(SnackBar(content: Text(l10n.cupDeleted)));
  return true;
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.colour,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final Color colour;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: DialSpace.s),
    padding: const EdgeInsets.symmetric(horizontal: DialSpace.l),
    decoration: BoxDecoration(
      color: colour,
      borderRadius: BorderRadius.circular(DialRadius.card),
    ),
    alignment: alignment,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        const SizedBox(width: DialSpace.s),
        Text(label),
      ],
    ),
  );
}
