import 'dart:convert';

import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/fixtures/hit_rates.dart';
import 'support.dart';

/// Phase B flows (the dial-in) on a real device, with the on-device
/// database restored after each test.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  useDeviceDatabaseSnapshot();

  late GearItem k6;

  /// The K6 and a fresh bag of [weightG].
  Future<Bag> seedBag({int weightG = 250}) async {
    final catalog = getIt<SeedCatalog>();
    k6 = await getIt<GearRepository>().insert(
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
    return getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: weightG,
    );
  }

  Future<void> tapKey(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await waitFor(t, f);
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('pour guide: 500 g double bloom, brew, the cup carries it', (
    tester,
  ) async {
    final bag = await seedBag();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'open-recipes');
    await tapKey(tester, 'recipe-v60_double_bloom_single_pour');

    // Total water: 500 g on the numpad.
    await tapKey(tester, 'guide-total');
    await tapKey(tester, 'quick-number-value');
    for (final k in ['5', '0', '0']) {
      await tester.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('to 60 g'), findsOneWidget);
    expect(find.text('to 120 g'), findsOneWidget);
    expect(find.text('to 500 g'), findsOneWidget);

    await tapKey(tester, 'guide-brew');
    await tapKey(tester, 'log-next');
    await passResult(tester);
    await tapKey(tester, 'log-save');
    await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);

    final db = getIt<AppDatabase>();
    final cup = await (db.select(
      db.cups,
    )..where((c) => c.bagId.equals(bag.id))).getSingle();
    final recipe = await getIt<RecipesRepository>().byCode(
      'v60_double_bloom_single_pour',
    );
    expect(cup.startKind, StartKind.recipe);
    expect(cup.startRefId, recipe!.id);
    expect(cup.doseG, 29.9);
    expect(cup.waterOrYieldG, 500);
    expect(cup.totalTimeS, 210);
    expect(cup.valuesJson, contains('"bloom_water_g":60'));
    expect(
      await getIt<StockRepository>().remainingG(bag.id),
      closeTo(220.1, 0.001),
    );
  });

  testWidgets('two sour cups lead to a "grind finer" suggestion', (
    tester,
  ) async {
    final bag = await seedBag();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> logSourCup() async {
      await tester.tap(find.byTooltip('Log a cup'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'method-v60');
      await tapKey(tester, 'log-next');
      await passResult(tester);
      await tapKey(tester, 'flag-sour');
      await tapKey(tester, 'log-save');
      await waitFor(tester, find.byKey(const ValueKey('log-done')));
    }

    await logSourCup();
    await tapKey(tester, 'log-done');
    await waitFor(tester, find.byKey(const ValueKey('log-done')), gone: true);

    await logSourCup();
    expect(find.text('Grind finer, to 1.36'), findsOneWidget);
    expect(find.text('Last 2 cups: Sour'), findsOneWidget);
    expect(find.text('Likely'), findsOneWidget);
    await tapKey(tester, 'suggestion-0');
    await waitFor(tester, find.text('Your next cup of this bag starts here'));
    await tapKey(tester, 'log-done');

    final picked = await getIt<SuggestionsRepository>().all();
    expect(picked.single.bagId, bag.id);
    expect(picked.single.ruleId, 'sour');
  });

  testWidgets('past outcomes raise the confidence and say why', (tester) async {
    final bag = await seedBag();
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    await seedOutcomes(
      bagId: bag.id,
      methodId: v60.id,
      ruleId: 'sour',
      variable: 'grind',
      towards: 'finer',
      better: 3,
    );
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> logSourCup() async {
      await tester.tap(find.byTooltip('Log a cup'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'method-v60');
      await tapKey(tester, 'log-next');
      await passResult(tester);
      await tapKey(tester, 'flag-sour');
      await tapKey(tester, 'log-save');
      await waitFor(tester, find.byKey(const ValueKey('log-done')));
    }

    await logSourCup();
    await tapKey(tester, 'log-done');
    await waitFor(tester, find.byKey(const ValueKey('log-done')), gone: true);

    // Same two cups as above: "Likely" alone, one level up with 3 of 3.
    await logSourCup();
    expect(find.text('Grind finer, to 1.36'), findsOneWidget);
    expect(
      find.text('Consistent pattern · worked 3 of 3 times for you'),
      findsOneWidget,
    );
    await tapKey(tester, 'log-done');
  });

  testWidgets('follow a suggestion, log, the outcome is recorded', (
    tester,
  ) async {
    final bag = await seedBag();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> grade({required bool high}) async {
      final f = find.byKey(const ValueKey('taste-grade'));
      await waitFor(tester, f);
      final rect = tester.getRect(f);
      await tester.tapAt(
        high
            ? rect.centerRight - const Offset(2, 0)
            : rect.centerLeft + const Offset(2, 0),
      );
      await tester.pumpAndSettle();
    }

    // A sour cup with a low grade; pick "grind finer".
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'method-v60');
    await tapKey(tester, 'log-next');
    await passResult(tester);
    await grade(high: false);
    await tapKey(tester, 'flag-sour');
    await tapKey(tester, 'log-save');
    await tapKey(tester, 'suggestion-0');
    await waitFor(tester, find.text('Your next cup of this bag starts here'));
    await tapKey(tester, 'log-done');
    await waitFor(tester, find.byKey(const ValueKey('log-done')), gone: true);

    // The next cup starts from it, and tastes better.
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'method-v60');
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('start-suggestion')),
    );
    expect(chip.selected, isTrue);
    await tapKey(tester, 'log-next');
    await passResult(tester);
    await grade(high: true);
    await tapKey(tester, 'log-save');
    await waitFor(tester, find.text('Cup logged'));

    final s = (await getIt<SuggestionsRepository>().all()).single;
    final followed = await getIt<CupsRepository>().byId(s.followedByCupId!);
    expect(followed!.bagId, bag.id);
    expect(followed.startKind, StartKind.suggestion);
    expect(followed.grindSetting, 96);
    expect(s.outcome, SuggestionOutcome.better);
    expect(await getIt<SuggestionsRepository>().gate(), (
      followed: 1,
      better: 1,
    ));
  });

  testWidgets('last doses: pick an option, the bag ends at 0 g', (
    tester,
  ) async {
    final bag = await seedBag(weightG: 53);
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 11, 25),
        values: {
          'grinder': k6.id,
          'grind_setting': 100,
          'dose_g': 15.0,
          'water_g': 240.0,
          'total_time_s': 180,
        },
        variables: parseVariables(jsonDecode(v60.variablesJson) as List),
      ),
    );
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> brewOption(String label) async {
      await tester.tap(find.text('Beans').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Integration bean'));
      await tester.pumpAndSettle();
      await waitFor(tester, find.byKey(const ValueKey('last-doses')));
      final option = find.ancestor(
        of: find.text(label),
        matching: find.byType(ActionChip),
      );
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      await tapKey(tester, 'log-next');
      await passResult(tester);
      await tapKey(tester, 'log-save');
      await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);
      // An ungraded cup may still get options; close them.
      if (find.byKey(const ValueKey('log-done')).evaluate().isNotEmpty) {
        await tapKey(tester, 'log-done');
      }
      await waitFor(tester, find.byKey(const ValueKey('log-done')), gone: true);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    // 38 g left: two 19 g cups.
    await brewOption('2 × 19 g');
    expect(await getIt<StockRepository>().remainingG(bag.id), 19);
    await brewOption('1 × 19 g');
    expect(await getIt<StockRepository>().remainingG(bag.id), 0);
    final cups = await getIt<CupsRepository>().forBagAndMethod(
      bagId: bag.id,
      methodId: v60.id,
    );
    expect([for (final c in cups) c.doseG], [15, 19, 19]);
    expect([for (final c in cups) c.waterOrYieldG], [240, 304, 304]);
  });

  testWidgets('split a bag, freeze half, thaw it: ages stay right', (
    tester,
  ) async {
    final now = DateTime.now();
    final bags = getIt<BagsRepository>();
    final bag = await getIt<BagsRepository>().create(
      beanId: (await seedBag()).beanId,
      roastDate: now.subtract(const Duration(days: 30, hours: 1)),
      initialWeightG: 250,
    );
    await bags.openIfSealed(bag.id);
    // Ten days in the freezer last month.
    await bags.freeze(bag.id, at: now.subtract(const Duration(days: 25)));
    await bags.thaw(bag.id, at: now.subtract(const Duration(days: 15)));
    // Only this bag on the bean.
    final seeded = (await bags.byBean(bag.beanId)).where((b) => b.id != bag.id);
    for (final b in seeded) {
      await bags.softDelete(b.id);
    }

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beans').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Integration bean'));
    await tester.pumpAndSettle();
    await waitFor(tester, find.text('20 days off roast'));

    Future<void> menu(String bagId, String action) async {
      await tester.tap(
        find.descendant(
          of: find.byKey(ValueKey('bag-$bagId')),
          matching: find.byType(PopupMenuButton<VoidCallback>),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(action).last);
      await tester.pumpAndSettle();
    }

    // Split 125 g (the default half) into a frozen bag.
    await menu(bag.id, 'Split');
    await tapKey(tester, 'split-confirm');
    await waitFor(tester, find.text('Frozen'));
    final child = (await bags.byBean(bag.beanId))
        .singleWhere((b) => b.parentBagId == bag.id);
    expect(child.status, BagStatus.frozen);
    expect(await getIt<StockRepository>().remainingG(bag.id), 125);
    expect(await getIt<StockRepository>().remainingG(child.id), 125);
    expect(
      [
        for (final m in await getIt<StockRepository>().byBag(child.id))
          m.reason,
      ],
      [StockReason.split],
    );
    expect(find.text('20 days off roast'), findsNWidgets(2));

    // Thaw it: open again, history kept.
    await menu(child.id, 'Thaw');
    await waitFor(tester, find.text('Frozen'), gone: true);
    expect((await bags.byId(child.id))!.status, BagStatus.open);
    expect(await bags.freezePeriods(child.id), hasLength(2));
    expect(find.text('20 days off roast'), findsNWidgets(2));
    expect(find.textContaining('10 days frozen'), findsNWidgets(2));
  });

  testWidgets('log a flat white: drink, milk and amount are saved', (
    tester,
  ) async {
    final bag = await seedBag();
    final catalog = getIt<SeedCatalog>();
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'ninja_luxe_cafe'),
        french: false,
      ).toCompanion(),
    );
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> pick(String field, String option) async {
      await tester.ensureVisible(find.text(field));
      await tester.pumpAndSettle();
      await tester.tap(find.text(field));
      await tester.pumpAndSettle();
      final search = find.byType(TextField);
      if (search.evaluate().isNotEmpty) {
        await tester.enterText(search.last, option);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    Future<void> number(String field, String digits) async {
      await tester.ensureVisible(find.text(field));
      await tester.pumpAndSettle();
      await tester.tap(find.text(field));
      await tester.pumpAndSettle();
      await tapKey(tester, 'quick-number-value');
      for (final k in digits.split('')) {
        await tester.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'method-espresso');
    expect(find.text('Milk amount'), findsNothing);
    await pick('Drink', 'Flat white');
    await pick('Milk', 'Oat');
    await number('Milk amount', '150');
    await number('Grind', '12');
    await tapKey(tester, 'log-next');
    await passResult(tester);
    await tapKey(tester, 'log-save');
    await waitFor(tester, find.byKey(const ValueKey('log-save')), gone: true);
    if (find.byKey(const ValueKey('log-done')).evaluate().isNotEmpty) {
      await tapKey(tester, 'log-done');
    }

    final cup = (await getIt<CupsRepository>().all()).singleWhere(
      (c) => c.bagId == bag.id,
    );
    expect(cup.drinkType, 'flat_white');
    expect(cup.milkType, 'oat');
    expect(cup.milkG, 150);
    await waitFor(tester, find.textContaining('Flat white, oat 150 g'));
  });

  testWidgets('espresso run long: the result stays apart from the recipe, '
      'and the first suggestion is to stop at the target', (tester) async {
    final bag = await seedBag();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    Future<void> enter(String tile, String digits) async {
      await tapKey(tester, tile);
      await tapKey(tester, 'quick-number-value');
      for (final k in digits.split('')) {
        await tester.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'method-espresso');
    await waitFor(tester, find.text('Target yield'));
    await tapKey(tester, 'log-next');
    await waitFor(tester, find.byKey(const ValueKey('result-hint')));
    await enter('actual-yield_g', '45');
    await enter('actual-time_s', '36');
    await waitFor(tester, find.byKey(const ValueKey('result-off')));
    await tapKey(tester, 'log-next');
    await tapKey(tester, 'flag-bitter');
    await tapKey(tester, 'flag-heavy');
    await tapKey(tester, 'log-save');
    await waitFor(tester, find.byKey(const ValueKey('log-done')));

    expect(find.text("Stop at the recipe's 36 g"), findsOneWidget);
    expect(find.textContaining('Longer shot'), findsNothing);

    final db = getIt<AppDatabase>();
    final cup = await (db.select(
      db.cups,
    )..where((c) => c.bagId.equals(bag.id))).getSingle();
    expect(cup.targetOutG, 36);
    expect(cup.waterOrYieldG, 45);
    expect(cup.totalTimeS, 36);
    await tapKey(tester, 'log-done');
  });
}
