import 'package:coffee_engine/coffee_engine.dart';
import 'package:test/test.dart';

/// K6 on filter: 4 clicks per suggestion, more clicks = coarser.
const k6Filter = EngineGear(grindStep: 4, grindMin: 0, grindMax: 600);

/// Ninja Luxe Café: settings 1–25, three temperature levels.
const ninja = EngineGear(
  grindStep: 1,
  grindMin: 1,
  grindMax: 25,
  tempControl: TempControl.levels,
  tempLevels: ['low', 'medium', 'high'],
);

const v60 = Brew(grindSetting: 100, doseG: 15, outG: 250, agitation: 'swirl');
const shot = Brew(grindSetting: 12, doseG: 18, outG: 36, tempLevel: 'medium');

var _n = 0;
EngineCup cup(
  Set<TasteFlag> flags, {
  Brew brew = v60,
  double? grade,
  Map<String, double> attributes = const {},
  bool milk = false,
  bool excluded = false,
}) => EngineCup(
  id: 'c${++_n}',
  brewedAt: DateTime(2026, 12, 1, 8, _n),
  brew: brew,
  grade: grade,
  flags: flags,
  attributes: attributes,
  milk: milk,
  excluded: excluded,
);

const sour = TasteFlag.sour;
const bitter = TasteFlag.bitter;
const light = TasteFlag.light;
const heavy = TasteFlag.heavy;

