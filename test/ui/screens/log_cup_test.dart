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
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  /// Seeds methods and recipes, optional gear presets, and bags.
  Future<List<Bag>> seed(
    WidgetTester t, {
    List<String> gear = const ['kingrinder_k6'],
    List<String> beans = const ['Kenya'],
  }) async => (await t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    for (final code in gear) {
      final preset = catalog.gearPresets.firstWhere((p) => p.code == code);
      await getIt<GearRepository>().insert(
        GearDraft.fromPreset(preset, french: false).toCompanion(),
      );
    }
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    return [
      for (final name in beans)
        await getIt<BagsRepository>().create(
          beanId: (await getIt<BeansRepository>().insert(
            BeansCompanion.insert(roasterId: r.id, name: name),
          )).id,
          roastDate: DateTime(2026, 11, 20),
          initialWeightG: 250,
        ),
    ];
  }))!;

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  var taps = 0;
  Future<void> tap(WidgetTester t, Finder f) async {
    taps++;
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester t) async {
    taps = 0;
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  testDialWidgets('V60 in 4 taps or fewer; the dose leaves the bag', (t) async {
    final [bag] = await seed(t);
    await openApp(t);

    await tap(t, find.byTooltip('Log a cup'));
    expect(find.text('What are you brewing?'), findsOneWidget);
    expect(find.text('Kenya'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('method-v60')));
    // Prefilled from the default recipe and the K6's filter setting.
    expect(find.text('Ratio 1:16.7'), findsOneWidget);
    expect(find.text('1.40'), findsOneWidget);
    expect(find.text('3:30'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-save')));

    expect(taps, lessThanOrEqualTo(4));
    expect(find.text('Cup logged'), findsOneWidget);
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.bagId, bag.id);
    expect(cup.doseG, 15);
    expect(cup.grindSetting, 100);
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 235);
    expect(
      (await db(t, () => getIt<BagsRepository>().byId(bag.id)))!.status,
      BagStatus.open,
    );
  });

  testDialWidgets('the next cup of the bag starts from the last one', (
    t,
  ) async {
    await seed(t);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.text('Dose'));
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in ['1', '7']) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await tap(t, find.text('Done'));
    await tap(t, find.byKey(const ValueKey('log-save')));

    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-v60')));
    expect(find.text('17.0'), findsOneWidget);
  });

  testDialWidgets('café: venue and drink, no stock change', (t) async {
    final [bag] = await seed(t);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-cafe')));
    expect(find.text('Dose'), findsNothing);

    await t.enterText(find.byKey(const ValueKey('log-venue')), 'Ten Belles');
    await tap(t, find.text('Drink'));
    await t.enterText(find.byType(TextField).last, 'flat');
    await t.pumpAndSettle();
    await tap(t, find.text('Flat white'));
    await tap(t, find.byKey(const ValueKey('log-save')));

    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.kind, CupKind.cafe);
    expect(cup.bagId, isNull);
    expect(cup.drinkType, 'flat_white');
    final venue = await db(
      t,
      () => getIt<VenuesRepository>().byId(cup.venueId!),
    );
    expect(venue!.name, 'Ten Belles');
    expect(await db(t, () => getIt<StockRepository>().remainingG(bag.id)), 250);
  });

  testDialWidgets('missing grind blocks the save', (t) async {
    await seed(t, gear: const []);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-save')));
    expect(find.text('Required'), findsOneWidget);
    expect(await db(t, getIt<CupsRepository>().all), isEmpty);
    // Grinder is not required without one in Gear.
    expect(find.text('Add one in Gear'), findsOneWidget);
  });

  testDialWidgets('pick another bag; back returns to the first step', (
    t,
  ) async {
    final bags = await seed(t, beans: const ['Kenya', 'Ethiopia']);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    // Newest sealed bag first.
    expect(find.text('Ethiopia'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-bag')));
    await tap(t, find.textContaining('Kenya ·'));
    expect(find.text('Kenya'), findsOneWidget);

    await tap(t, find.byKey(const ValueKey('method-espresso')));
    expect(find.text('Yield'), findsOneWidget);
    await tap(t, find.byTooltip('Back'));
    expect(find.text('What are you brewing?'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-save')));
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.bagId, bags.first.id);
  });

  testDialWidgets('French labels', (t) async {
    await seed(t);
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Noter une tasse'));
    await t.pumpAndSettle();
    expect(find.text("Qu'est-ce que vous préparez ?"), findsOneWidget);
    expect(find.text('Café (dehors)'), findsOneWidget);
  });
}
