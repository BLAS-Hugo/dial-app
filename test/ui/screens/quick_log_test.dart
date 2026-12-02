import 'dart:convert';

import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/links.dart';
import 'package:dial/core/quick_actions_gateway.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/ui/components/inputs/chips.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

/// Records the actions and lets the test fire one, as the OS would.
class FakeQuickActions extends QuickActionsGateway {
  void Function(String type)? handler;
  List<QuickAction> actions = const [];

  @override
  Future<void> start(void Function(String type) onAction) async =>
      handler = onAction;

  @override
  Future<void> setActions(List<QuickAction> actions) async =>
      this.actions = actions;
}

void main() {
  late FakeQuickActions quick;

  setUp(() {
    setupTestLocator();
    quick = FakeQuickActions();
    getIt
      ..unregister<QuickActionsGateway>()
      ..registerSingleton<QuickActionsGateway>(quick);
  });
  tearDown(() => getIt.reset());

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  /// Kenya (one espresso logged), then Brazil, the newest bag.
  Future<({Bag kenya, Bag brazil})> seed(WidgetTester t) => db(t, () async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    final k6 = await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    Future<Bag> bag(String name) async => getIt<BagsRepository>().create(
      beanId: (await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: name),
      )).id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final kenya = await bag('Kenya');
    final espresso = (await getIt<MethodsRepository>().byCode('espresso'))!;
    await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: kenya.id,
        methodId: espresso.id,
        brewedAt: DateTime(2026, 11, 25, 8),
        values: {
          'dose_g': 18.0,
          'yield_g': 36.0,
          'time_s': 28,
          'grinder': k6.id,
          'grind_setting': 40,
          'drink_type': 'espresso',
        },
        variables: parseVariables(jsonDecode(espresso.variablesJson) as List),
      ),
    );
    // UUID v7 ids only sort across milliseconds: keep "newest bag" exact.
    await Future<void>.delayed(const Duration(milliseconds: 2));
    return (kenya: kenya, brazil: await bag('Brazil'));
  });

  Future<void> openApp(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  /// On the brew step of [method] (the method chips are on step 1).
  void expectBrewing(String method) {
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text(method), findsWidgets);
    expect(find.byType(MethodChip), findsNothing);
  }

  testDialWidgets('a link to a bag opens the sheet on it, at its method', (
    t,
  ) async {
    final (:kenya, brazil: _) = await seed(t);
    await openApp(t);
    // What the engine sends a running app for dial://app/log/<id>.
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {
          'location': LogLink(kenya.id).uri.toString(),
        }),
      ),
      (_) {},
    );
    await t.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expectBrewing('Espresso');
    expect(find.text('Target yield'), findsOneWidget);
    expect(find.text('Brazil'), findsNothing);
  });

  testDialWidgets('a link to a bag without cups stops at the method', (
    t,
  ) async {
    final (kenya: _, :brazil) = await seed(t);
    await openApp(t);
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': '/log/${brazil.id}'}),
      ),
      (_) {},
    );
    await t.pumpAndSettle();
    expect(find.text('What are you brewing?'), findsOneWidget);
    expect(find.text('Brazil'), findsOneWidget);
    expect(
      t
          .widgetList<MethodChip>(find.byType(MethodChip))
          .where((c) => c.selected),
      isEmpty,
    );
  });

  testDialWidgets('launched from a link: the journal with the sheet on top', (
    t,
  ) async {
    final (:kenya, brazil: _) = await seed(t);
    t.platformDispatcher.defaultRouteNameTestValue = LogLink(kenya.id).uri
        .toString();
    addTearDown(t.platformDispatcher.clearDefaultRouteNameTestValue);
    await openApp(t);
    expect(find.byType(BottomSheet), findsOneWidget);
    expectBrewing('Espresso');

    // Log it: the sheet closes on the journal, which says so.
    final save = find.byKey(const ValueKey('log-next'));
    await t.ensureVisible(save);
    await t.tap(save);
    await passResult(t);
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Cup logged'), findsOneWidget);
    final cups = await db(t, getIt<CupsRepository>().all);
    expect(cups.where((c) => c.bagId == kenya.id), hasLength(2));
  });

  testDialWidgets('quick actions: log a cup, then one per open bag', (t) async {
    final (:kenya, :brazil) = await seed(t);
    await openApp(t);
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
    // Open bags first (Kenya has a cup), as in the log sheet.
    expect(quick.actions, [
      (type: 'log', title: 'Log a cup'),
      (type: 'log:${kenya.id}', title: 'Log Kenya'),
      (type: 'log:${brazil.id}', title: 'Log Brazil'),
    ]);

    quick.handler!('log:${kenya.id}');
    await t.pumpAndSettle();
    expectBrewing('Espresso');

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    quick.handler!('log');
    await t.pumpAndSettle();
    expect(find.text('What are you brewing?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('log-bag')),
        matching: find.text('Kenya'),
      ),
      findsOneWidget,
      reason: 'the newest open bag',
    );

    quick.handler!('unknown');
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testDialWidgets('quick action titles follow the language', (t) async {
    await seed(t);
    await openApp(t);
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
    expect(quick.actions.first.title, 'Noter une tasse');
    expect(quick.actions[1].title, 'Noter Kenya');
  });
}
