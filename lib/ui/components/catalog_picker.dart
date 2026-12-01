import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';

import '../../domain/catalog/catalog_item.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_tokens.dart';

/// Searchable single-choice list over seed picklist items, labelled in the
/// app's language. Popular items come first, then the rest alphabetically.
class CatalogPicker extends StatefulWidget {
  const CatalogPicker({
    super.key,
    required this.items,
    required this.onSelected,
    this.selected = const {},
  });

  final List<CatalogItem> items;
  final ValueChanged<CatalogItem> onSelected;

  /// Codes shown with a tick (one for single choice, several for multi).
  final Set<String> selected;

  @override
  State<CatalogPicker> createState() => _CatalogPickerState();
}

class _CatalogPickerState extends State<CatalogPicker> {
  final _query = signal('');

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<CatalogItem> _sorted(Locale locale) {
    String key(CatalogItem i) => foldForSearch(i.label.of(locale));
    return [...widget.items.where((i) => i.matches(_query.value))]..sort(
      (a, b) => a.popular == b.popular
          ? key(a).compareTo(key(b))
          : (a.popular ? -1 : 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(DialSpace.l),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.search,
            ),
            onChanged: (v) => _query.value = v,
          ),
        ),
        Expanded(
          child: SignalBuilder(
            builder: (context) {
              final items = _sorted(locale);
              if (items.isEmpty) {
                return Center(child: Text(l10n.noMatches(_query.value.trim())));
              }
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  final selected = widget.selected.contains(item.code);
                  return ListTile(
                    title: Text(item.label.of(locale)),
                    subtitle: item.hint == null
                        ? null
                        : Text(item.hint!.of(locale)),
                    trailing: selected ? const Icon(Icons.check) : null,
                    selected: selected,
                    onTap: () => widget.onSelected(item),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Opens a [CatalogPicker] in a sheet. Single choice closes on tap and
/// returns `{code}`; [multi] toggles and returns the set on "Done".
/// Returns null when dismissed.
Future<Set<String>?> showCatalogPicker(
  BuildContext context, {
  required String title,
  required List<CatalogItem> items,
  Set<String> selected = const {},
  bool multi = false,
}) => showModalBottomSheet<Set<String>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) =>
      _PickerSheet(title: title, items: items, initial: selected, multi: multi),
);

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.items,
    required this.initial,
    required this.multi,
  });

  final String title;
  final List<CatalogItem> items;
  final Set<String> initial;
  final bool multi;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  late final Set<String> _selected = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DialSpace.l,
              DialSpace.s,
              DialSpace.s,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (widget.multi)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(_selected),
                    child: Text(l10n.done),
                  ),
              ],
            ),
          ),
          Expanded(
            child: CatalogPicker(
              items: widget.items,
              selected: _selected,
              onSelected: (item) {
                if (!widget.multi) {
                  Navigator.of(context).pop({item.code});
                  return;
                }
                setState(() {
                  if (!_selected.remove(item.code)) _selected.add(item.code);
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
