import 'dart:async';

import 'package:coffee_engine/coffee_engine.dart' show LastDoseOption;

import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/bags_repository.dart';
import '../../../data/repositories/beans_repository.dart';
import '../../../data/repositories/roasters_repository.dart';
import '../../../domain/bags/bag_stock.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/cups_repository.dart';
import '../../../data/services/last_dose_service.dart';
import '../../../domain/cups/start_points.dart';
import '../../components/bag_card.dart';
import '../../components/best_recipe_tile.dart';
import '../../components/last_doses_banner.dart';
import '../../components/inputs/quick_number_sheet.dart';
import '../../components/inputs/step_math.dart';
import '../log/log_cup_sheet.dart';
import 'add_bag_sheet.dart';
import 'bean_form_screen.dart';
import 'split_bag_sheet.dart';

Future<void> openBeanDetail(BuildContext context, String beanId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BeanDetailScreen(beanId: beanId)),
    );

/// A bag as the detail screen shows it.
class BagView {
  const BagView(
    this.bag,
    this.stock,
    this.daysOff, {
    this.frozenDays,
    this.cups = const [],
    this.lastDoses,
  });
  final Bag bag;
  final BagStock stock;

  /// Effective age: days off roast minus freezer time.
  final int daysOff;

  /// Whole days in the freezer, or null if never frozen.
  final int? frozenDays;

  /// How to finish it, when fewer than 3 doses are left.
  final LastDosePlan? lastDoses;

  /// Live cups of the bag, for its best recipes.
  final List<Cup> cups;
}

/// Best recipe per method among [cups], in method order of first use.
List<(String methodId, BestRecipe best)> bestPerMethod(Iterable<Cup> cups) {
  final byMethod = <String, List<Cup>>{};
  for (final c in cups) {
    if (c.methodId case final m?) (byMethod[m] ??= []).add(c);
  }
  return [
    for (final e in byMethod.entries)
      if (bestRecipe(e.value) case final best?) (e.key, best),
  ];
}

/// Bean header, its bags with stock, add a bag, rebuy a staple.
class BeanDetailScreen extends StatelessWidget {
  const BeanDetailScreen({super.key, required this.beanId, this.now});

  final String beanId;

  /// Clock for tests.
  final DateTime? now;

  /// The theme's buttons are full width; this one sits in a row.
  static final _inline = FilledButton.styleFrom(
    minimumSize: const Size(0, kDialMinTarget),
  );

