import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/links.dart';
import 'package:dial/core/quick_actions_gateway.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/shelf_bag_tile.dart';
import 'package:dial/ui/screens/log/log_cup_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import 'quick_log_test.dart' show FakeQuickActions;

/// Home (the journal tab) with bags but no cups yet: it must show the bags
/// and never ask for a bag again.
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

  Future<void> seedCatalog(WidgetTester t) =>
      db(t, () => getIt<SeedImporter>().run(getIt<SeedCatalog>()));

  Future<Bag> createBag(String bean) async {
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    final b = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: bean),
    );
    return getIt<BagsRepository>().create(
      beanId: b.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  }

  Future<Bag> addBag(WidgetTester t, String bean) =>
      db(t, () => createBag(bean));

  /// Lets drift's query stream emit, then rebuilds.
  Future<void> settle(WidgetTester t) async {
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await settle(t);
  }

  testDialWidgets('a bag and no cups: home shows the bag, not "add a bag"', (
    t,
  ) async {
    await seedCatalog(t);
    await addBag(t, 'Kenya');
    await openApp(t);

    expect(find.text('Your first cup starts with a bag'), findsNothing);
    expect(find.byType(ShelfBagTile), findsOneWidget);
    expect(find.text('Kenya'), findsOneWidget);
    expect(find.text('250 g left of 250 g'), findsOneWidget);
    expect(find.text('No cups yet. Tap a bag to log your first.'), findsOne);
  });

  testDialWidgets('a bag added while the app runs reaches home at once', (
    t,
  ) async {
    await seedCatalog(t);
    await openApp(t);
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);

    // Written from the app's own zone, as the add-bag sheet does.
    final bag = await createBag('Kenya');
    await t.pumpAndSettle();

    expect(find.text('Your first cup starts with a bag'), findsNothing);
    expect(find.text('Kenya'), findsOneWidget);
    // The app icon's quick actions follow too.
    expect(
      [for (final a in quick.actions) a.type],
      [const LogLink().shortcut, LogLink(bag.id).shortcut],
    );
  });

  testDialWidgets('tapping a bag on home opens the log sheet on it', (t) async {
    await seedCatalog(t);
    final bag = await addBag(t, 'Kenya');
    await openApp(t);

    await t.tap(find.byType(ShelfBagTile));
    await settle(t);

    final sheet = t.widget<LogCupSheet>(find.byType(LogCupSheet));
    expect(sheet.bagId, bag.id);
  });
}
