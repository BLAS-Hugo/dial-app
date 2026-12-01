import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/domain/gear/gear_capabilities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';

void main() {
  late SeedCatalog catalog;
  setUpAll(() => catalog = seedCatalog());

  GearDraft preset(String code, {bool french = false}) => GearDraft.fromPreset(
    catalog.gearPresets.firstWhere((p) => p.code == code),
    french: french,
  );

  group('capability rules', () {
    test('basic kettle: no temperature field', () {
      final kettle = preset('basic_kettle');
      expect(kettle.type, GearType.kettle);
      expect(
        CapabilityRules.temperatureField(kettle.type, kettle.capabilities),
        TempControl.none,
      );
    });

    test('precise gooseneck: °C field with its range', () {
      final kettle = preset('gooseneck_precise');
      expect(
        CapabilityRules.temperatureField(kettle.type, kettle.capabilities),
        TempControl.precise,
      );
      expect(kettle.capabilities.tempRange, (min: 40, max: 100));
    });

    test('Ninja: levels, built-in grinder, frother, fixed pressure', () {
      final ninja = preset('ninja_luxe_cafe');
      final c = ninja.capabilities;
      expect(ninja.type, GearType.espressoMachine);
      expect(
        CapabilityRules.temperatureField(ninja.type, c),
        TempControl.levels,
      );
      expect(c.tempLevels.map((l) => l.code), ['low', 'medium', 'high']);
      expect(CapabilityRules.grinds(ninja.type, c), isTrue);
      expect(c.builtInGrinder!.min, 1);
      expect(c.builtInGrinder!.max, 25);
      expect(ninja.maxSetting, 25);
      expect(c.frother, isTrue);
      expect(c.preinfusionControl, isFalse);
      expect(c.pressureControl, isFalse);
    });

    test('temperature never applies to brewers or grinders', () {
      final v60 = preset('hario_v60_02');
      expect(
        CapabilityRules.temperatureField(
          v60.type,
          v60.capabilities.copyWith(tempControl: TempControl.precise),
        ),
        TempControl.none,
      );
      expect(v60.capabilities.method, 'v60');
      expect(CapabilityRules.grinds(v60.type, v60.capabilities), isFalse);
    });

    test('scale auto-timer flag', () {
      final scale = preset('scale_auto_timer');
      expect(scale.capabilities.autoTimer, isTrue);
      expect(CapabilityRules.hasAutoTimer(scale.type), isTrue);
    });
  });

  group('grinder defaults', () {
    test('K6: 60 clicks per rotation, seeded defaults, notation', () {
      final k6 = preset('kingrinder_k6');
      expect(k6.clicksPerRotation, 60);
      expect(k6.capabilities.grinderAdjustment, GrinderAdjustment.stepped);
      expect(grinderDefault(k6.capabilities, 'espresso'), 30);
      expect(grinderDefault(k6.capabilities, 'filter'), 100);
      expect(k6.notation!.format(80), '1.20');
    });

    test('blank grinder: stepped, 30 clicks', () {
      final g = GearDraft.blank(GearType.grinder);
      expect(g.clicksPerRotation, 30);
      expect(g.capabilities.grinderAdjustment, GrinderAdjustment.stepped);
      expect(grinderDefault(g.capabilities, 'filter'), isNull);
    });

    test('stepless grinders have no notation and store no clicks', () {
      final g = GearDraft.blank(GearType.grinder).copyWith(
        name: 'Comandante-ish',
        capabilities: GearCapabilities(
          grinderAdjustment: GrinderAdjustment.stepless,
        ),
      );
      expect(g.notation, isNull);
      expect(g.toCompanion().clicksPerRotation.value, isNull);
    });
  });

  group('drafts', () {
    test('French preset names for generic gear, brand names unchanged', () {
      expect(preset('basic_kettle', french: true).name, 'Bouilloire simple');
      expect(preset('kingrinder_k6', french: true).name, 'KINGrinder K6');
    });

    test('validation', () {
      expect(GearDraft.blank(GearType.kettle).validate(), 'name');
      expect(
        GearDraft.blank(GearType.grinder)
            .copyWith(name: 'G', clicksPerRotation: 0)
            .validate(),
        'clicksPerRotation',
      );
      expect(preset('kingrinder_k6').validate(), isNull);
    });

    test('capabilities survive encode → decode, extra keys included', () {
      final k6 = preset('kingrinder_k6');
      final back = GearCapabilities.decode(k6.capabilities.encode());
      expect(back.grinderAdjustment, GrinderAdjustment.stepped);
      expect(back.extra['typicalRange'], isNotNull);
      final ninja = preset('ninja_luxe_cafe');
      final ninjaBack = GearCapabilities.decode(ninja.capabilities.encode());
      expect(ninjaBack.tempLevels.first.label.fr, 'Basse');
      expect(ninjaBack.builtInGrinder!.max, 25);
    });

    test('a row round-trips through the draft', () {
      final k6 = preset('kingrinder_k6');
      final c = k6.toCompanion();
      final row = GearItem(
        id: 'x',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        type: c.type.value,
        name: c.name.value,
        presetCode: c.presetCode.value,
        capabilitiesJson: c.capabilitiesJson.value,
        clicksPerRotation: c.clicksPerRotation.value,
        maxSetting: c.maxSetting.value,
      );
      final back = GearDraft.fromRow(row);
      expect(back.clicksPerRotation, 60);
      expect(back.presetCode, 'kingrinder_k6');
      expect(back.notation!.format(100), '1.40');
    });
  });
}
