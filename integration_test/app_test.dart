import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// End-to-end flows on a real device or emulator, with the real on-device
/// drift database (native sqlite) and real platform plugins.
///
/// Run locally with `flutter test integration_test` (pick a device with -d).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    setupLocator();
    // The device language is unknown on CI: pin English for stable finders.
    getIt<SettingsStore>().locale.value = const Locale('en');
  });
  tearDown(() => getIt.reset());

  testWidgets('boots with the on-device database', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
    // Forces drift to open the native sqlite file on the device.
    final version = await getIt<AppDatabase>()
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), 1);
  });

  testWidgets('every tab is reachable from the bottom bar', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beans'));
    await tester.pumpAndSettle();
    expect(find.text('No beans yet'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to learn from yet'), findsOneWidget);

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
  });

  testWidgets('dark theme and French apply app-wide', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Matériel'), findsWidgets);
  });

  testWidgets('log button opens the log sheet', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    expect(find.text('Coming in the next PR.'), findsOneWidget);
  });
}
