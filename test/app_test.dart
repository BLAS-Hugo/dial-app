import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => setupLocator(database: AppDatabase(NativeDatabase.memory())));
  tearDown(() => getIt.reset());

  testWidgets('boots on the journal empty state', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
  });

  testWidgets('theme and language switches apply app-wide', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(getIt<SettingsStore>().themeMode.value, ThemeMode.dark);
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Matériel'), findsWidgets);
  });

  testWidgets('log button opens the sheet', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    expect(find.text('Coming in the next PR.'), findsOneWidget);
  });
}
