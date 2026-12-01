import 'package:dial/app.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/backup_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/stat_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/fixtures/insights_journal.dart';
import 'support.dart';

/// Phase C flows (learn) on a real device, with the on-device database
/// restored after each test.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  useDeviceDatabaseSnapshot();

  /// Only the fixture journal on the device, so the numbers are exact.
  Future<void> freshJournal() async {
    await getIt<BackupService>().wipe();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    await seedInsightsJournal();
  }

  testWidgets('Insights after a seeded journal match the hand count', (
    tester,
  ) async {
    await freshJournal();
    await tester.pumpWidget(const DialApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights').last);
    await tester.pumpAndSettle();
    await waitFor(tester, find.byKey(const ValueKey('stat-cups')));

    String stat(String key) =>
        tester.widget<StatTile>(find.byKey(ValueKey('stat-$key'))).value;
    expect(stat('cups'), '6');
    expect(stat('grams'), '81 g');
    expect(stat('beans'), '2');
    expect(stat('grade'), '4.08');

    final list = find
        .descendant(
          of: find.byKey(const ValueKey('insights')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Belleville'),
      150,
      scrollable: list,
    );
    expect(find.text('3 cups'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Kenya · V60'),
      150,
      scrollable: list,
    );
  });
}
