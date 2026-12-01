import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/bags_repository.dart';
import 'package:dial/data/repositories/beans_repository.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';
import 'package:dial/data/repositories/roasters_repository.dart';
import 'package:dial/data/repositories/settings_repository.dart';
import 'package:dial/data/seed/seed_importer.dart';
import 'package:dial/data/services/cup_log_service.dart';
import 'package:dial/data/services/method_editor_service.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/methods/custom_variables.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late MethodEditorService service;
  late MethodDefinition v60;
  late Bag bag;

  setUp(() async {
    setupTestLocator();
    await getIt<SeedImporter>().run(getIt<SeedCatalog>());
    service = getIt<MethodEditorService>();
    v60 = (await getIt<MethodsRepository>().byCode('v60'))!;
    final roaster = await getIt<RoastersRepository>().create(name: 'R');
    final bean = await getIt<BeansRepository>().insert(
      BeansCompanion.insert(roasterId: roaster.id, name: 'B'),
    );
    bag = await getIt<BagsRepository>().create(
      beanId: bean.id,
      roastDate: DateTime(2026, 11, 1),
      initialWeightG: 250,
    );
  });
  tearDown(() => getIt.reset());

  const kettle = CustomVariableDraft(
    label: 'Kettle',
    type: CustomVarType.choice,
    options: [
      (code: null, label: 'Gooseneck'),
      (code: null, label: 'Stovetop'),
    ],
  );
  const rinsed = CustomVariableDraft(
    label: 'Rinsed paper',
    type: CustomVarType.yesNo,
  );

  Future<MethodDefinition> reload(String id) async =>
      (await getIt<MethodsRepository>().byId(id))!;

  Future<Cup> log(MethodDefinition m, Map<String, Object?> extra) async {
    final fresh = await reload(m.id);
    return getIt<CupLogService>().log(
      CupDraft(
        kind: CupKind.home,
        bagId: bag.id,
        methodId: m.id,
        brewedAt: DateTime(2026, 11, 20, 8),
        values: {
          'dose_g': 15.0,
          'water_g': 250.0,
          'grind_setting': 100,
          'total_time_s': 180,
          ...extra,
        },
        variables: parseVariables(jsonDecode(fresh.variablesJson) as List),
      ),
    );
  }

  Future<Map<String, Object?>> valuesOf(Cup c) async => (jsonDecode(
    (await getIt<CupsRepository>().byId(c.id))!.valuesJson!,
  ) as Map).cast<String, Object?>();

  test('your fields go after the built-in ones, with "my_" keys', () async {
    await service.save(v60.id, [kettle, rinsed]);
    final m = await reload(v60.id);
    final keys = [for (final v in MethodEditorService.variablesOf(m)) v['key']];
    expect(keys.first, 'dose_g');
    expect(keys.sublist(keys.length - 2), ['my_kettle', 'my_rinsed_paper']);
    final custom = MethodEditorService.customOf(m);
    expect(custom.map((c) => c.key), ['my_kettle', 'my_rinsed_paper']);
    expect(custom.first.options.map((o) => o.code), ['gooseneck', 'stovetop']);
  });

  test('a cup logged with your field keeps its value', () async {
    await service.save(v60.id, [kettle]);
    final cup = await log(v60, {'my_kettle': 'stovetop'});
    expect((await valuesOf(cup))['my_kettle'], 'stovetop');
  });

  test('removing a field clears it from logged cups, after a count', () async {
    await service.save(v60.id, [kettle, rinsed]);
    final a = await log(v60, {
      'my_kettle': 'stovetop',
      'my_rinsed_paper': true,
    });
    await log(v60, {'my_rinsed_paper': false});
    final [k, _] = MethodEditorService.customOf(await reload(v60.id));

    expect(await service.affectedCups(v60.id, [k]), 2);
    expect(
      await service.affectedCups(
        v60.id,
        MethodEditorService.customOf(await reload(v60.id)),
      ),
      0,
    );
    await service.save(v60.id, [k]);
    final values = await valuesOf(a);
    expect(values['my_kettle'], 'stovetop');
    expect(values.containsKey('my_rinsed_paper'), isFalse);
    expect(values['dose_g'], isNull, reason: 'core values are columns');
  });

  test('renaming an option keeps the cups that picked it', () async {
    await service.save(v60.id, [kettle]);
    final cup = await log(v60, {'my_kettle': 'gooseneck'});
    final [k] = MethodEditorService.customOf(await reload(v60.id));
    final renamed = k.copyWith(
      label: 'My kettle',
      options: [(code: 'gooseneck', label: 'Swan neck'), k.options.last],
    );
    expect(await service.affectedCups(v60.id, [renamed]), 0);
    await service.save(v60.id, [renamed]);
    expect((await valuesOf(cup))['my_kettle'], 'gooseneck');
    final def = parseVariables(
      MethodEditorService.variablesOf(await reload(v60.id)),
    ).last;
    expect(def.key, 'my_kettle');
    expect(def.label.en, 'My kettle');
    expect(def.options.first.label.en, 'Swan neck');
  });

  test('a new filter method: the V60 basics, none of its pours', () async {
    await service.save(v60.id, [kettle]);
    final m = await service.create(
      name: ' Orea ',
      base: MethodBase.filter,
      variables: [rinsed],
    );
    expect(m.customName, 'Orea');
    expect(m.code, isNull);
    expect(m.kind, MethodKind.custom);
    final keys = {for (final v in MethodEditorService.variablesOf(m)) v['key']};
    expect(keys, containsAll(['dose_g', 'water_g', 'ratio', 'grind_setting']));
    expect(keys, isNot(contains('bloom_time_s')));
    expect(keys, isNot(contains('my_kettle')), reason: "the V60's own field");
    expect(keys, contains('my_rinsed_paper'));
    final logging = await getIt<MethodsRepository>().forLogging(
      seedOrder: [for (final s in getIt<SeedCatalog>().methods) s.code],
    );
    expect(logging.last.id, m.id);
    final cup = await log(m, {'my_rinsed_paper': true});
    expect(cup.methodId, m.id);
    expect((await valuesOf(cup))['my_rinsed_paper'], isTrue);
  });

  test('a new espresso method keeps the espresso kind', () async {
    final m = await service.create(name: 'Flair', base: MethodBase.espresso);
    expect(m.kind, MethodKind.espresso);
    expect({
      for (final v in MethodEditorService.variablesOf(m)) v['key'],
    }, containsAll(['dose_g', 'yield_g', 'time_s']));
  });

  test('a seed update of the V60 keeps your fields', () async {
    await service.save(v60.id, [kettle]);
    await getIt<SettingsRepository>().set(
      SeedImporter.versionKey('methods'),
      '0',
    );
    expect(await getIt<SeedImporter>().run(getIt<SeedCatalog>()), isTrue);
    final custom = MethodEditorService.customOf(await reload(v60.id));
    expect(custom.single.key, 'my_kettle');
  });
}
