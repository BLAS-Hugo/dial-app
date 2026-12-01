import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/prior_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/prior_beans.dart';
import '../../helpers.dart';

void main() {
  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
  });
  tearDown(() => getIt.reset());

  test(
    'a new bag starts from the similar bean, shrunk to the recipe',
    () async {
      final seed = await seedPriorBeans();
      final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
      final p = (await getIt<PriorService>().startFor(
        seed.newBag,
        v60.id,
        defaultDoseG: 15,
        defaultOutG: 250,
        defaultGrind: 100,
        grinderId: seed.k6.id,
      ))!;
      // Only the Belleville Kenya is similar enough: k = 0.75 / 1.75.
      expect(p.refs.single.beanId, seed.kenya.id);
      expect(p.refs.single.similarity, closeTo(0.75, 1e-9));
      expect(p.doseG, closeTo(15.4, 1e-9));
      expect(p.outG, 252);
      expect(p.grind, 97);
    },
  );

  test('facts carry the process family', () async {
    final seed = await seedPriorBeans();
    final facts = await getIt<PriorService>().beanFacts();
    expect(facts[seed.kenya.id]!.processFamily, 'washed');
    expect(facts[seed.kenya.id]!.countries, {'KE'});
  });

  test('nothing once the bag has a cup on the method, or for an unknown '
      'method', () async {
    final seed = await seedPriorBeans();
    final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    final espresso = (await getIt<MethodsRepository>().byCode('espresso'))!;
    // No past espresso cups.
    expect(
      await getIt<PriorService>().startFor(seed.newBag, espresso.id),
      isNull,
    );
    final kenyaBag = (await getIt<PriorService>().referenceCups(
      v60.id,
    ))[seed.kenya.id]!;
    final bag = await getIt<PriorService>().db
        .select(getIt<PriorService>().db.bags)
        .get();
    final own = bag.firstWhere((b) => b.id == kenyaBag.bagId);
    expect(await getIt<PriorService>().startFor(own, v60.id), isNull);
  });

  test(
    'a bean without a best recipe stands by its best cup from 3.5',
    () async {
      final seed = await seedPriorBeans();
      final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
      final refs = await getIt<PriorService>().referenceCups(v60.id);
      expect(refs[seed.kenya.id]!.doseG, 16);
      expect(refs, hasLength(2));
    },
  );
}
