import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/screen_awake_gateway.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/recipes/brew_plan.dart';
import 'package:dial/ui/components/brew_steps_list.dart';
import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  late List<bool> awake;

  setUp(() {
    setupTestLocator();
    awake = [];
    getIt
      ..unregister<ScreenAwakeGateway>()
      ..registerSingleton(
        ScreenAwakeGateway(toggle: (on) async => awake.add(on)),
      );
  });
  tearDown(() => getIt.reset());

  Future<void> seed(WidgetTester t) => t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    final k6 = catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6');
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(k6, french: false).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    await getIt<BagsRepository>().create(
      beanId: (await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
      )).id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  });

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> toSteps(WidgetTester t, {String locale = 'en'}) async {
    await seed(t);
    getIt<SettingsStore>().locale.value = Locale(locale);
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await tap(
      t,
      find.byTooltip(locale == 'fr' ? 'Noter une tasse' : 'Log a cup'),
    );
    await tap(t, find.byKey(const ValueKey('method-v60')));
    await tap(t, find.byKey(const ValueKey('log-next')));
  }

  testDialWidgets("a named recipe's steps keep its names: Hoffmann 1 cup", (
    t,
  ) async {
    await seed(t);
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await tap(t, find.text('Gear'));
    await tap(t, find.byKey(const ValueKey('open-recipes')));
    await tap(t, find.byKey(const ValueKey('recipe-v60_hoffmann_1cup')));
    expect(find.text('By James Hoffmann'), findsOneWidget);
    expect(find.text('15 g of coffee'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('guide-brew')));
    await tap(t, find.byKey(const ValueKey('log-next')));

    expect(find.byKey(const ValueKey('brew-steps')), findsOneWidget);
    expect(find.text('Bloom, then swirl'), findsOneWidget);
    expect(find.text('+50 g → 50 g'), findsOneWidget);
    expect(find.text('Pour 4'), findsOneWidget);
    expect(find.text('+50 g → 250 g'), findsOneWidget);
    await t.ensureVisible(find.text('Gentle swirl'));
    expect(find.text('Gentle swirl'), findsOneWidget);
  });

  testDialWidgets('V60: the default recipe as steps, then the result', (
    t,
  ) async {
    await toSteps(t);
    expect(find.text('Brew'), findsOneWidget);
    // Default V60 recipe: double bloom + single pour, 15 g for 250 g.
    expect(find.byKey(const ValueKey('brew-summary')), findsOneWidget);
    expect(find.textContaining('1.40'), findsOneWidget);
    expect(find.text('Bloom 1'), findsOneWidget);
    expect(find.text('Bloom 2'), findsOneWidget);
    expect(find.text('Main pour'), findsOneWidget);
    expect(find.text('0:45'), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('+30 g → 30 g'), findsOneWidget);
    expect(find.text('+30 g → 60 g'), findsOneWidget);
    expect(find.text('+190 g → 250 g'), findsOneWidget);
    expect(find.text('Aim to finish by 3:30'), findsOneWidget);
    // No clock or start button: the scale times the brew.
    expect(find.text('Start'), findsNothing);
    expect(awake, [true]);

    await tap(t, find.byKey(const ValueKey('log-next')));
    expect(find.text('What did you get?'), findsOneWidget);
    expect(awake, [true, false]);

    // Back from the result shows the steps again.
    await tap(t, find.byTooltip('Back'));
    expect(find.byKey(const ValueKey('brew-steps')), findsOneWidget);
    expect(find.text('Brew'), findsOneWidget);
  });

  testDialWidgets('steps in French', (t) async {
    await toSteps(t, locale: 'fr');
    expect(find.text('Infusion'), findsOneWidget);
    expect(find.text('Versement principal'), findsOneWidget);
    expect(find.text('Visez une fin à 3:30'), findsOneWidget);
    expect(find.textContaining('Faire tourner'), findsWidgets);
  });

  testWidgets('steps without recipe names are numbered', (t) async {
    const plan = BrewPlan(
      doseG: 15,
      waterG: 250,
      steps: [
        BrewStep(kind: BrewStepKind.bloom, atS: 0, addG: 30, toG: 30),
        BrewStep(kind: BrewStepKind.pour, atS: 40, addG: 110, toG: 140),
        BrewStep(kind: BrewStepKind.pour, atS: 80, addG: 110, toG: 250),
        BrewStep(kind: BrewStepKind.closeValve, atS: 100),
      ],
    );
    await t.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: BrewStepsList(plan: plan)),
      ),
    );
    expect(find.text('Bloom'), findsOneWidget);
    expect(find.text('Pour 1'), findsOneWidget);
    expect(find.text('Pour 2'), findsOneWidget);
    expect(find.text('Close the valve'), findsOneWidget);
    expect(find.text('+110 g → 250 g'), findsOneWidget);
  });
}
