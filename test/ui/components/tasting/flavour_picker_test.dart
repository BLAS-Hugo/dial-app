import 'package:dial/domain/tasting/tasting.dart';
import 'package:dial/ui/components/tasting/compare_panel.dart';
import 'package:dial/ui/components/tasting/flavour_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/catalog/seed_files.dart';
import '../inputs/harness.dart';

void main() {
  final catalog = seedCatalog();

  Widget host({
    Set<String> roaster = const {},
    List<String> recent = const [],
    bool compare = false,
  }) {
    var selected = <String>{};
    return StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Column(
          children: [
            FlavourPicker(
              taxonomy: catalog.flavours,
              selected: selected,
              roasterNotes: roaster,
              recent: recent,
              onToggle: (code) => setState(
                () => selected = const Tasting()
                    .copyWith(flavours: selected)
                    .toggleFlavour(code)
                    .flavours,
              ),
            ),
            if (compare)
              ComparePanel(
                taxonomy: catalog.flavours,
                roasterNotes: roaster,
                mine: selected,
              ),
            Text('picked: ${(selected.toList()..sort()).join(',')}'),
          ],
        ),
      ),
    );
  }

  forBothBrightnesses('family → group → note, or a group alone', (t, b) async {
    await pumpComponent(t, host(), brightness: b);
    await t.tap(find.text('Fruity'));
    await t.pumpAndSettle();
    await t.tap(find.text('Berry'));
    await t.pumpAndSettle();
    await t.tap(find.text('Blueberry'));
    await t.pumpAndSettle();
    expect(find.text('picked: blueberry'), findsOneWidget);

    // The group chip next to its notes tags the group alone.
    await t.tap(find.byKey(const ValueKey('flavour-berry')));
    await t.pumpAndSettle();
    expect(find.text('picked: berry,blueberry'), findsOneWidget);
  });

  testWidgets('roaster notes are suggestions until tapped; compare', (t) async {
    await pumpComponent(t, host(roaster: {'jasmine', 'peach'}, compare: true));
    expect(find.text("Roaster's notes"), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    await t.tap(find.text('Jasmine'));
    await t.pumpAndSettle();
    expect(find.text('picked: jasmine'), findsOneWidget);
    expect(find.textContaining('Both: Jasmine'), findsOneWidget);
    expect(find.textContaining('Not tasted: Peach'), findsOneWidget);
  });

  testWidgets('recent flavours are one tap', (t) async {
    await pumpComponent(t, host(recent: ['cocoa', 'plum']));
    expect(find.text('Your recent flavours'), findsOneWidget);
    await t.tap(find.text('Cocoa'));
    await t.pumpAndSettle();
    expect(find.text('picked: cocoa'), findsOneWidget);
  });

  testWidgets('more flavours searches every level', (t) async {
    await pumpComponent(t, host());
    await t.tap(find.byKey(const ValueKey('more-flavours')));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'yuzu');
    await t.pumpAndSettle();
    await t.tap(find.text('Yuzu'));
    await t.pumpAndSettle();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('picked: yuzu'), findsOneWidget);
  });

  testWidgets('French labels', (t) async {
    await pumpComponent(t, host(), locale: const Locale('fr'));
    expect(find.text('Fruité'), findsOneWidget);
    expect(find.text('Plus de saveurs'), findsOneWidget);
  });
}
