import 'package:dial/app.dart';
import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<String> seedBean(WidgetTester t, {bool staple = false}) async =>
      (await t.runAsync(() async {
        final r = await getIt<RoastersRepository>().create(name: 'Belleville');
        final b = await getIt<BeansRepository>().insert(
          BeansCompanion.insert(
            roasterId: r.id,
            name: 'Kenya',
            staple: Value(staple),
          ),
        );
        return b.id;
      }))!;

  Future<void> openKenya(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Beans').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Kenya'));
    await t.pumpAndSettle();
  }

  testDialWidgets('add a 250 g bag, then weigh it', (t) async {
    await seedBean(t);
    await openKenya(t);
    expect(find.text('No bags of this bean yet'), findsOneWidget);

    await t.tap(find.text('Add a bag'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Sealed'), findsOneWidget);
    expect(find.text('250 g left of 250 g'), findsOneWidget);

    // Weigh: type 241.5 on the numpad.
    await t.tap(find.byType(PopupMenuButton<VoidCallback>));
    await t.pumpAndSettle();
    await t.tap(find.text('Weigh bag'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('quick-number-value')));
    await t.pump();
    for (final k in ['2', '4', '1', '.', '5']) {
      await t.tap(find.byKey(ValueKey('numpad-$k')));
    }
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('241.5 g left of 250 g'), findsOneWidget);
  });

  testDialWidgets('custom weight and open now', (t) async {
    await seedBean(t);
    await openKenya(t);
    await t.tap(find.text('Add a bag'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('bag-weight-custom')));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Decrease by 50'));
    await t.tap(find.bySemanticsLabel('Decrease by 50'));
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('150 g'), findsWidgets);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();

    await t.tap(find.byType(PopupMenuButton<VoidCallback>));
    await t.pumpAndSettle();
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget, reason: 'state chip');
  });

  testDialWidgets('a finished staple offers Rebuy with the same weight', (
    t,
  ) async {
    final beanId = await seedBean(t, staple: true);
    await t.runAsync(() async {
      final bag = await getIt<BagsRepository>().create(
        beanId: beanId,
        roastDate: DateTime(2026, 10, 1),
        initialWeightG: 1000,
      );
      await getIt<BagsRepository>().finish(bag.id);
    });
    await openKenya(t);
    expect(find.text('Finished'), findsOneWidget);
    await t.tap(find.text('Rebuy'));
    await t.pumpAndSettle();
    final chip = t.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '1000 g'),
    );
    expect(chip.selected, isTrue);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Sealed'), findsOneWidget);
    expect(find.text('Rebuy'), findsNothing);
  });

  testDialWidgets('low stock shows on the card', (t) async {
    final beanId = await seedBean(t);
    await t.runAsync(() async {
      final bag = await getIt<BagsRepository>().create(
        beanId: beanId,
        roastDate: DateTime(2026, 11, 1),
        initialWeightG: 250,
      );
      await getIt<BagsRepository>().openIfSealed(bag.id);
      await getIt<StockRepository>().record(
        bagId: bag.id,
        deltaG: -225,
        reason: StockReason.correction,
      );
    });
    await openKenya(t);
    expect(find.text('Running low'), findsOneWidget);
    expect(find.text('About 1 dose'), findsOneWidget);
  });
}
