import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../screens/beans/beans_screen.dart';
import '../screens/gear/gear_screen.dart';
import '../screens/insights_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/log/log_cup_sheet.dart';
import '../screens/settings/data_actions.dart';
import 'dial_bottom_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  Future<void> _openLog() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final cup = await showLogCup(context);
    if (cup != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            JournalScreen(
              onLogCup: _openLog,
              onAddBag: () => setState(() => _index = 1),
              onImport: () => restoreBackup(context),
            ),
            const BeansScreen(),
            const InsightsScreen(),
            const GearScreen(),
          ],
        ),
      ),
      bottomNavigationBar: DialBottomBar(
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
        onLog: _openLog,
        logLabel: l10n.logCup,
        items: [
          DialNavItem(
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book,
            label: l10n.navJournal,
          ),
          DialNavItem(
            icon: Icons.shopping_bag_outlined,
            selectedIcon: Icons.shopping_bag,
            label: l10n.navBeans,
          ),
          DialNavItem(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights,
            label: l10n.navInsights,
          ),
          DialNavItem(
            icon: Icons.tune_outlined,
            selectedIcon: Icons.tune,
            label: l10n.navGear,
          ),
        ],
      ),
    );
  }
}
