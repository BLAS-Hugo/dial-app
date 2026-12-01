import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../components/empty_state.dart';

class BeansScreen extends StatelessWidget {
  const BeansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyState(
      title: l10n.emptyBeansTitle,
      body: l10n.emptyBeansBody,
      primaryLabel: l10n.addBag,
      onPrimary: () {},
    );
  }
}
