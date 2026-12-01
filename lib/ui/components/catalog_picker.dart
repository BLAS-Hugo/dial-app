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
    this.selected,
  });

  final List<CatalogItem> items;
  final ValueChanged<CatalogItem> onSelected;
  final String? selected;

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
                  final selected = item.code == widget.selected;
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
