import 'package:dial/domain/methods/method_form.dart';
import 'package:dial/ui/components/method_form/method_form_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/catalog/seed_files.dart';
import '../../../domain/methods/method_fixtures.dart';
import '../inputs/harness.dart';

/// Owns the values like the log sheet will.
class _Host extends StatefulWidget {
  const _Host(this.form, {this.initial = const {}});

  final MethodForm form;
  final Map<String, Object?> initial;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Map<String, Object?> values = {
    ...widget.form.defaults(),
    ...widget.initial,
  };

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: MethodFormView(
      form: widget.form,
      values: values,
      onChanged: (k, v) => setState(() => values = {...values, k: v}),
    ),
  );
}

Map<String, Object?> valuesOf(WidgetTester t) =>
    t.state<_HostState>(find.byType(_Host)).values;

void main() {
  final catalog = seedCatalog();
  final k6 = gearFromPreset(catalog, 'kingrinder_k6');
  final ninja = gearFromPreset(catalog, 'ninja_luxe_cafe');
  final basicKettle = gearFromPreset(catalog, 'basic_kettle');
  final gooseneck = gearFromPreset(catalog, 'gooseneck_precise');
  final paper = gearFromPreset(catalog, 'hario_v60_02', id: 'not-paper');

  Future<void> openMore(WidgetTester t) async {
    final more = find.textContaining(RegExp('^(More|Plus)'));
    await t.ensureVisible(more);
    await t.tap(more);
    await t.pumpAndSettle();
  }

  group('V60', () {
    testWidgets('2x2 tiles, ratio, grinder, °C; extras behind More', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6, gooseneck, paper]);
      await pumpComponent(t, _Host(form, initial: {'grinder': k6.id}));

      for (final label in ['Dose', 'Water', 'Grind', 'Total time']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Ratio 1:16.7'), findsOneWidget);
      expect(find.text('Grinder'), findsOneWidget);
      expect(find.text('Water temperature'), findsOneWidget);
      expect(find.text('Bloom water'), findsNothing);

      await openMore(t);
      expect(find.text('Bloom water'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('Agitation'), findsOneWidget);
      expect(find.text('Filter paper'), findsOneWidget);
    });

    testWidgets('a basic kettle hides the temperature', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6, basicKettle]);
      await pumpComponent(t, _Host(form));
      expect(find.text('Water temperature'), findsNothing);
      expect(find.text('Temperature'), findsNothing);
    });

    testWidgets('editing the dose updates the ratio', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6]);
      await pumpComponent(t, _Host(form));
      await t.tap(find.text('Dose'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('quick-number-value')));
      await t.pump();
      for (final k in ['2', '0']) {
        await t.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(valuesOf(t)['dose_g'], 20.0);
      expect(find.text('Ratio 1:12.5'), findsOneWidget);
    });

    testWidgets('grind shows the K6 notation', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6]);
      await pumpComponent(
        t,
        _Host(form, initial: {'grinder': k6.id, 'grind_setting': 100}),
      );
      expect(find.text('1.40'), findsOneWidget);
      expect(find.text('3:00'), findsNothing);
    });

    testWidgets('picking the grinder from the gear list', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6, ninja]);
      await pumpComponent(t, _Host(form));
      await t.tap(find.text('Grinder'));
      await t.pumpAndSettle();
      await t.tap(find.text(k6.name).last);
      await t.pumpAndSettle();
      expect(valuesOf(t)['grinder'], k6.id);
      expect(find.text(k6.name), findsOneWidget);
    });

    testWidgets('French labels come from the JSON', (t) async {
      final form = formFor(catalog, 'v60', gear: [k6, gooseneck]);
      await pumpComponent(t, _Host(form), locale: const Locale('fr'));
      expect(find.text('Mouture'), findsOneWidget);
      expect(find.text("Température de l'eau"), findsOneWidget);
      expect(find.textContaining('Plus'), findsOneWidget);
    });
  });

  group('Switch', () {
    testWidgets('phase editor adds, edits and removes phases', (t) async {
      final form = formFor(catalog, 'switch', gear: [k6]);
      await pumpComponent(t, _Host(form));
      await openMore(t);
      expect(find.text('Phases'), findsOneWidget);

      await t.ensureVisible(find.byKey(const ValueKey('add-phase')));
      await t.tap(find.byKey(const ValueKey('add-phase')));
      await t.pumpAndSettle();
      expect(find.text('Phase 1'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('choice-closed')));
      await t.pumpAndSettle();

      await t.ensureVisible(find.byKey(const ValueKey('add-phase')));
      await t.tap(find.byKey(const ValueKey('add-phase')));
      await t.pumpAndSettle();
      expect(valuesOf(t)['phases'], [
        {'valve': 'closed'},
        {'valve': 'closed'},
      ]);

      await t.ensureVisible(find.byTooltip('Remove phase').first);
      await t.tap(find.byTooltip('Remove phase').first);
      await t.pumpAndSettle();
      expect(valuesOf(t)['phases'], hasLength(1));
      expect(find.text('Phase 2'), findsNothing);
    });
  });

  group('espresso', () {
    testWidgets('Ninja: yield, levels, built-in grind, milk on demand', (
      t,
    ) async {
      final form = formFor(catalog, 'espresso', gear: [ninja]);
      await pumpComponent(t, _Host(form, initial: {'grinder': ninja.id}));

      for (final label in ['Dose', 'Yield', 'Shot time', 'Grind']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Ratio 1:2.0'), findsOneWidget);
      expect(find.byKey(const ValueKey('choice-medium')), findsOneWidget);
      expect(find.text('Water temperature'), findsNothing);
      expect(find.text('Milk'), findsNothing);

      await t.ensureVisible(find.text('Drink'));
      await t.tap(find.text('Drink'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'latt');
      await t.pumpAndSettle();
      await t.tap(find.text('Latte'));
      await t.pumpAndSettle();
      expect(valuesOf(t)['drink_type'], 'latte');
      expect(find.text('Milk', skipOffstage: false), findsOneWidget);
      expect(find.text('Frother', skipOffstage: false), findsOneWidget);
    });

    testWidgets('grind range comes from the built-in grinder', (t) async {
      final form = formFor(catalog, 'espresso', gear: [ninja]);
      await pumpComponent(t, _Host(form, initial: {'grinder': ninja.id}));
      await t.tap(find.text('Grind'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('quick-number-value')));
      await t.pump();
      for (final k in ['3', '0']) {
        await t.tap(find.byKey(ValueKey('numpad-$k')));
      }
      await t.pump();
      // 30 is past the Ninja's 25 settings: Done does not take it.
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(valuesOf(t)['grind_setting'], isNot(30));
    });
  });
}
