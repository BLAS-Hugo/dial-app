import 'package:coffee_engine/coffee_engine.dart';
import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/ui/components/suggestion_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/catalog/seed_files.dart';
import 'inputs/harness.dart';

void main() {
  final catalog = seedCatalog();

  EngineOption option(
    Variable v, {
    int direction = -1,
    String? towards,
    Object? from,
    Object? to,
    String rule = 'sour+light',
    int cups = 2,
    int? age,
    bool multi = false,
    Confidence confidence = Confidence.likely,
  }) => EngineOption(
    variable: v,
    direction: direction,
    towards: towards,
    from: from,
    to: to,
    reason: Reason(ruleId: rule, cups: cups, ageDays: age, multiChange: multi),
    confidence: confidence,
  );

  Future<AppLocalizations> l10nFor(Locale locale) =>
      AppLocalizations.delegate.load(locale);

  group('option text', () {
    test('every variable reads as one change, in English', () async {
      final l10n = await l10nFor(const Locale('en'));
      final f = OptionFormat(
        grind: (v) => '${v ~/ 60}.${(v % 60).toString().padLeft(2, '0')}',
        level: (c) => c == 'high' ? 'High' : c,
        agitation: (c) => c == 'none' ? 'None' : c,
        doseG: 15,
      );
      String t(EngineOption o) => optionTitle(l10n, o, f);
      expect(
        t(option(Variable.grind, towards: 'finer', from: 100, to: 96)),
        'Grind finer, to 1.36',
      );
      expect(
        t(option(Variable.grind, towards: 'coarser', from: 100, to: 104)),
        'Grind coarser, to 1.44',
      );
      expect(
        t(option(Variable.ratio, from: 250.0, to: 245.0)),
        'Tighter ratio, 1:16.3 (245 g)',
      );
      expect(
        t(option(Variable.dose, direction: 1, from: 15.0, to: 15.5)),
        'Higher dose, 15.5 g',
      );
      expect(
        t(option(Variable.yieldG, direction: 1, from: 36.0, to: 40.0)),
        'Longer shot, 40 g',
      );
      expect(
        t(
          option(
            Variable.temperature,
            direction: 1,
            from: 'medium',
            to: 'high',
          ),
        ),
        'Hotter, High',
      );
      expect(
        t(option(Variable.temperature, from: 92.0, to: 90.0)),
        'Cooler, 90 °C',
      );
      expect(
        t(option(Variable.agitation, from: 'swirl', to: 'none')),
        'Less agitation: None',
      );
      expect(t(option(Variable.rest)), 'Let the bag rest a few days');
      expect(t(option(Variable.keep)), 'Keep this recipe');
    });

    test('reasons say how many cups, the age and multi-changes', () async {
      final l10n = await l10nFor(const Locale('en'));
      String r(EngineOption o) =>
          optionReason(l10n, o, catalog, const Locale('en'));
      expect(r(option(Variable.grind)), 'Last 2 cups: Sour + Light');
      expect(
        r(option(Variable.ratio, rule: 'balanced+heavy', cups: 1)),
        'Last cup: Balanced + Heavy',
      );
      expect(
        r(option(Variable.grind, age: 50, multi: true)),
        'Last 2 cups: Sour + Light. 50 days off roast: older coffee needs a '
        'finer grind. The last cup changed several things at once',
      );
      expect(
        r(option(Variable.rest, rule: 'rest', age: 3)),
        '3 days off roast: very fresh coffee can taste sour or flat',
      );
      expect(r(option(Variable.keep, rule: 'keep')), '2 good cups in a row');
    });

    test('French', () async {
      final l10n = await l10nFor(const Locale('fr'));
      expect(
        optionTitle(
          l10n,
          option(Variable.grind, towards: 'finer', from: 100, to: 96),
          const OptionFormat(),
        ),
        'Moudre plus fin, à 96',
      );
      expect(
        optionReason(l10n, option(Variable.grind), catalog, const Locale('fr')),
        '2 dernières tasses : Acide + Léger',
      );
      expect(confidenceLabel(l10n, Confidence.consistent), 'Tendance nette');
    });
  });

  for (final b in Brightness.values) {
    testWidgets('card shows title, reason and confidence; taps (${b.name})', (
      t,
    ) async {
      var taps = 0;
      await pumpComponent(
        t,
        Column(
          children: [
            for (final (i, title) in ['A', 'B', 'C'].indexed)
              SuggestionCard(
                key: ValueKey('card-$i'),
                title: title,
                reason: 'Because',
                confidence: 'Likely',
                selected: i == 1,
                onTap: () => taps++,
              ),
          ],
        ),
        brightness: b,
      );
      expect(find.byType(SuggestionCard), findsNWidgets(3));
      expect(find.text('Because'), findsNWidgets(3));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await t.tap(find.text('C'));
      expect(taps, 1);
    });
  }
}
