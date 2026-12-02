import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../domain/tasting/tasting.dart';
import '../repositories/cups_repository.dart';

/// Why a backup can't be restored.
enum RestoreProblem {
  /// Not a Dial backup.
  notABackup,

  /// Written by a newer Dial (higher schema version).
  tooNew,

  /// There is already data here; restore only fills an empty journal.
  notEmpty,
}

class RestoreException implements Exception {
  const RestoreException(this.problem);
  final RestoreProblem problem;

  @override
  String toString() => 'RestoreException(${problem.name})';
}

/// JSON backup and restore, and the CSV export of cups.
///
/// The backup is every row of every table as stored (soft-deleted rows
/// included, so sync history survives), keyed by table name:
///
/// ```json
/// {"format": "dial-backup", "version": 1, "schemaVersion": 3,
///  "exportedAt": "...", "tables": {"cups": [{"id": "...", ...}], ...}}
/// ```
///
/// `version` is the file format; `schemaVersion` the database schema the
/// rows follow. Restoring a backup from an older schema will go through
/// migrations once there are any; a newer one is refused.
class BackupService {
  BackupService(this.db);

  final AppDatabase db;

  static const format = 'dial-backup';
  static const formatVersion = 1;

  /// Tables that make a journal non-empty. Built-in methods, recipes and
  /// settings exist from the first launch and are replaced on restore.
  static const userTables = {
    'roasters',
    'beans',
    'bags',
    'gear',
    'venues',
    'cups',
  };

  Future<Map<String, dynamic>> export({DateTime? now}) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final t in db.allTables) {
      final rows = await db
          .customSelect('SELECT * FROM "${t.actualTableName}"')
          .get();
      tables[t.actualTableName] = [for (final r in rows) r.data];
    }
    return {
      'format': format,
      'version': formatVersion,
      'schemaVersion': db.schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  Future<String> exportJson({DateTime? now}) async =>
      const JsonEncoder.withIndent(' ').convert(await export(now: now));

  /// True when no user data exists yet.
  Future<bool> isEmpty() async {
    for (final name in userTables) {
      final row = await db
          .customSelect('SELECT COUNT(*) AS n FROM "$name"')
          .getSingle();
      if (row.read<int>('n') > 0) return false;
    }
    return true;
  }

  /// Replaces everything with the backup. Only into an empty journal.
  Future<void> restore(Map<String, dynamic> backup) async {
    if (backup['format'] != format || backup['tables'] is! Map) {
      throw const RestoreException(RestoreProblem.notABackup);
    }
    final schema = backup['schemaVersion'];
    if (schema is! int || schema > db.schemaVersion) {
      throw const RestoreException(RestoreProblem.tooNew);
    }
    if (!await isEmpty()) {
      throw const RestoreException(RestoreProblem.notEmpty);
    }
    final tables = (backup['tables'] as Map).cast<String, dynamic>();
    await db.transaction(() async {
      // Rows reference each other across tables (stock ↔ cups): check
      // foreign keys once, at commit.
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in db.allTables.toList().reversed) {
        await db.customStatement('DELETE FROM "${t.actualTableName}"');
      }
      for (final t in db.allTables) {
        final known = {for (final c in t.$columns) c.name};
        final rows = (tables[t.actualTableName] as List? ?? const [])
            .cast<Map<String, dynamic>>();
        for (final row in rows) {
          final cols = [
            for (final k in row.keys)
              if (known.contains(k)) k,
          ];
          if (cols.isEmpty) continue;
          await db.customInsert(
            'INSERT INTO "${t.actualTableName}" '
            '(${cols.map((c) => '"$c"').join(', ')}) '
            'VALUES (${List.filled(cols.length, '?').join(', ')})',
            variables: [for (final c in cols) Variable(row[c])],
            updates: {t},
          );
        }
      }
    });
  }

  Future<void> restoreJson(String json) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const RestoreException(RestoreProblem.notABackup);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const RestoreException(RestoreProblem.notABackup);
    }
    return restore(decoded);
  }

  /// Deletes every user row (cups, stock, bags, beans, roasters, gear,
  /// venues). Methods, recipes and settings stay.
  Future<void> wipe() => db.transaction(() async {
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in <TableInfo<Table, dynamic>>[
      db.cupFlavours,
      db.suggestions,
      db.stockMovements,
      db.cups,
      db.freezePeriods,
      db.bags,
      db.beanCountries,
      db.beanVarieties,
      db.beanRoasterNotes,
      db.beans,
      db.roasters,
      db.venues,
      db.gear,
    ]) {
      await db.delete(t).go();
    }
  });
}

/// Column order of the cups CSV.
const cupCsvColumns = [
  'brewed_at',
  'kind',
  'bean',
  'roaster',
  'venue',
  'method',
  'dose_g',
  'water_or_yield_g',
  'target_out_g',
  'grinder',
  'grind_setting',
  'temp_c',
  'temp_level',
  'total_time_s',
  'target_time_s',
  'drink_type',
  'milk_type',
  'milk_g',
  'grade',
  ...Tasting.attributeColumns,
  'flags',
  'flavours',
  'notes',
  'excluded',
];

/// The journal as CSV, one row per live cup, oldest first. Codes, not
/// labels, so the file reads the same in any language; flags and
/// flavours are `|`-separated.
String cupsCsv(
  List<JournalEntry> entries, {
  required List<GearItem> gear,
  required SeedCatalog catalog,
}) {
  final gearNames = {for (final g in gear) g.id: g.name};
  String cell(Object? v) {
    if (v == null) return '';
    final s = switch (v) {
      DateTime d => d.toIso8601String(),
      double d => d == d.roundToDouble() ? '${d.round()}' : '$d',
      _ => '$v',
    };
    return RegExp(r'[",\n\r]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  final rows = [...entries]
    ..sort((a, b) => a.cup.brewedAt.compareTo(b.cup.brewedAt));
  final out = StringBuffer()..writeln(cupCsvColumns.join(','));
  for (final e in rows) {
    final c = e.cup;
    final t = Tasting.fromCup(c, flavours: e.flavours);
    final values = <Object?>[
      c.brewedAt,
      c.kind.code,
      e.bean?.name,
      e.roaster?.name,
      e.venue?.name,
      e.method?.code ?? e.method?.customName,
      c.doseG,
      c.waterOrYieldG,
      c.targetOutG,
      c.grinderId == null ? null : gearNames[c.grinderId] ?? c.grinderId,
      c.grindSetting,
      c.tempC,
      c.tempLevel,
      c.totalTimeS,
      c.targetTimeS,
      c.drinkType,
      c.milkType,
      c.milkG,
      c.grade,
      for (final a in Tasting.attributeColumns) t.attributes[a],
      [
        for (final f in catalog.quickFlags)
          if (t.flags.any((x) => x.code == f.code)) f.code,
      ].join('|'),
      (t.flavours.toList()..sort()).join('|'),
      c.notes,
      c.excluded ? 1 : 0,
    ];
    out.writeln(values.map(cell).join(','));
  }
  return out.toString();
}
