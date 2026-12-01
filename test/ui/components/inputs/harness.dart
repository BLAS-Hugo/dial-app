import 'package:dial/l10n/gen/app_localizations.dart';
import 'package:dial/theme/dial_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] in a themed, localised app.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  TargetPlatform? platform,
}) {
  final theme = brightness == Brightness.light
      ? DialTheme.light
      : DialTheme.dark;
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: platform == null ? theme : theme.copyWith(platform: platform),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

/// Runs [body] once per brightness.
void forBothBrightnesses(
  String description,
  Future<void> Function(WidgetTester tester, Brightness brightness) body,
) {
  for (final b in Brightness.values) {
    testWidgets('$description (${b.name})', (tester) => body(tester, b));
  }
}
