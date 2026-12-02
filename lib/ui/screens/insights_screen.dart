import 'dart:async';

import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/di.dart';
import '../../data/services/insights_service.dart';
import '../../domain/catalog/catalog_item.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../domain/insights/insights.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../theme/dial_text.dart';
import '../../theme/adaptive.dart';
import '../../theme/dial_tokens.dart';
import '../components/bean_rating.dart';
import '../components/best_recipe_tile.dart';
import '../components/empty_state.dart';
import '../components/stat_tile.dart';
import 'log/log_cup_sheet.dart';

/// `850 g`, or `1.2 kg` from a kilo up.
String formatGrams(double g, Locale locale) {
  final tag = locale.toLanguageTag();
  if (g >= 1000) {
    return '${NumberFormat('0.#', tag).format(g / 1000)} kg';
  }
  return '${NumberFormat('0', tag).format(g)} g';
}

/// Rating with at most two decimals: `4.25`, `4.5`, `4`.
String formatMean(double v, Locale locale) =>
    NumberFormat('0.##', locale.toLanguageTag()).format(v);

/// Totals, what you like best, recipes worth brewing again and the last
/// 12 months. Left-out cups don't count.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, this.clock});

  /// Clock for tests.
  final DateTime Function()? clock;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late final _stream = getIt<InsightsService>().watch(clock: widget.clock);
  RankBy _rankBy = RankBy.roaster;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    return StreamBuilder<InsightsView>(
      stream: _stream,
      builder: (context, snap) {
        final view = snap.data;
        if (view == null) return const SizedBox.shrink();
        final i = view.insights;
        if (i.isEmpty) {
          return EmptyState(
            title: l10n.emptyInsightsTitle,
            body: l10n.emptyInsightsBody,
          );
        }
        final t = i.totals;
        return ListView(
          key: const ValueKey('insights'),
          padding: pagePadding(context),
          children: [
            Text(l10n.navInsights, style: theme.textTheme.displaySmall),
            const SizedBox(height: DialSpace.m),
            _TwoByTwo(
              children: [
                StatTile(
                  key: const ValueKey('stat-cups'),
                  label: l10n.statCups,
                  value: '${t.cups}',
                  caption: l10n.statCupsSplit(t.homeCups, t.cafeCups),
                ),
                StatTile(
                  key: const ValueKey('stat-grams'),
                  label: l10n.statGrams,
                  value: formatGrams(t.gramsBrewed, locale),
                ),
                StatTile(
                  key: const ValueKey('stat-beans'),
                  label: l10n.statBeans,
                  value: '${t.beans}',
                  caption: l10n.statRoasters(t.roasters),
                ),
                StatTile(
                  key: const ValueKey('stat-grade'),
                  label: l10n.statGrade,
                  value: t.meanGrade == null
                      ? '—'
                      : formatMean(t.meanGrade!, locale),
                  caption: l10n.statGradeCaption(t.gradedCups),
                ),
              ],
            ),
            const SizedBox(height: DialSpace.xl),
            Text(l10n.rankingsTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: DialSpace.s),
            Wrap(
              spacing: DialSpace.s,
              runSpacing: DialSpace.s,
              children: [
                for (final by in RankBy.values)
                  ChoiceChip(
                    key: ValueKey('rank-${by.name}'),
                    label: Text(_rankLabel(l10n, by)),
                    selected: _rankBy == by,
                    onSelected: (_) => setState(() => _rankBy = by),
                  ),
              ],
            ),
            const SizedBox(height: DialSpace.s),
            _Ranking(
              entries: i.rankings[_rankBy] ?? const [],
              label: (key) => _keyLabel(view, _rankBy, key, locale),
            ),
            if (i.remakes.isNotEmpty) ...[
              const SizedBox(height: DialSpace.xl),
              Text(l10n.remakeTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: DialSpace.s),
              for (final r in i.remakes)
                if (view.methods[r.methodId] case final method?)
                  Padding(
                    key: ValueKey('remake-${r.beanId}-${r.methodId}'),
                    padding: const EdgeInsets.only(bottom: DialSpace.s),
                    child: BestRecipeTile(
                      best: r.best,
                      method:
                          '${view.beans[r.beanId]?.name ?? ''} · '
                          '${methodLabel(method, locale)}',
                      grinder: view.gear[r.best.cup.grinderId],
                      onBrew: () => unawaited(_brew(context, r)),
                    ),
                  ),
            ],
            const SizedBox(height: DialSpace.xl),
            Text(l10n.monthsTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: DialSpace.s),
            _Months(months: i.months),
          ],
        );
      },
    );
  }

  Future<void> _brew(BuildContext context, RemakeRecipe r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final cup = await showLogCup(
      context,
      from: r.best.cup,
      startAs: StartKind.best,
    );
    if (cup != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
    }
  }

  static String _rankLabel(AppLocalizations l10n, RankBy by) => switch (by) {
    RankBy.roaster => l10n.rankRoaster,
    RankBy.process => l10n.rankProcess,
    RankBy.variety => l10n.rankVariety,
    RankBy.country => l10n.rankCountry,
    RankBy.roastStep => l10n.rankRoastStep,
  };

  static String _keyLabel(
    InsightsView view,
    RankBy by,
    String key,
    Locale locale,
  ) {
    final catalog = getIt<SeedCatalog>();
    String? inList(List<CatalogItem> items) =>
        SeedCatalog.labelIn(items, key)?.of(locale);
    return switch (by) {
          RankBy.roaster => view.roasters[key]?.name,
          RankBy.process => inList(catalog.processes),
          RankBy.variety => inList(catalog.varieties),
          RankBy.country => inList(catalog.countries),
          RankBy.roastStep =>
            catalog.roastSteps
                .where((s) => '${s.value}' == key)
                .firstOrNull
                ?.label
                .of(locale),
        } ??
        key;
  }
}

