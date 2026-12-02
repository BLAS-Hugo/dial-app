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
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> seed(WidgetTester t) => t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    for (final code in ['kingrinder_k6', 'ninja_luxe_cafe']) {
      await getIt<GearRepository>().insert(
        GearDraft.fromPreset(
          catalog.gearPresets.firstWhere((p) => p.code == code),
          french: false,
        ).toCompanion(),
      );
    }
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    await getIt<BagsRepository>().create(
      beanId: (await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
      )).id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  });

  Finder inSheet(Finder f) => find.descendant(
    of: find.byType(BottomSheet),
    matching: f,
    skipOffstage: false,
  );

  Future<void> reveal(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        f,
        150,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await reveal(t, f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> typeNumber(WidgetTester t, String field, String digits) async {
    await tap(t, find.text(field));
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in digits.split('')) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
  }

  Future<void> openLog(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Log a cup'));
  }

  Future<void> pickChoice(WidgetTester t, String field, String option) async {
    await tap(t, find.text(field));
    final search = find.byType(TextField);
    if (search.evaluate().isNotEmpty) {
      await t.enterText(
        search.last,
        option.length > 4 ? option.substring(0, 4) : option,
      );
      await t.pumpAndSettle();
    }
    await t.tap(find.text(option).last);
    await t.pumpAndSettle();
  }

  testDialWidgets('no drink or milk fields on a filter method', (t) async {
    await seed(t);
    await openLog(t);
    await tap(t, find.byKey(const ValueKey('method-v60')));
    expect(inSheet(find.text('Drink')), findsNothing);
    expect(inSheet(find.text('Milk')), findsNothing);
    expect(inSheet(find.text('Milk amount')), findsNothing);
  });

  testDialWidgets('milk fields only once the drink has milk', (t) async {
    await seed(t);
    await openLog(t);
    await tap(t, find.byKey(const ValueKey('method-espresso')));
    await reveal(t, find.text('Drink'));
    expect(inSheet(find.text('Milk')), findsNothing);
    expect(inSheet(find.text('Frother')), findsNothing);

    await pickChoice(t, 'Drink', 'Americano');
    expect(inSheet(find.text('Milk')), findsNothing);

    await pickChoice(t, 'Drink', 'Flat white');
    expect(inSheet(find.text('Milk')), findsOneWidget);
    expect(inSheet(find.text('Milk amount')), findsOneWidget);
    expect(inSheet(find.text('Frother')), findsOneWidget);

    // Back to a plain shot: the milk fields go away again.
    await pickChoice(t, 'Drink', 'Espresso');
    expect(inSheet(find.text('Milk')), findsNothing);
  });

  testDialWidgets('log a flat white with oat milk; the journal says so', (
    t,
  ) async {
    await seed(t);
    await openLog(t);
    await tap(t, find.byKey(const ValueKey('method-espresso')));
    await pickChoice(t, 'Drink', 'Flat white');
    await pickChoice(t, 'Milk', 'Oat');
    await typeNumber(t, 'Milk amount', '150');
    await typeNumber(t, 'Grind', '12');

    await tap(t, find.byKey(const ValueKey('log-next')));
    await passResult(t);
    await tap(t, find.byKey(const ValueKey('log-save')));
    final cup = (await t.runAsync(getIt<CupsRepository>().all))!.single;
    expect(cup.drinkType, 'flat_white');
    expect(cup.milkType, 'oat');
    expect(cup.milkG, 150);

    if (find.byKey(const ValueKey('log-done')).evaluate().isNotEmpty) {
      await tap(t, find.byKey(const ValueKey('log-done')));
    }
    expect(find.textContaining('Flat white, oat 150 g'), findsOneWidget);
  });
}
