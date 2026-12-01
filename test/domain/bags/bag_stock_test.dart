import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/bags/bag_stock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BagStock', () {
    test('fraction, doses left and correction', () {
      const s = BagStock(initialG: 250, remainingG: 100, typicalDoseG: 15);
      expect(s.fraction, 0.4);
      expect(s.dosesLeft, 6);
      expect(s.correctionFor(103.25), 3.3);
      expect(s.correctionFor(95), -5);
    });

    test('fraction is clamped', () {
      expect(const BagStock(initialG: 250, remainingG: 260).fraction, 1);
      expect(const BagStock(initialG: 250, remainingG: -3).fraction, 0);
    });

    test('low below N doses, but empty is not low', () {
      const base = BagStock(initialG: 250, remainingG: 31, typicalDoseG: 15);
      expect(base.isLow, isFalse, reason: '31 g ≥ 2 × 15 g');
      expect(
        const BagStock(initialG: 250, remainingG: 29, typicalDoseG: 15).isLow,
        isTrue,
      );
      expect(
        const BagStock(
          initialG: 250,
          remainingG: 40,
          typicalDoseG: 15,
          lowStockDoses: 3,
        ).isLow,
        isTrue,
      );
      const empty = BagStock(initialG: 250, remainingG: 0.2);
      expect(empty.isEmpty, isTrue);
      expect(empty.isLow, isFalse);
    });
  });

  group('typicalDose', () {
    test('averages the latest doses, default without cups', () {
      expect(typicalDose([]), defaultDoseG);
      expect(typicalDose([18, 18, 16]), closeTo(17.33, 0.01));
      expect(typicalDose([20, 10, 10, 10, 10, 10, 99]), 12);
      expect(typicalDose([0, 15]), 15);
    });
  });

  group('daysOffRoast', () {
    final roast = DateTime(2026, 11, 1, 9);

    test('whole days, never negative', () {
      expect(daysOffRoast(roast, DateTime(2026, 11, 1, 20)), 0);
      expect(daysOffRoast(roast, DateTime(2026, 11, 11, 10)), 10);
      expect(daysOffRoast(roast, DateTime(2026, 10, 30)), 0);
    });

    test('freezer time does not count', () {
      final freezes = [
        FreezePeriod(
          id: 'f',
          createdAt: roast,
          updatedAt: roast,
          bagId: 'b',
          frozenAt: DateTime(2026, 11, 3, 9),
          thawedAt: DateTime(2026, 11, 23, 9),
        ),
      ];
      expect(
        daysOffRoast(roast, DateTime(2026, 11, 25, 9), freezes: freezes),
        4,
      );
    });

    test('a bag still in the freezer stops ageing', () {
      final freezes = [
        FreezePeriod(
          id: 'f',
          createdAt: roast,
          updatedAt: roast,
          bagId: 'b',
          frozenAt: DateTime(2026, 11, 5, 9),
        ),
      ];
      expect(daysOffRoast(roast, DateTime(2026, 12, 25), freezes: freezes), 4);
    });
  });

  test('card state from status and stock', () {
    const ok = BagStock(initialG: 250, remainingG: 200);
    const low = BagStock(initialG: 250, remainingG: 20);
    expect(cardState(BagStatus.sealed, ok), BagCardState.sealed);
    expect(cardState(BagStatus.open, ok), BagCardState.open);
    expect(cardState(BagStatus.open, low), BagCardState.low);
    expect(cardState(BagStatus.frozen, low), BagCardState.frozen);
    expect(cardState(BagStatus.finished, ok), BagCardState.finished);
  });
}
