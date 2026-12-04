import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Boots the app services before each test and puts the device database
/// back as it was after, pass or fail: the database outlives each test, so
/// one test's rows must never reach the next.
void useDeviceDatabaseSnapshot() {
  late String snapshot;
  setUp(() async {
    await bootstrap();
    snapshot = await getIt<BackupService>().exportJson();
    // The device language is unknown on CI: pin English for stable finders.
    getIt<SettingsStore>().locale.value = const Locale('en');
  });
  tearDown(() async {
    final backups = getIt<BackupService>();
    await backups.wipe();
    await backups.restoreJson(snapshot);
    await getIt.reset();
  });
}

/// On a device the database is real I/O that `pumpAndSettle` does not wait
/// for: pump until [f] shows up (or, with [gone], goes away).
Future<void> waitFor(WidgetTester t, Finder f, {bool gone = false}) async {
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (f.evaluate().isEmpty != gone) {
    if (DateTime.now().isAfter(end)) {
      fail('Timed out waiting for $f${gone ? ' to go away' : ''}');
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await t.pump();
  }
  await t.pumpAndSettle();
}

Future<void> waitForCount(WidgetTester t, Finder f, int n) async {
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (f.evaluate().length != n) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for $n of $f');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await t.pump();
  }
  await t.pumpAndSettle();
}

Future<void> eventually(Future<bool> Function() check) async {
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (!await check()) {
    if (DateTime.now().isAfter(end)) fail('Timed out');
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

/// Steps over the log flow's guided brew step and result step,
/// keeping the recipe's targets, when the method has them. Waits for the
/// step after the recipe first: the guide or result step, else the taste
/// step (café cups) or a validation error.
Future<void> passResult(WidgetTester t) async {
  final guide = find.byKey(const ValueKey('brew-steps'));
  final result = find.byKey(const ValueKey('result-hint'));
  final save = find.byKey(const ValueKey('log-save'));
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (guide.evaluate().isEmpty &&
      result.evaluate().isEmpty &&
      save.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await t.pump();
  }
  await t.pumpAndSettle();
  if (guide.evaluate().isNotEmpty) {
    final next = find.byKey(const ValueKey('log-next'));
    await t.ensureVisible(next);
    await t.pumpAndSettle();
    await t.tap(next);
    await t.pumpAndSettle();
  }
  while (result.evaluate().isEmpty && save.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await t.pump();
  }
  await t.pumpAndSettle();
  if (result.evaluate().isEmpty) return;
  final next = find.byKey(const ValueKey('log-next'));
  await t.ensureVisible(next);
  await t.pumpAndSettle();
  await t.tap(next);
  await t.pumpAndSettle();
}
