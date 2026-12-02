import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:dial/ui/components/inputs/quick_number_sheet.dart';
import 'package:dial/ui/components/inputs/step_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Input components on a real device: real touch timing and haptics.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  insetsTests();

  testWidgets('QuickNumberSheet: holding + repeats on device', (tester) async {
    double? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: DialTheme.light,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async => result = await showQuickNumberSheet(
                  context,
                  value: 15,
                  spec: const QuickNumberSpec(
                    label: 'Dose',
                    unit: 'g',
                    range: StepRange(min: 5, max: 40, step: 0.1),
                    steps: [0.1, 1],
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final plus = find.bySemanticsLabel('Increase by 1.0');
    final gesture = await tester.startGesture(tester.getCenter(plus));
    // Hold for real time: long-press kicks in, then repeats speed up.
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // 1 on press + several repeats in ~1.5 s; at least 4 steps.
    expect(result, isNotNull);
    expect(result!, greaterThanOrEqualTo(19));
    expect(result! <= 40, isTrue);
  });
}

/// The device's real system insets (Android 15+ always runs edge-to-edge).
void insetsTests() {
  testWidgets('sheet buttons sit above the system navigation bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: DialTheme.dark,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showQuickNumberSheet(
                  context,
                  value: 35,
                  spec: const QuickNumberSpec(
                    label: 'Extraction time',
                    range: StepRange(min: 0, max: 600, step: 1),
                    steps: [1, 10],
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final view = tester.view;
    final height = view.physicalSize.height / view.devicePixelRatio;
    final inset = view.padding.bottom / view.devicePixelRatio;
    final done = tester.getRect(find.widgetWithText(FilledButton, 'Done'));
    expect(done.bottom, lessThanOrEqualTo(height - inset));
  });
}