class _Ranking extends StatelessWidget {
  const _Ranking({required this.entries, required this.label});

  final List<RankEntry> entries;
  final String Function(String key) label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: DialSpace.s),
        child: Text(l10n.rankEmpty(minRankCups), style: muted),
      );
    }
    return Column(
      children: [
        for (final (n, e) in entries.take(5).indexed)
          ListTile(
            key: ValueKey('rank-entry-${e.key}'),
            contentPadding: EdgeInsets.zero,
            leading: Text('${n + 1}', style: theme.textTheme.titleMedium),
            title: Text(label(e.key)),
            subtitle: Text(l10n.rankCups(e.cups)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BeanRating(value: e.meanGrade.clamp(0, 5).toDouble()),
                const SizedBox(width: DialSpace.s),
                Text(
                  formatMean(e.meanGrade, locale),
                  style: theme.textTheme.bodyMedium?.tabular,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Cups per month as bars, with the month's line under the tallest.
class _Months extends StatelessWidget {
  const _Months({required this.months});

  final List<MonthStat> months;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final tag = locale.toLanguageTag();
    final most = months.fold<int>(0, (m, s) => s.cups > m ? s.cups : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 96,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final m in months)
                Expanded(
                  child: Semantics(
                    label: DateFormat.yMMMM(tag).format(m.month),
                    value: l10n.monthLine(m.cups, formatGrams(m.grams, locale)),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          key: ValueKey(
                            'month-${DateFormat('yyyy-MM').format(m.month)}',
                          ),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: most == 0 ? 0 : 72 * m.cups / most,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                        const SizedBox(height: DialSpace.xs),
                        Text(
                          DateFormat('MMMMM', tag).format(m.month),
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: DialSpace.s),
        if (months.isNotEmpty)
          Text(
            '${DateFormat.yMMMM(tag).format(months.last.month)}: '
            '${l10n.monthLine(months.last.cups, formatGrams(months.last.grams, locale))}',
            key: const ValueKey('month-current'),
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}

/// Two tiles per row, each row as tall as its tallest tile, so long
/// labels or large text never clip.
class _TwoByTwo extends StatelessWidget {
  const _TwoByTwo({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < children.length; i += 2) ...[
        if (i > 0) const SizedBox(height: DialSpace.s),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: DialSpace.s),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}
