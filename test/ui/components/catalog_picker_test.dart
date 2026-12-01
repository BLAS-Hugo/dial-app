import 'package:dial/domain/catalog/catalog_item.dart';
import 'package:dial/domain/catalog/localized_text.dart';
import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:dial/ui/components/catalog_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/catalog/seed_files.dart';

void main() {
  final countries = seedCatalog().countries;

  Future<void> pump(
    WidgetTester tester, {
    required Locale locale,
    List<CatalogItem>? items,
    ValueChanged<CatalogItem>? onSelected,
    Set<String> selected = const {},
    ThemeData? theme,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: theme ?? DialTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: CatalogPicker(
          items: items ?? countries,
          selected: selected,
          onSelected: onSelected ?? (_) {},
        ),
      ),
    ),
  );

  testWidgets('shows English labels', (tester) async {
    await pump(tester, locale: const Locale('en'));
    await tester.enterText(find.byType(TextField), 'ethi');
    await tester.pump();
    expect(find.text('Ethiopia'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('shows French labels and searches across accents', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('fr'));
    expect(find.text('Rechercher'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ethiopie');
    await tester.pump();
    expect(find.text('Éthiopie'), findsOneWidget);
    expect(find.text('Ethiopia'), findsNothing);
  });

  testWidgets('popular items first, then alphabetical', (tester) async {
    const items = [
      CatalogItem(code: 'b', label: LocalizedText.same('Bravo')),
      CatalogItem(code: 'z', label: LocalizedText.same('Zulu'), popular: true),
      CatalogItem(code: 'a', label: LocalizedText.same('Alpha')),
    ];
    await pump(tester, locale: const Locale('en'), items: items);
    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => (t.title! as Text).data)
        .toList();
    expect(titles, ['Zulu', 'Alpha', 'Bravo']);
  });

  testWidgets('tapping selects, the selected item is ticked', (tester) async {
    CatalogItem? picked;
    await pump(
      tester,
      locale: const Locale('en'),
      selected: const {'KE'},
      onSelected: (i) => picked = i,
      theme: DialTheme.dark,
    );
    await tester.enterText(find.byType(TextField), 'ken');
    await tester.pump();
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text('Kenya'));
    expect(picked?.code, 'KE');
  });

  testWidgets('says when nothing matches', (tester) async {
    await pump(tester, locale: const Locale('en'));
    await tester.enterText(find.byType(TextField), 'atlantis');
    await tester.pump();
    expect(find.text('Nothing matches “atlantis”'), findsOneWidget);
  });
}
