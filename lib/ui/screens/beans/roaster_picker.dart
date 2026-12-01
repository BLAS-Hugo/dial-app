import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/roasters_repository.dart';
import '../../../domain/beans/bean_draft.dart';
import '../../../domain/catalog/catalog_item.dart' show foldForSearch;
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/dial_tokens.dart';

/// Search your roasters; when the name is new, one tap adds it (created
/// for real when the bean is saved).
Future<RoasterChoice?> showRoasterPicker(BuildContext context) =>
    showModalBottomSheet<RoasterChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const RoasterPickerSheet(),
    );

class RoasterPickerSheet extends StatefulWidget {
  const RoasterPickerSheet({super.key});

  @override
  State<RoasterPickerSheet> createState() => _RoasterPickerSheetState();
}

class _RoasterPickerSheetState extends State<RoasterPickerSheet> {
  String _query = '';
  List<Roaster> _all = const [];

  @override
  void initState() {
    super.initState();
    getIt<RoastersRepository>().search('').then((r) {
      if (mounted) setState(() => _all = r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = foldForSearch(_query);
    final matches = [
      for (final r in _all)
        if (foldForSearch(r.name).contains(q)) r,
    ];
    final exact = matches.any((r) => foldForSearch(r.name) == q);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DialSpace.l,
              DialSpace.s,
              DialSpace.l,
              DialSpace.s,
            ),
            child: Text(
              l10n.pickRoaster,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DialSpace.l),
            child: TextField(
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.search,
              ),
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                final hit = matches.where(
                  (r) => foldForSearch(r.name) == foldForSearch(v),
                );
                Navigator.of(context).pop(
                  hit.isEmpty
                      ? NewRoaster(v.trim())
                      : ExistingRoaster(hit.first.id, hit.first.name),
                );
              },
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (_query.trim().isNotEmpty && !exact)
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: Text(l10n.createRoaster(_query.trim())),
                    onTap: () =>
                        Navigator.of(context).pop(NewRoaster(_query.trim())),
                  ),
                for (final r in matches)
                  ListTile(
                    title: Text(r.name),
                    subtitle: r.city == null ? null : Text(r.city!),
                    onTap: () =>
                        Navigator.of(context)
                            .pop(ExistingRoaster(r.id, r.name)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
