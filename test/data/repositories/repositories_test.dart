import 'package:dial/core/db/app_database.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:dial/data/repositories/stock_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_test/flutter_test.dart';

import 'test_db.dart';

void main() {
  late AppDatabase db;
  late RoastersRepository roasters;
  late BeansRepository beans;
  late StockRepository stock;
  late BagsRepository bags;
  late CupsRepository cups;

  setUp(() {
    db = testDb();
    roasters = RoastersRepository(db);
    beans = BeansRepository(db);
    stock = StockRepository(db);
    bags = BagsRepository(db, stock);
    cups = CupsRepository(db);
  });
  tearDown(() => db.close());

  Future<Bean> aBean() async {
    final r = await roasters.create(name: 'Café Mokxa', country: 'FR');
    return beans.insert(BeansCompanion.insert(roasterId: r.id, name: 'Kenya'));
  }

  group('SyncableRepository', () {
    test('insert fills a UUID v7 id and timestamps', () async {
      final r = await roasters.create(name: '  Belleville ');
      expect(r.name, 'Belleville');
      expect(
        r.id,
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab]')),
      );
      expect(r.createdAt, r.updatedAt);
      expect(r.deletedAt, isNull);
    });

    test('ids sort by creation', () async {
      final a = await roasters.create(name: 'B');
      final b = await roasters.create(name: 'A');
      expect((await roasters.all()).map((r) => r.id), [a.id, b.id]);
    });

    test('update writes fields and bumps updatedAt', () async {
      final r = await roasters.create(name: 'Old');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(
        await roasters.update(
          r.id,
          const RoastersCompanion(name: Value('New')),
        ),
        isTrue,
      );
      final after = (await roasters.byId(r.id))!;
      expect(after.name, 'New');
      expect(after.updatedAt.isAfter(r.updatedAt), isTrue);
      expect(after.createdAt, r.createdAt);
    });

    test('soft delete hides the row but keeps it', () async {
      final r = await roasters.create(name: 'Gone');
      expect(await roasters.softDelete(r.id), isTrue);
      expect(await roasters.byId(r.id), isNull);
      expect(await roasters.all(), isEmpty);
      expect(await roasters.softDelete(r.id), isFalse);
      expect(
        await roasters.update(r.id, const RoastersCompanion(city: Value('x'))),
        isFalse,
      );
      final raw = await db.select(db.roasters).getSingle();
      expect(raw.deletedAt, isNotNull);
    });

    test('watchAll emits on change', () async {
      final emissions = roasters.watchAll().map((l) => l.length);
      expectLater(emissions, emitsInOrder([0, 1]));
      await Future<void>.delayed(Duration.zero);
      await roasters.create(name: 'Streamed');
    });

    test('millisecond precision survives a round trip', () async {
      final r = await roasters.create(name: 'Precise');
      final read = (await roasters.byId(r.id))!;
      expect(read.createdAt.millisecond, r.createdAt.millisecond);
    });
  });

  group('RoastersRepository', () {
    test('search is case-insensitive and skips deleted', () async {
      await roasters.create(name: 'Café Mokxa');
      final gone = await roasters.create(name: 'Mok Coffee');
      await roasters.create(name: 'Belleville');
      await roasters.softDelete(gone.id);
      expect((await roasters.search('MOK')).map((r) => r.name), ['Café Mokxa']);
    });
  });

  group('BeansRepository', () {
    test('only roaster and name are required', () async {
      final b = await aBean();
      expect(b.decaf, isFalse);
      expect(b.staple, isFalse);
      expect(b.lowStockDoses, 2);
      expect(b.roastIntent, isNull);
    });

    test('rejects an unknown roaster', () async {
      await expectLater(
        beans.insert(BeansCompanion.insert(roasterId: 'nope', name: 'x')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('rejects an empty name', () async {
      final r = await roasters.create(name: 'R');
      await expectLater(
        beans.insert(BeansCompanion.insert(roasterId: r.id, name: '')),
        throwsA(anything),
      );
    });

    test('stores enums by seed code', () async {
      final r = await roasters.create(name: 'R');
      await beans.insert(
        BeansCompanion.insert(
          roasterId: r.id,
          name: 'Omni',
          roastIntent: const Value(RoastIntent.omni),
        ),
      );
      final raw = await db
          .customSelect('SELECT roast_intent FROM beans')
          .getSingle();
      expect(raw.read<String>('roast_intent'), 'omni');
    });

    test('tags replace only the sets passed', () async {
      final b = await aBean();
      await beans.setTags(
        b.id,
        countries: {'KE'},
        varieties: {'sl28', 'sl34'},
        roasterNotes: {'blackcurrant'},
      );
      await beans.setTags(b.id, varieties: {'batian'});
      expect(await beans.countries(b.id), {'KE'});
      expect(await beans.varieties(b.id), {'batian'});
      expect(await beans.roasterNotes(b.id), {'blackcurrant'});
    });

    test('byRoaster lists live beans by name', () async {
      final r = await roasters.create(name: 'R');
      for (final n in ['Zeta', 'Alpha']) {
        await beans.insert(BeansCompanion.insert(roasterId: r.id, name: n));
      }
      expect((await beans.byRoaster(r.id)).map((b) => b.name), [
        'Alpha',
        'Zeta',
      ]);
    });
  });

  group('Bags and the stock ledger', () {
    test('a new bag is sealed and its stock is its weight', () async {
      final bean = await aBean();
      final bag = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 20),
        initialWeightG: 250,
      );
      expect(bag.status, BagStatus.sealed);
      expect(await stock.remainingG(bag.id), 250);
      final ledger = await stock.byBag(bag.id);
      expect(ledger.single.reason, StockReason.initial);
    });

    test('stock = initial - doses + corrections', () async {
      final bean = await aBean();
      final bag = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 20),
        initialWeightG: 250,
      );
      final cup = await cups.insert(
        CupsCompanion.insert(
          kind: CupKind.home,
          brewedAt: DateTime(2026, 12, 1),
          bagId: Value(bag.id),
          doseG: const Value(15.5),
        ),
      );
      await stock.record(
        bagId: bag.id,
        deltaG: -15.5,
        reason: StockReason.cup,
        cupId: cup.id,
      );
      await stock.record(bagId: bag.id, deltaG: -18, reason: StockReason.cup);
      await stock.record(
        bagId: bag.id,
        deltaG: 3,
        reason: StockReason.correction,
      );
      expect(await stock.remainingG(bag.id), 219.5);

      // Deleting the cup's movement puts the dose back.
      expect(await stock.softDeleteForCup(cup.id), 1);
      expect(await stock.remainingG(bag.id), 235);
    });

    test('stock of an unknown bag is 0', () async {
      expect(await stock.remainingG('none'), 0);
    });

    test('watchRemainingG follows the ledger', () async {
      final bean = await aBean();
      final bag = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 20),
        initialWeightG: 100,
      );
      expectLater(stock.watchRemainingG(bag.id), emitsInOrder([100.0, 85.0]));
      await Future<void>.delayed(Duration.zero);
      await stock.record(bagId: bag.id, deltaG: -15, reason: StockReason.cup);
    });

    test('rejects a zero-gram bag', () async {
      final bean = await aBean();
      await expectLater(
        bags.create(
          beanId: bean.id,
          roastDate: DateTime(2026, 11, 20),
          initialWeightG: 0,
        ),
        throwsA(anything),
      );
      expect(await bags.byBean(bean.id), isEmpty);
    });

    test('freeze and thaw track periods and status', () async {
      final bean = await aBean();
      final bag = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 1),
        initialWeightG: 150,
      );
      await bags.freeze(bag.id, at: DateTime(2026, 11, 5));
      expect((await bags.byId(bag.id))!.status, BagStatus.frozen);
      await bags.thaw(bag.id, at: DateTime(2026, 11, 25));
      expect((await bags.byId(bag.id))!.status, BagStatus.open);
      final periods = await bags.freezePeriods(bag.id);
      expect(periods.single.frozenAt, DateTime(2026, 11, 5));
      expect(periods.single.thawedAt, DateTime(2026, 11, 25));
    });

    test('watchByStatus filters by status', () async {
      final bean = await aBean();
      final a = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 1),
        initialWeightG: 250,
      );
      await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 2),
        initialWeightG: 250,
      );
      await bags.update(
        a.id,
        const BagsCompanion(status: Value(BagStatus.open)),
      );
      final open = await bags.watchByStatus({BagStatus.open}).first;
      expect(open.map((b) => b.id), [a.id]);
    });
  });

  group('CupsRepository', () {
    test('flavours, flags and journal order', () async {
      final older = await cups.insert(
        CupsCompanion.insert(
          kind: CupKind.cafe,
          brewedAt: DateTime(2026, 1, 1),
        ),
      );
      final newer = await cups.insert(
        CupsCompanion.insert(
          kind: CupKind.cafe,
          brewedAt: DateTime(2026, 2, 1),
          flags: Value(CupFlag.encode({CupFlag.sour, CupFlag.light})),
        ),
      );
      await cups.setFlavours(newer.id, {'lemon', 'black_tea'});
      await cups.setFlavours(newer.id, {'lemon'});
      expect(await cups.flavours(newer.id), {'lemon'});

      final journal = await cups.watchJournal().first;
      expect(journal.map((c) => c.id), [newer.id, older.id]);
      expect(CupFlag.decode(journal.first.flags), {
        CupFlag.sour,
        CupFlag.light,
      });
      expect(journal.last.grade, isNull, reason: 'unrated is null, not 3');
    });
  });

  group('Catalog repositories', () {
    test('gear by type, methods and recipes by code', () async {
      final gear = GearRepository(db);
      final methods = MethodsRepository(db);
      final recipes = RecipesRepository(db);

      await gear.insert(
        GearCompanion.insert(
          type: GearType.grinder,
          name: 'KINGrinder K6',
          presetCode: const Value('kingrinder_k6'),
          clicksPerRotation: const Value(60),
        ),
      );
      await gear.insert(
        GearCompanion.insert(type: GearType.kettle, name: 'Kettle'),
      );
      final grinders = await gear.byType(GearType.grinder);
      expect(grinders.single.clicksPerRotation, 60);
      expect(grinders.single.capabilitiesJson, '{}');

      final v60 = await methods.insert(
        MethodDefinitionsCompanion.insert(
          code: const Value('v60'),
          kind: MethodKind.pourOver,
          variablesJson: '[]',
          builtIn: const Value(true),
        ),
      );
      await methods.softDelete(v60.id);
      expect((await methods.byCode('v60'))?.id, v60.id);

      await expectLater(
        methods.insert(
          MethodDefinitionsCompanion.insert(
            code: const Value('v60'),
            kind: MethodKind.pourOver,
            variablesJson: '[]',
          ),
        ),
        throwsA(anything),
        reason: 'seed codes are unique',
      );

      final r = await recipes.insert(
        RecipesCompanion.insert(
          code: const Value('v60_double_bloom_single_pour'),
          methodId: v60.id,
          name: 'Double bloom',
          ratio: 16.7,
        ),
      );
      expect((await recipes.byMethod(v60.id)).single.id, r.id);
      expect(
        (await recipes.byCode('v60_double_bloom_single_pour'))?.phasesJson,
        '[]',
      );
    });

    test('venues and suggestions', () async {
      final venues = VenuesRepository(db);
      final suggestions = SuggestionsRepository(db);
      final methods = MethodsRepository(db);

      final v = await venues.insert(VenuesCompanion.insert(name: 'Ten Belles'));
      expect((await venues.byId(v.id))?.name, 'Ten Belles');

      final bean = await aBean();
      final bag = await bags.create(
        beanId: bean.id,
        roastDate: DateTime(2026, 11, 20),
        initialWeightG: 250,
      );
      final m = await methods.insert(
        MethodDefinitionsCompanion.insert(
          kind: MethodKind.pourOver,
          variablesJson: '[]',
        ),
      );
      final s = await suggestions.insert(
        SuggestionsCompanion.insert(
          bagId: bag.id,
          methodId: m.id,
          ruleId: 'sour_grind_finer',
          payloadJson: '{"variable":"grindSetting","delta":-4}',
        ),
      );
      await suggestions.update(
        s.id,
        const SuggestionsCompanion(outcome: Value(SuggestionOutcome.better)),
      );
      final list = await suggestions.byBagAndMethod(bag.id, m.id);
      expect(list.single.outcome, SuggestionOutcome.better);
    });
  });

  group('SettingsRepository', () {
    test('set, overwrite, watch and remove', () async {
      final settings = SettingsRepository(db);
      expect(await settings.get('theme'), isNull);
      expectLater(
        settings.watch('theme'),
        emitsInOrder([null, 'dark', 'light', null]),
      );
      await Future<void>.delayed(Duration.zero);
      await settings.set('theme', 'dark');
      await settings.set('theme', 'light');
      expect(await settings.get('theme'), 'light');
      await settings.remove('theme');
    });
  });
}