  Stream<List<BagView>> _bags(Bean bean) {
    final bags = getIt<BagsRepository>();
    return bags.watchWithStock(beanId).asyncMap((rows) async {
      final clock = now ?? DateTime.now();
      return [
        for (final (bag, remaining) in rows)
          if (await bags.freezePeriods(bag.id) case final freezes)
            BagView(
              bag,
              BagStock(
                initialG: bag.initialWeightG.toDouble(),
                remainingG: remaining,
                typicalDoseG: typicalDose(await bags.recentDoses(bag.id)),
                lowStockDoses: bean.lowStockDoses,
              ),
              daysOffRoast(bag.roastDate, clock, freezes: freezes),
              frozenDays: freezes.isEmpty
                  ? null
                  : frozenFor(freezes, clock).inDays,
              cups: await getIt<CupsRepository>().byBag(bag.id),
              lastDoses: await getIt<LastDoseService>().planFor(bag),
            ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return StreamBuilder<Bean?>(
      stream: getIt<BeansRepository>().watchById(beanId),
      builder: (context, beanSnap) {
        final bean = beanSnap.data;
        if (bean == null) {
          // Deleted from the edit form: leave the detail too.
          if (beanSnap.connectionState == ConnectionState.active) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => Navigator.of(context).maybePop(),
            );
          }
          return const Scaffold();
        }
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => openBeanForm(context, beanId: beanId),
              ),
            ],
          ),
          body: StreamBuilder<List<BagView>>(
            stream: _bags(bean),
            builder: (context, snap) {
              final bags = snap.data ?? const <BagView>[];
              final active = bags.where(
                (b) => b.bag.status != BagStatus.finished,
              );
              return ListView(
                padding: pagePadding(context),
                children: [
                  Text(bean.name, style: theme.textTheme.headlineMedium),
                  FutureBuilder<Roaster?>(
                    future: getIt<RoastersRepository>().byId(bean.roasterId),
                    builder: (context, r) => Text(
                      r.data?.name ?? '',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: DialSpace.xl),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.bags,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      if (bean.staple && active.isEmpty && bags.isNotEmpty)
                        FilledButton.icon(
                          style: _inline,
                          icon: const Icon(Icons.repeat),
                          label: Text(l10n.rebuy),
                          onPressed: () => showAddBag(
                            context,
                            beanId: beanId,
                            initialWeightG: bags.first.bag.initialWeightG,
                          ),
                        )
                      else
                        FilledButton.tonalIcon(
                          style: _inline,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addBagTitle),
                          onPressed: () => showAddBag(context, beanId: beanId),
                        ),
                    ],
                  ),
                  const SizedBox(height: DialSpace.m),
                  if (bags.isEmpty)
                    Text(
                      l10n.noBagsYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (bestPerMethod([for (final v in bags) ...v.cups])
                      case final bests when bests.isNotEmpty) ...[
                    Text(l10n.bestRecipe, style: theme.textTheme.titleLarge),
                    const SizedBox(height: DialSpace.s),
                    for (final (methodId, best) in bests)
                      _Best(
                        key: ValueKey('best-bean-$methodId'),
                        methodId: methodId,
                        best: best,
                      ),
                    const SizedBox(height: DialSpace.l),
                  ],
                  for (final v in bags) ...[
                    BagCard(
                      key: ValueKey('bag-${v.bag.id}'),
                      roastDate: v.bag.roastDate,
                      daysOff: v.daysOff,
                      frozenDays: v.frozenDays,
                      splitOff: v.bag.parentBagId != null,
                      state: cardState(v.bag.status, v.stock),
                      stock: v.stock,
                      actions: _actions(context, v),
                      footer: v.lastDoses == null
                          ? null
                          : LastDosesBanner(
                              method: methodLabel(
                                v.lastDoses!.method,
                                Localizations.localeOf(context),
                              ),
                              espresso:
                                  v.lastDoses!.method.kind ==
                                  MethodKind.espresso,
                              options: v.lastDoses!.options,
                              onPick: (o) =>
                                  unawaited(_brewLastDose(context, v, o)),
                            ),
                    ),
                    for (final (methodId, best) in bestPerMethod(v.cups))
                      Padding(
                        padding: const EdgeInsets.only(bottom: DialSpace.m),
                        child: _Best(
                          key: ValueKey('best-bag-${v.bag.id}-$methodId'),
                          methodId: methodId,
                          best: best,
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<PopupMenuEntry<VoidCallback>> _actions(BuildContext context, BagView v) {
    final l10n = AppLocalizations.of(context);
    final bags = getIt<BagsRepository>();
    final id = v.bag.id;
    PopupMenuItem<VoidCallback> item(String label, VoidCallback run) =>
        PopupMenuItem(value: run, child: Text(label));
    return switch (v.bag.status) {
      BagStatus.finished => const [],
      BagStatus.frozen => [item(l10n.thawBag, () => bags.thaw(id))],
      BagStatus.sealed || BagStatus.open => [
        if (v.bag.status == BagStatus.sealed)
          item(l10n.openBag, () => bags.openIfSealed(id)),
        item(l10n.weighBag, () => unawaited(_weigh(context, v))),
        item(l10n.freezeBag, () => bags.freeze(id)),
        if (v.stock.remainingG >= 2)
          item(
            l10n.splitBag,
            () => unawaited(showSplitBag(context, bagId: id, stock: v.stock)),
          ),
        item(l10n.finishBag, () => bags.finish(id)),
      ],
    };
  }

  Future<void> _brewLastDose(
    BuildContext context,
    BagView v,
    LastDoseOption o,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final cup = await showLogCup(
      context,
      lastDose: (
        bagId: v.bag.id,
        methodId: v.lastDoses!.method.id,
        doseG: o.doseG,
        outG: o.waterG,
      ),
    );
    if (cup != null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
    }
  }

  Future<void> _weigh(BuildContext context, BagView v) async {
    final l10n = AppLocalizations.of(context);
    final weighed = await showQuickNumberSheet(
      context,
      value: v.stock.remainingG < 0 ? 0 : v.stock.remainingG,
      spec: QuickNumberSpec(
        label: l10n.weighBag,
        unit: 'g',
        range: StepRange(min: 0, max: v.stock.initialG * 2, step: 0.1),
        steps: const [0.1, 1],
        helper: (_) => l10n.weighBagHint,
      ),
    );
    if (weighed != null) {
      await getIt<BagsRepository>().correctTo(v.bag.id, weighed);
    }
  }
}

/// A best recipe with its method and grinder looked up.
class _Best extends StatelessWidget {
  const _Best({super.key, required this.methodId, required this.best});

  final String methodId;
  final BestRecipe best;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return FutureBuilder<(MethodDefinition?, GearItem?)>(
      future: () async {
        final m = await getIt<MethodsRepository>().byId(methodId);
        final g = best.cup.grinderId == null
            ? null
            : await getIt<GearRepository>().byId(best.cup.grinderId!);
        return (m, g);
      }(),
      builder: (context, snap) {
        final (method, grinder) = snap.data ?? (null, null);
        if (method == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: DialSpace.s),
          child: BestRecipeTile(
            best: best,
            method: methodLabel(method, locale),
            grinder: grinder,
            onBrew: () async {
              final messenger = ScaffoldMessenger.of(context);
              final l10n = AppLocalizations.of(context);
              final cup = await showLogCup(
                context,
                from: best.cup,
                startAs: StartKind.best,
              );
              if (cup != null) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.cupLogged)));
              }
            },
          ),
        );
      },
    );
  }
}
