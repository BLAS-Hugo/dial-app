import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  testDialWidgets('boots on the journal empty state', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
  });

  testDialWidgets('boots on schema v2 with every repository wired', (
    tester,
  ) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    final version = await tester.runAsync(
      () =>
          getIt<AppDatabase>().customSelect('PRAGMA user_version').getSingle(),
    );
    expect(version!.read<int>('user_version'), 2);
    expect(getIt<AppDatabase>().schemaVersion, 2);

    final roaster = await tester.runAsync(
      () => getIt<RoastersRepository>().create(name: 'Belleville'),
    );
    expect(getIt<BagsRepository>(), isNotNull);
    expect(getIt<SettingsRepository>(), isNotNull);
    expect(roaster!.name, 'Belleville');
    expect(find.text('Your first cup starts with a bag'), findsOneWidget);
  });

  testDialWidgets('theme and language switches apply app-wide', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gear'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(getIt<SettingsStore>().themeMode.value, ThemeMode.dark);
    final ctx = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await tester.ensureVisible(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Matériel'), findsWidgets);
  });

  testDialWidgets('log button opens the sheet', (tester) async {
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log a cup'));
    await tester.pumpAndSettle();
    expect(find.text('What are you brewing?'), findsOneWidget);
  });
}
