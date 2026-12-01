import 'package:dial/domain/bags/bag_stock.dart';
import 'package:dial/theme/dial_tokens.dart';
import 'package:dial/ui/components/bag_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'inputs/harness.dart';

void main() {
  Widget card(BagCardState state, {double remaining = 180}) =>
      SingleChildScrollView(
        child: BagCard(
          roastDate: DateTime(2026, 11, 20),
          daysOff: 11,
          state: state,
          stock: BagStock(
            initialG: 250,
            remainingG: remaining,
            typicalDoseG: 15,
          ),
        ),
      );

  final cases = {
    BagCardState.sealed: 'Sealed',
    BagCardState.open: 'Open',
    BagCardState.low: 'Running low',
    BagCardState.frozen: 'Frozen',
    BagCardState.finished: 'Finished',
  };

  for (final MapEntry(key: state, value: label) in cases.entries) {
    forBothBrightnesses('${state.name} card', (t, b) async {
      await pumpComponent(
        t,
        card(state, remaining: state == BagCardState.low ? 20 : 180),
        brightness: b,
      );
      expect(find.text(label), findsOneWidget);
      expect(find.text('11 days off roast'), findsOneWidget);
      if (state == BagCardState.finished) {
        expect(find.byType(StockBar), findsNothing);
      } else {
        expect(find.byType(StockBar), findsOneWidget);
      }
    });
  }

  testWidgets('stock text and doses', (t) async {
    await pumpComponent(t, card(BagCardState.open, remaining: 182.5));
    expect(find.text('182.5 g left of 250 g'), findsOneWidget);
    expect(find.text('About 12 doses'), findsOneWidget);
  });

  testWidgets('low bar uses the low colour', (t) async {
    await pumpComponent(t, card(BagCardState.low, remaining: 20));
    final finder = find.byType(LinearProgressIndicator);
    final bar = t.widget<LinearProgressIndicator>(finder);
    final tokens = DialTokens.of(t.element(finder));
    expect(bar.color, tokens.stockLow);
    expect(bar.value, closeTo(0.08, 1e-9));
  });

  testWidgets('French', (t) async {
    await pumpComponent(
      t,
      card(BagCardState.low, remaining: 20),
      locale: const Locale('fr'),
    );
    expect(find.text('Bientôt fini'), findsOneWidget);
    expect(find.text('11 jours après torréfaction'), findsOneWidget);
    expect(find.text('Environ 1 dose'), findsOneWidget);
  });
}
