import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/beans_repository.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/empty_state.dart';
import 'bean_detail_screen.dart';
import 'bean_form_screen.dart';

/// Your beans: search, quick filters, tap to edit.
class BeansScreen extends StatefulWidget {
  const BeansScreen({super.key});

  @override
  State<BeansScreen> createState() => _BeansScreenState();
}

class _BeansScreenState extends State<BeansScreen> {
  BeanFilter _filter = const BeanFilter();
  late Stream<List<BeanListItem>> _stream = _watch();

  Stream<List<BeanListItem>> _watch() =>
      getIt<BeansRepository>().watchList(_filter);

  void _setFilter(BeanFilter f) => setState(() {
    _filter = f;
    _stream = _watch();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return StreamBuilder<List<BeanListItem>>(
      stream: _stream,
      builder: (context, snap) {
        final items = snap.data;
        if (items == null) return const SizedBox.shrink();
        if (items.isEmpty && _filter.isEmpty) {
          return EmptyState(
            title: l10n.emptyBeansTitle,
            body: l10n.emptyBeansBody,
            primaryLabel: l10n.addBean,
            onPrimary: () => openBeanForm(context),
          );
        }
        return ListView(
          padding: pagePadding(context),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.navBeans,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.addBean,
                  icon: const Icon(Icons.add),
                  onPressed: () => openBeanForm(context),
                ),
              ],
            ),
            const SizedBox(height: DialSpace.m),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchBeans,
              ),
              onChanged: (q) => _setFilter(
                BeanFilter(
                  query: q,
                  staplesOnly: _filter.staplesOnly,
                  decafOnly: _filter.decafOnly,
                  roastIntent: _filter.roastIntent,
                ),
              ),
            ),
            const SizedBox(height: DialSpace.s),
            _Filters(filter: _filter, onChanged: _setFilter),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(DialSpace.xl),
                child: Text(
                  l10n.noBeansMatch,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final item in items) _BeanTile(item: item),
          ],
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.filter, required this.onChanged});

  final BeanFilter filter;
  final ValueChanged<BeanFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final catalog = getIt<SeedCatalog>();
    BeanFilter copy({
      bool? staples,
      bool? decaf,
      RoastIntent? intent,
      bool clearIntent = false,
    }) => BeanFilter(
      query: filter.query,
      staplesOnly: staples ?? filter.staplesOnly,
      decafOnly: decaf ?? filter.decafOnly,
      roastIntent: clearIntent ? null : intent ?? filter.roastIntent,
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(l10n.filterStaples),
            selected: filter.staplesOnly,
            onSelected: (v) => onChanged(copy(staples: v)),
          ),
          const SizedBox(width: DialSpace.s),
          FilterChip(
            label: Text(l10n.filterDecaf),
            selected: filter.decafOnly,
            onSelected: (v) => onChanged(copy(decaf: v)),
          ),
          for (final intent in RoastIntent.values) ...[
            const SizedBox(width: DialSpace.s),
            FilterChip(
              label: Text(
                SeedCatalog.labelIn(
                      catalog.roastIntents,
                      intent.code,
                    )?.of(locale) ??
                    intent.code,
              ),
              selected: filter.roastIntent == intent,
              onSelected: (v) =>
                  onChanged(v ? copy(intent: intent) : copy(clearIntent: true)),
            ),
          ],
        ],
      ),
    );
  }
}

class _BeanTile extends StatelessWidget {
  const _BeanTile({required this.item});

  final BeanListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final catalog = getIt<SeedCatalog>();
    final l10n = AppLocalizations.of(context);
    final countries = [
      for (final c in catalog.countries)
        if (item.countries.contains(c.code)) c.label.of(locale),
    ];
    final subtitle = [
      item.roasterName,
      ...countries,
      if (item.bean.decaf) l10n.decaf,
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        item.bean.name,
        style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
      ),
      subtitle: Text(subtitle),
      trailing: item.bean.staple ? const Icon(Icons.repeat, size: 18) : null,
      onTap: () => openBeanDetail(context, item.bean.id),
    );
  }
}
