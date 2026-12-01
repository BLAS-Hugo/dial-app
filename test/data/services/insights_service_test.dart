import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/insights_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/insights/insights.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/insights_journal.dart';
import '../../helpers.dart';

void main() {
  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    await seedInsightsJournal();
  });
  tearDown(() => getIt.reset());

  test('reads each cup with its bean facts, the bean from the bag', () async {
    final cups = await getIt<InsightsService>().cups();
    expect(cups, hasLength(7));
    final kenya = cups.where((c) => c.countries.contains('KE'));
    expect(kenya, hasLength(3));
    expect(kenya.first.process, 'washed');
    expect(kenya.first.roastStep, 2);
    expect(kenya.first.varieties, {'sl28'});
    final cafe = cups.singleWhere((c) => c.beanId == null);
    expect(cafe.roasterId, isNull);
  });

  test('the view matches the hand count', () async {
    final view = await getIt<InsightsService>().view(
      now: DateTime(2026, 12, 1),
    );
    final t = view.insights.totals;
    expect((t.cups, t.homeCups, t.cafeCups), (6, 5, 1));
    expect(t.gramsBrewed, 81);
    expect((t.beans, t.roasters), (2, 2));
    expect(t.meanGrade, closeTo(24.5 / 6, 1e-9));
    final roasters = view.insights.rankings[RankBy.roaster]!;
    expect(roasters.map((e) => view.roasters[e.key]!.name), ['Belleville']);
    expect(view.insights.remakes, hasLength(2));
    final remake = view.insights.remakes.first;
    expect(view.beans[remake.beanId]!.name, 'Kenya');
    expect(view.methods[remake.methodId]!.code, 'v60');
    expect(remake.best.meanGrade, 4.25);
    expect(view.insights.remakes.last.best.meanGrade, 3.25);
  });

  test('the stream updates when a cup is left out', () async {
    final service = getIt<InsightsService>();
    final counts = service
        .watch(clock: () => DateTime(2026, 12, 1))
        .map((v) => v.insights.totals.cups);
    final done = expectLater(counts, emitsThrough(5));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final cup = (await getIt<CupsRepository>().all()).firstWhere(
      (c) => !c.excluded,
    );
    await getIt<CupsRepository>().setExcluded(cup.id, excluded: true);
    await done;
  });
}
