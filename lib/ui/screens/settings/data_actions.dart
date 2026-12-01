import 'dart:convert';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../../core/settings/settings_store.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/cups_repository.dart';
import '../../../data/services/backup_service.dart';
import '../../../data/services/file_gateway.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';

String _stamp(DateTime now) => DateFormat('yyyyMMdd-HHmm').format(now);

/// Shares a full JSON backup.
Future<void> shareBackup(BuildContext context, {DateTime? now}) async {
  final at = now ?? DateTime.now();
  final json = await getIt<BackupService>().exportJson(now: at);
  await getIt<FileGateway>().share(
    'dial-backup-${_stamp(at)}.json',
    json,
    mime: 'application/json',
  );
}

/// Shares the cups as CSV.
Future<void> shareCupsCsv(BuildContext context, {DateTime? now}) async {
  final at = now ?? DateTime.now();
  final entries = await getIt<CupsRepository>().watchEntries().first;
  final csv = cupsCsv(
    entries,
    gear: await getIt<GearRepository>().all(),
    catalog: getIt<SeedCatalog>(),
  );
  await getIt<FileGateway>().share(
    'dial-cups-${_stamp(at)}.csv',
    csv,
    mime: 'text/csv',
  );
}

/// Picks a backup, confirms, restores into the empty journal.
Future<void> restoreBackup(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));

  final backups = getIt<BackupService>();
  if (!await backups.isEmpty()) {
    say(l10n.restoreNotEmpty);
    return;
  }
  final json = await getIt<FileGateway>().pickJson();
  if (json == null || !context.mounted) return;

  Map<String, dynamic>? decoded;
  try {
    final d = jsonDecode(json);
    if (d is Map<String, dynamic>) decoded = d;
  } on FormatException {
    decoded = null;
  }
  final tables = decoded?['tables'];
  if (decoded == null || tables is! Map) {
    say(l10n.restoreNotABackup);
    return;
  }
  // Soft-deleted rows travel in the file but are not part of the journal.
  int count(String table) => [
    for (final row in (tables[table] as List?) ?? const [])
      if (row is Map && row['deleted_at'] == null) row,
  ].length;

  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(l10n.restoreTitle),
      content: Text(
        l10n.restoreBody(count('cups'), count('beans'), count('gear')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey('confirm-restore'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.restore),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await backups.restore(decoded);
    await getIt<SettingsStore>().load();
    say(l10n.restoreDone);
  } on RestoreException catch (e) {
    say(switch (e.problem) {
      RestoreProblem.notABackup => l10n.restoreNotABackup,
      RestoreProblem.tooNew => l10n.restoreTooNew,
      RestoreProblem.notEmpty => l10n.restoreNotEmpty,
    });
  }
}

/// The "Data" block of Settings.
class DataSettings extends StatelessWidget {
  const DataSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.settingsData, style: text.labelMedium),
        ListTile(
          key: const ValueKey('backup-json'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.save_alt),
          title: Text(l10n.backupNow),
          subtitle: Text(l10n.backupNowHint),
          onTap: () => shareBackup(context),
        ),
        ListTile(
          key: const ValueKey('export-csv'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.table_chart_outlined),
          title: Text(l10n.exportCsv),
          subtitle: Text(l10n.exportCsvHint),
          onTap: () => shareCupsCsv(context),
        ),
        ListTile(
          key: const ValueKey('restore-json'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.settings_backup_restore),
          title: Text(l10n.restoreBackup),
          subtitle: Text(l10n.restoreBackupHint),
          onTap: () => restoreBackup(context),
        ),
      ],
    );
  }
}
