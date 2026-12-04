import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../core/format/duration.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/recipes/pour_guide.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/inputs/chips.dart';
import '../log/log_cup_sheet.dart';
import 'pour_guide_screen.dart';

Future<void> openRecipes(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RecipesScreen()));

/// Recipes of each method; tap one for its pour guide.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  List<MethodDefinition> _methods = const [];
  MethodDefinition? _method;
  List<Recipe> _recipes = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final methods = await getIt<MethodsRepository>().forLogging(
      seedOrder: [for (final m in getIt<SeedCatalog>().methods) m.code],
    );
    if (!mounted) return;
    setState(() => _methods = methods);
    if (methods.isNotEmpty) await _select(methods.first);
  }

  Future<void> _select(MethodDefinition m) async {
    final recipes = await getIt<RecipesRepository>().byMethod(m.id);
    final order = [for (final r in getIt<SeedCatalog>().recipes) r.code];
    int rank(Recipe r) {
      final i = r.code == null ? -1 : order.indexOf(r.code!);
      return i < 0 ? order.length : i;
    }

    if (!mounted) return;
    setState(() {
      _method = m;
      _recipes = sortedByRank(recipes, rank);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final method = _method;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recipesTitle)),
      body: ListView(
        padding: pagePadding(context),
        children: [
          Wrap(
            spacing: DialSpace.s,
            runSpacing: DialSpace.s,
            children: [
              for (final m in _methods)
                MethodChip(
                  key: ValueKey('recipes-method-${m.code ?? m.id}'),
                  label: methodLabel(m, locale),
                  icon: methodIcon(m),
                  selected: m.id == method?.id,
                  onSelected: () => unawaited(_select(m)),
                ),
            ],
          ),
          const SizedBox(height: DialSpace.l),
          if (method != null && _recipes.isEmpty)
            Text(
              l10n.recipesEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final r in _recipes)
            ListTile(
              key: ValueKey('recipe-${r.code ?? r.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(recipeLabel(r, locale)),
              subtitle: Text(_summary(l10n, r)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(openPourGuide(context, r, method!)),
            ),
        ],
      ),
    );
  }

  String _summary(AppLocalizations l10n, Recipe r) {
    final phases = parsePhases(r.phasesJson);
    final pours = phases.where((p) => p.pours).length;
    return [
      ?recipeSeed(r)?.source?.author,
      '1:${r.ratio.toStringAsFixed(1)}',
      if (r.doseG case final d?) '${d.toStringAsFixed(d % 1 == 0 ? 0 : 1)} g',
      if (pours > 0) l10n.pourCount(pours),
      if (r.targetTimeMinS case final min?)
        r.targetTimeMaxS == null || r.targetTimeMaxS == min
            ? formatSeconds(min)
            : '${formatSeconds(min)}–${formatSeconds(r.targetTimeMaxS!)}',
    ].join(' · ');
  }
}
