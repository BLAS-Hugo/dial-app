import 'package:coffee_engine/coffee_engine.dart';
import 'package:test/test.dart';

const k6 = EngineGear(grindStep: 4, grindMin: 0, grindMax: 600);
const v60 = Brew(grindSetting: 100, doseG: 15, outG: 250, agitation: 'swirl');

var _n = 0;
EngineCup cup(Set<TasteFlag> flags, {double? grade}) => EngineCup(
  id: 'c${++_n}',
  brewedAt: DateTime(2026, 12, 1, 8, _n),
  brew: v60,
  flags: flags,
  grade: grade,
);

void main() {
  final engine = CoffeeEngine();
  const sourLight = {TasteFlag.sour, TasteFlag.light};

  List<EngineOption> suggest(
    Map<String, HitRate> rates, {
    int? age = 14,
    List<EngineCup>? cups,
  }) => engine.suggest(
    EngineInput(
      family: BrewFamily.filter,
      cups: cups ?? [cup(sourLight), cup(sourLight)],
      gear: k6,
      effectiveAgeDays: age,
      hitRates: rates,
    ),
  );

  group('HitRate', () {
    test('Laplace: unknown is a coin flip, one success is not certainty', () {
      expect(const HitRate(followed: 0, better: 0).rate, 0.5);
      expect(const HitRate(followed: 1, better: 1).rate, closeTo(2 / 3, 1e-9));
      expect(const HitRate(followed: 5, better: 4).rate, closeTo(5 / 7, 1e-9));
      expect(const HitRate(followed: 4, better: 0).rate, closeTo(1 / 6, 1e-9));
    });

    test('keys name the rule, the variable and the direction', () {
      final keys = [for (final o in suggest(const {})) o.key];
      expect(keys, ['sour+light/grind/finer', 'sour+light/ratio/tighter']);
      expect(optionKey('keep', 'keep', null), 'keep/keep/');
    });
  });

  group('ranking', () {
    test('without outcomes nothing changes', () {
      final o = suggest(const {});
      expect(o.map((x) => x.variable), [Variable.grind, Variable.ratio]);
      expect(o.every((x) => x.hitRate == null), isTrue);
    });

    test('a rule that fails for you sinks and loses confidence', () {
      final before = suggest(const {});
      final o = suggest(const {
        'sour+light/grind/finer': HitRate(followed: 4, better: 0),
        'sour+light/ratio/tighter': HitRate(followed: 5, better: 4),
      });
      expect(o.map((x) => x.variable), [Variable.ratio, Variable.grind]);
      final grind = o.last;
      final ratio = o.first;
      expect(grind.confidence.index, before.first.confidence.index - 1);
      expect(ratio.confidence.index, before.last.confidence.index + 1);
      expect(ratio.hitRate, const HitRate(followed: 5, better: 4));
    });

    test('under 3 outcomes: shown, but neither ranked nor rated', () {
      final before = suggest(const {});
      final o = suggest(const {
        'sour+light/grind/finer': HitRate(followed: 2, better: 0),
      });
      expect(o.map((x) => x.variable), [Variable.grind, Variable.ratio]);
      expect(o.first.confidence, before.first.confidence);
      expect(o.first.hitRate, const HitRate(followed: 2, better: 0));
    });

    test('a middling rate keeps the confidence', () {
      final before = suggest(const {});
      final o = suggest(const {
        'sour+light/grind/finer': HitRate(followed: 4, better: 2),
      });
      expect(o.first.confidence, before.first.confidence);
    });

    test('a fresh bag still rests first', () {
      final o = suggest(const {
        'sour+light/grind/finer': HitRate(followed: 6, better: 6),
      }, age: 2);
      expect(o.first.variable, Variable.rest);
      expect(o[1].variable, Variable.grind);
    });

    test('keep gets its rate too', () {
      final o = suggest(
        const {'keep/keep/': HitRate(followed: 3, better: 3)},
        cups: [cup(const {}, grade: 4.5)],
      );
      expect(o.single.variable, Variable.keep);
      expect(o.single.hitRate!.followed, 3);
    });

    test('the rate travels in the stored option', () {
      final o = suggest(const {
        'sour+light/ratio/tighter': HitRate(followed: 5, better: 4),
      });
      expect(o.first.toJson()['hitRate'], {'followed': 5, 'better': 4});
      expect(o.last.toJson().containsKey('hitRate'), isFalse);
    });
  });

  test('applyHitRates keeps back to best last', () {
    const reason = Reason(ruleId: 'bitter');
    const options = [
      EngineOption(
        variable: Variable.backToBest,
        reason: Reason(ruleId: 'back_to_best'),
        confidence: Confidence.likely,
      ),
      EngineOption(
        variable: Variable.grind,
        towards: 'coarser',
        reason: reason,
        confidence: Confidence.likely,
      ),
    ];
    final o = applyHitRates(options, const {
      'back_to_best/backToBest/': HitRate(followed: 9, better: 9),
    });
    expect(o.map((x) => x.variable), [Variable.grind, Variable.backToBest]);
  });
}
