import 'package:dial/app.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> openGear(WidgetTester tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
  }

  bool switchValue(WidgetTester tester, [String title = 'Guided tasting']) =>
      tester
          .widget<SwitchListTile>(
            find.ancestor(
              of: find.text(title),
              matching: find.byType(SwitchListTile),
            ),
          )
          .value;

  // Persistence itself is covered by settings_store_test (unit) and the
  // restart test in integration_test/, outside the fake-async zone.
  testDialWidgets('guided tasting switch survives a rebuild', (tester) async {
    final store = getIt<SettingsStore>()..locale.value = const Locale('en');
    await openGear(tester);
    expect(switchValue(tester), isFalse);

    await tester.ensureVisible(find.text('Guided tasting'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guided tasting'));
    await tester.pumpAndSettle();
    expect(switchValue(tester), isTrue);

    // Tear the whole tree down and build it again.
    await tester.pumpWidget(const SizedBox());
    await openGear(tester);
    expect(switchValue(tester), isTrue);
    expect(store.guidedTasting.value, isTrue);
  });

  testDialWidgets('milk drink advice switch', (tester) async {
    final store = getIt<SettingsStore>()..locale.value = const Locale('en');
    await openGear(tester);
    expect(switchValue(tester, 'Advice on milk drinks'), isFalse);
    await tester.ensureVisible(find.text('Advice on milk drinks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advice on milk drinks'));
    await tester.pumpAndSettle();
    expect(switchValue(tester, 'Advice on milk drinks'), isTrue);
    expect(store.adviseMilkDrinks.value, isTrue);
    expect(store.guidedTasting.value, isFalse);
  });

  testDialWidgets('labels in French', (tester) async {
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matériel'));
    await tester.pumpAndSettle();
    expect(find.text('Dégustation guidée'), findsOneWidget);
    expect(
      find.text('Noter les 8 attributs après chaque tasse'),
      findsOneWidget,
    );
    expect(find.text('Conseils sur les boissons lactées'), findsOneWidget);
  });

  testDialWidgets('dark theme renders the switch', (tester) async {
    getIt<SettingsStore>()
      ..locale.value = const Locale('en')
      ..themeMode.value = ThemeMode.dark;
    await openGear(tester);
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    expect(
      Theme.of(tester.element(find.byType(SwitchListTile).first)).brightness,
      Brightness.dark,
    );
  });
}
