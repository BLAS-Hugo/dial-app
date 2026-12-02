import 'package:coffee_engine/coffee_engine.dart';
import 'package:test/test.dart';

/// KINGrinder K6 on espresso: 2 clicks per suggestion, more = coarser.
const k6Espresso = EngineGear(grindStep: 2, grindMin: 0, grindMax: 900);

var _n = 0;
EngineCup shot({
  int grind = 32,
  double dose = 18,
  double? out = 36,
  int? time = 28,
  double? targetOut = 36,
  int? targetTime = 28,
  Set<TasteFlag> flags = const {},
  Map<String, double> attributes = const {},
  double? grade,
}) => EngineCup(
  id: 's${++_n}',
  brewedAt: DateTime(2026, 12, 2, 7, _n),
  grade: grade,
  flags: flags,
  attributes: attributes,
  brew: Brew(
    grindSetting: grind,
    doseG: dose,
    outG: out,
    timeS: time,
    targetOutG: targetOut,
    targetTimeS: targetTime,
  ),
);

void main() {
  final engine = CoffeeEngine();

  List<EngineOption> suggest(
    List<EngineCup> cups, {
    BrewFamily family = BrewFamily.espresso,
    int? age = 14,
  }) => engine.suggest(
    EngineInput(
      family: family,
      cups: cups,
      gear: k6Espresso,
      effectiveAgeDays: age,
    ),
  );

  group('regression: 2 December, Classic 1:2 run long', () {
    // Recipe: 18 g → 36 g in 25–32 s (target 29 s). Actual: 45 g in 36 s,
    // K6 at 32. Tasted bitter 4.5, body 2, astringency 3, flagged heavy.
    EngineCup morning({Set<TasteFlag> flags = const {TasteFlag.heavy}}) => shot(
      out: 45,
      time: 36,
      targetTime: 29,
      flags: flags,
      grade: 2.5,
      attributes: const {
        'sweetness': 2,
        'acidity': 1.5,
        'bitterness': 4.5,
        'body': 2,
        'clarity': 2,
        'finish': 2,
        'astringency': 3,
      },
    );

    test('never suggests a longer yield', () {
      for (final flags in [
        {TasteFlag.heavy},
        {TasteFlag.light},
        <TasteFlag>{},
      ]) {
        final options = suggest([morning(flags: flags)]);
        expect(options, isNotEmpty, reason: '$flags');
        for (final o in options) {
          expect(
            o.variable == Variable.yieldG && o.direction > 0,
            isFalse,
            reason: '$flags: $o',
          );
        }
      }
    });

    test('first: back to the 36 g target, backed by the bitterness', () {
      final first = suggest([morning()]).first;
      expect(first.variable, Variable.yieldG);
      expect(first.ruleId, 'yield_over_target');
      expect(first.towards, 'target');
      expect(first.from, 45);
      expect(first.to, 36);
      expect(first.direction, -1);
      expect(first.confidence, Confidence.consistent);
      expect(first.reason.taste, 'bitter+heavy');
      expect(first.reason.deviation!.yieldOff, 1);
    });

    test('then: grind coarser for the bitterness', () {
      final options = suggest([morning()]);
      expect(options, hasLength(2));
      expect(options[1].variable, Variable.grind);
      expect(options[1].towards, 'coarser');
      expect(options[1].from, 32);
      expect(options[1].to, 34);
    });

    test('flow was on pace for 45 g, so no "slow shot" diagnosis', () {
      final d = engine.deviationOf(morning().brew, BrewFamily.espresso)!;
      expect(d.yieldOff, 1);
      expect(d.flowOff, 0);
      expect(d.expectedTimeS, 36);
    });
  });

  group('regression, as it really ran: choked, restarted, >40 s', () {
    // The first pull choked short of the weight; a second pull on the same
    // puck reached 45 g, over 40 s in all. Tasted bitter and light.
    final options = engine.suggest(
      EngineInput(
        family: BrewFamily.espresso,
        cups: [
          shot(
            out: 45,
            time: 42,
            targetTime: 29,
            flags: {TasteFlag.light},
            attributes: const {'bitterness': 4.5, 'body': 2},
          ),
        ],
        gear: k6Espresso,
        effectiveAgeDays: 14,
      ),
    );

    test('first: grind coarser, two clicks up on the K6', () {
      expect(options.first.ruleId, 'slow_flow');
      expect(options.first.towards, 'coarser');
      expect(options.first.from, 32);
      expect(options.first.to, 34);
      expect(options.first.confidence, Confidence.consistent);
      expect(options.first.reason.taste, 'bitter+light');
    });

    test('then: stop at 36 g; never longer, never finer', () {
      expect(options[1].ruleId, 'yield_over_target');
      expect(options[1].to, 36);
      for (final o in options) {
        expect(o.variable == Variable.yieldG && o.direction > 0, isFalse);
        expect(o.variable == Variable.grind && o.towards == 'finer', isFalse);
      }
    });
  });

  group('deviation from the recipe', () {
    test('on target: the tasting decides as before', () {
      expect(engine.deviationOf(shot().brew, BrewFamily.espresso), isNull);
      final options = suggest([
        shot(flags: {TasteFlag.sour, TasteFlag.light}),
      ]);
      expect(options.first.ruleId, 'sour+light');
    });

    test('within 10 % of the yield and 15 % of the time is on target', () {
      expect(
        engine.deviationOf(shot(out: 39, time: 32).brew, BrewFamily.espresso),
        isNull,
      );
    });

    test('a slow shot at the right yield: grind coarser first', () {
      final options = suggest([shot(time: 40)]);
      expect(options, hasLength(1));
      expect(options.first.ruleId, 'slow_flow');
      expect(options.first.towards, 'coarser');
      expect(options.first.confidence, Confidence.likely);
    });

    test('a slow shot tasting bitter is consistent', () {
      final options = suggest([
        shot(time: 40, flags: {TasteFlag.bitter}),
      ]);
      expect(options.first.ruleId, 'slow_flow');
      expect(options.first.confidence, Confidence.consistent);
      // The bitter rule's own "coarser" is not offered twice.
      expect(options.where((o) => o.variable == Variable.grind), hasLength(1));
    });

    test('a slow shot tasting sour: tentative, and never finer', () {
      final options = suggest([
        shot(time: 40, flags: {TasteFlag.sour}),
      ]);
      expect(options.first.ruleId, 'slow_flow');
      expect(options.first.confidence, Confidence.tentative);
      expect(
        options.any(
          (o) => o.variable == Variable.grind && o.towards == 'finer',
        ),
        isFalse,
      );
    });

    test('a fast shot: grind finer, and never coarser', () {
      final options = suggest([
        shot(time: 18, flags: {TasteFlag.bitter}),
      ]);
      expect(options.first.ruleId, 'fast_flow');
      expect(options.first.towards, 'finer');
      expect(
        options.any(
          (o) => o.variable == Variable.grind && o.towards == 'coarser',
        ),
        isFalse,
      );
    });

    test('stopped short of the yield: back up to the target', () {
      final options = suggest([
        shot(out: 28, time: 22, flags: {TasteFlag.sour}),
      ]);
      expect(options.first.ruleId, 'yield_under_target');
      expect(options.first.to, 36);
      expect(options.first.direction, 1);
      expect(options.first.confidence, Confidence.consistent);
    });

    test('the target yield drives the taste rules, not the actual', () {
      // On target and heavy+bitter: "shorter" starts from the 36 g recipe.
      final options = suggest([
        shot(out: 37, flags: {TasteFlag.bitter, TasteFlag.heavy}),
      ]);
      final y = options.firstWhere((o) => o.variable == Variable.yieldG);
      expect(y.from, 36);
      expect(y.to, 32);
    });

    test('a fresh bag still rests, but after the fix', () {
      final options = suggest([
        shot(out: 45, time: 36, targetTime: 29),
      ], age: 2);
      expect(options.first.ruleId, 'yield_over_target');
      expect(options[1].variable, Variable.rest);
    });

    test('a good cup off its recipe still gets the fix', () {
      final options = suggest([shot(out: 45, time: 36, grade: 4.5)]);
      expect(options.single.ruleId, 'yield_over_target');
      expect(options.single.confidence, Confidence.likely);
    });

    test('no targets (cups logged before them): no deviation', () {
      expect(
        engine.deviationOf(
          shot(targetOut: null, targetTime: null, out: 45, time: 40).brew,
          BrewFamily.espresso,
        ),
        isNull,
      );
    });

    test('filter: only the time counts, the water is the recipe', () {
      final d = engine.deviationOf(
        const Brew(
          grindSetting: 100,
          doseG: 15,
          outG: 250,
          timeS: 260,
          targetTimeS: 180,
        ),
        BrewFamily.filter,
      )!;
      expect(d.yieldOff, 0);
      expect(d.flowOff, 1);
    });

    test('pinned first even when hit rates favour a taste option', () {
      final options = engine.suggest(
        EngineInput(
          family: BrewFamily.espresso,
          cups: [
            shot(out: 45, time: 36, targetTime: 29, flags: {TasteFlag.bitter}),
          ],
          gear: k6Espresso,
          effectiveAgeDays: 14,
          hitRates: {
            optionKey('bitter', 'grind', 'coarser'): const HitRate(
              followed: 10,
              better: 10,
            ),
          },
        ),
      );
      expect(options.first.ruleId, 'yield_over_target');
    });
  });

  group('flags and attributes read together', () {
    test('a strength flag alone no longer hides a bitter score', () {
      final d = engine.diagnose(
        shot(flags: {TasteFlag.heavy}, attributes: const {'bitterness': 4.5}),
      );
      expect(d?.ruleId, 'bitter+heavy');
    });

    test('a taste flag wins over the attributes', () {
      final d = engine.diagnose(
        shot(flags: {TasteFlag.sour}, attributes: const {'bitterness': 5}),
      );
      expect(d?.ruleId, 'sour');
    });

    test('the body score gives the strength when no strength flag', () {
      final d = engine.diagnose(
        shot(flags: {TasteFlag.bitter}, attributes: const {'body': 1.5}),
      );
      expect(d?.ruleId, 'bitter+light');
    });

    test('sour and bitter flags stay "uneven" whatever the attributes', () {
      expect(
        engine.diagnose(
          shot(
            flags: {TasteFlag.sour, TasteFlag.bitter},
            attributes: const {'body': 1},
          ),
        ),
        isNull,
      );
    });
  });
}
