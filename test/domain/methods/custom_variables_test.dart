import 'package:dial/domain/methods/custom_variables.dart';
import 'package:dial/domain/methods/variable_def.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validation', () {
    test('a label is required and must be new, any case', () {
      expect(const CustomVariableDraft().validate(), {'label': 'required'});
      expect(const CustomVariableDraft(label: '  ').validate(), {
        'label': 'required',
      });
      expect(
        const CustomVariableDraft(label: 'dose')
            .validate(takenLabels: ['Dose', 'Water']),
        {'label': 'taken'},
      );
      expect(const CustomVariableDraft(label: 'TDS').validate(), isEmpty);
    });

    test('a number range needs min below max', () {
      const d = CustomVariableDraft(label: 'TDS', min: 2, max: 1);
      expect(d.validate(), {'range': 'range'});
      expect(d.copyWith(max: () => 2).validate(), {'range': 'range'});
      expect(d.copyWith(max: () => null).validate(), isEmpty);
    });

    test('a choice needs 2 distinct options; blanks are ignored', () {
      CustomVariableDraft choice(List<String> labels) => CustomVariableDraft(
        label: 'Kettle',
        type: CustomVarType.choice,
        options: [for (final l in labels) (code: null, label: l)],
      );
      expect(choice(['Gooseneck', '']).validate(), {'options': 'few'});
      expect(choice(['Gooseneck', 'gooseneck ']).validate(), {
        'options': 'duplicate',
      });
      expect(choice(['Gooseneck', 'Stovetop', '']).validate(), isEmpty);
    });

    test('a yes/no only needs its label', () {
      expect(
        const CustomVariableDraft(
          label: 'Rinsed paper',
          type: CustomVarType.yesNo,
        ).validate(),
        isEmpty,
      );
    });
  });

  group('JSON', () {
    test('a number with a unit reads like a methods.json variable', () {
      final json = const CustomVariableDraft(
        label: ' Bypass water ',
        unit: 'g',
        min: 0,
        max: 200,
        step: 0.5,
      ).toJson(newKey: 'my_bypass_water');
      expect(json, {
        'key': 'my_bypass_water',
        'label': {'en': 'Bypass water', 'fr': 'Bypass water'},
        'type': 'number',
        'unit': 'g',
        'min': 0.0,
        'max': 200.0,
        'step': 0.5,
        'required': false,
        'role': 'none',
        'section': 'recipe',
        'custom': true,
      });
      final def = VariableDef.fromJson(json);
      expect(def.type, VarType.number);
      expect(def.unit, 'g');
      expect(def.isCore, isFalse);
      expect(CustomVariableDraft.fromJson(json).label, 'Bypass water');
    });

    test('choice options get codes; renamed ones keep theirs', () {
      final json = const CustomVariableDraft(
        key: 'my_kettle',
        label: 'Kettle',
        type: CustomVarType.choice,
        options: [
          (code: 'gooseneck', label: 'Swan neck'),
          (code: null, label: 'Stovetop'),
          (code: null, label: ''),
          (code: null, label: 'Gooseneck'),
        ],
      ).toJson();
      expect(json['key'], 'my_kettle');
      expect(json['type'], 'choice');
      expect(
        [for (final o in json['options']! as List) (o as Map)['code']],
        ['gooseneck', 'stovetop', 'gooseneck_2'],
      );
      final back = CustomVariableDraft.fromJson(json);
      expect(back.type, CustomVarType.choice);
      expect(back.options.first, (code: 'gooseneck', label: 'Swan neck'));
      expect(VariableDef.fromJson(json).options, hasLength(3));
    });

    test('yes/no is a bool variable', () {
      final json = const CustomVariableDraft(
        label: 'Rinsed paper',
        type: CustomVarType.yesNo,
      ).toJson(newKey: 'my_rinsed_paper');
      expect(VariableDef.fromJson(json).type, VarType.boolean);
      expect(CustomVariableDraft.fromJson(json).type, CustomVarType.yesNo);
    });
  });

  test('keys: "my_" plus a slug, never a duplicate', () {
    expect(slug('Température (°C) bypass'), 'temperature_c_bypass');
    expect(slug('!!!'), 'x');
    expect(customKey('TDS', const []), 'my_tds');
    expect(customKey('TDS', const ['my_tds', 'my_tds_2']), 'my_tds_3');
  });

  test('a seed update keeps your variables, unless it now has the key', () {
    final seed = [
      {'key': 'dose_g'},
      {'key': 'my_tds'},
    ];
    final current = [
      {'key': 'dose_g'},
      {'key': 'old_seed_field'},
      {'key': 'my_tds', 'custom': true},
      {'key': 'my_kettle', 'custom': true},
    ];
    expect(mergeSeedVariables(seed, current), [
      {'key': 'dose_g'},
      {'key': 'my_tds'},
      {'key': 'my_kettle', 'custom': true},
    ]);
  });

  group('valuesJson migration', () {
    final kettle = VariableDef.fromJson(
      const CustomVariableDraft(
        key: 'my_kettle',
        label: 'Kettle',
        type: CustomVarType.choice,
        options: [
          (code: 'gooseneck', label: 'Gooseneck'),
          (code: 'stovetop', label: 'Stovetop'),
        ],
      ).toJson(),
    );
    final rinsed = VariableDef.fromJson(
      const CustomVariableDraft(
        key: 'my_rinsed',
        label: 'Rinsed',
        type: CustomVarType.yesNo,
      ).toJson(),
    );
    final bypass = VariableDef.fromJson(
      const CustomVariableDraft(key: 'my_bypass', label: 'Bypass').toJson(),
    );
    final dose = VariableDef.fromJson(const {
      'key': 'dose_g',
      'type': 'number',
    });
    final values = <String, Object?>{
      'dose_g': 15.0,
      'bloom_time_s': 45,
      'my_kettle': 'stovetop',
      'my_rinsed': true,
      'my_bypass': 20.0,
    };

    test('nothing changes when the variables stay', () {
      final defs = [dose, kettle, rinsed, bypass];
      expect(migrateValues(values, defs, defs), values);
      expect(migrationDrops(values, defs, defs), isFalse);
    });

    test('a removed variable drops its values, nothing else', () {
      final out = migrateValues(
        values,
        [dose, kettle, rinsed, bypass],
        [dose, kettle, bypass],
      );
      expect(out, {
        'dose_g': 15.0,
        'bloom_time_s': 45,
        'my_kettle': 'stovetop',
        'my_bypass': 20.0,
      });
    });

    test('a removed option drops the cups that picked it', () {
      final fewer = VariableDef.fromJson(
        const CustomVariableDraft(
          key: 'my_kettle',
          label: 'Kettle',
          type: CustomVarType.choice,
          options: [
            (code: 'gooseneck', label: 'Gooseneck'),
            (code: null, label: 'Electric'),
          ],
        ).toJson(),
      );
      final before = [dose, kettle, rinsed, bypass];
      final after = [dose, fewer, rinsed, bypass];
      expect(
        migrateValues(values, before, after).containsKey('my_kettle'),
        isFalse,
      );
      expect(
        migrationDrops({...values, 'my_kettle': 'gooseneck'}, before, after),
        isFalse,
      );
    });

    test('values that no longer fit their type are dropped', () {
      final nowYesNo = VariableDef.fromJson({
        ...const CustomVariableDraft(
          key: 'my_bypass',
          label: 'Bypass',
          type: CustomVarType.yesNo,
        ).toJson(),
      });
      final out = migrateValues(
        values,
        [dose, kettle, rinsed, bypass],
        [dose, kettle, rinsed, nowYesNo],
      );
      expect(out.containsKey('my_bypass'), isFalse);
    });
  });
}
