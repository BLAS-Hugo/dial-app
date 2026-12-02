import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/services/method_editor_service.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../log/log_cup_sheet.dart';
import 'method_editor_screen.dart';

Future<void> openMethods(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const MethodsScreen()));

/// Every method you log with; tap one to add your own fields, or add a
/// new brewer.
class MethodsScreen extends StatefulWidget {
  const MethodsScreen({super.key});

  @override
  State<MethodsScreen> createState() => _MethodsScreenState();
}

class _MethodsScreenState extends State<MethodsScreen> {
  List<MethodDefinition> _methods = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final methods = await getIt<MethodsRepository>().forLogging(
      seedOrder: [for (final m in getIt<SeedCatalog>().methods) m.code],
    );
    if (mounted) setState(() => _methods = methods);
  }

  Future<void> _open(MethodDefinition? m) async {
    await openMethodEditor(context, m);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.methodsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-method'),
        onPressed: () => _open(null),
        icon: const Icon(Icons.add),
        label: Text(l10n.newMethod),
      ),
      body: ListView(
        // Room for the FAB, plus the system navigation bar.
        padding: pagePadding(
          context,
          bottom: DialSpace.xxl * 2,
        ).copyWith(top: DialSpace.s),
        children: [
          for (final m in _methods)
            ListTile(
              key: ValueKey('method-${m.code ?? m.id}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(methodIcon(m)),
              title: Text(methodLabel(m, locale)),
              subtitle: Text(
                l10n.yourFieldCount(MethodEditorService.customOf(m).length),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(m),
            ),
        ],
      ),
    );
  }
}
