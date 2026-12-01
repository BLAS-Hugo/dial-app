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

    FreezePeriod period(DateTime from, [DateTime? to]) => FreezePeriod(
      id: '$from',
      createdAt: roast,
      updatedAt: roast,
      bagId: 'b',
      frozenAt: from,
      thawedAt: to,
    );

    test('several frozen periods add up', () {
      final freezes = [
        // Out of order on purpose.
        period(DateTime(2026, 11, 20, 9), DateTime(2026, 11, 30, 9)),
        period(DateTime(2026, 11, 3, 9), DateTime(2026, 11, 8, 9)),
        period(DateTime(2026, 12, 5, 9)),
      ];
      final now = DateTime(2026, 12, 10, 9);
      expect(frozenFor(freezes, now), const Duration(days: 20));
      // 39 days since roast, 20 in the freezer.
      expect(daysOffRoast(roast, now, freezes: freezes), 19);
    });

    test('overlapping periods count once (a split copies its parent)', () {
      final freezes = [
        period(DateTime(2026, 11, 3), DateTime(2026, 11, 13)),
        period(DateTime(2026, 11, 3), DateTime(2026, 11, 13)),
        period(DateTime(2026, 11, 10), DateTime(2026, 11, 15)),
      ];
      expect(
        frozenFor(freezes, DateTime(2026, 11, 20)),
        const Duration(days: 12),
      );
    });

    test('periods after now do not count yet', () {
      final freezes = [
        period(DateTime(2026, 11, 3), DateTime(2026, 11, 13)),
        period(DateTime(2026, 11, 30)),
      ];
      expect(
        frozenFor(freezes, DateTime(2026, 11, 8)),
        const Duration(days: 5),
      );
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
