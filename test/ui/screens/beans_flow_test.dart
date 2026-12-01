import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> openBeans(
    WidgetTester t, {
    Locale locale = const Locale('en'),
  }) async {
    getIt<SettingsStore>().locale.value = locale;
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(
      find.text(locale.languageCode == 'fr' ? 'Cafés' : 'Beans').last,
    );
    await t.pumpAndSettle();
  }

  Future<void> pickRoaster(WidgetTester t, String typed) async {
    await t.tap(find.byKey(const ValueKey('bean-roaster')));
    await t.pumpAndSettle();
    await t.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      typed,
    );
    await t.pump();
  }

  testDialWidgets('a bean from a new roaster in two fields', (t) async {
    await openBeans(t);
    await t.tap(find.text('Add a bean'));
    await t.pumpAndSettle();

    await pickRoaster(t, 'Belleville');
    await t.tap(find.text('Add “Belleville”'));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const ValueKey('bean-name')),
      'Kenya Gatomboya',
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(find.text('Kenya Gatomboya'), findsOneWidget);
    expect(find.text('Belleville'), findsOneWidget);
    final roasters = await t.runAsync(() => getIt<RoastersRepository>().all());
    expect(roasters!.single.name, 'Belleville');
  });

  testDialWidgets('a known roaster is picked from the list', (t) async {
    await t.runAsync(
      () => getIt<RoastersRepository>().create(name: 'Ten Belles'),
    );
    await openBeans(t);
    await t.tap(find.text('Add a bean'));
    await t.pumpAndSettle();
    await pickRoaster(t, 'ten');
    expect(find.text('Add “ten”'), findsOneWidget);
    await t.tap(find.text('Ten Belles'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('bean-name')), 'Brazil');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Brazil'), findsOneWidget);
    final roasters = await t.runAsync(() => getIt<RoastersRepository>().all());
    expect(roasters, hasLength(1));
  });

  testDialWidgets('save without roaster or name shows both errors', (t) async {
    await openBeans(t);
    await t.tap(find.text('Add a bean'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pump();
    expect(find.text('Pick or add a roaster'), findsOneWidget);
    expect(find.text('Name the bean'), findsOneWidget);
  });

  testDialWidgets('all the details', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);

    await openBeans(t);
    await t.tap(find.text('Add a bean'));
    await t.pumpAndSettle();
    await pickRoaster(t, 'Belleville');
    await t.tap(find.text('Add “Belleville”'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('bean-name')), 'Kenya');

    await t.tap(find.text('More details'));
    await t.pumpAndSettle();

    // Countries: multi picker.
    await t.tap(find.text('Countries'));
    await t.pumpAndSettle();
    await t.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'kenya',
    );
    await t.pump();
    await t.tap(find.text('Kenya').last);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();

    // Region suggestions come from the seed for the chosen country.
    await t.enterText(find.byKey(const ValueKey('bean-region')).last, 'Nye');
    await t.pumpAndSettle();
    await t.tap(find.text('Nyeri').last);
    await t.pumpAndSettle();

    // Process: single picker.
    await t.ensureVisible(find.text('Process'));
    await t.tap(find.text('Process'));
    await t.pumpAndSettle();
    await t.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'washed',
    );
    await t.pump();
    await t.tap(find.text('Washed').first);
    await t.pumpAndSettle();

    // Agtron selects the roast step.
    await t.ensureVisible(find.byKey(const ValueKey('bean-agtron')));
    await t.enterText(find.byKey(const ValueKey('bean-agtron')), '95');
    await t.pump();
    expect(
      t.widget<ChoiceChip>(find.byKey(const ValueKey('roast-step-1'))).selected,
      isTrue,
    );

    await t.ensureVisible(find.text('Staple'));
    await t.tap(find.text('Staple'));
    await t.pump();
    await t.ensureVisible(find.text('Save'));
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    final items = await t.runAsync(
      () => getIt<BeansRepository>().watchList().first,
    );
    final bean = items!.single.bean;
    expect(items.single.countries, {'KE'});
    expect(bean.region, 'Nyeri');
    expect(bean.process, 'washed');
    expect(bean.agtron, 95);
    expect(bean.roastStep, 1);
    expect(bean.staple, isTrue);

    // Search and filters.
    await t.enterText(find.byType(TextField).first, 'nyeri');
    await t.pumpAndSettle();
    expect(find.text('Kenya'), findsOneWidget);
    await t.tap(find.text('Decaf'));
    await t.pumpAndSettle();
    expect(find.text('No bean matches these filters'), findsOneWidget);
  });

  testDialWidgets('French labels and edit', (t) async {
    await t.runAsync(() async {
      final r = await getIt<RoastersRepository>().create(name: 'Belleville');
      await getIt<BeansRepository>().insert(
        BeansCompanion.insert(roasterId: r.id, name: 'Kenya'),
      );
    });
    await openBeans(t, locale: const Locale('fr'));
    expect(find.text('Habituels'), findsOneWidget);
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();
    expect(find.text('Sachets'), findsOneWidget);
    await t.tap(find.byTooltip('Modifier'));
    await t.pumpAndSettle();
    expect(find.text('Modifier le café'), findsOneWidget);
    expect(find.text('Plus de détails'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('bean-name')), 'Kenya AA');
    await t.tap(find.text('Enregistrer'));
    await t.pumpAndSettle();
    expect(find.text('Kenya AA'), findsOneWidget, reason: 'detail header');
    await t.tap(find.byTooltip('Retour'));
    await t.pumpAndSettle();
    expect(find.text('Kenya AA'), findsOneWidget, reason: 'list');
  });

  testDialWidgets('dark theme renders the form', (t) async {
    getIt<SettingsStore>().themeMode.value = ThemeMode.dark;
    await openBeans(t);
    await t.tap(find.text('Add a bean'));
    await t.pumpAndSettle();
    expect(
      Theme.of(t.element(find.text('Add a bean').last)).brightness,
      Brightness.dark,
    );
  });
}