void main() {
  final engine = CoffeeEngine();

  List<EngineOption> suggest(
    List<EngineCup> cups, {
    BrewFamily family = BrewFamily.filter,
    EngineGear gear = k6Filter,
    int? age = 14,
    bool includeMilk = false,
    int changed = 0,
  }) => engine.suggest(
    EngineInput(
      family: family,
      cups: cups,
      gear: gear,
      effectiveAgeDays: age,
      includeMilk: includeMilk,
      changedVariables: changed,
    ),
  );

  group('filter rules', () {
    test('sour + light → grind finer, then a tighter ratio', () {
      final o = suggest([
        cup({sour, light}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind, Variable.ratio]);
      expect(o[0].from, 100);
      expect(o[0].to, 96);
      expect(o[0].direction, -1);
      expect(o[0].ruleId, 'sour+light');
      expect(o[0].towards, 'finer');
      // 1:16.7 → 1:16.2 at 15 g: 243 g, rounded to 245 g.
      expect(o[1].to, 245);
      expect(o[1].direction, -1);
    });

    test('sour + heavy → finer, then a lower dose', () {
      final o = suggest([
        cup({sour, heavy}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind, Variable.dose]);
      expect(o[1].to, 14.5);
    });

    test('bitter + heavy → coarser, then a wider ratio', () {
      final o = suggest([
        cup({bitter, heavy}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind, Variable.ratio]);
      expect(o[0].to, 104);
      expect(o[1].to, 260);
    });

    test('bitter + light → coarser, then a higher dose', () {
      final o = suggest([
        cup({bitter, light}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind, Variable.dose]);
      expect(o[1].to, 15.5);
    });

    test('astringent → coarser, then less agitation (swirl → none)', () {
      final o = suggest([
        cup({TasteFlag.astringent}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind, Variable.agitation]);
      expect(o[1].to, 'none');
    });

    test('balanced but light or heavy → only the ratio moves', () {
      expect(
        suggest([
          cup({light}),
        ]).single.to,
        245,
      );
      expect(
        suggest([
          cup({heavy}),
        ]).single.to,
        260,
      );
    });

    test('sour and bitter together say nothing single', () {
      expect(
        suggest([
          cup({sour, bitter}),
        ]),
        isEmpty,
      );
    });

    test('every option changes exactly one variable and says why', () {
      for (final flags in [
        {sour, light},
        {sour, heavy},
        {bitter, heavy},
        {bitter, light},
        {TasteFlag.astringent},
        {TasteFlag.flat},
        {light},
        {heavy},
      ]) {
        final o = suggest([cup(flags)], age: 20);
        expect(o, isNotEmpty, reason: '$flags');
        expect(o.length, lessThanOrEqualTo(3));
        for (final x in o) {
          expect(x.ruleId, isNotEmpty);
          expect(x.variable, isNot(Variable.keep));
        }
        expect({for (final x in o) x.variable}.length, o.length);
      }
    });
  });

  group('gear capabilities', () {
    test('no temperature advice on a basic kettle', () {
      final o = suggest([
        cup({sour}),
      ]);
      expect(o.map((x) => x.variable), [Variable.grind]);
    });

    test('a precise kettle gets +2 °C', () {
      final o = suggest(
        [
          cup({sour}, brew: const Brew(grindSetting: 100, tempC: 92)),
        ],
        gear: const EngineGear(grindStep: 4, tempControl: TempControl.precise),
      );
      expect(o.map((x) => x.variable), [Variable.grind, Variable.temperature]);
      expect(o[1].to, 94);
    });

    test('no grind advice when the grinder is unknown', () {
      final o = suggest([
        cup({sour, light}),
      ], gear: const EngineGear());
      expect(o.map((x) => x.variable), [Variable.ratio]);
    });

    test('the grind stays inside the grinder range', () {
      final o = suggest(
        [
          cup({sour, light}, brew: shot.copyWithGrind(1)),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.map((x) => x.variable), [Variable.yieldG, Variable.temperature]);
    });
  });

  group('espresso on the Ninja', () {
    test('sour + light → one setting finer, longer yield, one level up', () {
      final o = suggest(
        [
          cup({sour, light}, brew: shot),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.map((x) => x.variable), [
        Variable.grind,
        Variable.yieldG,
        Variable.temperature,
      ]);
      expect(o[0].to, 11);
      expect(o[1].to, 40);
      expect(o[2].to, 'high');
    });

    test('no level above the highest', () {
      final o = suggest(
        [
          cup({sour, heavy}, brew: const Brew(outG: 36, tempLevel: 'high')),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.map((x) => x.variable), [Variable.yieldG]);
    });

    test('bitter + light → coarser, one level down', () {
      final o = suggest(
        [
          cup({bitter, light}, brew: shot),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.map((x) => x.to), [13, 'low']);
    });
  });

  group('history', () {
    test('two sour cups make "grind finer" likely, four consistent', () {
      final o = suggest([
        cup({sour, light}),
        cup({sour, light}),
      ]);
      expect(o.first.variable, Variable.grind);
      expect(o.first.direction, -1);
      expect(o.first.reason.cups, 2);
      expect(o.first.confidence, Confidence.likely);
      final three = suggest([
        cup({sour, light}),
        cup({sour, light}),
        cup({sour, light}),
        cup({sour, light}),
      ]);
      expect(three.first.reason.cups, 3);
      expect(three.first.confidence, Confidence.consistent);
    });

    test('one sour cup is tentative; a multi-variable change lowers it', () {
      expect(
        suggest([
          cup({sour, light}),
          cup({sour, light}),
        ], changed: 2).first.confidence,
        Confidence.tentative,
      );
      expect(
        suggest([
          cup({sour}),
        ]).first.confidence,
        Confidence.tentative,
      );
    });

    test('never repeats a direction that made it worse; back to best', () {
      final best = cup(const {}, grade: 3.75);
      final worse = cup(
        {sour, light},
        grade: 3,
        brew: const Brew(grindSetting: 96, doseG: 15, outG: 250),
      );
      final o = suggest([best, worse]);
      expect(o.any((x) => x.variable == Variable.grind), isFalse);
      expect(o.map((x) => x.variable), [Variable.ratio, Variable.backToBest]);
      final back = o.last;
      expect(back.cupId, best.id);
      expect(back.reason.avoided, [(variable: Variable.grind, direction: -1)]);
    });

    test('a change that helped can be repeated', () {
      final o = suggest([
        cup({sour, light}, grade: 3),
        cup(
          {sour, light},
          grade: 3.5,
          brew: const Brew(grindSetting: 96, doseG: 15, outG: 250),
        ),
      ]);
      expect(o.first.variable, Variable.grind);
      expect(o.first.to, 92);
    });

    test('a good cup with no flags is a keeper', () {
      final o = suggest([cup(const {}, grade: 4), cup(const {}, grade: 4.25)]);
      expect(o.single.variable, Variable.keep);
      expect(o.single.reason.cups, 2);
    });

    test('an average cup with no flags gets nothing', () {
      expect(suggest([cup(const {}, grade: 3)]), isEmpty);
      expect(suggest(const []), isEmpty);
    });

    test('excluded cups are skipped', () {
      final o = suggest([
        cup({sour, light}),
        cup({bitter, heavy}, excluded: true),
      ]);
      expect(o.first.ruleId, 'sour+light');
    });
  });

  group('attributes when there are no flags', () {
    test('high acidity and low sweetness read sour; thin body light', () {
      final o = suggest([
        cup(
          const {},
          attributes: const {'acidity': 4, 'sweetness': 2, 'body': 1.5},
        ),
      ]);
      expect(o.first.ruleId, 'sour+light');
    });

    test('high bitterness reads bitter', () {
      final o = suggest([
        cup(const {}, attributes: const {'bitterness': 4.5}),
      ]);
      expect(o.first.ruleId, 'bitter');
      expect(o.first.direction, 1);
    });

    test('a high acidity alone is a compliment', () {
      expect(
        suggest([
          cup(const {}, attributes: const {'acidity': 4, 'sweetness': 4}),
        ]),
        isEmpty,
      );
    });
  });

  group('age', () {
    test('a very fresh bag: rest first', () {
      final o = suggest([
        cup({sour, light}),
      ], age: 3);
      expect(o.first.variable, Variable.rest);
      expect(o.first.reason.ageDays, 3);
      expect(o.length, 3);
    });

    test(
      'flat and fresh: grind finer, then rest; flat and not fresh: finer',
      () {
        expect(
          suggest([
            cup({TasteFlag.flat}),
          ], age: 3).map((x) => x.variable),
          [Variable.grind, Variable.rest],
        );
        expect(
          suggest([
            cup({TasteFlag.flat}),
          ], age: 20).map((x) => x.variable),
          [Variable.grind],
        );
      },
    );

    test('stale beans: finer comes first and says the age', () {
      final o = suggest([
        cup({sour, light}),
      ], age: 50);
      expect(o.first.variable, Variable.grind);
      expect(o.first.reason.ageDays, 50);
    });
  });

  group('milk drinks', () {
    test('are ignored without a flag', () {
      expect(
        suggest(
          [cup(const {}, brew: shot, grade: 2, milk: true)],
          family: BrewFamily.espresso,
          gear: ninja,
        ),
        isEmpty,
      );
    });

    test('count when they carry a flag ("sour" still means something)', () {
      final o = suggest(
        [
          cup({sour}, brew: shot, milk: true),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.first.variable, Variable.grind);
    });

    test('a milk drink without flags does not hide the cup before it', () {
      final o = suggest(
        [
          cup({bitter}, brew: shot),
          cup(const {}, brew: shot, grade: 4.5, milk: true),
        ],
        family: BrewFamily.espresso,
        gear: ninja,
      );
      expect(o.first.ruleId, 'bitter');
    });

    test('count without a flag when asked to', () {
      final o = suggest(
        [cup(const {}, brew: shot, grade: 4.5, milk: true)],
        family: BrewFamily.espresso,
        gear: ninja,
        includeMilk: true,
      );
      expect(o.single.variable, Variable.keep);
    });
  });

  group('config', () {
    test('rules come from the config map', () {
      final custom = CoffeeEngine(
        EngineConfig.fromJson({
          ...defaultEngineConfig,
          'rules': {
            'sour': {
              'filter': ['ratio:tighter'],
              'espresso': <String>[],
            },
          },
        }),
      );
      final o = custom.suggest(
        EngineInput(
          family: BrewFamily.filter,
          cups: [
            cup({sour}),
          ],
          gear: k6Filter,
        ),
      );
      expect(o.single.variable, Variable.ratio);
    });

    test('an unknown variable in the config is rejected', () {
      expect(() => RuleStep.parse('pressure:up'), throwsFormatException);
    });

    test('options serialise for the suggestions table', () {
      final o = suggest([
        cup({sour, light}),
      ]).first;
      expect(o.toJson(), {
        'variable': 'grind',
        'direction': -1,
        'towards': 'finer',
        'from': 100,
        'to': 96,
        'confidence': 'tentative',
      });
    });
  });
}

extension on Brew {
  Brew copyWithGrind(int grind) =>
      Brew(grindSetting: grind, doseG: doseG, outG: outG, tempLevel: tempLevel);
}
