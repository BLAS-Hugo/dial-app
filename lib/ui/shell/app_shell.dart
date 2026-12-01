import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../theme/adaptive.dart';
import '../../theme/dial_tokens.dart';
import '../screens/beans/beans_screen.dart';
import '../screens/gear/gear_screen.dart';
import '../screens/insights_screen.dart';
import '../screens/journal_screen.dart';
import 'dial_bottom_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _openLog() {
    final l10n = AppLocalizations.of(context);
    showDialSheet<void>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          DialSpace.l,
          0,
          DialSpace.l,
          DialSpace.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.logCup, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: DialSpace.s),
            Text(l10n.comingSoon),
          ],
        ),
      ),
    );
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
            JournalScreen(onLogCup: _openLog),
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
