import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> openGear(
    WidgetTester t, {
    Locale locale = const Locale('en'),
  }) async {
    getIt<SettingsStore>().locale.value = locale;
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text(locale.languageCode == 'fr' ? 'Matériel' : 'Gear'));
    await t.pumpAndSettle();
  }

  Future<void> addPreset(WidgetTester t, String name) async {
    await t.tap(find.text('Add gear'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text(name),
      200,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await t.tap(find.text(name));
    await t.pumpAndSettle();
  }

  testDialWidgets('empty state invites to add gear', (t) async {
    await openGear(t);
    expect(find.text('No gear yet'), findsOneWidget);
  });

  testDialWidgets('add the K6 from its preset, with calibration preview', (
    t,
  ) async {
    await openGear(t);
    await addPreset(t, 'KINGrinder K6');

    expect(find.text('Add gear'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('80 clicks reads as 1.20'), findsOneWidget);

    // Calibration preview follows the clicks per rotation.
    await t.enterText(find.byKey(const ValueKey('clicks-per-rotation')), '30');
    await t.pump();
    expect(find.text('80 clicks reads as 2.20'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('clicks-per-rotation')), '60');
    await t.pump();

    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    expect(find.text('KINGrinder K6'), findsOneWidget);
    expect(find.text('60 clicks per rotation'), findsOneWidget);
    final rows = await t.runAsync(() => getIt<GearRepository>().all());
    expect(rows!.single.clicksPerRotation, 60);
    expect(rows.single.presetCode, 'kingrinder_k6');
  });

  testDialWidgets('basic kettle: temperature control defaults to none', (
    t,
  ) async {
    await openGear(t);
    await addPreset(t, 'Basic kettle');
    final chip = t.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'No control'),
    );
    expect(chip.selected, isTrue);
    expect(find.text('Preset levels'), findsNothing);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Basic kettle'), findsOneWidget);
    expect(find.text('Kettle'), findsOneWidget);
  });

  testDialWidgets('blank gear needs a name; French labels', (t) async {
    await openGear(t, locale: const Locale('fr'));
    await t.tap(find.text('Ajouter du matériel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Partir de zéro').first);
    await t.pumpAndSettle();
    expect(find.text('Clics par tour'), findsOneWidget);
    await t.tap(find.text('Enregistrer'));
    await t.pump();
    expect(find.text('Donnez-lui un nom'), findsOneWidget);
  });

  testDialWidgets('edit then delete a piece of gear', (t) async {
    await t.runAsync(
      () => getIt<GearRepository>().insert(
        GearCompanion.insert(type: GearType.kettle, name: 'Old kettle'),
      ),
    );
    await openGear(t);
    await t.tap(find.text('Old kettle'));
    await t.pumpAndSettle();
    expect(find.text('Edit gear'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'New kettle');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('New kettle'), findsOneWidget);

    await t.tap(find.text('New kettle'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Delete'));
    await t.pumpAndSettle();
    expect(find.text('New kettle'), findsNothing);
    expect(find.text('No gear yet'), findsOneWidget);
  });

  testDialWidgets('dark theme renders the gear form', (t) async {
    getIt<SettingsStore>().themeMode.value = ThemeMode.dark;
    await openGear(t);
    await addPreset(t, 'Ninja Luxe Café');
    expect(find.text('Built-in grinder, settings 1 to 25'), findsOneWidget);
    expect(find.text('Preset levels'), findsOneWidget);
    expect(
      Theme.of(t.element(find.text('Milk frother'))).brightness,
      Brightness.dark,
    );
  });
}
