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
import 'package:dial/ui/components/suggestion_card.dart';
import 'package:dial/ui/screens/log/log_cup_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fixtures/hit_rates.dart';
import '../../helpers.dart';

/// [f] inside the log sheet, not on the home screen behind it.
Finder inSheet(Finder f) =>
    find.descendant(of: find.byType(LogCupSheet), matching: f);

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
    final bags = <Bag>[];
    for (final name in beans) {
      // UUID v7 ids only sort across milliseconds: keep "newest bag" exact.
      if (bags.isNotEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      bags.add(
        await getIt<BagsRepository>().create(
          beanId: (await getIt<BeansRepository>().insert(
            BeansCompanion.insert(roasterId: r.id, name: name),
          )).id,
          roastDate: DateTime(2026, 11, 20),
          initialWeightG: 250,
        ),
      );
    }
    return bags;
  }))!;

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  var taps = 0;

  /// Scrolls the log sheet until [f] is built (its list is lazy).
  Future<void> reveal(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      final sheet = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      );
      await t.scrollUntilVisible(f, 150, scrollable: sheet.first);
    }
    // Centre it: the sheet's bottom button covers the list's last pixels.
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    taps++;
    await reveal(t, f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester t) async {
    taps = 0;
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  testDialWidgets(
    'V60 in 6 taps: log, V60, next, next, next, save; the dose leaves the bag',
    (t) async {
      final [bag] = await seed(t);
      await openApp(t);

      await tap(t, find.byTooltip('Log a cup'));
      expect(find.text('What are you brewing?'), findsOneWidget);
      expect(inSheet(find.text('Kenya')), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('method-v60')));
      // Prefilled from the default recipe and the K6's filter setting.
      expect(find.text('Ratio 1:16.7'), findsOneWidget);
      expect(find.text('1.40'), findsOneWidget);
      expect(find.text('3:30'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('log-next')));
      // The pour steps: one tap on.
      expect(find.byKey(const ValueKey('brew-steps')), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('log-next')));
      // The result starts on the recipe's targets: one tap when on target.
      expect(find.text('What did you get?'), findsOneWidget);
      expect(find.text('Target 3:30'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('log-next')));
      await tap(t, find.byKey(const ValueKey('log-save')));

      expect(taps, 6);
      expect(find.text('Cup logged'), findsOneWidget);
      final cup = (await db(t, getIt<CupsRepository>().all)).single;
      expect(cup.bagId, bag.id);
      expect(cup.doseG, 15);
      expect(cup.grindSetting, 100);
      expect(
        await db(t, () => getIt<StockRepository>().remainingG(bag.id)),
        235,
      );
      expect(
        (await db(t, () => getIt<BagsRepository>().byId(bag.id)))!.status,
        BagStatus.open,
      );
    },
  );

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
    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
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
    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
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

  testDialWidgets('missing grind blocks the next step', (t) async {
    await seed(t, gear: const []);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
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
    expect(inSheet(find.text('Ethiopia')), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-bag')));
    await tap(t, find.textContaining('Kenya ·'));
    expect(inSheet(find.text('Kenya')), findsOneWidget);

    await tap(t, find.byKey(const ValueKey('method-espresso')));
    expect(find.text('Target yield'), findsOneWidget);
    await tap(t, find.byTooltip('Back'));
    expect(find.text('What are you brewing?'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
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

  Future<void> toTaste(WidgetTester t) async {
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
  }

  testDialWidgets('quick tasting: rating and a flag', (t) async {
    await seed(t);
    await openApp(t);
    await toTaste(t);
    expect(find.text('How was it?'), findsOneWidget);
    // Guided tasting is off: its attributes wait behind the expander.
    expect(find.text('Sweetness'), findsNothing);

    final beans = t.getRect(find.byKey(const ValueKey('taste-grade')));
    await t.tapAt(beans.centerRight - const Offset(2, 0));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('flag-sour')));
    await tap(t, find.byKey(const ValueKey('log-save')));

    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.grade, 5);
    expect(CupFlag.decode(cup.flags), {CupFlag.sour});
    expect(cup.sweetness, isNull, reason: 'unset, not 3');
  });

  testDialWidgets('a sour cup ends on the suggestions; pick one, done', (
    t,
  ) async {
    final [bag] = await seed(t);
    await openApp(t);
    await toTaste(t);
    await tap(t, find.byKey(const ValueKey('flag-sour')));
    await tap(t, find.byKey(const ValueKey('flag-light')));
    await tap(t, find.byKey(const ValueKey('log-save')));

    // Saved: the sheet stays open on 1 to 3 options.
    expect(find.text('Try one change next time'), findsOneWidget);
    expect(find.byType(SuggestionCard), findsNWidgets(2));
    expect(find.text('Grind finer, to 1.36'), findsOneWidget);
    expect(find.text('Last cup: Sour + Light'), findsNWidgets(2));
    expect(find.text('Tentative'), findsNWidgets(2));

    await tap(t, find.byKey(const ValueKey('suggestion-0')));
    expect(find.text('Your next cup of this bag starts here'), findsOneWidget);
    final rows = await db(t, () => getIt<SuggestionsRepository>().all());
    expect(rows.single.bagId, bag.id);
    expect(rows.single.payloadJson, contains('"to":96'));

    await tap(t, find.byKey(const ValueKey('log-done')));
    expect(find.byType(SuggestionCard), findsNothing);
    expect(find.text('Cup logged'), findsOneWidget);
  });

  testDialWidgets('what worked before ranks first and says so', (t) async {
    final [bag] = await seed(t);
    await db(t, () async {
      final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
      await seedOutcomes(
        bagId: bag.id,
        methodId: v60.id,
        ruleId: 'sour+light',
        variable: 'ratio',
        towards: 'tighter',
        better: 3,
      );
      await seedOutcomes(
        bagId: bag.id,
        methodId: v60.id,
        ruleId: 'sour+light',
        variable: 'grind',
        towards: 'finer',
        better: 1,
        worse: 3,
      );
    });
    await openApp(t);
    await toTaste(t);
    await tap(t, find.byKey(const ValueKey('flag-sour')));
    await tap(t, find.byKey(const ValueKey('flag-light')));
    await tap(t, find.byKey(const ValueKey('log-save')));

    // Without outcomes both read "Tentative" and grind comes first.
    final first = find.byKey(const ValueKey('suggestion-0'));
    expect(
      find.descendant(of: first, matching: find.textContaining('ratio')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: first,
        matching: find.text('Likely · worked 3 of 3 times for you'),
      ),
      findsOneWidget,
    );
    final second = find.byKey(const ValueKey('suggestion-1'));
    expect(
      find.descendant(
        of: second,
        matching: find.text('Tentative · worked 1 of 4 times for you'),
      ),
      findsOneWidget,
    );
  });

  testDialWidgets('a cup with nothing to fix closes the sheet on save', (
    t,
  ) async {
    await seed(t);
    await openApp(t);
    await toTaste(t);
    await tap(t, find.byKey(const ValueKey('log-save')));
    expect(find.byKey(const ValueKey('log-done')), findsNothing);
    expect(find.text('Cup logged'), findsOneWidget);
  });

  testDialWidgets('guided tasting opens inline when the setting is on', (
    t,
  ) async {
    await seed(t);
    getIt<SettingsStore>().guidedTasting.value = true;
    await openApp(t);
    await toTaste(t);
    final sweetness = find.descendant(
      of: find.byKey(const ValueKey('attr-sweetness')),
      matching: find.byType(Slider),
    );
    await reveal(t, sweetness);
    await t.tap(sweetness);
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('log-save')));
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.sweetness, 3);
    expect(cup.acidity, isNull);
  });

  testDialWidgets('roaster notes: confirm one, add a family', (t) async {
    final [bag] = await seed(t);
    await db(t, () async {
      final beanId = bag.beanId;
      await getIt<BeansRepository>().setTags(
        beanId,
        roasterNotes: {'jasmine', 'peach'},
      );
    });
    await openApp(t);
    await toTaste(t);
    await tap(t, find.text('Jasmine'));
    await tap(t, find.byKey(const ValueKey('flavour-nav-sweet')));
    await tap(t, find.byKey(const ValueKey('flavour-sweet')));
    await reveal(t, find.byKey(const ValueKey('compare-panel')));
    expect(find.textContaining('Both: Jasmine'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-save')));
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(await db(t, () => getIt<CupsRepository>().flavours(cup.id)), {
      'jasmine',
      'sweet',
    });
  });

  testDialWidgets('taste step in French', (t) async {
    await seed(t);
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Noter une tasse'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('method-v60')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    expect(find.text("Alors, c'était comment ?"), findsOneWidget);
    expect(find.text('Note globale'), findsOneWidget);
    expect(find.text('Acide'), findsOneWidget);
  });
}
