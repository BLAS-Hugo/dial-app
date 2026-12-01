import 'package:dial/app.dart';
import 'package:dial/core/di.dart';
import 'package:dial/core/settings/settings_store.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/stat_tile.dart';
import 'package:dial/ui/screens/insights_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fixtures/insights_journal.dart';
import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Future<void> openInsights(WidgetTester t, {String lang = 'en'}) async {
    getIt<SettingsStore>().locale.value = Locale(lang);
    await t.pumpWidget(const DialApp());
    await t.pumpAndSettle();
    await t.tap(find.text(lang == 'en' ? 'Insights' : 'Analyses').last);
    await t.pumpAndSettle();
  }

  Future<void> seed(WidgetTester t) => t.runAsync(() async {
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    await seedInsightsJournal();
  });

  final list = find
      .descendant(
        of: find.byType(InsightsScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> scrollTo(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(f, 150, scrollable: list);
    await t.pumpAndSettle();
  }

  String stat(WidgetTester t, String key) =>
      t.widget<StatTile>(find.byKey(ValueKey('stat-$key'))).value;

  testDialWidgets('empty journal: the empty state', (t) async {
    await openInsights(t);
    expect(find.text('Nothing to learn from yet'), findsOneWidget);
    expect(find.byType(StatTile), findsNothing);
  });

  testDialWidgets('a journal: totals, rankings, recipes to brew again', (
    t,
  ) async {
    await seed(t);
    await openInsights(t);

    expect(stat(t, 'cups'), '6');
    expect(find.text('5 at home, 1 café'), findsOneWidget);
    expect(stat(t, 'grams'), '81 g');
    expect(stat(t, 'beans'), '2');
    expect(find.text('from 2 roasters'), findsOneWidget);
    expect(stat(t, 'grade'), '4.08');
    expect(find.text('over 6 rated cups'), findsOneWidget);

    await scrollTo(t, find.text('3 cups'));
    // By roaster: Café Lomi has only 2 graded cups (one is left out).
    expect(find.text('Belleville'), findsOneWidget);
    expect(find.text('Café Lomi'), findsNothing);
    expect(find.text('3 cups'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('rank-process')));
    await t.pumpAndSettle();
    expect(find.text('Washed'), findsOneWidget);
    expect(find.text('Natural'), findsNothing);

    await t.tap(find.byKey(const ValueKey('rank-variety')));
    await t.pumpAndSettle();
    expect(find.text('SL28'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('rank-roastStep')));
    await t.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('rank-country')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('rank-entry-KE')), findsOneWidget);
    expect(find.byKey(const ValueKey('rank-entry-ET')), findsNothing);

    await scrollTo(t, find.textContaining('Ethiopia · Espresso'));
    expect(find.textContaining('Kenya · V60'), findsOneWidget);
    expect(find.textContaining('Ethiopia · Espresso'), findsOneWidget);

    await scrollTo(t, find.byKey(const ValueKey('month-current')));
    expect(find.byKey(const ValueKey('month-current')), findsOneWidget);
  });

  testDialWidgets('"Brew it" opens the log from that recipe', (t) async {
    await seed(t);
    await openInsights(t);
    final brew = find.text('Brew it', skipOffstage: false);
    await scrollTo(t, find.text('Brew it'));
    await t.tap(brew.first);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('log-next')), findsOneWidget);
    // Kenya on V60, its best recipe: 15 g.
    expect(find.text('15.0'), findsOneWidget);
  });

  testDialWidgets('a small phone with large text: tiles grow, never clip', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(300, 640)
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await seed(t);
    await openInsights(t);
    expect(t.takeException(), isNull);
    expect(stat(t, 'cups'), '6');
  });

  testDialWidgets('French', (t) async {
    await seed(t);
    await openInsights(t, lang: 'fr');
    expect(find.text('Tasses'), findsOneWidget);
    expect(find.text('5 à la maison, 1 au café'), findsOneWidget);
    expect(stat(t, 'grade'), '4,08');
    await scrollTo(t, find.text('Ce que vous préférez'));
  });

  test('grams read in kilos from 1000 g', () {
    expect(formatGrams(850, const Locale('en')), '850 g');
    expect(formatGrams(1250, const Locale('en')), '1.3 kg');
    expect(formatGrams(1250, const Locale('fr')), '1,3 kg');
    expect(formatMean(4.25, const Locale('en')), '4.25');
    expect(formatMean(4.0, const Locale('en')), '4');
  });
}
