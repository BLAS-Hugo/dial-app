import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:dial/data/services/file_gateway.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/method_form.dart';
import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:dial/ui/components/cup_card.dart';
import 'package:dial/ui/components/method_form/method_form_view.dart';
import 'package:dial/ui/components/shelf_bag_tile.dart';
import 'package:dial/ui/screens/log/log_cup_sheet.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// End-to-end flows on a real device or emulator, with the real on-device
/// drift database (native sqlite) and real platform plugins.
///
/// Run locally with `flutter test integration_test` (pick a device with -d).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  useDeviceDatabaseSnapshot();

  testWidgets('boots with the on-device database', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
    // Forces drift to open the native sqlite file on the device.
    final version = await getIt<AppDatabase>()
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), 3);
  });

  testWidgets('first launch seeds methods and recipes, once', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    final db = getIt<AppDatabase>();
    final catalog = getIt<SeedCatalog>();
    Future<int> builtIns() async => (await (db.select(
      db.methodDefinitions,
    )..where((t) => t.code.isNotNull())).get()).length;
    Future<int> templates() async => (await (db.select(
      db.recipes,
    )..where((t) => t.code.isNotNull())).get()).length;

    expect(await builtIns(), catalog.methods.length);
    expect(await templates(), catalog.recipes.length);

    // A relaunch with the same seed writes nothing.
    expect(await getIt<SeedImporter>().run(catalog), isFalse);
    expect(await builtIns(), catalog.methods.length);
    expect(await templates(), catalog.recipes.length);
  });

  testWidgets('settings survive an app restart', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guided tasting'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guided tasting'));
    await tester.pumpAndSettle();
    await getIt<SettingsStore>().flushed;

    // Restart: drop every service, close the database, start again.
    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await bootstrap();
    expect(getIt<SettingsStore>().guidedTasting.value, isTrue);

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Guided tasting'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // Gear has several switches: read the guided tasting one.
    final tile = tester.widget<SwitchListTile>(
      find.ancestor(
        of: find.text('Guided tasting'),
        matching: find.byType(SwitchListTile),
      ),
    );
    expect(tile.value, isTrue);

    // Leave the device as it was.
    getIt<SettingsStore>().guidedTasting.value = false;
    await getIt<SettingsStore>().flushed;
  });

  testWidgets('add the K6 and a basic kettle; both survive a restart', (
    tester,
  ) async {
    Future<void> openGear() async {
      await tester.pumpWidget(const DialApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gear'));
      await tester.pumpAndSettle();
    }

    Future<void> addPreset(String name) async {
      await tester.tap(find.text('Add gear'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      // Settle the fling, then bring the whole row in: the list now ends
      // above the navigation bar, so a row at the very edge can be clipped.
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      // Saved once the form closes; restarting before would cut the write.
      await waitFor(tester, find.text('Save'), gone: true);
    }

    await openGear();
    await addPreset('KINGrinder K6');
    await addPreset('Basic kettle');

    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await bootstrap();
    getIt<SettingsStore>().locale.value = const Locale('en');
    await openGear();
    expect(find.text('KINGrinder K6'), findsOneWidget);
    expect(find.text('60 clicks per rotation'), findsOneWidget);
    expect(find.text('Basic kettle'), findsOneWidget);

    // Leave the device database as it was.
    final db = getIt<AppDatabase>();
    await (db.delete(
      db.gear,
    )..where((t) => t.presetCode.isIn(['kingrinder_k6', 'basic_kettle']))).go();
  });

  testWidgets('create a roaster and a bean; both survive a restart', (
    tester,
  ) async {
    Future<void> openBeans() async {
      await tester.pumpWidget(const DialApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beans').last);
      await tester.pumpAndSettle();
    }

    await openBeans();
    await tester.tap(
      find.byTooltip('Add a bean').evaluate().isEmpty
          ? find.text('Add a bean')
          : find.byTooltip('Add a bean'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bean-roaster')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Integration Roasters',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add “Integration Roasters”'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('bean-name')),
      'Integration Kenya',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    // Saved once the form closes (its name field also reads "Integration
    // Kenya"); restarting before would cut the transaction.
    await waitFor(tester, find.byKey(const ValueKey('bean-name')), gone: true);
    expect(find.text('Integration Kenya'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await bootstrap();
    getIt<SettingsStore>().locale.value = const Locale('en');
    await openBeans();
    expect(find.text('Integration Kenya'), findsOneWidget);
    expect(find.textContaining('Integration Roasters'), findsOneWidget);

    // Leave the device database as it was.
    final db = getIt<AppDatabase>();
    await db.transaction(() async {
      final roaster = await (db.select(
        db.roasters,
      )..where((t) => t.name.equals('Integration Roasters'))).getSingle();
      await (db.delete(
        db.beans,
      )..where((t) => t.roasterId.equals(roaster.id))).go();
      await (db.delete(
        db.roasters,
      )..where((t) => t.id.equals(roaster.id))).go();
    });
  });

  testWidgets('add a bag, weigh it, see the stock update', (tester) async {
    final r = await getIt<RoastersRepository>().create(name: 'Stock Roasters');
    await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Stock Kenya'),
    );
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beans').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stock Kenya'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add a bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    // Real I/O: home and the quick actions now also re-read on a new bag.
    await waitFor(tester, find.text('250 g left of 250 g'));

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weigh bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-number-value')));
    await tester.pumpAndSettle();
    for (final k in ['2', '3', '8']) {
      await tester.tap(find.byKey(ValueKey('numpad-$k')));
      await tester.pump();
    }
    await tester.tap(find.text('Done'));
    // Real I/O: the weighing is written, then the bag re-read; pumpAndSettle
    // does not wait for either, so the old stock can still be on screen.
    await waitFor(tester, find.text('238 g left of 250 g'));
    expect(find.text('238 g left of 250 g'), findsOneWidget);

    // Leave the device database as it was.
    final db = getIt<AppDatabase>();
    await db.transaction(() async {
      final bean = await (db.select(
        db.beans,
      )..where((t) => t.roasterId.equals(r.id))).getSingle();
      final bags = await (db.select(
        db.bags,
      )..where((t) => t.beanId.equals(bean.id))).get();
      for (final b in bags) {
        await (db.delete(
          db.stockMovements,
        )..where((t) => t.bagId.equals(b.id))).go();
      }
      await (db.delete(db.bags)..where((t) => t.beanId.equals(bean.id))).go();
      await (db.delete(db.beans)..where((t) => t.id.equals(bean.id))).go();
      await (db.delete(db.roasters)..where((t) => t.id.equals(r.id))).go();
    });
  });

  testWidgets('method forms render from the seeded definitions and gear', (
    tester,
  ) async {
    final catalog = getIt<SeedCatalog>();
    final gearRepo = getIt<GearRepository>();
    GearPreset preset(String code) =>
        catalog.gearPresets.firstWhere((p) => p.code == code);
    final k6 = await gearRepo.insert(
      GearDraft.fromPreset(
        preset('kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    await gearRepo.insert(
      GearDraft.fromPreset(preset('basic_kettle'), french: false).toCompanion(),
    );
    final methods = getIt<MethodsRepository>();
    final gear = await gearRepo.all();

    Future<void> show(String code, Map<String, Object?> extra) async {
      final form = MethodForm.fromDefinition(
        (await methods.byCode(code))!,
        catalog: catalog,
        gear: gear,
      );
      var values = {...form.defaults(), ...extra};
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          theme: DialTheme.light,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: MethodFormView(
                  form: form,
                  values: values,
                  onChanged: (k, v) =>
                      setState(() => values = {...values, k: v}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show('v60', {'grinder': k6.id, 'grind_setting': 100});
    expect(find.text('Ratio 1:16.7'), findsOneWidget);
    expect(find.text('1.40'), findsOneWidget);
    // The basic kettle has no temperature control.
    expect(find.text('Water temperature'), findsNothing);

    await show('espresso', {});
    expect(find.text('Yield'), findsOneWidget);
    expect(find.text('Ratio 1:2.0'), findsOneWidget);

    await (getIt<AppDatabase>().delete(
      getIt<AppDatabase>().gear,
    )..where((t) => t.presetCode.isIn(['kingrinder_k6', 'basic_kettle']))).go();
  });

  testWidgets('domain data persists in the on-device database', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    final roasters = getIt<RoastersRepository>();
    final roaster = await roasters.create(name: 'Integration roaster');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Integration bean'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final stock = getIt<StockRepository>();
    await stock.record(bagId: bag.id, deltaG: -15, reason: StockReason.cup);
    expect(await stock.remainingG(bag.id), 235);

    // Clean up: the device database outlives the test run.
    final db = getIt<AppDatabase>();
    await db.transaction(() async {
      await (db.delete(
        db.stockMovements,
      )..where((t) => t.bagId.equals(bag.id))).go();
      await (db.delete(db.bags)..where((t) => t.id.equals(bag.id))).go();
      await (db.delete(db.beans)..where((t) => t.id.equals(bean.id))).go();
      await (db.delete(
        db.roasters,
      )..where((t) => t.id.equals(roaster.id))).go();
    });
  });

  testWidgets('log a V60 cup and a café cup end to end', (tester) async {
    final catalog = getIt<SeedCatalog>();
    final k6Preset = catalog.gearPresets.firstWhere(
      (p) => p.code == 'kingrinder_k6',
    );
    final k6 = await getIt<GearRepository>().insert(
      GearDraft.fromPreset(k6Preset, french: false).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(
      name: 'Integration roaster',
    );
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Integration bean'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    // V60: log button, method chip, save.
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    // In the sheet: home behind it lists the same bag before any cup.
    expect(
      find.descendant(
        of: find.byType(LogCupSheet),
        matching: find.text('Integration bean'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('method-v60')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await passResult(tester);
    await waitFor(tester, find.byKey(const ValueKey('log-save')));
    await tester.tap(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.text('Cup logged'));
    expect(await getIt<StockRepository>().remainingG(bag.id), 235);

    // Café: venue and drink, no stock change.
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('method-cafe')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('log-venue')),
      'Integration café',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Drink'));
    await tester.tap(find.text('Drink'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'flat');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flat white'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await passResult(tester);
    await waitFor(tester, find.byKey(const ValueKey('log-save')));
    await tester.tap(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);
    expect(await getIt<StockRepository>().remainingG(bag.id), 235);

    final db = getIt<AppDatabase>();
    final cups =
        await (db.select(db.cups)..where(
              (t) => t.bagId.equals(bag.id) | t.kind.equalsValue(CupKind.cafe),
            ))
            .get();
    final home = cups.singleWhere((c) => c.kind == CupKind.home);
    expect(home.grinderId, k6.id);
    expect(home.doseG, 15);
    final cafe = cups.singleWhere((c) => c.kind == CupKind.cafe);
    expect(cafe.drinkType, 'flat_white');

    // Leave the device database as it was.
    await db.transaction(() async {
      final ids = [for (final c in cups) c.id];
      await (db.delete(
        db.stockMovements,
      )..where((t) => t.bagId.equals(bag.id))).go();
      await (db.delete(db.cups)..where((t) => t.id.isIn(ids))).go();
      await (db.delete(
        db.venues,
      )..where((t) => t.name.equals('Integration café'))).go();
      await (db.delete(db.bags)..where((t) => t.id.equals(bag.id))).go();
      await (db.delete(db.beans)..where((t) => t.id.equals(bean.id))).go();
      await (db.delete(
        db.roasters,
      )..where((t) => t.id.equals(roaster.id))).go();
      await (db.delete(db.gear)..where((t) => t.id.equals(k6.id))).go();
    });
  });

  testWidgets('taste a cup: flags and 3 flavours survive a restart', (
    tester,
  ) async {
    final catalog = getIt<SeedCatalog>();
    final k6 = await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(
      name: 'Integration roaster',
    );
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Integration bean'),
    );
    await getIt<BeansRepository>().setTags(bean.id, roasterNotes: {'jasmine'});
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );

    /// The sheet's list is lazy: scroll until [f] is built, then centre it.
    Future<void> tapIn(Finder f) async {
      if (f.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          f,
          150,
          scrollable: find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tapIn(find.byTooltip('Log a cup'));
    await tapIn(find.byKey(const ValueKey('method-v60')));
    await tapIn(find.byKey(const ValueKey('log-next')));
    await passResult(tester);
    await waitFor(tester, find.byKey(const ValueKey('log-save')));
    await tapIn(find.byKey(const ValueKey('flag-sour')));
    await tapIn(find.byKey(const ValueKey('flag-light')));
    await tapIn(find.text('Jasmine'));
    await tapIn(find.byKey(const ValueKey('flavour-nav-fruity')));
    await tapIn(find.byKey(const ValueKey('flavour-nav-berry')));
    await tapIn(find.byKey(const ValueKey('flavour-blueberry')));
    await tapIn(find.byKey(const ValueKey('flavour-nav-nutty_cocoa')));
    await tapIn(find.byKey(const ValueKey('flavour-nutty_cocoa')));
    await tapIn(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.text('Cup logged'));

    // Restart, then read the cup back.
    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await bootstrap();
    final cup = (await getIt<CupsRepository>().byBag(bag.id)).single;
    expect(CupFlag.decode(cup.flags), {CupFlag.sour, CupFlag.light});
    expect(await getIt<CupsRepository>().flavours(cup.id), {
      'jasmine',
      'blueberry',
      'nutty_cocoa',
    });
    expect(cup.grade, isNull);

    final db = getIt<AppDatabase>();
    await db.transaction(() async {
      await (db.delete(
        db.stockMovements,
      )..where((t) => t.bagId.equals(bag.id))).go();
      await (db.delete(db.cups)..where((t) => t.id.equals(cup.id))).go();
      await (db.delete(db.bags)..where((t) => t.id.equals(bag.id))).go();
      await (db.delete(
        db.beanRoasterNotes,
      )..where((t) => t.beanId.equals(bean.id))).go();
      await (db.delete(db.beans)..where((t) => t.id.equals(bean.id))).go();
      await (db.delete(
        db.roasters,
      )..where((t) => t.id.equals(roaster.id))).go();
      await (db.delete(db.gear)..where((t) => t.id.equals(k6.id))).go();
    });
  });

  testWidgets('journal: log the same again, then delete; stock stays right', (
    tester,
  ) async {
    final catalog = getIt<SeedCatalog>();
    final k6 = await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(
      name: 'Integration roaster',
    );
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Integration bean'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final stock = getIt<StockRepository>();

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    Future<void> tapKey(String key) async {
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    // Next and Save hit the on-device database: wait for their outcome.
    Future<void> logIt() async {
      await tapKey('log-next');
      await passResult(tester);
      await waitFor(tester, find.byKey(const ValueKey('log-save')));
      await tapKey('log-save');
      await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);
    }

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey('method-v60');
    await logIt();
    await waitFor(tester, find.byType(CupCard));
    expect(await stock.remainingG(bag.id), 235);

    // Swipe right: the same recipe again.
    final width = tester.getSize(find.byType(CupCard).first).width;
    await tester.drag(find.byType(CupCard).first, Offset(width, 0));
    await waitFor(tester, find.byKey(const ValueKey('log-next')));
    await logIt();
    await waitForCount(tester, find.byType(CupCard), 2);
    expect(find.byType(CupCard), findsNWidgets(2));
    expect(await stock.remainingG(bag.id), 220);

    // Swipe left: delete one, its dose goes back.
    await tester.drag(find.byType(CupCard).first, Offset(-width, 0));
    await tester.pumpAndSettle();
    await tapKey('confirm-delete');
    await waitForCount(tester, find.byType(CupCard), 1);
    expect(find.byType(CupCard), findsOneWidget);
    expect(await stock.remainingG(bag.id), 235);

    final db = getIt<AppDatabase>();
    await db.transaction(() async {
      await (db.delete(
        db.stockMovements,
      )..where((t) => t.bagId.equals(bag.id))).go();
      await (db.delete(db.cups)..where((t) => t.bagId.equals(bag.id))).go();
      await (db.delete(db.bags)..where((t) => t.id.equals(bag.id))).go();
      await (db.delete(db.beans)..where((t) => t.id.equals(bean.id))).go();
      await (db.delete(
        db.roasters,
      )..where((t) => t.id.equals(roaster.id))).go();
      await (db.delete(db.gear)..where((t) => t.id.equals(k6.id))).go();
    });
  });

  testWidgets('back up, wipe, restore: the journal comes back', (tester) async {
    final backups = getIt<BackupService>();
    final files = _FakeFiles();
    getIt.unregister<FileGateway>();
    getIt.registerSingleton<FileGateway>(files);
    await backups.wipe();
    final catalog = getIt<SeedCatalog>();
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(
      name: 'Backup roaster',
    );
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Backup bean'),
    );
    await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('method-v60')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await passResult(tester);
    await waitFor(tester, find.byKey(const ValueKey('log-save')));
    await tester.tap(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.byType(CupCard));
    expect(find.byType(CupCard), findsOneWidget);

    Future<void> tapSetting(String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // A "Cup logged" snackbar can still cover the last tiles.
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Gear').last);
    await tester.pumpAndSettle();
    await tapSetting('backup-json');
    await eventually(() async => files.shared.isNotEmpty);
    final backup = files.shared.single.$2;

    await backups.wipe();
    expect(await getIt<CupsRepository>().all(), isEmpty);

    files.toPick = backup;
    await tapSetting('restore-json');
    await waitFor(tester, find.byKey(const ValueKey('confirm-restore')));
    await tester.tap(find.byKey(const ValueKey('confirm-restore')));
    await waitFor(tester, find.text('Backup restored'));

    await tester.tap(find.text('Journal').last);
    await waitFor(tester, find.byType(CupCard));
    expect(find.byType(CupCard), findsOneWidget);
    expect(find.textContaining('Backup bean'), findsWidgets);
  });

  testWidgets('every tab is reachable from the bottom bar', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beans'));
    await tester.pumpAndSettle();
    expect(find.text('No beans yet'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to learn from yet'), findsOneWidget);

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
  });

  testWidgets('dark theme and French apply app-wide', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await tester.ensureVisible(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Matériel'), findsWidgets);
  });

  testWidgets('a bag added from Beans shows up on home before any cup', (
    tester,
  ) async {
    // From an empty journal, as on a first install.
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    final r = await getIt<RoastersRepository>().create(name: 'Home Roasters');
    await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Home Kenya'),
    );
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);

    await tester.tap(find.text('Beans').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home Kenya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a bag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await waitFor(tester, find.text('250 g left of 250 g'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Journal').last);
    await tester.pumpAndSettle();

    await waitFor(tester, find.byType(ShelfBagTile));
    expect(find.text('Your first cup starts with a bag'), findsNothing);
    expect(find.text('Home Kenya'), findsOneWidget);

    await tester.tap(find.byType(ShelfBagTile));
    await waitFor(tester, find.byType(LogCupSheet));
  });

  testWidgets('log button opens the log sheet', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    expect(find.text('What are you brewing?'), findsOneWidget);
  });
}

class _FakeFiles implements FileGateway {
  final shared = <(String, String, String)>[];
  String? toPick;

  @override
  Future<void> share(
    String name,
    String content, {
    required String mime,
  }) async => shared.add((name, content, mime));

  @override
  Future<String?> pickJson() async => toPick;
}
