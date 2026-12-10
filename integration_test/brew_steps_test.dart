import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// The pour steps between the recipe and the result, on a real device
/// with the real wakelock plugin.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  useDeviceDatabaseSnapshot();

  testWidgets('V60: recipe, pour steps, result, saved', (tester) async {
    final k6 = getIt<SeedCatalog>().gearPresets.firstWhere(
      (p) => p.code == 'kingrinder_k6',
    );
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(k6, french: false).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(name: 'Steps');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Steps bean'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('method-v60')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await waitFor(tester, find.byKey(const ValueKey('brew-steps')));

    // The default recipe (double bloom + single pour) at 15 g / 250 g.
    expect(find.text('Bloom 1'), findsOneWidget);
    expect(find.text('+30 g → 30 g'), findsOneWidget);
    expect(find.text('+190 g → 250 g'), findsOneWidget);
    expect(find.text('Aim to finish by 3:30'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('log-next')));
    await waitFor(tester, find.byKey(const ValueKey('result-hint')));
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await waitFor(tester, find.byKey(const ValueKey('log-save')));
    await tester.tap(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.text('Cup logged'));

    final cups = await getIt<CupsRepository>().all();
    final cup = cups.singleWhere((c) => c.bagId == bag.id);
    expect(cup.doseG, 15);
    expect(cup.totalTimeS, 210);
  });

  testWidgets("Hoffmann's 1 cup V60: credited guide, named steps, saved", (
    tester,
  ) async {
    final k6 = getIt<SeedCatalog>().gearPresets.firstWhere(
      (p) => p.code == 'kingrinder_k6',
    );
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(k6, french: false).toCompanion(),
    );
    final roaster = await getIt<RoastersRepository>().create(name: 'Famous');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'Famous bean'),
    );
    final bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );

    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    final openRecipes = find.byKey(const ValueKey('open-recipes'));
    await tester.ensureVisible(openRecipes);
    await tester.tap(openRecipes);
    await tester.pumpAndSettle();
    final recipeTile = find.byKey(const ValueKey('recipe-v60_hoffmann_1cup'));
    await waitFor(tester, recipeTile);
    await tester.ensureVisible(recipeTile);
    await tester.pumpAndSettle();
    await tester.tap(recipeTile);
    await tester.pumpAndSettle();

    // Credited, at the published 15 g / 250 g and boiling water.
    expect(find.text('By James Hoffmann'), findsOneWidget);
    expect(
      find.text('As published: 15 g of coffee, 250 g of water at 100 °C'),
      findsOneWidget,
    );
    expect(find.text('15 g of coffee'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('guide-brew')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('log-next')));
    await waitFor(tester, find.byKey(const ValueKey('brew-steps')));

    // The recipe's own step names and its five 50 g pours.
    expect(find.text('Bloom, then swirl'), findsOneWidget);
    expect(find.text('+50 g → 50 g'), findsOneWidget);
    expect(find.text('+50 g → 250 g'), findsOneWidget);
    final swirl = find.text('Gentle swirl');
    await tester.ensureVisible(swirl);
    expect(swirl, findsOneWidget);

    await passResult(tester);
    await tester.tap(find.byKey(const ValueKey('log-save')));
    await waitFor(tester, find.text('Cup logged'));

    final cups = await getIt<CupsRepository>().all();
    final cup = cups.singleWhere((c) => c.bagId == bag.id);
    final recipe = await getIt<RecipesRepository>().byCode('v60_hoffmann_1cup');
    expect(cup.startRefId, recipe!.id);
    expect(cup.doseG, 15);
    expect(cup.waterOrYieldG, 250);
  });
}
