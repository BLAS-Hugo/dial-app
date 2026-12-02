import 'dart:convert';

import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  /// A K6, a Kenya bag and one tasted V60 cup.
  Future<(Bag, Cup)> seed(WidgetTester t) async => (await t.runAsync(() async {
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
      BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    final cup = await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 12, 1, 8, 30),
        variables: parseVariables(jsonDecode(v60.variablesJson) as List),
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'grinder': k6.id,
          'grind_setting': 100,
          'total_time_s': 195,
        },
        actuals: {'total_time_s': 230},
        tasting: const Tasting(
          grade: 4.25,
          flags: {CupFlag.sour},
          flavours: {'blueberry'},
          notes: 'Bright and juicy',
        ),
      ),
    );
    return (bag, cup);
  }))!;

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  Future<void> openApp(
    WidgetTester t, {
    Locale locale = const Locale('en'),
  }) async {
    getIt<SettingsStore>().locale.value = locale;
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  testDialWidgets('the journal lists cups; the detail shows everything', (
    t,
  ) async {
    await seed(t);
    await openApp(t);
    expect(find.text('Kenya'), findsOneWidget);
    expect(find.text('Belleville · V60'), findsOneWidget);
    expect(find.text('Sour'), findsOneWidget);
    expect(find.text('Blueberry'), findsOneWidget);

    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();
    expect(find.text('Tasting'), findsOneWidget);
    expect(find.text('Bright and juicy'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Recipe'), 200);
    for (final (label, value) in [
      ('Dose', '15.0 g'),
      ('Ratio', '1:16.7'),
      ('Grinder', 'KINGrinder K6'),
      ('Grind', '1.40'),
      ('Target time', '3:15'),
    ]) {
      await t.scrollUntilVisible(find.text(value), 100);
      expect(find.text(label), findsOneWidget, reason: label);
    }
    // What the brew did, apart from the recipe, and how far off it ran.
    await t.scrollUntilVisible(find.text('Result'), 100);
    await t.scrollUntilVisible(find.text('3:50'), 100);
    expect(find.text('Actual time'), findsOneWidget);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('detail-result-off')),
      100,
    );
    expect(
      find.text('Ran slow: 3:50 where about 3:15 was expected for this yield'),
      findsOneWidget,
    );
  });

  testDialWidgets('swipe left deletes after confirming; stock comes back', (
    t,
  ) async {
    final (bag, _) = await seed(t);
    await openApp(t);
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 235);

    await t.drag(find.text('Kenya'), const Offset(-600, 0));
    await t.pumpAndSettle();
    expect(find.text('Delete this cup?'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('confirm-delete')));
    await t.pumpAndSettle();
    expect(find.text('Cup deleted'), findsOneWidget);
    // The bag is still there, so home lists it rather than asking for one.
    expect(find.text('No cups yet. Tap a bag to log your first.'), findsOne);
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 250);
  });

  testDialWidgets('cancel keeps the cup', (t) async {
    await seed(t);
    await openApp(t);
    await t.drag(find.text('Kenya'), const Offset(-600, 0));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Kenya'), findsOneWidget);
  });

  testDialWidgets('swipe right logs the same again, without the tasting', (
    t,
  ) async {
    final (bag, _) = await seed(t);
    await openApp(t);
    await t.drag(find.text('Kenya'), const Offset(600, 0));
    await t.pumpAndSettle();
    expect(find.text('Ratio 1:16.7'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();

    final all = await db(t, getIt<CupsRepository>().all);
    expect(all, hasLength(2));
    final again = all.firstWhere((c) => c.grade == null);
    expect(again.grindSetting, 100);
    expect(again.flags, 0);
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 220);
    expect(find.text('Kenya'), findsNWidgets(2));
  });

  testDialWidgets('edit from the detail; exclude; delete from the menu', (
    t,
  ) async {
    final (bag, cup) = await seed(t);
    await openApp(t);
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('Edit'));
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Dose'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in ['1', '8']) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 232);
    final edited = (await db(t, () => getIt<CupsRepository>().byId(cup.id)))!;
    expect(edited.grade, 4.25, reason: 'edit keeps the tasting');

    await t.tap(find.byKey(const ValueKey('cup-menu')));
    await t.pumpAndSettle();
    // Every menu label starts at the same x: no check-mark indent.
    final lefts = {
      for (final label in [
        'Log the same again',
        'Leave out of suggestions',
        'Delete',
      ])
        t.getTopLeft(find.text(label)).dx,
    };
    expect(lefts, hasLength(1));
    await t.tap(find.text('Leave out of suggestions'));
    await t.pumpAndSettle();
    expect(find.text('Left out'), findsOneWidget);

    // Once left out, the same item puts the cup back.
    await t.tap(find.byKey(const ValueKey('cup-menu')));
    await t.pumpAndSettle();
    expect(find.text('Leave out of suggestions'), findsNothing);
    await t.tap(find.text('Use in suggestions again'));
    await t.pumpAndSettle();
    expect(find.text('Left out'), findsNothing);

    await t.tap(find.byKey(const ValueKey('cup-menu')));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('confirm-delete')));
    await t.pumpAndSettle();
    expect(find.text('No cups yet. Tap a bag to log your first.'), findsOne);
  });

  testDialWidgets('the detail scrolls clear of the Android nav bar', (t) async {
    // Edge-to-edge phone with a 48 dp 3-button bar.
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    const insets = FakeViewPadding(top: 63, bottom: 126);
    t.view.padding = insets;
    t.view.viewPadding = insets;
    addTearDown(t.view.reset);
    await seed(t);
    await openApp(t);
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();
    final list = t.widget<ListView>(find.byType(ListView).last);
    expect(list.padding?.resolve(TextDirection.ltr).bottom, 16 + 48);
  });

  testDialWidgets('empty journal: add a bag goes to Beans', (t) async {
    await openApp(t);
    await t.tap(find.text('Add a bag'));
    await t.pumpAndSettle();
    expect(find.text('No beans yet'), findsOneWidget);
  });

  testDialWidgets('French', (t) async {
    await seed(t);
    await openApp(t, locale: const Locale('fr'));
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();
    expect(find.text('Dégustation'), findsOneWidget);
    expect(find.text('Acide'), findsOneWidget);
  });
}
