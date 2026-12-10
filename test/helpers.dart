import 'package:dial/core/di.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/test_db.dart';
import 'domain/catalog/seed_files.dart';

/// Registers every service on an in-memory database, with the real seed
/// catalog read from disk.
void setupTestLocator() =>
    setupLocator(database: testDb(), catalog: seedCatalog());

/// [testWidgets] for screens that watch drift queries: unmounts the tree
/// at the end and lets drift's stream cleanup timers fire, so no timer is
/// left pending.
void testDialWidgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  await body(tester);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
});

/// Steps over the log flow's guided brew step when the method has one (filter
/// does; espresso and café cups don't).
Future<void> passGuide(WidgetTester t) async {
  await t.pumpAndSettle();
  if (find.byKey(const ValueKey('brew-steps')).evaluate().isEmpty) return;
  final next = find.byKey(const ValueKey('log-next'));
  await t.ensureVisible(next);
  await t.pumpAndSettle();
  await t.tap(next);
  await t.pumpAndSettle();
}

/// Steps over the log flow's guided brew step and result step, keeping
/// the recipe's targets, when the method has them (filter and espresso
/// do; café cups don't).
Future<void> passResult(WidgetTester t) async {
  await passGuide(t);
  if (find.byKey(const ValueKey('result-hint')).evaluate().isEmpty) return;
  final next = find.byKey(const ValueKey('log-next'));
  await t.ensureVisible(next);
  await t.pumpAndSettle();
  await t.tap(next);
  await t.pumpAndSettle();
}
