import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/inputs/value_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fixtures/prior_beans.dart';
import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> openV60(WidgetTester t, {String lang = 'en'}) async {
    getIt<SettingsStore>().locale.value = Locale(lang);
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(lang == 'en' ? 'Log a cup' : 'Noter une tasse'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('method-v60')));
    await t.pumpAndSettle();
  }

  String? tile(WidgetTester t, String key) => t
      .widget<ValueTile>(
        find.descendant(
          of: find.byKey(ValueKey('field-$key')),
          matching: find.byType(ValueTile),
        ),
      )
      .value;

  bool selected(WidgetTester t, String kind) =>
      t.widget<ChoiceChip>(find.byKey(ValueKey('start-$kind'))).selected;

  testDialWidgets('a new bag of a similar bean starts from it', (t) async {
    await t.runAsync(() async {
      await getIt<SeedImporter>().run(getIt<SeedCatalog>());
      await seedPriorBeans();
    });
    await openV60(t);

    expect(selected(t, 'similar'), isTrue);
    expect(
      find.text('New bag: starts from what worked for Kenya'),
      findsOneWidget,
    );
    // The recipe's 15 g → 250 g, at 110 clicks (the last V60 cup, the
    // Brazil), moved 3/7 of the way to the Kenya's 16 g → 256 g at 92.
    expect(tile(t, 'dose_g'), '15.4');
    expect(tile(t, 'water_g'), '252');
    expect(tile(t, 'grind_setting'), '1.42');
    // Nothing changed from the start yet.
    expect(find.byKey(const ValueKey('multi-change-warning')), findsNothing);

    // The recipe is still one tap away.
    await t.tap(find.byKey(const ValueKey('start-recipe')));
    await t.pumpAndSettle();
    expect(tile(t, 'dose_g'), '15.0');

    await t.tap(find.byKey(const ValueKey('start-similar')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('log-save')));
    await t.pumpAndSettle();
    final cups = await t.runAsync(getIt<CupsRepository>().all);
    final cup = cups!.firstWhere((c) => c.doseG == 15.4);
    expect(cup.startKind, StartKind.similar);
    expect(cup.waterOrYieldG, 252);
  });

  testDialWidgets('no similar start without a similar past bean', (t) async {
    await t.runAsync(() async {
      await getIt<SeedImporter>().run(getIt<SeedCatalog>());
      await seedPriorBeans(
        newBean: (process: 'honey', step: 3, country: 'CO', roaster: 'other'),
      );
    });
    await openV60(t);
    expect(find.byKey(const ValueKey('start-similar')), findsNothing);
  });

  testDialWidgets('French', (t) async {
    await t.runAsync(() async {
      await getIt<SeedImporter>().run(getIt<SeedCatalog>());
      await seedPriorBeans();
    });
    await openV60(t, lang: 'fr');
    expect(find.text('Cafés proches'), findsOneWidget);
    expect(
      find.text('Nouveau sachet : part de ce qui a marché pour Kenya'),
      findsOneWidget,
    );
  });
}
