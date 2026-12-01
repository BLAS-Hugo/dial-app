import 'package:dial/core/format/grind.dart';
import 'package:dial/ui/components/bean_rating.dart';
import 'package:dial/ui/components/inputs/adaptive_date_picker.dart';
import 'package:dial/ui/components/inputs/attribute_scale.dart';
import 'package:dial/ui/components/inputs/bean_rating_input.dart';
import 'package:dial/ui/components/inputs/chips.dart';
import 'package:dial/ui/components/inputs/more_section.dart';
import 'package:dial/ui/components/inputs/quick_number_sheet.dart';
import 'package:dial/ui/components/inputs/step_header.dart';
import 'package:dial/ui/components/inputs/step_math.dart';
import 'package:dial/ui/components/inputs/value_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

const _fr = Locale('fr');

void main() {
  group('ValueTile', () {
    forBothBrightnesses('shows value, unit and helper; taps', (t, b) async {
      var taps = 0;
      await pumpComponent(
        t,
        ValueTile(
          label: 'Grind',
          value: '1.20',
          helper: '80 clicks',
          onTap: () => taps++,
        ),
        brightness: b,
      );
      expect(find.text('Grind'), findsOneWidget);
      expect(find.text('1.20'), findsOneWidget);
      expect(find.text('80 clicks'), findsOneWidget);
      await t.tap(find.byType(ValueTile));
      expect(taps, 1);
    });

    testWidgets('empty value shows a dash and says "Not set"', (t) async {
      await pumpComponent(
        t,
        const ValueTile(label: 'Dose', value: null, unit: 'g'),
      );
      expect(find.text('—'), findsOneWidget);
      expect(find.text('g'), findsNothing);
      expect(
        t.getSemantics(find.byType(ValueTile)),
        matchesSemantics(label: 'Dose', value: 'Not set'),
      );
    });

    testWidgets('French empty value', (t) async {
      await pumpComponent(
        t,
        const ValueTile(label: 'Dose', value: null),
        locale: _fr,
      );
      expect(
        t.getSemantics(find.byType(ValueTile)),
        matchesSemantics(label: 'Dose', value: 'Non renseigné'),
      );
    });
  });

  group('QuickNumberSheet', () {
    const doseSpec = QuickNumberSpec(
      label: 'Dose',
      unit: 'g',
      range: StepRange(min: 5, max: 40, step: 0.1),
      steps: [0.1, 1],
    );

    double? lastResult;
    Future<void> openAndCapture(
      WidgetTester t, {
      QuickNumberSpec spec = doseSpec,
      double value = 15,
      Locale locale = const Locale('en'),
      Brightness brightness = Brightness.light,
    }) async {
      lastResult = null;
      await pumpComponent(
        t,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => lastResult = await showQuickNumberSheet(
              context,
              spec: spec,
              value: value,
            ),
            child: const Text('open'),
          ),
        ),
        locale: locale,
        brightness: brightness,
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    forBothBrightnesses('steppers nudge by each step', (t, b) async {
      await openAndCapture(t, brightness: b);
      expect(find.text('15.0'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Increase by 0.1'));
      await t.tap(find.bySemanticsLabel('Increase by 0.1'));
      await t.tap(find.bySemanticsLabel('Decrease by 1.0'));
      await t.pump();
      expect(find.text('14.2'), findsOneWidget);
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(lastResult, 14.2);
    });

    testWidgets('long-press repeats faster and faster', (t) async {
      await openAndCapture(t);
      final plus = find.bySemanticsLabel('Increase by 1.0');
      final gesture = await t.startGesture(t.getCenter(plus));
      await t.pump(const Duration(milliseconds: 510));
      // First step on long-press start, then repeats at 400, 320, 256 ms.
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 320));
      await t.pump(const Duration(milliseconds: 256));
      await gesture.up();
      await t.pump(const Duration(seconds: 1));
      expect(find.text('19.0'), findsOneWidget);
    });

    testWidgets('clamps at the bounds', (t) async {
      await openAndCapture(t, value: 39.5);
      await t.tap(find.bySemanticsLabel('Increase by 1.0'));
      await t.pump();
      expect(find.text('40.0'), findsOneWidget);
    });

    testWidgets('numpad types an exact value', (t) async {
      await openAndCapture(t);
      await t.tap(find.byKey(const ValueKey('quick-number-value')));
      await t.pump();
      for (final k in ['1', '8', '.', '5']) {
        await t.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await t.pump();
      expect(find.text('18.5'), findsOneWidget);
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(lastResult, 18.5);
    });

    testWidgets('numpad rejects out-of-range values, in French', (t) async {
      await openAndCapture(t, locale: _fr);
      await t.tap(find.byKey(const ValueKey('quick-number-value')));
      await t.pump();
      for (final k in ['9', '9']) {
        await t.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await t.tap(find.text('OK'));
      await t.pump();
      expect(find.text('Entre 5.0 et 40.0'), findsOneWidget);
      expect(lastResult, isNull);
    });

    testWidgets('grind uses rotation.click both ways', (t) async {
      const notation = GrindNotation(clicksPerRotation: 60);
      await openAndCapture(
        t,
        value: 80,
        spec: QuickNumberSpec(
          label: 'Grind',
          range: const StepRange(min: 0, max: 180, step: 1),
          steps: const [1, 5],
          format: (v) => notation.format(v.round()),
          parse: (s) => notation.parse(s)?.toDouble(),
          helper: (v) => '${v.round()} clicks',
          typedDecimals: 2,
        ),
      );
      expect(find.text('1.20'), findsOneWidget);
      expect(find.text('80 clicks'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Decrease by 5'));
      await t.pump();
      expect(find.text('1.15'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('quick-number-value')));
      await t.pump();
      for (final k in ['1', '.', '3', '0']) {
        await t.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(lastResult, 90);
    });
  });

  group('MethodChip and FlagChip', () {
    forBothBrightnesses('method chip selects', (t, b) async {
      var picked = 0;
      await pumpComponent(
        t,
        MethodChip(
          label: 'V60',
          icon: Icons.coffee,
          selected: false,
          onSelected: () => picked++,
        ),
        brightness: b,
      );
      await t.tap(find.text('V60'));
      expect(picked, 1);
      final size = t.getSize(find.byType(MethodChip));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    forBothBrightnesses('flag chip toggles', (t, b) async {
      bool? value;
      await pumpComponent(
        t,
        FlagChip(
          label: 'Acide',
          tooltip: 'Aigre, vert, fait grimacer',
          selected: false,
          onChanged: (v) => value = v,
        ),
        brightness: b,
        locale: _fr,
      );
      await t.tap(find.text('Acide'));
      expect(value, isTrue);
    });
  });

  group('BeanRatingInput', () {
    Widget input(
      double? value,
      ValueChanged<double?> onChanged, {
      double step = 0.25,
    }) => Align(
      alignment: Alignment.topLeft,
      child: BeanRatingInput(value: value, step: step, onChanged: onChanged),
    );

    forBothBrightnesses('tap sets the value under the finger', (t, b) async {
      double? value;
      await pumpComponent(t, input(null, (v) => value = v), brightness: b);
      final box = t.getRect(find.byType(BeanRating));
      // 3.5 beans in: rounds up to the quarter.
      await t.tapAt(box.topLeft + Offset(box.width * 0.7 - 1, 10));
      expect(value, 3.5);
    });

    testWidgets('drag snaps to the step', (t) async {
      final values = <double?>[];
      await pumpComponent(t, input(null, values.add, step: 0.5));
      final box = t.getRect(find.byType(BeanRating));
      final gesture = await t.startGesture(box.centerLeft + const Offset(5, 0));
      await gesture.moveBy(Offset(box.width * 0.45, 0));
      await gesture.up();
      expect(values.last! % 0.5, 0);
      expect(values.last, greaterThanOrEqualTo(2.5));
    });

    testWidgets('null reads "Not rated"; semantics in French', (t) async {
      await pumpComponent(t, input(null, (_) {}), locale: _fr);
      expect(
        t.getSemantics(find.byType(BeanRatingInput)),
        matchesSemantics(
          label: 'Faites glisser ou touchez les grains',
          value: 'Non noté',
          isSlider: true,
          hasIncreaseAction: true,
        ),
      );
    });

    testWidgets('valueAt maths', (t) async {
      await pumpComponent(t, input(null, (_) {}));
      final state = t.state(find.byType(BeanRatingInput)) as dynamic;
      expect(state.valueAt(0.0), 0.25, reason: 'a touch always rates');
      expect(state.valueAt(1000.0), 5);
    });
  });

  group('AttributeScale', () {
    forBothBrightnesses('unset until touched, then clearable', (t, b) async {
      double? value;
      await t.pumpWidget(const SizedBox());
      Future<void> pump() => pumpComponent(
        t,
        StatefulBuilder(
          builder: (context, setState) => AttributeScale(
            label: 'Sweetness',
            value: value,
            anchors: const {1: 'None, dry', 3: 'Noticeable', 5: 'Syrupy'},
            onChanged: (v) => setState(() => value = v),
          ),
        ),
        brightness: b,
      );
      await pump();
      expect(find.text('Not rated'), findsOneWidget);
      expect(find.byTooltip('Clear'), findsNothing);

      await t.tap(find.byType(Slider));
      await t.pump();
      expect(value, 3, reason: 'centre of 1..5');
      expect(find.text('3.0'), findsOneWidget);
      expect(find.text('Noticeable'), findsOneWidget);

      await t.tap(find.byTooltip('Clear'));
      await t.pump();
      expect(value, isNull);
      expect(find.text('Not rated'), findsOneWidget);
    });

    testWidgets('French unset label', (t) async {
      await pumpComponent(
        t,
        AttributeScale(label: 'Acidité', value: null, onChanged: (_) {}),
        locale: _fr,
      );
      expect(find.text('Non noté'), findsOneWidget);
    });
  });

  group('StepHeader', () {
    forBothBrightnesses('says where you are', (t, b) async {
      await pumpComponent(
        t,
        const StepHeader(current: 2, total: 4, title: 'Brew'),
        brightness: b,
      );
      expect(find.text('Step 2 of 4'), findsOneWidget);
      expect(find.text('Brew'), findsOneWidget);
    });

    testWidgets('French', (t) async {
      await pumpComponent(
        t,
        const StepHeader(current: 1, total: 4, title: 'Quoi'),
        locale: _fr,
      );
      expect(find.text('Étape 1 sur 4'), findsOneWidget);
    });
  });

  group('MoreSection', () {
    forBothBrightnesses('collapsed by default, counts set fields', (
      t,
      b,
    ) async {
      await pumpComponent(
        t,
        const MoreSection(setCount: 2, child: Text('Paper')),
        brightness: b,
      );
      expect(find.text('More (2 set)'), findsOneWidget);
      expect(find.text('Paper'), findsNothing);
      await t.tap(find.text('More (2 set)'));
      await t.pumpAndSettle();
      expect(find.text('Paper'), findsOneWidget);
      expect(find.text('Less'), findsOneWidget);
    });

    testWidgets('French plural', (t) async {
      await pumpComponent(
        t,
        const MoreSection(setCount: 1, child: SizedBox()),
        locale: _fr,
      );
      expect(find.text('Plus (1 renseigné)'), findsOneWidget);
    });
  });

  group('AdaptiveDateField', () {
    Widget field(ValueChanged<DateTime> onChanged) => AdaptiveDateField(
      label: 'Roast date',
      value: DateTime(2026, 11, 20),
      first: DateTime(2025),
      last: DateTime(2026, 12, 31),
      onChanged: onChanged,
    );

    forBothBrightnesses('Android: material calendar', (t, b) async {
      DateTime? picked;
      await pumpComponent(
        t,
        field((d) => picked = d),
        brightness: b,
        platform: TargetPlatform.android,
      );
      expect(find.text('Nov 20, 2026'), findsOneWidget);
      await t.tap(find.text('Roast date'));
      await t.pumpAndSettle();
      await t.tap(find.text('18'));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(picked, DateTime(2026, 11, 18));
    });

    testWidgets('iOS: wheel in a sheet, French', (t) async {
      DateTime? picked;
      await pumpComponent(
        t,
        field((d) => picked = d),
        platform: TargetPlatform.iOS,
        locale: _fr,
      );
      expect(find.text('20 nov. 2026'), findsOneWidget);
      await t.tap(find.text('Roast date'));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(picked, DateTime(2026, 11, 20));
    });
  });
}
