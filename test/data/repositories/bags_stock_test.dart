import 'package:dial/core/db/app_database.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import 'test_db.dart';

void main() {
  late AppDatabase db;
  late BagsRepository bags;
  late StockRepository stock;
  late CupsRepository cups;
  late String beanId;

  setUp(() async {
    db = testDb();
    stock = StockRepository(db);
    bags = BagsRepository(db, stock);
    cups = CupsRepository(db);
    final r = await RoastersRepository(db).create(name: 'R');
    beanId = (await BeansRepository(
      db,
    ).insert(BeansCompanion.insert(roasterId: r.id, name: 'B'))).id;
  });
  tearDown(() => db.close());

  Future<Bag> aBag({int g = 250, DateTime? roast}) => bags.create(
    beanId: beanId,
    roastDate: roast ?? DateTime(2026, 11, 20),
    initialWeightG: g,
  );

  Future<void> cup(Bag bag, double dose, DateTime at) async {
    final c = await cups.insert(
      CupsCompanion.insert(
        kind: CupKind.home,
        brewedAt: at,
        bagId: Value(bag.id),
        doseG: Value(dose),
      ),
    );
    await stock.record(
      bagId: bag.id,
      deltaG: -dose,
      reason: StockReason.cup,
      cupId: c.id,
    );
  }

  test('opened once, on the first call only', () async {
    final bag = await aBag();
    expect(await bags.openIfSealed(bag.id, at: DateTime(2026, 11, 22)), isTrue);
    expect(
      await bags.openIfSealed(bag.id, at: DateTime(2026, 11, 25)),
      isFalse,
    );
    final open = (await bags.byId(bag.id))!;
    expect(open.status, BagStatus.open);
    expect(open.openedAt, DateTime(2026, 11, 22));
  });

  test('weigh bag: correction makes stock match the scale', () async {
    final bag = await aBag();
    await cup(bag, 15, DateTime(2026, 11, 21));
    await cup(bag, 15, DateTime(2026, 11, 22));
    expect(await stock.remainingG(bag.id), 220);
    expect(await bags.correctTo(bag.id, 216.5), -3.5);
    expect(await stock.remainingG(bag.id), 216.5);
    expect(await bags.correctTo(bag.id, 216.5), 0, reason: 'already right');
    final ledger = await stock.byBag(bag.id);
    expect(ledger.map((m) => m.reason), [
      StockReason.initial,
      StockReason.cup,
      StockReason.cup,
      StockReason.correction,
    ]);
  });

  test('stock = initial - doses + corrections, always', () async {
    final bag = await aBag(g: 500);
    var expected = 500.0;
    for (var i = 0; i < 12; i++) {
      final dose = 14 + (i % 3) * 1.5;
      await cup(bag, dose, DateTime(2026, 11, 21 + i));
      expected -= dose;
    }
    await bags.correctTo(bag.id, expected + 4);
    expect(await stock.remainingG(bag.id), closeTo(expected + 4, 1e-9));
  });

  test('recent doses, newest first', () async {
    final bag = await aBag();
    await cup(bag, 15, DateTime(2026, 11, 21));
    await cup(bag, 18, DateTime(2026, 11, 23));
    await cup(bag, 16, DateTime(2026, 11, 22));
    expect(await bags.recentDoses(bag.id, limit: 2), [18, 16]);
  });

  test('finish keeps the bag, with a date', () async {
    final bag = await aBag();
    await bags.finish(bag.id, at: DateTime(2026, 12, 1));
    final done = (await bags.byId(bag.id))!;
    expect(done.status, BagStatus.finished);
    expect(done.finishedAt, DateTime(2026, 12, 1));
  });

  test('watchWithStock: each bag with its remaining grams', () async {
    final older = await aBag(roast: DateTime(2026, 10, 1));
    final newer = await aBag(g: 150, roast: DateTime(2026, 11, 1));
    await cup(older, 20, DateTime(2026, 11, 2));
    final rows = await bags.watchWithStock(beanId).first;
    expect(rows.map((r) => r.$1.id), [newer.id, older.id]);
    expect(rows.map((r) => r.$2), [150, 230]);
  });

  group('split', () {
    test('moves grams to a sibling with a split ledger', () async {
      final bag = await aBag();
      await cup(bag, 15, DateTime(2026, 11, 22));
      final child = await bags.split(bag.id, grams: 100);

      expect(child.parentBagId, bag.id);
      expect(child.beanId, bag.beanId);
      expect(child.roastDate, bag.roastDate);
      expect(child.initialWeightG, 100);
      expect(await stock.remainingG(bag.id), 135);
      expect(await stock.remainingG(child.id), 100);

      final parentLedger = await stock.byBag(bag.id);
      expect(parentLedger.last.reason, StockReason.split);
      expect(parentLedger.last.deltaG, -100);
      final childLedger = await stock.byBag(child.id);
      expect(childLedger.single.reason, StockReason.split);
      expect(childLedger.single.deltaG, 100);
      // Nothing is created or lost.
      expect(
        [
          ...parentLedger,
          ...childLedger,
        ].fold<double>(0, (a, m) => a + m.deltaG),
        235,
      );
    });

    test('keeps the status and the freezer history; can freeze', () async {
      final bag = await aBag(roast: DateTime(2026, 11, 1));
      await bags.openIfSealed(bag.id, at: DateTime(2026, 11, 2));
      await bags.freeze(bag.id, at: DateTime(2026, 11, 3));
      await bags.thaw(bag.id, at: DateTime(2026, 11, 13));

      final open = await bags.split(bag.id, grams: 50);
      expect(open.status, BagStatus.open);
      expect(open.openedAt, DateTime(2026, 11, 2));
      expect(
        (await bags.freezePeriods(open.id))
            .map((f) => (f.frozenAt, f.thawedAt)),
        [(DateTime(2026, 11, 3), DateTime(2026, 11, 13))],
      );

      final frozen = await bags.split(
        bag.id,
        grams: 100,
        freeze: true,
        at: DateTime(2026, 11, 14),
      );
      expect(frozen.status, BagStatus.frozen);
      expect(await bags.freezePeriods(frozen.id), hasLength(2));
      expect((await bags.byId(bag.id))!.status, BagStatus.open);
      expect(await stock.remainingG(bag.id), 100);
    });

    test('refuses more than is left, or a finished bag', () async {
      final bag = await aBag(g: 100);
      expect(() => bags.split(bag.id, grams: 101), throwsArgumentError);
      expect(() => bags.split(bag.id, grams: 0), throwsArgumentError);
      await bags.finish(bag.id);
      expect(() => bags.split(bag.id, grams: 10), throwsStateError);
    });
  });

  group('watchShelf', () {
    test('open and sealed bags with bean, roaster and stock', () async {
      final sealed = await aBag(roast: DateTime(2026, 11, 10));
      final open = await aBag(roast: DateTime(2026, 11, 20));
      await bags.openIfSealed(open.id, at: DateTime(2026, 11, 22));
      await cup(open, 18, DateTime(2026, 11, 23));
      final finished = await aBag();
      await bags.finish(finished.id);

      final shelf = await bags.watchShelf().first;
      expect([for (final s in shelf) s.bag.id], [open.id, sealed.id]);
      expect(shelf.first.bean.name, 'B');
      expect(shelf.first.roaster.name, 'R');
      expect(shelf.first.remainingG, 232);
      expect(shelf.last.remainingG, 250);
    });

    test('emits again when a bag is added or a cup is logged', () async {
      final seen = <List<double>>[];
      final sub = bags.watchShelf().listen(
        (s) => seen.add([for (final b in s) b.remainingG]),
      );
      await pumpEventQueue();
      expect(seen.last, isEmpty);

      final bag = await aBag();
      await pumpEventQueue();
      expect(seen.last, [250]);

      await cup(bag, 15, DateTime(2026, 11, 25));
      await pumpEventQueue();
      expect(seen.last, [235]);
      await sub.cancel();
    });
  });
}
