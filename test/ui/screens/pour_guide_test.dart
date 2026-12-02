import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/ui/components/pour_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<Bag> seed(WidgetTester t) async => (await t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    final k6 = catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6');
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(k6, french: false).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
    );
    return getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  }))!;

  Future<void> openRecipes(WidgetTester t, {Locale? locale}) async {
    getIt<SettingsStore>().locale.value = locale ?? const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text(locale == null ? 'Gear' : 'Matériel'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('open-recipes')));
    await t.tap(find.byKey(const ValueKey('open-recipes')));
    await t.pumpAndSettle();
  }

  Future<void> type(WidgetTester t, Finder tile, String digits) async {
    await t.tap(tile);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in digits.split('')) {
      await t.tap(find.byKey(ValueKey('numpad-${k == '.' ? '.' : k}')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
  }

  testDialWidgets('recipes are listed per method', (t) async {
    await seed(t);
    await openRecipes(t);

    expect(find.text('Recipes'), findsWidgets);
    expect(find.text('Double bloom + single pour'), findsOneWidget);
    expect(find.text('4:6 (five pours)'), findsOneWidget);
    expect(find.text('Closed steep, then open'), findsNothing);

    await t.tap(find.byKey(const ValueKey('recipes-method-switch')));
    await t.pumpAndSettle();
    expect(find.text('Double bloom + single pour'), findsNothing);
    expect(
      find.byKey(const ValueKey('recipe-switch_closed_steep_open')),
      findsOneWidget,
    );

    await t.tap(find.byKey(const ValueKey('recipes-method-espresso')));
    await t.pumpAndSettle();
    expect(find.textContaining('18 g'), findsWidgets);
  });

  testDialWidgets('the chart and phases follow the total and ratio pickers', (
    t,
  ) async {
    await seed(t);
    await openRecipes(t);
    await t.tap(find.text('Double bloom + single pour'));
    await t.pumpAndSettle();

    expect(find.byType(PourChart), findsOneWidget);
    // Default V60 total is 250 g at 1:16.7.
    expect(find.text('to 30 g'), findsOneWidget);
    expect(find.text('to 60 g'), findsOneWidget);
    expect(find.text('to 250 g'), findsOneWidget);

    await type(t, find.byKey(const ValueKey('guide-total')), '500');
    expect(find.text('to 60 g'), findsOneWidget);
    expect(find.text('to 120 g'), findsOneWidget);
    expect(find.text('to 500 g'), findsOneWidget);
    expect(find.text('29.9 g of coffee'), findsOneWidget);
    final chart = t.widget<PourChart>(find.byType(PourChart));
    expect(chart.guide.waterG, 500);

    await type(t, find.byKey(const ValueKey('guide-ratio')), '15');
    expect(find.text('1:15.0'), findsOneWidget);
    expect(find.text('33.3 g of coffee'), findsOneWidget);
    expect(find.text('to 67 g'), findsOneWidget);
  });

  testDialWidgets('Switch phases show their valve, in French', (t) async {
    await seed(t);
    await openRecipes(t, locale: const Locale('fr'));
    await t.tap(find.byKey(const ValueKey('recipes-method-switch')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('recipe-switch_closed_steep_open')));
    await t.pumpAndSettle();

    expect(find.text('Remplir'), findsOneWidget);
    expect(find.textContaining('Valve fermée'), findsWidgets);
    final release = find.text('Valve ouverte · Ouvrir la valve');
    await t.scrollUntilVisible(release, 100);
    expect(release, findsOneWidget);
    expect(find.text('Préparer avec cette recette'), findsOneWidget);
  });

  testDialWidgets('brew with this recipe opens the log with its values', (
    t,
  ) async {
    final bag = await seed(t);
    await openRecipes(t);
    await t.tap(find.text('Double bloom + single pour'));
    await t.pumpAndSettle();
    await type(t, find.byKey(const ValueKey('guide-total')), '500');

    await t.tap(find.byKey(const ValueKey('guide-brew')));
    await t.pumpAndSettle();
    expect(find.text('500'), findsWidgets);
    expect(find.text('29.9'), findsWidgets);

    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();
    expect(find.text('Cup logged'), findsOneWidget);

    final db = getIt<AppDatabase>();
    final cup = (await t.runAsync(() => db.select(db.cups).getSingle()))!;
    final recipe = (await t.runAsync(
      () => getIt<RecipesRepository>().byCode('v60_double_bloom_single_pour'),
    ))!;
    expect(cup.bagId, bag.id);
    expect(cup.startKind, StartKind.recipe);
    expect(cup.startRefId, recipe.id);
    expect(cup.doseG, 29.9);
    expect(cup.waterOrYieldG, 500);
    expect(cup.totalTimeS, 210);
    expect(cup.valuesJson, contains('"bloom_water_g":60'));
    expect(
      await t.runAsync(() => getIt<StockRepository>().remainingG(bag.id)),
      closeTo(220.1, 0.001),
    );
  });
}
