import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:dial/domain/recipes/brew_plan.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:dial/ui/screens/log/log_cup_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late Bag bag;
  late Cup first;
  late StockRepository stock;
  late CupsRepository cups;
  final now = DateTime(2026, 12, 2, 9);

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    stock = getIt<StockRepository>();
    cups = getIt<CupsRepository>();
    final r = await getIt<RoastersRepository>().create(name: 'R');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
    );
    bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    first = await getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: v60.id,
        brewedAt: DateTime(2026, 12, 1, 8),
        variables: parseVariables(jsonDecode(v60.variablesJson) as List),
        values: const {
          'dose_g': 16.0,
          'water_g': 260.0,
          'grind_setting': 90,
          'total_time_s': 200,
        },
        tasting: const Tasting(
          grade: 4.5,
          flags: {CupFlag.bitter},
          flavours: {'cocoa'},
        ),
      ),
    );
  });
  tearDown(() => getIt.reset());

  test('duplicate copies the recipe but not the tasting', () async {
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: false);
    expect(c.step.value, 2);
    expect(c.values.value['dose_g'], 16.0);
    expect(c.values.value['grind_setting'], 90);
    expect(c.tasting.value.isEmpty, isTrue);

    final again = (await c.save())!;
    expect(again.id, isNot(first.id));
    expect(again.brewedAt, now);
    expect(again.doseG, 16);
    expect(again.grade, isNull);
    expect(again.flags, 0);
    expect(again.startKind, StartKind.last);
    expect(again.startRefId, first.id);
    expect(await cups.flavours(again.id), isEmpty);
    expect(await stock.remainingG(bag.id), 250 - 32);
    c.dispose();
  });

  test('edit keeps the tasting and the date, re-books the dose', () async {
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: true);
    expect(c.tasting.value.grade, 4.5);
    expect(c.tasting.value.flavours, {'cocoa'});
    c.setValue('dose_g', 18.0);
    final edited = (await c.save())!;
    expect(edited.id, first.id);
    expect(edited.brewedAt, first.brewedAt);
    expect(edited.grade, 4.5);
    expect(await cups.flavours(first.id), {'cocoa'});
    expect(await stock.remainingG(bag.id), 232);
    expect(await cups.all(), hasLength(1));
    c.dispose();
  });

  test('a finished bag stays editable', () async {
    await getIt<BagsRepository>().finish(bag.id);
    final c = LogCupController(clock: () => now);
    await c.startFrom(first, edit: true);
    expect(c.selectedBag?.bag.id, bag.id);
    c.dispose();
  });

  test('journal entries carry bean, roaster, method and flavours', () async {
    final entries = await cups.watchEntries().first;
    final e = entries.single;
    expect(e.bean!.name, 'Kenya');
    expect(e.roaster!.name, 'R');
    expect(e.method!.code, 'v60');
    expect(e.flavours, {'cocoa'});

    await cups.setExcluded(first.id, excluded: true);
    expect((await cups.watchEntry(first.id).first)!.cup.excluded, isTrue);
    await getIt<CupLogService>().delete(first.id);
    expect(await cups.watchEntry(first.id).first, isNull);
  });

  group('recipe, then result', () {
    late MethodDefinition espresso;
    setUp(() async {
      espresso = (await getIt<MethodsRepository>().byCode('espresso'))!;
    });

    test('a 45 g shot is recorded as the result, not the recipe', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(espresso);
      c.setValue('grind_setting', 32);
      expect(c.step.value, LogCupController.recipeStep);
      expect(c.totalSteps.value, 4);
      // Classic 1:2 by default: 18 g → 36 g in 25–32 s.
      expect(c.values.value['yield_g'], 36.0);
      expect(c.values.value['time_s'], 29);

      expect(await c.next(), isTrue, reason: '${c.errors.value}');
      expect(c.step.value, LogCupController.resultStep);
      expect(c.results.value.map((v) => v.key), ['yield_g', 'time_s']);
      // Untouched results are the targets.
      expect(c.measured.value, {'yield_g': 36.0, 'time_s': 29});

      c
        ..setActual('yield_g', 45.0)
        ..setActual('time_s', 36);
      expect(c.values.value['yield_g'], 36.0, reason: 'recipe untouched');
      expect(await c.next(), isTrue);
      expect(c.step.value, LogCupController.tasteStep);
      expect(c.stepNumber.value, 4);

      final cup = (await c.save())!;
      expect(cup.targetOutG, 36);
      expect(cup.waterOrYieldG, 45);
      expect(cup.targetTimeS, 29);
      expect(cup.totalTimeS, 36);
      // Even untasted, the missed target is worth a suggestion.
      expect(c.step.value, LogCupController.savedStep);
      expect(c.options.value.first.towards, 'target');
      expect(c.options.value.first.to, 36);
      c.dispose();
    });

    test('back from the result keeps what you entered', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(espresso);
      c.setValue('grind_setting', 32);
      await c.next();
      c.setActual('yield_g', 40.0);
      c.back();
      expect(c.step.value, LogCupController.recipeStep);
      c.setValue('yield_g', 38.0);
      await c.next();
      // What you entered stays; what you didn't follows the new target.
      expect(c.measured.value['yield_g'], 40.0);
      c.back();
      c.setValue('time_s', 27);
      await c.next();
      expect(c.measured.value['time_s'], 27);
      c.dispose();
    });

    test('an impossible result is refused on the result step', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(espresso);
      c.setValue('grind_setting', 32);
      await c.next();
      c.setActual('time_s', 300);
      expect(await c.next(), isFalse);
      expect(c.actualErrors.value, {'time_s': 'range'});
      expect(c.step.value, LogCupController.resultStep);
      c.setActual('time_s', 36);
      expect(c.actualErrors.value, isEmpty);
      c.dispose();
    });

    test(
      'edit reads target and actual apart; a duplicate starts fresh',
      () async {
        final c = LogCupController(clock: () => now);
        await c.load();
        await c.pickMethod(espresso);
        c.setValue('grind_setting', 32);
        await c.next();
        c.setActual('yield_g', 45.0);
        await c.next();
        final cup = (await c.save())!;
        c.dispose();

        final edit = LogCupController(clock: () => now);
        await edit.startFrom(cup, edit: true);
        expect(edit.values.value['yield_g'], 36.0);
        expect(edit.actuals.value['yield_g'], 45.0);
        edit.dispose();

        final again = LogCupController(clock: () => now);
        await again.startFrom(cup, edit: false);
        expect(again.values.value['yield_g'], 36.0);
        expect(again.actuals.value, isEmpty);
        again.dispose();
      },
    );

    test('café cups have no result step', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(c.cafeMethod!);
      expect(c.hasResultStep.value, isFalse);
      expect(c.totalSteps.value, 3);
      c.setValue('drink_type', 'espresso');
      expect(await c.next(), isTrue);
      expect(c.step.value, LogCupController.tasteStep);
      expect(c.stepNumber.value, 3);
      c.back();
      expect(c.step.value, LogCupController.recipeStep);
      c.dispose();
    });
  });

  group('pour steps', () {
    late MethodDefinition v60;
    setUp(() async {
      v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    });

    test('pour-over goes recipe → steps → result → taste', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(v60);
      c.setValue('grind_setting', 90);
      expect(c.hasGuideStep.value, isTrue);
      expect(c.totalSteps.value, 5);
      final plan = c.brewPlan.value!;
      expect(plan.steps.first.kind, BrewStepKind.bloom);
      expect(plan.steps.last.toG, c.values.value['water_g']);

      expect(await c.next(), isTrue, reason: '${c.errors.value}');
      expect(c.step.value, LogCupController.guideStep);
      expect(c.stepNumber.value, 3);
      expect(await c.next(), isTrue);
      expect(c.step.value, LogCupController.resultStep);
      expect(c.stepNumber.value, 4);
      c.back();
      expect(c.step.value, LogCupController.guideStep);
      c.back();
      expect(c.step.value, LogCupController.recipeStep);
      c.dispose();
    });

    test('the steps follow the recipe page', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(v60);
      c.setValue('bloom_water_g', 50.0);
      expect(c.brewPlan.value!.steps.first.toG, 50);
      c.dispose();
    });

    test('editing a logged cup skips the steps', () async {
      final c = LogCupController(clock: () => now);
      await c.startFrom(first, edit: true);
      expect(c.hasGuideStep.value, isFalse);
      expect(c.totalSteps.value, 4);
      c.dispose();
    });

    test('espresso has no pour steps', () async {
      final c = LogCupController(clock: () => now);
      await c.load();
      await c.pickMethod(
        (await getIt<MethodsRepository>().byCode('espresso'))!,
      );
      expect(c.hasGuideStep.value, isFalse);
      c.dispose();
    });
  });
}
