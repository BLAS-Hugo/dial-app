import 'package:dial/core/db/app_database.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/domain/beans/bean_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_db.dart';

void main() {
  late AppDatabase db;
  late BeansRepository beans;
  late RoastersRepository roasters;

  setUp(() {
    db = testDb();
    beans = BeansRepository(db);
    roasters = RoastersRepository(db);
  });
  tearDown(() => db.close());

  Future<String> save(BeanDraft d, {String? id}) =>
      beans.save(d, roasters: roasters, beanId: id);

  group('save', () {
    test('creates a new roaster inline, once', () async {
      final id = await save(
        const BeanDraft(roaster: NewRoaster('Belleville'), name: 'Kenya'),
      );
      final bean = (await beans.byId(id))!;
      final roaster = (await roasters.byId(bean.roasterId))!;
      expect(roaster.name, 'Belleville');
      await save(
        BeanDraft(
          roaster: ExistingRoaster(roaster.id, roaster.name),
          name: 'Brazil',
        ),
      );
      expect(await roasters.all(), hasLength(1));
    });

    test('edit updates fields and replaces tags', () async {
      final id = await save(
        const BeanDraft(
          roaster: NewRoaster('R'),
          name: 'Blend',
          countries: {'BR', 'ET'},
          varieties: {'bourbon'},
        ),
      );
      final r = (await roasters.all()).single;
      await save(
        BeanDraft(
          roaster: ExistingRoaster(r.id, r.name),
          name: 'Blend v2',
          countries: const {'ET'},
          staple: true,
        ),
        id: id,
      );
      final bean = (await beans.byId(id))!;
      expect(bean.name, 'Blend v2');
      expect(bean.staple, isTrue);
      expect(await beans.countries(id), {'ET'});
      expect(await beans.varieties(id), isEmpty);
      expect(await beans.all(), hasLength(1));
    });
  });

  group('learned picklists', () {
    test('regions: most used first, by country, by prefix', () async {
      await save(
        const BeanDraft(
          roaster: NewRoaster('A'),
          name: '1',
          countries: {'KE'},
          region: 'Nyeri',
        ),
      );
      final r = (await roasters.all()).single;
      final a = ExistingRoaster(r.id, r.name);
      await save(
        BeanDraft(
          roaster: a,
          name: '2',
          countries: const {'KE'},
          region: 'Nyeri',
        ),
      );
      await save(
        BeanDraft(
          roaster: a,
          name: '3',
          countries: const {'KE'},
          region: 'Kirinyaga',
        ),
      );
      await save(
        BeanDraft(
          roaster: a,
          name: '4',
          countries: const {'ET'},
          region: 'Guji',
        ),
      );
      expect(await beans.learnedRegions(), ['Nyeri', 'Guji', 'Kirinyaga']);
      expect(await beans.learnedRegions(country: 'KE'), ['Nyeri', 'Kirinyaga']);
      expect(await beans.learnedRegions(prefix: 'ki'), ['Kirinyaga']);
    });

    test('deleted beans no longer teach', () async {
      final id = await save(
        const BeanDraft(roaster: NewRoaster('A'), name: '1', farm: 'Gatomboya'),
      );
      expect(await beans.learnedFarms(), ['Gatomboya']);
      await beans.softDelete(id);
      expect(await beans.learnedFarms(), isEmpty);
    });
  });

  group('watchList', () {
    setUp(() async {
      await save(
        const BeanDraft(
          roaster: NewRoaster('Belleville'),
          name: 'Kenya',
          countries: {'KE'},
          region: 'Nyeri',
          roastIntent: RoastIntent.filter,
        ),
      );
      final b = (await roasters.all()).single;
      await save(
        BeanDraft(
          roaster: ExistingRoaster(b.id, b.name),
          name: 'Ethiopia decaf',
          decaf: true,
          staple: true,
          roastIntent: RoastIntent.omni,
        ),
      );
      await save(
        const BeanDraft(roaster: NewRoaster('Ten Belles'), name: 'Brazil'),
      );
    });

    Future<List<String>> names(BeanFilter f) async => [
      for (final i in await beans.watchList(f).first) i.bean.name,
    ];

    test('ordered by roaster then name, with roaster and countries', () async {
      final list = await beans.watchList().first;
      expect(list.map((i) => i.bean.name), [
        'Ethiopia decaf',
        'Kenya',
        'Brazil',
      ]);
      expect(list[1].roasterName, 'Belleville');
      expect(list[1].countries, {'KE'});
    });

    test('search hits bean, roaster and region', () async {
      expect(await names(const BeanFilter(query: 'ten')), ['Brazil']);
      expect(await names(const BeanFilter(query: 'NYERI')), ['Kenya']);
      expect(await names(const BeanFilter(query: 'belle')), [
        'Ethiopia decaf',
        'Kenya',
        'Brazil',
      ]);
    });

    test('filters combine', () async {
      expect(await names(const BeanFilter(staplesOnly: true)), [
        'Ethiopia decaf',
      ]);
      expect(
        await names(const BeanFilter(decafOnly: true, query: 'kenya')),
        isEmpty,
      );
      expect(await names(const BeanFilter(roastIntent: RoastIntent.filter)), [
        'Kenya',
      ]);
    });

    test('soft-deleted beans disappear', () async {
      final kenya =
          (await beans.watchList(const BeanFilter(query: 'kenya')).first)
              .single;
      await beans.softDelete(kenya.bean.id);
      expect(await names(const BeanFilter()), ['Ethiopia decaf', 'Brazil']);
    });
  });
}
