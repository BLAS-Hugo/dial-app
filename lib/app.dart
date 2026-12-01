import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import 'core/di.dart';
import 'core/settings/settings_store.dart';
import 'l10n/gen/app_localizations.dart';
import 'theme/dial_theme.dart';
import 'ui/shell/app_shell.dart';

class DialApp extends StatelessWidget {
  const DialApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = getIt<SettingsStore>();
    return SignalBuilder(
      builder: (context) => MaterialApp(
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
        home: const AppShell(),
      ),
    );
  }
}
