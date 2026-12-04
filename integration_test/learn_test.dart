import 'dart:convert';

import 'package:dial/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/core/links.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/stat_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/fixtures/insights_journal.dart';
import '../test/fixtures/prior_beans.dart';
import 'support.dart';

/// Phase C flows (learn) on a real device, with the on-device database
/// restored after each test.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  useDeviceDatabaseSnapshot();

  /// Only the fixture journal on the device, so the numbers are exact.
  Future<void> freshJournal() async {
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    await seedInsightsJournal();
  }

  testWidgets('Insights after a seeded journal match the hand count', (
    tester,
  ) async {
    await freshJournal();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    await waitFor(tester, find.byKey(const ValueKey('stat-cups')));

    String stat(String key) =>
        tester.widget<StatTile>(find.byKey(ValueKey('stat-$key'))).value;
    expect(stat('cups'), '6');
    expect(stat('grams'), '81 g');
    expect(stat('beans'), '2');
    expect(stat('grade'), '4.08');

    final list = find
        .descendant(
          of: find.byKey(const ValueKey('insights')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Belleville'),
      150,
      scrollable: list,
    );
    expect(find.text('3 cups'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Kenya · V60'),
      150,
      scrollable: list,
    );
  });

  testWidgets('a new bag of a similar bean starts from the right recipe', (
    tester,
  ) async {
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    final seed = await seedPriorBeans();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    final v60 = find.byKey(const ValueKey('method-v60'));
    await waitFor(tester, v60);
    await tester.tap(v60);
    await tester.pumpAndSettle();
    final chip = find.byKey(const ValueKey('start-similar'));
    await waitFor(tester, chip);
    expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
    expect(
      find.text('New bag: starts from what worked for Kenya'),
      findsOneWidget,
    );

    // Recipe, pour steps, result, then save.
    for (final key in ['log-next', 'log-next', 'log-next', 'log-save']) {
      final f = find.byKey(ValueKey(key));
      await waitFor(tester, f);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);

    final cup = (await getIt<CupsRepository>().all()).singleWhere(
      (c) => c.bagId == seed.newBag.id,
    );
    expect(cup.startKind, StartKind.similar);
    expect(cup.doseG, 15.4);
    expect(cup.waterOrYieldG, 252);
  });

  testWidgets('add a yes/no to the V60, log a cup with it', (tester) async {
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    await seedPriorBeans();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> tapKey(String key) async {
      final f = find.byKey(ValueKey(key));
      await waitFor(tester, f);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Scrolls the log sheet's lazy list to [f].
    Future<void> reveal(Finder f) async {
      final sheet = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      );
      await waitFor(tester, sheet);
      await tester.scrollUntilVisible(f, 150, scrollable: sheet.first);
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Gear').last);
    await tester.pumpAndSettle();
    await tapKey('open-methods');
    await tapKey('method-v60');
    await tapKey('add-field');
    await tester.enterText(
      find.byKey(const ValueKey('field-label')),
      'Rinsed paper',
    );
    await tapKey('field-type-yesNo');
    await tapKey('field-save');
    await tapKey('method-save');
    await waitFor(tester, find.text('1 field of yours'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey('method-v60');
    final more = find.textContaining('More');
    await reveal(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    final rinsed = find.descendant(
      of: find.byKey(const ValueKey('field-my_rinsed_paper')),
      matching: find.byType(Switch),
    );
    await reveal(rinsed);
    await tester.tap(rinsed);
    await tester.pumpAndSettle();
    // Recipe, pour steps, result, then save.
    for (final key in ['log-next', 'log-next', 'log-next', 'log-save']) {
      final f = find.byKey(ValueKey(key));
      await reveal(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);

    final cup = (await getIt<CupsRepository>().all()).singleWhere(
      (c) => c.valuesJson?.contains('my_rinsed_paper') ?? false,
    );
    expect(jsonDecode(cup.valuesJson!), containsPair('my_rinsed_paper', true));
  });

  testWidgets('the app icon quick action opens the sheet on its bag', (
    tester,
  ) async {
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    final seed = await seedPriorBeans();
    final kenya = (await getIt<BagsRepository>().byBean(seed.kenya.id)).first;
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await waitFor(tester, find.byTooltip('Log a cup'));

    // What the quick_actions plugin sends when the OS launches the app
    // from the action: the same message, sent from the native side.
    final platform = defaultTargetPlatform == TargetPlatform.iOS
        ? 'ios.IOSQuickActionsFlutterApi'
        : 'android.AndroidQuickActionsFlutterApi';
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'dev.flutter.pigeon.quick_actions_$platform.launchAction',
      const StandardMessageCodec().encodeMessage(<Object?>[
        LogLink(kenya.id).shortcut,
      ]),
      (_) {},
    );
    await tester.pumpAndSettle();
    await waitFor(tester, find.text('Step 2 of 5'));
    // On the Belleville Kenya bag and its V60, from its last cup: 16 g to
    // 256 g (the newest bag would start from 15.4 g, see above).
    expect(find.text('V60'), findsWidgets);
    expect(find.text('16.0'), findsOneWidget);
    expect(find.text('256'), findsOneWidget);
  });
}
