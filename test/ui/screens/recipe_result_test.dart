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
import 'package:dial/ui/components/suggestion_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

/// The log flow sets the recipe first, then records what the brew did:
/// the 2 December shot (Classic 1:2 pulled to 45 g) must not become a
/// 1:2.5 recipe, nor be told to run longer.
void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> seed(WidgetTester t) => t.runAsync(() async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Anom');
    await getIt<BagsRepository>().create(
      beanId: (await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: 'Hermosa'),
      )).id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  });

  Future<void> tap(WidgetTester t, Finder f) async {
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
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> enter(WidgetTester t, String tile, String text) async {
    await tap(t, find.byKey(ValueKey(tile)));
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in text.split('')) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.pump();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
  }

  testDialWidgets('a shot run long: result apart, stop at the target first', (
    t,
  ) async {
    await seed(t);
    await openApp(t);
    await tap(t, find.byTooltip('Log a cup'));
    await tap(t, find.byKey(const ValueKey('method-espresso')));

    // Step 2: the recipe and its targets.
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Target yield'), findsOneWidget);
    expect(find.text('Target time'), findsOneWidget);
    expect(find.text('Ratio 1:2.0'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-next')));

    // Step 3: what came out, against the targets.
    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.text('What did you get?'), findsOneWidget);
    expect(find.text('Target 36 g'), findsOneWidget);
    expect(find.text('On target'), findsOneWidget);
    await enter(t, 'actual-yield_g', '45');
    await enter(t, 'actual-time_s', '36');
    expect(
      find.text('9 g past the target: ratio 1:2.5 instead of 1:2.0'),
      findsOneWidget,
    );
    // On pace for 45 g: the time alone is not flagged.
    expect(find.byKey(const ValueKey('result-off')), findsOneWidget);

    // Back to the recipe: still 1:2.
    await tap(t, find.byTooltip('Back'));
    expect(find.text('Ratio 1:2.0'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-next')));
    await tap(t, find.byKey(const ValueKey('log-next')));

    // Step 4: bitter and heavy, as tasted.
    expect(find.text('Step 4 of 4'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('flag-bitter')));
    await tap(t, find.byKey(const ValueKey('flag-heavy')));
    await tap(t, find.byKey(const ValueKey('log-save')));

    final cup = (await t.runAsync(getIt<CupsRepository>().all))!.single;
    expect(cup.targetOutG, 36);
    expect(cup.waterOrYieldG, 45);
    expect(cup.totalTimeS, 36);

    final first = find.byKey(const ValueKey('suggestion-0'));
    expect(
      find.descendant(
        of: first,
        matching: find.text("Stop at the recipe's 36 g"),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: first,
        matching: find.text(
          '45 g pulled for a 36 g target. '
          'The taste agrees (Bitter + Heavy)',
        ),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Longer shot'), findsNothing);
    expect(find.byType(SuggestionCard), findsWidgets);
  });

  testDialWidgets('French: recipe targets and the result step', (t) async {
    await seed(t);
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Noter une tasse'));
    await tap(t, find.byKey(const ValueKey('method-espresso')));
    expect(find.text('Rendement visé'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('log-next')));
    expect(find.text("Qu'avez-vous obtenu ?"), findsOneWidget);
    expect(find.text('Rendement obtenu'), findsOneWidget);
    expect(find.text('Dans la cible'), findsOneWidget);
  });
}
