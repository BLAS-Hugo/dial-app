import 'dart:convert';

import 'package:dial/app.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:dial/data/services/file_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/backup_service_test.dart' show seedJournal;
import '../../helpers.dart';

class FakeGateway implements FileGateway {
  final shared = <(String, String, String)>[];
  String? toPick;

  @override
  Future<void> share(
    String name,
    String content, {
    required String mime,
  }) async => shared.add((name, content, mime));

  @override
  Future<String?> pickJson() async => toPick;
}

void main() {
  late FakeGateway files;

  setUp(() {
    setupTestLocator();
    getIt.unregister<FileGateway>();
    files = FakeGateway();
    getIt.registerSingleton<FileGateway>(files);
  });
  tearDown(() => getIt.reset());

  Future<T> db<T>(WidgetTester t, Future<T> Function() run) async =>
      (await t.runAsync(run)) as T;

  Future<void> openSettings(WidgetTester t) async {
    getIt<SettingsStore>().locale.value = const Locale('en');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Gear').last);
    await t.pumpAndSettle();
  }

  Future<void> tapTile(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.runAsync(
      () => Scrollable.ensureVisible(t.element(f), alignment: 0.5),
    );
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pumpAndSettle();
  }

  testDialWidgets('back up shares a JSON backup', (t) async {
    await db(t, seedJournal);
    await openSettings(t);
    await tapTile(t, 'backup-json');
    final (name, content, mime) = files.shared.single;
    expect(name, matches(RegExp(r'^dial-backup-\d{8}-\d{4}\.json$')));
    expect(mime, 'application/json');
    expect((jsonDecode(content) as Map)['format'], 'dial-backup');
  });

  testDialWidgets('export cups shares a CSV', (t) async {
    await db(t, seedJournal);
    await openSettings(t);
    await tapTile(t, 'export-csv');
    final (name, content, mime) = files.shared.single;
    expect(name, endsWith('.csv'));
    expect(mime, 'text/csv');
    expect(content, startsWith('brewed_at,kind,bean'));
  });

  testDialWidgets('restore asks first, then fills the empty journal', (
    t,
  ) async {
    final backup = await db(t, () async {
      await seedJournal();
      final json = await getIt<BackupService>().exportJson();
      await getIt<BackupService>().wipe();
      return json;
    });
    files.toPick = backup;
    await openSettings(t);
    await tapTile(t, 'restore-json');
    expect(find.text('Restore this backup?'), findsOneWidget);
    expect(
      find.text('2 cups, 1 bean and 1 piece of gear.'),
      findsOneWidget,
      reason: 'the deleted cup is in the file but not counted',
    );
    await t.tap(find.byKey(const ValueKey('confirm-restore')));
    for (
      var i = 0;
      i < 40 && find.text('Backup restored').evaluate().isEmpty;
      i++
    ) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Backup restored'), findsOneWidget);
    expect(await db(t, getIt<CupsRepository>().all), hasLength(2));
  });

  testDialWidgets('restore refuses a journal that has data', (t) async {
    await db(t, seedJournal);
    files.toPick = '{}';
    await openSettings(t);
    await tapTile(t, 'restore-json');
    expect(
      find.text('Restore only works into an empty journal.'),
      findsOneWidget,
    );
  });

  testDialWidgets('a file that is not a backup', (t) async {
    files.toPick = '{"hello": 1}';
    await openSettings(t);
    await tapTile(t, 'restore-json');
    expect(find.text("That file isn't a Dial backup."), findsOneWidget);
  });

  testDialWidgets('French labels', (t) async {
    getIt<SettingsStore>().locale.value = const Locale('fr');
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Matériel').last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Restaurer une sauvegarde'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sauvegarder'), findsOneWidget);
  });
}
