import 'package:dial/core/di.dart';
import 'package:dial/domain/beans/bean_draft.dart';
import 'package:dial/domain/catalog/catalog_item.dart';
import 'package:dial/domain/catalog/localized_text.dart';
import 'package:dial/domain/methods/custom_variables.dart';
import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/theme/adaptive.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:dial/theme/dial_tokens.dart';
import 'package:dial/ui/components/catalog_picker.dart';
import 'package:dial/ui/components/inputs/quick_number_sheet.dart';
import 'package:dial/ui/components/inputs/step_math.dart';
import 'package:dial/ui/screens/beans/add_bag_sheet.dart';
import 'package:dial/ui/screens/beans/bean_form_screen.dart';
import 'package:dial/ui/screens/methods/field_editor_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// A 1080x2340 phone at 2.625 dpr (411x891 logical) running edge-to-edge
/// with Android's 3-button bar: 48 logical px at the bottom.
const navBar = 48.0;
const dpr = 2.625;

void simulateNavBar(WidgetTester t, {double keyboard = 0}) {
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = dpr;
  const insets = FakeViewPadding(top: 24 * dpr, bottom: navBar * dpr);
  t.view.padding = insets;
  t.view.viewPadding = insets;
  t.view.viewInsets = FakeViewPadding(bottom: keyboard * dpr);
  addTearDown(t.view.reset);
}

double screenHeight(WidgetTester t) =>
    t.view.physicalSize.height / t.view.devicePixelRatio;

