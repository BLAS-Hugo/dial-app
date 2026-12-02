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
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/data/services/suggestion_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:dial/ui/components/best_recipe_tile.dart';
import 'package:dial/ui/components/inputs/value_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  late Bag bag;
  late MethodDefinition v60;
  late GearItem k6;

  Future<void> seed(WidgetTester t) async => t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    k6 = await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
    );
    bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
  });

  var minute = 0;
  Future<Cup> logCup(
    WidgetTester t, {
    double dose = 16,
    int grind = 100,
    double? grade,
    Set<CupFlag> flags = const {},
  }) async => (await t.runAsync(
    () => getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 11, 25, 8, minute++),
        values: {
          'dose_g': dose,
          'water_g': 250.0,
          'grinder': k6.id,
          'grind_setting': grind,
          'total_time_s': 180,
        },
        variables: parseVariables(jsonDecode(v60.variablesJson) as List),
        tasting: Tasting(grade: grade, flags: flags),
      ),
    ),
  ))!;

  Future<void> openApp(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  Future<void> toBrew(WidgetTester t) async {
    await t.tap(find.byTooltip('Log a cup'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('method-v60')));
    await t.pumpAndSettle();
  }

  bool selected(WidgetTester t, String kind) =>
      t.widget<ChoiceChip>(find.byKey(ValueKey('start-$kind'))).selected;

  ValueTile tile(WidgetTester t, String key) => t.widget<ValueTile>(
    find.descendant(
      of: find.byKey(ValueKey('field-$key')),
      matching: find.byType(ValueTile),
    ),
  );

  Future<void> typeInto(WidgetTester t, String key, String digits) async {
    await t.tap(find.byKey(ValueKey('field-$key')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in digits.split('')) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
  }

  testDialWidgets('chips offer last, recipe and blank; last is the default', (
    t,
  ) async {
    await seed(t);
    await logCup(t);
    await openApp(t);
    await toBrew(t);

    expect(find.byKey(const ValueKey('start-best')), findsNothing);
    expect(find.byKey(const ValueKey('start-suggestion')), findsNothing);
    expect(selected(t, 'last'), isTrue);
    expect(find.text('Same as your last cup of this bag'), findsOneWidget);
    expect(tile(t, 'dose_g').value, '16.0');

    await t.tap(find.byKey(const ValueKey('start-recipe')));
    await t.pumpAndSettle();
    expect(selected(t, 'recipe'), isTrue);
    expect(find.text('Double bloom + single pour'), findsOneWidget);
    expect(tile(t, 'dose_g').value, '15.0');

    await t.tap(find.byKey(const ValueKey('start-blank')));
    await t.pumpAndSettle();
    expect(find.text('Method defaults'), findsOneWidget);
  });

  testDialWidgets('what changed is highlighted; two changes warn', (t) async {
    await seed(t);
    await logCup(t);
    await openApp(t);
    await toBrew(t);
    expect(tile(t, 'dose_g').highlighted, isFalse);

    await typeInto(t, 'dose_g', '17');
    expect(tile(t, 'dose_g').highlighted, isTrue);
    expect(tile(t, 'water_g').highlighted, isFalse);
    expect(find.byKey(const ValueKey('multi-change-warning')), findsNothing);

    await typeInto(t, 'water_g', '300');
    expect(find.byKey(const ValueKey('multi-change-warning')), findsOneWidget);
    expect(
      find.text(
        '2 things changed from the start: the next suggestion will be less '
        'sure.',
      ),
      findsOneWidget,
    );

    // Going back to the start clears it.
    await t.tap(find.byKey(const ValueKey('start-last')));
    await t.pumpAndSettle();
    expect(tile(t, 'dose_g').highlighted, isFalse);
    expect(find.byKey(const ValueKey('multi-change-warning')), findsNothing);
  });

  testDialWidgets('a picked suggestion is the next start; saving follows it', (
    t,
  ) async {
    await seed(t);
    final before = await logCup(
      t,
      dose: 15,
      grade: 3,
      flags: {CupFlag.sour, CupFlag.light},
    );
    await t.runAsync(() async {
      final service = getIt<SuggestionService>();
      await service.choose(before, (await service.forCup(before)).first);
    });
    await openApp(t);
    await toBrew(t);

    expect(selected(t, 'suggestion'), isTrue);
    expect(find.text('Grind finer, to 1.36'), findsOneWidget);
    expect(tile(t, 'grind_setting').value, '1.36');
    // The suggestion's one change is not a change of this brew.
    expect(tile(t, 'grind_setting').highlighted, isFalse);

    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('taste-grade')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();

    final cups = (await t.runAsync(getIt<CupsRepository>().all))!;
    final after = cups.firstWhere((c) => c.id != before.id);
    expect(after.startKind, StartKind.suggestion);
    expect(after.grindSetting, 96);
    final s = (await t.runAsync(getIt<SuggestionsRepository>().all))!.single;
    expect(s.followedByCupId, after.id);
  });

  testDialWidgets('the best recipe is pinned on the bean and its bag', (
    t,
  ) async {
    await seed(t);
    await logCup(t, grind: 96, grade: 4);
    await logCup(t, grind: 96, grade: 4.5);
    await logCup(t, grind: 100, grade: 5);
    await openApp(t);
    await t.tap(find.text('Beans').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();

    expect(find.text('Best recipe'), findsOneWidget);
    // Bean level and bag level.
    expect(find.byType(BestRecipeTile), findsNWidgets(2));
    expect(find.text('V60 · 4.25 over 2 cups'), findsNWidgets(2));
    expect(find.text('1.36 · 16 g → 250 g'), findsNWidgets(2));

    await t.tap(find.text('Brew it').first);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('log-next')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();
    final cups = (await t.runAsync(getIt<CupsRepository>().all))!;
    final latest = cups.reduce(
      (a, b) => a.createdAt.isAfter(b.createdAt) ? a : b,
    );
    expect(latest.startKind, StartKind.best);
    expect(latest.grindSetting, 96);
  });
}
