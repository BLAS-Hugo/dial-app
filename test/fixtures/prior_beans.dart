import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:drift/drift.dart' show Value;

/// The K6, two past beans with V60 cups and a new bag of a third:
///
/// - Belleville Kenya (washed, light, KE): best recipe 16 g → 256 g at
///   92 clicks, 4.5 twice.
/// - Café Lomi Brazil (natural, dark, BR): 20 g → 300 g at 110, 4.5 twice.
/// - The new bag: Café Lomi Kenya (washed, light, KE). Similar to the
///   Belleville Kenya (0.75 of 0.9 known → 0.75), not to the Brazil
///   (0.12).
/// [newBean] overrides the new bag's bean (roaster `other` is a third
/// roaster).
Future<({Bag newBag, GearItem k6, Bean kenya})> seedPriorBeans({
  ({String process, int step, String country, String roaster})? newBean,
}) async {
  final catalog = getIt<SeedCatalog>();
  final k6 = await getIt<GearRepository>().insert(
    GearDraft.fromPreset(
      catalog.gearPresets.firstWhere((p) => p.code == 'kingrinder_k6'),
      french: false,
    ).toCompanion(),
  );
  final v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
  final belleville = await getIt<RoastersRepository>().create(
    name: 'Belleville',
  );
  final lomi = await getIt<RoastersRepository>().create(name: 'Café Lomi');

  Future<(Bean, Bag)> bean(
    String roasterId,
    String name,
    String process,
    int step,
    String country,
  ) async {
    final b = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(
        roasterId: roasterId,
        name: name,
        process: Value(process),
        roastStep: Value(step),
      ),
    );
    await getIt<BeansRepository>().setTags(b.id, countries: {country});
    final bag = await getIt<BagsRepository>().create(
      beanId: b.id,
      roastDate: DateTime(2026, 10, 1),
      initialWeightG: 250,
    );
    return (b, bag);
  }

  var minute = 0;
  Future<void> cup(Bag bag, double dose, double water, int grind) =>
      getIt<CupsRepository>().insert(
        CupsCompanion.insert(
          kind: CupKind.home,
          bagId: Value(bag.id),
          methodId: Value(v60.id),
          brewedAt: DateTime(2026, 10, 10, 8, minute++),
          doseG: Value(dose),
          waterOrYieldG: Value(water),
          grinderId: Value(k6.id),
          grindSetting: Value(grind),
          grade: const Value(4.5),
        ),
      );

  final (kenya, kenyaBag) = await bean(
    belleville.id,
    'Kenya',
    'washed',
    2,
    'KE',
  );
  await cup(kenyaBag, 16, 256, 92);
  await cup(kenyaBag, 16, 256, 92);
  final (_, brazilBag) = await bean(lomi.id, 'Brazil', 'natural', 5, 'BR');
  await cup(brazilBag, 20, 300, 110);
  await cup(brazilBag, 20, 300, 110);
  // Newest bag, so the log sheet preselects it.
  await Future<void>.delayed(const Duration(milliseconds: 2));
  final roasterId = switch (newBean?.roaster) {
    null => lomi.id,
    final name => (await getIt<RoastersRepository>().create(name: name)).id,
  };
  final (_, newBag) = await bean(
    roasterId,
    'Kenya Kiambu',
    newBean?.process ?? 'washed',
    newBean?.step ?? 2,
    newBean?.country ?? 'KE',
  );
  return (newBag: newBag, k6: k6, kenya: kenya);
}
