import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

/// A K6, a bag, a frozen-then-thawed bag, a tasted V60 cup, a café cup
/// and a deleted cup.
Future<String> seedJournal() async {
  final catalog = getIt<SeedCatalog>();
  await getIt<SeedImporter>().run(catalog);
  final k6 = await getIt<GearRepository>().insert(
    GearDraft.fromPreset(
      catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
      french: false,
    ).toCompanion(),
  );
  final r = await getIt<RoastersRepository>().create(name: 'Belleville');
  final bean = await getIt<BeansRepository>().insert(
    BeansCompanion.insert(roasterId: r.id, name: 'Kenya, "AA"'),
  );
  await getIt<BeansRepository>().setTags(
    bean.id,
    countries: {'KE'},
    roasterNotes: {'blackcurrant'},
  );
  final bags = getIt<BagsRepository>();
  final bag = await bags.create(
    beanId: bean.id,
    roastDate: DateTime(2026, 11, 20),
    initialWeightG: 250,
  );
  final frozen = await bags.create(
    beanId: bean.id,
    roastDate: DateTime(2026, 11, 20),
    initialWeightG: 250,
  );
  await bags.freeze(frozen.id, at: DateTime(2026, 11, 22));
  await bags.thaw(frozen.id, at: DateTime(2026, 11, 29));
  final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
  final vars = parseVariables(jsonDecode(v60.variablesJson) as List);
  final log = getIt<CupLogService>();
  await log.log(
    CupDraft(
      kind: CupKind.home,
      bagId: bag.id,
      methodId: v60.id,
      brewedAt: DateTime(2026, 12, 1, 8, 30),
      variables: vars,
      values: {
        'dose_g': 15.0,
        'water_g': 250.0,
        'grinder': k6.id,
        'grind_setting': 100,
        'total_time_s': 195,
        'bloom_time_s': 40,
      },
      tasting: const Tasting(
        grade: 4.25,
        flags: {CupFlag.sour, CupFlag.light},
        flavours: {'blackcurrant', 'cocoa'},
        notes: 'Juicy, then dry',
      ).withAttribute('acidity', 4.5),
    ),
  );
  final gone = await log.log(
    CupDraft(
      kind: CupKind.home,
      bagId: bag.id,
      methodId: v60.id,
      brewedAt: DateTime(2026, 12, 1, 9),
      variables: vars,
      values: const {'dose_g': 15.0},
    ),
  );
  await log.delete(gone.id);
  final cafe = (await getIt<MethodsRepository>().byCode('cafe'))!;
  final venue = await getIt<VenuesRepository>().findOrCreate('Ten Belles');
  await log.log(
    CupDraft(
      kind: CupKind.cafe,
      venueId: venue.id,
      methodId: cafe.id,
      brewedAt: DateTime(2026, 12, 2, 15),
      variables: parseVariables(jsonDecode(cafe.variablesJson) as List),
      values: const {'drink_type': 'flat_white', 'milk_type': 'oat'},
    ),
  );
  await getIt<SettingsRepository>().set('theme', 'dark');
  return bag.id;
}

Map<String, dynamic> tablesOf(Map<String, dynamic> backup) =>
    backup['tables'] as Map<String, dynamic>;

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  test('export → restore on a fresh install reproduces everything', () async {
    final bagId = await seedJournal();
    final backup = await getIt<BackupService>().export(
      now: DateTime.utc(2026, 12, 3),
    );
    expect(backup['format'], 'dial-backup');
    expect(backup['version'], 1);
    expect(backup['schemaVersion'], 3);
    expect(backup['exportedAt'], '2026-12-03T00:00:00.000Z');
    final json = jsonEncode(backup);

    // A new phone: fresh database, seeded with its own method ids.
    await getIt.reset();
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    final restorer = getIt<BackupService>();
    expect(await restorer.isEmpty(), isTrue);
    await restorer.restoreJson(json);

    final again = await restorer.export(now: DateTime.utc(2026, 12, 3));
    expect(tablesOf(again), tablesOf(backup));
    expect(await getIt<StockRepository>().remainingG(bagId), 235);
    final journal = await getIt<CupsRepository>().watchEntries().first;
    expect(journal, hasLength(2), reason: 'the deleted cup stays deleted');
    final home = journal.firstWhere((e) => e.cup.kind == CupKind.home);
    expect(home.flavours, {'blackcurrant', 'cocoa'});
    expect(home.method!.code, 'v60');
    expect(home.cup.acidity, 4.5);
    expect(await getIt<SettingsRepository>().get('theme'), 'dark');
    expect(await getIt<GearRepository>().all(), hasLength(1));
  });

  test(
    'restore refuses non-empty journals, other files, newer schemas',
    () async {
      await seedJournal();
      final backups = getIt<BackupService>();
      final backup = await backups.export();
      expect(
        () => backups.restore(backup),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.problem,
            'problem',
            RestoreProblem.notEmpty,
          ),
        ),
      );
      await backups.wipe();
      expect(await backups.isEmpty(), isTrue);
      expect(
        await getIt<MethodsRepository>().byCode('v60'),
        isNotNull,
        reason: 'wipe keeps the built-ins',
      );
      for (final (input, problem) in [
        ('not json', RestoreProblem.notABackup),
        ('[1, 2]', RestoreProblem.notABackup),
        ('{"format": "other", "tables": {}}', RestoreProblem.notABackup),
        (
          '{"format": "dial-backup", "schemaVersion": 99, "tables": {}}',
          RestoreProblem.tooNew,
        ),
      ]) {
        await expectLater(
          backups.restoreJson(input),
          throwsA(
            isA<RestoreException>().having((e) => e.problem, 'p', problem),
          ),
          reason: input,
        );
      }
      await backups.restore(backup);
      expect(await getIt<CupsRepository>().all(), hasLength(2));
    },
  );

  test('CSV: header, codes, escaping, oldest first', () async {
    await seedJournal();
    final csv = cupsCsv(
      await getIt<CupsRepository>().watchEntries().first,
      gear: await getIt<GearRepository>().all(),
      catalog: getIt<SeedCatalog>(),
    );
    final lines = const LineSplitter().convert(csv);
    expect(lines.first.split(','), cupCsvColumns);
    expect(cupCsvColumns, containsAll(['grade', 'flags', 'flavours']));
    expect(lines, hasLength(3));
    final home = lines[1];
    expect(home, startsWith('2026-12-01T08:30:00.000,home,"Kenya, ""AA""",'));
    expect(home, contains(',v60,15,250,,KINGrinder K6,100,'));
    // Filter: no target yield; the time was on target.
    expect(home, contains(',195,195,'));
    expect(home, contains(',4.25,'));
    expect(home, contains(',sour|light,blackcurrant|cocoa,'));
    expect(home, endsWith('"Juicy, then dry",0'));
    expect(lines[2], contains(',cafe,,,Ten Belles,cafe,'));
    expect(lines[2], contains('flat_white,oat'));
  });
}
