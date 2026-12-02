import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import 'core/db/app_database.dart';
import 'core/di.dart';
import 'core/links.dart';
import 'core/settings/settings_store.dart';
import 'l10n/gen/app_localizations.dart';
import 'theme/adaptive.dart';
import 'theme/dial_theme.dart';
import 'ui/screens/log/log_cup_sheet.dart';
import 'ui/shell/app_shell.dart';

/// The app's navigator: links and quick actions push routes on it.
final dialNavigatorKey = GlobalKey<NavigatorState>();

/// Shows "Cup logged" after a cup logged from a link.
final dialMessengerKey = GlobalKey<ScaffoldMessengerState>();

class DialApp extends StatelessWidget {
  const DialApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = getIt<SettingsStore>();
    return SignalBuilder(
      builder: (context) => MaterialApp(
        navigatorKey: dialNavigatorKey,
        scaffoldMessengerKey: dialMessengerKey,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: DialTheme.light,
        darkTheme: DialTheme.dark,
        themeMode: settings.themeMode.value,
        locale: settings.locale.value,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        onGenerateRoute: (settings) =>
            settings.name == Navigator.defaultRouteName
            ? _shellRoute()
            : dialRoute(settings),
        // A launch link (`dial://app/log/<bagId>`) opens the shell with the
        // sheet on top, not one route per path segment.
        onGenerateInitialRoutes: (initial) => [
          _shellRoute(),
          ?dialRoute(RouteSettings(name: initial)),
        ],
      ),
    );
  }
}

Route<void> _shellRoute() => MaterialPageRoute<void>(
  settings: const RouteSettings(name: Navigator.defaultRouteName),
  builder: (_) => const AppShell(),
);

/// Routes beyond the shell: `/log` and `/log/:bagId` open the log sheet
/// (on that bag and its last method). Null for anything else.
Route<Cup>? dialRoute(RouteSettings settings) {
  final link = LogLink.parse(settings.name);
  if (link == null) return null;
  final route = ModalBottomSheetRoute<Cup>(
    settings: settings,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DialSheetSafeArea(child: LogCupSheet(bagId: link.bagId)),
  );
  route.popped.then((cup) {
    final context = dialMessengerKey.currentContext;
    final messenger = dialMessengerKey.currentState;
    if (cup == null || context == null || messenger == null) return;
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).cupLogged)),
    );
  }).ignore();
  return route;
}
