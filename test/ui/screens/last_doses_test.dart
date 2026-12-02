import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';
import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/ui/components/inputs/value_tile.dart';
import 'package:dial/ui/components/last_doses_banner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../components/inputs/harness.dart';

void main() {
  group('LastDosesBanner', () {
    const filter = [
      LastDoseOption(
        cups: 2,
        doseG: 19,
        waterG: 304,
        leftoverG: 0,
        grindHint: 1,
      ),
      LastDoseOption(
        cups: 3,
        doseG: 12.7,
        waterG: 203,
        leftoverG: 0,
        grindHint: -1,
      ),
      LastDoseOption(
        cups: 2,
        doseG: 15,
        waterG: 240,
        leftoverG: 8,
        asUsual: true,
      ),
    ];

    testWidgets('filter options, their water and grind hints', (t) async {
      LastDoseOption? picked;
      await pumpComponent(
        t,
        LastDosesBanner(
          method: 'V60',
          options: filter,
          espresso: false,
          onPick: (o) => picked = o,
        ),
      );
      expect(find.text('Finish the bag on V60'), findsOneWidget);
      expect(find.text('2 × 19 g'), findsOneWidget);
      expect(find.text('304 g water · a touch coarser'), findsOneWidget);
      expect(find.text('3 × 12.7 g'), findsOneWidget);
      expect(find.text('203 g water · a touch finer'), findsOneWidget);
      expect(find.text('As usual: 2 × 15 g, 8 g left'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('last-dose-1')));
      expect(picked, same(filter[1]));
    });

    testWidgets('espresso, in French', (t) async {
      await pumpComponent(
        t,
        const LastDosesBanner(
          method: 'Espresso',
          options: [
            LastDoseOption(
              cups: 2,
              doseG: 18,
              waterG: 36,
              leftoverG: 2,
              asUsual: true,
            ),
          ],
          espresso: true,
        ),
        locale: const Locale('fr'),
      );
      expect(find.text('Finir le sachet en Espresso'), findsOneWidget);
      expect(find.text('2 extractions restantes, 2 g en trop'), findsOneWidget);
      expect(find.text('36 g en tasse'), findsOneWidget);
    });
  });

  group('on the bag', () {
    setUp(setupTestLocator);
    tearDown(() => getIt.reset());

    testDialWidgets('the banner shows under 3 doses; a chip prefills the log', (
      t,
    ) async {
      final bag = (await t.runAsync(() async {
        final catalog = getIt<SeedCatalog>();
        await getIt<SeedImporter>().run(catalog);
        final k6 = await getIt<GearRepository>().insert(
          GearDraft.fromPreset(
            catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
            french: false,
          ).toCompanion(),
        );
        final r = await getIt<RoastersRepository>().create(name: 'Belleville');
        final bean = await getIt<BeansRepository>().insert(
          BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
        );
        final bag = await getIt<BagsRepository>().create(
          beanId: bean.id,
          roastDate: DateTime(2026, 11, 20),
          initialWeightG: 53,
        );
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
        return bag;
      }))!;
      getIt<SettingsStore>().locale.value = const Locale('en');
      await t.pumpWidget(const DialApp());
      await t.pumpAndSettle();
      await t.tap(find.text('Beans').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Kenya'));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('last-doses')), findsOneWidget);
      // Centre it: the log button floats over the bottom of the list.
      final chip = find.byKey(const ValueKey('last-dose-0'));
      expect(
        find.descendant(of: chip, matching: find.text('2 × 19 g')),
        findsOneWidget,
      );
      await Scrollable.ensureVisible(t.element(chip), alignment: 0.5);
      await t.pumpAndSettle();
      await t.tap(chip);
      await t.pumpAndSettle();

      String? tileValue(String key) => t
          .widget<ValueTile>(
            find.descendant(
              of: find.byKey(ValueKey('field-$key')),
              matching: find.byType(ValueTile),
            ),
          )
          .value;
      expect(tileValue('dose_g'), '19.0');
      expect(tileValue('water_g'), '304');

      await t.tap(find.byKey(const ValueKey('log-next')));
      await passResult(t);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('log-save')));
      await t.pumpAndSettle();
      expect(
        await t.runAsync(() => getIt<StockRepository>().remainingG(bag.id)),
        19,
      );
    });
  });
}
