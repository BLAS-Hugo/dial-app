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
import 'package:dial/data/services/method_editor_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:dial/domain/methods/custom_variables.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  Future<Bag> seed(WidgetTester t) async => db(t, () async {
    final catalog = getIt<SeedCatalog>();
    await getIt<SeedImporter>().run(catalog);
    await getIt<GearRepository>().insert(
      GearDraft.fromPreset(
        catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
        french: false,
      ).toCompanion(),
    );
    final r = await getIt<RoastersRepository>().create(name: 'Belleville');
    return getIt<BagsRepository>().create(
      beanId: (await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
      )).id,
      roastDate: DateTime(2026, 11, 20),
      initialWeightG: 250,
    );
  });

  Future<void> tap(WidgetTester t, Finder f) async {
    final sheet = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    );
    if (f.evaluate().isEmpty && sheet.evaluate().isNotEmpty) {
      await t.scrollUntilVisible(f, 150, scrollable: sheet.first);
    }
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> key(WidgetTester t, String k) => tap(t, find.byKey(ValueKey(k)));

  Future<void> type(WidgetTester t, String k, String text) async {
    await t.enterText(find.byKey(ValueKey(k)), text);
    await t.pumpAndSettle();
  }

  /// The system back button.
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  Future<void> openMethods(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Gear').last);
    await t.pumpAndSettle();
    await key(t, 'open-methods');
  }

  /// Scrolls the log sheet until [f] is built (its list is lazy).
  Future<void> reveal(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      final sheet = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      );
      await t.scrollUntilVisible(f, 150, scrollable: sheet.first);
    }
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await t.pumpAndSettle();
  }

  Future<MethodDefinition> v60(WidgetTester t) async =>
      db(t, () async => (await getIt<MethodsRepository>().byCode('v60'))!);

  testDialWidgets('add a choice to the V60, then pick it when logging', (
    t,
  ) async {
    await seed(t);
    await openMethods(t);
    expect(find.text('Built-in fields only'), findsWidgets);
    await key(t, 'method-v60');
    expect(find.text('Built-in fields'), findsOneWidget);
    expect(find.text('None yet'), findsOneWidget);

    await key(t, 'add-field');
    await key(t, 'field-type-choice');
    // Validation first: no label, one option.
    await type(t, 'field-option-0', 'Gooseneck');
    await key(t, 'field-save');
    expect(find.text('Another field has this name'), findsNothing);
    expect(find.text('Give it a name'), findsOneWidget);
    expect(find.text('At least 2 options'), findsOneWidget);
    await type(t, 'field-label', 'Dose');
    await type(t, 'field-option-1', 'Stovetop');
    await key(t, 'field-save');
    expect(find.text('Another field has this name'), findsOneWidget);
    await type(t, 'field-label', 'Kettle');
    await key(t, 'field-save');

    expect(find.text('Kettle'), findsOneWidget);
    expect(find.text('Gooseneck · Stovetop'), findsOneWidget);
    await key(t, 'method-save');
    expect(find.text('1 field of yours'), findsOneWidget);

    // Log a V60 cup: the field waits under "More".
    await back(t);
    await back(t);
    await tap(t, find.byTooltip('Log a cup'));
    await key(t, 'method-v60');
    final more = find.textContaining('More');
    await reveal(t, more);
    await t.tap(more);
    await t.pumpAndSettle();
    final stovetop = find.descendant(
      of: find.byKey(const ValueKey('field-my_kettle')),
      matching: find.byKey(const ValueKey('choice-stovetop')),
    );
    await reveal(t, stovetop);
    await t.tap(stovetop);
    await t.pumpAndSettle();
    await key(t, 'log-next');
    await passResult(t);
    await key(t, 'log-save');
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(jsonDecode(cup.valuesJson!), containsPair('my_kettle', 'stovetop'));
  });

  testDialWidgets('a number field: unit, range check and precision', (t) async {
    await seed(t);
    await openMethods(t);
    await key(t, 'method-v60');
    await key(t, 'add-field');
    await type(t, 'field-label', 'Bypass');
    await type(t, 'field-unit', 'g');
    await type(t, 'field-min', '50');
    await type(t, 'field-max', '10');
    await key(t, 'field-save');
    expect(find.text('Min must be below max'), findsOneWidget);
    await type(t, 'field-max', '200');
    await key(t, 'field-step-0.5');
    await key(t, 'field-save');
    expect(find.text('Number · g'), findsOneWidget);
    await key(t, 'method-save');

    final [bypass] = MethodEditorService.customOf(await v60(t));
    expect(bypass.key, 'my_bypass');
    expect(
      (bypass.min, bypass.max, bypass.step, bypass.unit),
      (50, 200, 0.5, 'g'),
    );
  });

  testDialWidgets('removing a field you logged asks first', (t) async {
    final bag = await seed(t);
    await db(t, () async {
      final m = (await getIt<MethodsRepository>().byCode('v60'))!;
      await getIt<MethodEditorService>().save(m.id, [
        const CustomVariableDraft(
          label: 'Rinsed paper',
          type: CustomVarType.yesNo,
        ),
      ]);
      final fresh = (await getIt<MethodsRepository>().byId(m.id))!;
      await getIt<CupLogService>().log(
        CupDraft(
          kind: CupKind.home,
          bagId: bag.id,
          methodId: m.id,
          brewedAt: DateTime(2026, 11, 21),
          values: const {
            'dose_g': 15.0,
            'water_g': 250.0,
            'grind_setting': 100,
            'total_time_s': 180,
            'my_rinsed_paper': true,
          },
          variables: parseVariables(jsonDecode(fresh.variablesJson) as List),
        ),
      );
    });
    await openMethods(t);
    await key(t, 'method-v60');
    await key(t, 'remove-field-0');
    expect(find.text('Rinsed paper'), findsNothing);
    await key(t, 'method-save');
    expect(find.text('Remove logged values?'), findsOneWidget);
    expect(
      find.text('1 cup has a value you removed. It will be cleared.'),
      findsOneWidget,
    );
    await tap(t, find.text('Cancel'));
    expect(MethodEditorService.customOf(await v60(t)), hasLength(1));

    await key(t, 'method-save');
    await key(t, 'confirm-migrate');
    expect(find.text('Built-in fields only'), findsWidgets);
    expect(MethodEditorService.customOf(await v60(t)), isEmpty);
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(jsonDecode(cup.valuesJson!), isNot(contains('my_rinsed_paper')));
  });

  testDialWidgets('a new brewer: name it, pick a base, log with it', (t) async {
    await seed(t);
    await openMethods(t);
    await key(t, 'new-method');
    await key(t, 'method-save');
    expect(find.text('Give it a name'), findsOneWidget);
    await type(t, 'method-name', 'Orea');
    expect(find.text('Built-in fields'), findsNothing);
    await key(t, 'base-filter');
    await key(t, 'method-save');
    expect(find.text('Orea'), findsOneWidget);

    final orea = (await db(
      t,
      getIt<MethodsRepository>().all,
    )).firstWhere((m) => m.customName == 'Orea');
    await back(t);
    await tap(t, find.byTooltip('Log a cup'));
    await key(t, 'method-${orea.id}');
    // No recipe yet: the V60 basics with their defaults, time to fill.
    expect(find.text('Orea'), findsWidgets);
    await tap(
      t,
      find.descendant(
        of: find.byKey(const ValueKey('field-total_time_s')),
        matching: find.text('—'),
      ),
    );
    await key(t, 'quick-number-value');
    for (final k in ['2', '3', '0']) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    await key(t, 'log-next');
    await passResult(t);
    await key(t, 'log-save');
    final cup = (await db(t, getIt<CupsRepository>().all)).single;
    expect(cup.methodId, orea.id);
    expect(cup.doseG, 15);
    expect(cup.totalTimeS, isNotNull);
  });
}