/// Pumps a themed app whose home has an "open" button running [open].
Future<void> pumpOpener(
  WidgetTester t,
  void Function(BuildContext context) open,
) async {
  await t.pumpWidget(
    MaterialApp(
      theme: DialTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

/// The widget's bottom edge sits above the navigation bar.
void expectAboveNavBar(WidgetTester t, Finder finder) {
  final bottom = t.getRect(finder).bottom;
  expect(
    bottom,
    lessThanOrEqualTo(screenHeight(t) - navBar),
    reason:
        'bottom at $bottom, nav bar starts at '
        '${screenHeight(t) - navBar}',
  );
}

void main() {
  group('pagePadding', () {
    testWidgets('adds the system bottom inset to the page padding', (t) async {
      late EdgeInsets padding;
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: navBar)),
          child: Builder(
            builder: (context) {
              padding = pagePadding(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(padding, const EdgeInsets.fromLTRB(16, 16, 16, 16 + navBar));
    });

    testWidgets('adds nothing under a bottom bar, which takes the inset', (
      t,
    ) async {
      simulateNavBar(t);
      late EdgeInsets padding;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                padding = pagePadding(context, bottom: DialSpace.xl);
                return const SizedBox();
              },
            ),
            bottomNavigationBar: const SizedBox(height: 80),
          ),
        ),
      );
      expect(padding.bottom, DialSpace.xl);
    });
  });

  group('DialSheetSafeArea', () {
    Future<double> bottomGap(WidgetTester t) async {
      await pumpOpener(
        t,
        (context) => showDialSheet<void>(
          context,
          builder: (_) => const SizedBox(key: ValueKey('content'), height: 10),
        ),
      );
      return screenHeight(t) -
          t.getRect(find.byKey(const ValueKey('content'))).bottom;
    }

    testWidgets('keeps content above the navigation bar', (t) async {
      simulateNavBar(t);
      expect(await bottomGap(t), navBar);
    });

    testWidgets('adds nothing more when the keyboard covers the bar', (
      t,
    ) async {
      simulateNavBar(t, keyboard: 300);
      // The sheet route itself does not lift content for the keyboard;
      // sheets with text fields add viewInsets themselves.
      expect(await bottomGap(t), 0);
    });
  });

  group('keyboardInset', () {
    // The iOS simulator can report a negative bottom inset for a frame
    // while the keyboard hides (CI run 96 on develop).
    testWidgets('is never negative', (t) async {
      late double inset;
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(viewInsets: EdgeInsets.only(bottom: -20)),
          child: Builder(
            builder: (context) {
              inset = keyboardInset(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(inset, 0);
    });

    testWidgets('a negative inset does not break the keyboard sheets', (
      t,
    ) async {
      simulateNavBar(t, keyboard: -20);
      await pumpOpener(
        t,
        (context) =>
            showFieldEditor(context, draft: const CustomVariableDraft()),
      );
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('field-save')), findsOneWidget);
      Navigator.of(t.element(find.byType(FieldEditorSheet))).pop();
      await t.pumpAndSettle();

      await pumpOpener(t, (context) => showAddBag(context, beanId: 'b'));
      expect(t.takeException(), isNull);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
    });
  });

  group('sheets clear the navigation bar', () {
    testWidgets('number sheet: the Done button (reported overlap)', (t) async {
      simulateNavBar(t);
      await pumpOpener(
        t,
        (context) => showQuickNumberSheet(
          context,
          value: 35,
          spec: const QuickNumberSpec(
            label: 'Extraction time',
            range: StepRange(min: 0, max: 600, step: 1),
            steps: [1, 10],
          ),
        ),
      );
      expectAboveNavBar(t, find.widgetWithText(FilledButton, 'Done'));
    });

    testWidgets('catalog picker: the last item scrolls clear', (t) async {
      simulateNavBar(t);
      await pumpOpener(
        t,
        (context) => showCatalogPicker(
          context,
          title: 'Countries',
          multi: true,
          items: [
            for (var i = 0; i < 40; i++)
              CatalogItem(
                code: 'c$i',
                label: LocalizedText.same(
                  'Item ${i.toString().padLeft(2, '0')}',
                ),
              ),
          ],
        ),
      );
      await t.drag(find.text('Item 03'), const Offset(0, -5000));
      await t.pumpAndSettle();
      expectAboveNavBar(t, find.text('Item 39'));
    });

    testWidgets('add bag: the Save button', (t) async {
      simulateNavBar(t);
      await pumpOpener(t, (context) => showAddBag(context, beanId: 'b'));
      expectAboveNavBar(t, find.widgetWithText(FilledButton, 'Save'));
    });

    testWidgets('field editor: the Save button', (t) async {
      simulateNavBar(t);
      await pumpOpener(
        t,
        (context) =>
            showFieldEditor(context, draft: const CustomVariableDraft()),
      );
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('field-save')),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expectAboveNavBar(t, find.byKey(const ValueKey('field-save')));
    });
  });

  group('form spacing', () {
    /// Vertical gap between two widgets, top one first.
    double gap(WidgetTester t, Finder top, Finder bottom) =>
        t.getRect(bottom).top - t.getRect(top).bottom;

    testDialWidgets('bean form: no two fields touch', (t) async {
      setupTestLocator();
      addTearDown(getIt.reset);
      simulateNavBar(t);
      await t.pumpWidget(
        MaterialApp(
          theme: DialTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BeanFormScreen(draft: BeanDraft()),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('More details'));
      await t.pumpAndSettle();

      Finder field(String label) => find
          .ancestor(of: find.text(label), matching: find.byType(InputDecorator))
          .first;
      for (final (top, bottom) in [
        ('Countries', 'Region'),
        ('Region', 'Farm'),
        ('Varieties', 'Process'),
      ]) {
        await t.scrollUntilVisible(
          field(bottom),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          gap(t, field(top), field(bottom)),
          greaterThanOrEqualTo(DialSpace.m),
          reason: '$top → $bottom',
        );
      }

      // The Save button scrolls clear of the navigation bar.
      final save = find.widgetWithText(FilledButton, 'Save');
      await t.scrollUntilVisible(
        save,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await t.pumpAndSettle();
      expectAboveNavBar(t, save);
    });

    testWidgets('field editor: unit, range and options are spaced', (t) async {
      simulateNavBar(t);
      await pumpOpener(
        t,
        (context) =>
            showFieldEditor(context, draft: const CustomVariableDraft()),
      );
      Finder byKey(String k) => find.byKey(ValueKey(k));
      expect(
        gap(t, find.text('Choice'), byKey('field-unit')),
        greaterThanOrEqualTo(DialSpace.m),
      );
      expect(
        gap(t, byKey('field-unit'), byKey('field-min')),
        greaterThanOrEqualTo(DialSpace.m),
      );

      await t.tap(byKey('field-type-choice'));
      await t.pumpAndSettle();
      await t.ensureVisible(byKey('field-option-1'));
      await t.pumpAndSettle();
      expect(
        gap(t, byKey('field-option-0'), byKey('field-option-1')),
        greaterThanOrEqualTo(DialSpace.m),
      );
    });
  });
}
