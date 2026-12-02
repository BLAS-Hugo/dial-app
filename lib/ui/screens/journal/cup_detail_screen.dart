import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:coffee_engine/coffee_engine.dart' show BrewFamily;

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/cups_repository.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/cups/cup_values.dart';
import '../../../domain/methods/method_form.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../domain/tasting/tasting.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/bean_rating.dart';
import '../../components/cup_card.dart';
import '../../components/method_form/variable_display.dart';
import '../../components/tasting/compare_panel.dart';
import '../../components/tasting/flavour_chip.dart';
import '../journal_screen.dart';
import '../log/log_cup_sheet.dart';
import '../../../data/repositories/beans_repository.dart';

Future<void> openCupDetail(BuildContext context, String cupId) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => CupDetailScreen(cupId: cupId)));

/// Everything about one cup, with edit, log again, exclude and delete.
class CupDetailScreen extends StatefulWidget {
  const CupDetailScreen({super.key, required this.cupId});

  final String cupId;

  @override
  State<CupDetailScreen> createState() => _CupDetailScreenState();
}

class _CupDetailScreenState extends State<CupDetailScreen> {
  late final _entry = getIt<CupsRepository>().watchEntry(widget.cupId);
  List<GearItem> _gear = const [];
  Set<String> _roasterNotes = const {};
  bool _seen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadGear());
  }

  Future<void> _loadGear() async {
    final gear = await getIt<GearRepository>().all();
    if (mounted) setState(() => _gear = gear);
  }

  Future<void> _loadNotes(Bean? bean) async {
    if (bean == null) return;
    final notes = await getIt<BeansRepository>().roasterNotes(bean.id);
    if (mounted) setState(() => _roasterNotes = notes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<JournalEntry?>(
      stream: _entry,
      builder: (context, snap) {
        final e = snap.data;
        if (e == null) {
          // Deleted: leave the detail.
          if (_seen && snap.connectionState == ConnectionState.active) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => Navigator.of(context).maybePop(),
            );
          }
          return const Scaffold();
        }
        if (!_seen) {
          _seen = true;
          unawaited(_loadNotes(e.bean));
        }
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    unawaited(showLogCup(context, from: e.cup, edit: true)),
              ),
              PopupMenuButton<String>(
                key: const ValueKey('cup-menu'),
                onSelected: (action) => unawaited(_act(context, e, action)),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'again', child: Text(l10n.logSameAgain)),
                  // A plain item: CheckedPopupMenuItem reserves room for its
                  // check mark, which indented this label against the others.
                  PopupMenuItem(
                    value: 'exclude',
                    child: Text(
                      e.cup.excluded ? l10n.includeCup : l10n.excludeCup,
                    ),
                  ),
                  PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                ],
              ),
            ],
          ),
          body: _Body(entry: e, gear: _gear, roasterNotes: _roasterNotes),
        );
      },
    );
  }

  Future<void> _act(BuildContext context, JournalEntry e, String action) async {
    switch (action) {
      case 'again':
        await logAgain(context, e);
      case 'exclude':
        await getIt<CupsRepository>().setExcluded(
          e.cup.id,
          excluded: !e.cup.excluded,
        );
      case 'delete':
        await confirmDeleteCup(context, e.cup.id);
    }
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.entry,
    required this.gear,
    required this.roasterNotes,
  });

  final JournalEntry entry;
  final List<GearItem> gear;
  final Set<String> roasterNotes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final catalog = getIt<SeedCatalog>();
    final cup = entry.cup;
    final tasting = Tasting.fromCup(cup, flavours: entry.flavours);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final form = entry.method == null
        ? null
        : MethodForm.fromDefinition(
            entry.method!,
            catalog: catalog,
            gear: gear,
          );
    // The recipe holds targets; cups logged before targets existed only
    // know what happened, which goes under the result.
    final hasTarget = {
      'yield': cup.targetOutG != null,
      'time': cup.targetTimeS != null,
    };
    final variables = form?.variables ?? const <VariableDef>[];
    final values = form == null
        ? const <String, Object?>{}
        : {
            for (final MapEntry(:key, :value) in valuesFromCup(
              cup,
              variables,
            ).entries)
              if (variables
                  .where((v) => v.key == key && isResult(v))
                  .every((v) => hasTarget[v.role] ?? false))
                key: value,
          };
    final actuals = form == null
        ? const <String, Object?>{}
        : actualsFromCup(cup, variables);
    final rows = <(String, String)>[
      if (form != null)
        for (final v in form.visible(values))
          if (v.type != VarType.phaseList || values[v.key] != null)
            if (displayVariable(context, form, v, values) case final text?)
              (
                !isResult(v)
                    ? v.label.of(locale)
                    : (v.role == 'yield' ? l10n.targetYield : l10n.targetTime),
                text,
              ),
    ];
    final results = [
      for (final v in variables)
        if (isResult(v) && actuals[v.key] != null) v,
    ];
    final dose = (values[byRole(variables, 'dose')?.key] as num?)?.toDouble();
    final resultRows = <(String, String)>[
      if (form != null)
        for (final v in results) ...[
          (
            v.role == 'yield' ? l10n.actualYield : l10n.actualTime,
            displayVariable(context, form, v, actuals) ?? '—',
          ),
          if (v.role == 'yield' && dose != null && dose > 0)
            (
              l10n.actualRatio,
              '1:${((actuals[v.key]! as num) / dose).toStringAsFixed(1)}',
            ),
        ],
    ];
    final lines = results.isEmpty || entry.method == null
        ? const <(String, bool)>[]
        : resultLines(
            l10n,
            results: results,
            targets: values,
            actuals: actuals,
            doseG: dose,
            family: entry.method!.kind == MethodKind.espresso
                ? BrewFamily.espresso
                : BrewFamily.filter,
          );

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: DialSpace.xl, bottom: DialSpace.s),
      child: Text(title, style: theme.textTheme.titleLarge),
    );
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: DialSpace.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: muted)),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );

    return ListView(
      padding: pagePadding(context),
      children: [
        Text(entryTitle(context, entry), style: theme.textTheme.headlineMedium),
        const SizedBox(height: DialSpace.xs),
        Text(entrySubtitle(context, entry), style: muted),
        Text(entryDate(context, cup.brewedAt), style: muted),
        if (cup.excluded) ...[
          const SizedBox(height: DialSpace.s),
          Text(l10n.excludedBadge, style: muted),
        ],
        section(l10n.cupTasting),
        if (tasting.grade != null)
          BeanRating(value: tasting.grade!, size: 24)
        else
          Text(l10n.notRated, style: muted),
        if (tasting.flags.isNotEmpty) ...[
          const SizedBox(height: DialSpace.s),
          Wrap(
            spacing: DialSpace.s,
            runSpacing: DialSpace.xs,
            children: [
              for (final f in catalog.quickFlags)
                if (tasting.flags.any((x) => x.code == f.code))
                  Chip(label: Text(f.label.of(locale))),
            ],
          ),
        ],
        if (tasting.flavours.isNotEmpty) ...[
          const SizedBox(height: DialSpace.s),
          Wrap(
            spacing: DialSpace.s,
            runSpacing: DialSpace.xs,
            children: [
              for (final code in tasting.flavours)
                Chip(
                  avatar: CircleAvatar(
                    radius: 6,
                    backgroundColor: flavourColour(
                      context,
                      catalog.flavours,
                      code,
                    ),
                  ),
                  label: Text(
                    catalog.flavours.pathOf(code)?.leaf.label.of(locale) ??
                        code,
                  ),
                ),
            ],
          ),
        ],
        if (roasterNotes.isNotEmpty) ...[
          const SizedBox(height: DialSpace.m),
          ComparePanel(
            taxonomy: catalog.flavours,
            roasterNotes: roasterNotes,
            mine: tasting.flavours,
          ),
        ],
        if (tasting.attributes.isNotEmpty) const SizedBox(height: DialSpace.m),
        for (final a in catalog.attributes)
          if (tasting.attributes[a.column] case final v?)
            row(a.label.of(locale), v.toStringAsFixed(1)),
        if (tasting.notes != null) ...[
          const SizedBox(height: DialSpace.l),
          Text(tasting.notes!, style: theme.textTheme.bodyLarge),
        ],
        if (rows.isNotEmpty) ...[
          section(l10n.cupRecipe),
          for (final (label, value) in rows) row(label, value),
        ],
        if (resultRows.isNotEmpty) ...[
          section(l10n.cupResult),
          for (final (label, value) in resultRows) row(label, value),
          // "On target" only says something when there was a target.
          for (final (text, off) in lines)
            if (off || hasTarget.values.any((t) => t))
              Padding(
                padding: const EdgeInsets.only(top: DialSpace.s),
                child: Text(
                  text,
                  key: ValueKey(off ? 'detail-result-off' : 'detail-result-on'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: off ? theme.colorScheme.tertiary : null,
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
