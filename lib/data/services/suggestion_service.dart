import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';
import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../../domain/bags/bag_stock.dart';
import '../../domain/catalog/seed_catalog.dart';
import '../../domain/gear/gear_capabilities.dart' as caps;
import '../repositories/bags_repository.dart';
import '../repositories/catalog_repositories.dart';
import '../repositories/cups_repository.dart';

/// Feeds the engine from the database and records the option you pick.
class SuggestionService {
  SuggestionService({
    required this.engine,
    required this.catalog,
    required this.cups,
    required this.bags,
    required this.gear,
    required this.methods,
    required this.suggestions,
    this.includeMilk = _never,
  });

  static bool _never() => false;

  final CoffeeEngine engine;
  final SeedCatalog catalog;
  final CupsRepository cups;
  final BagsRepository bags;
  final GearRepository gear;
  final MethodsRepository methods;
  final SuggestionsRepository suggestions;

  /// Whether the engine reads milk drinks without flags (a setting).
  final bool Function() includeMilk;

  /// Options for the cup after [cup]: its bag on its method, read up to
  /// and including [cup]. Empty for café cups and cups without a bag.
  /// [changedVariables] is how many recipe variables the cup changed from
  /// its start point.
  Future<List<EngineOption>> forCup(Cup cup, {int changedVariables = 0}) async {
    final input = await inputFor(cup, changedVariables: changedVariables);
    return input == null ? const [] : engine.suggest(input);
  }

  /// The engine's view of [cup]'s bag and method, or null when the engine
  /// has nothing to read.
  Future<EngineInput?> inputFor(Cup cup, {int changedVariables = 0}) async {
    final bagId = cup.bagId;
    final methodId = cup.methodId;
    if (cup.kind != CupKind.home || bagId == null || methodId == null) {
      return null;
    }
    final method = await methods.byId(methodId);
    final bag = await bags.byId(bagId);
    if (method == null || bag == null || method.kind == MethodKind.cafe) {
      return null;
    }
    final family = method.kind == MethodKind.espresso
        ? BrewFamily.espresso
        : BrewFamily.filter;
    final rows = await cups.forBagAndMethod(
      bagId: bagId,
      methodId: methodId,
      until: cup.brewedAt,
    );
    final allGear = await gear.all();
    return EngineInput(
      family: family,
      cups: [for (final c in rows) engineCup(c)],
      gear: engineGear(cup, allGear, family),
      effectiveAgeDays: daysOffRoast(
        bag.roastDate,
        cup.brewedAt,
        freezes: await bags.freezePeriods(bagId),
      ),
      changedVariables: changedVariables,
      includeMilk: includeMilk(),
      hitRates: {
        for (final MapEntry(:key, :value)
            in (await suggestions.hitRates()).entries)
          key: HitRate(followed: value.followed, better: value.better),
      },
    );
  }

  EngineCup engineCup(Cup c) {
    final extra = c.valuesJson == null
        ? const <String, dynamic>{}
        : jsonDecode(c.valuesJson!) as Map<String, dynamic>;
    return EngineCup(
      id: c.id,
      brewedAt: c.brewedAt,
      grade: c.grade,
      flags: {
        for (final f in CupFlag.decode(c.flags)) ?TasteFlag.parse(f.code),
      },
      attributes: {
        'sweetness': ?c.sweetness,
        'acidity': ?c.acidity,
        'bitterness': ?c.bitterness,
        'body': ?c.body,
        'clarity': ?c.clarity,
        'finish': ?c.finish,
        'balance': ?c.balance,
        'astringency': ?c.astringency,
      },
      milk: _hasMilk(c.drinkType),
      excluded: c.excluded,
      brew: Brew(
        grindSetting: c.grindSetting,
        doseG: c.doseG,
        outG: c.waterOrYieldG,
        tempC: c.tempC,
        tempLevel: c.tempLevel,
        agitation: extra['agitation'] as String?,
        timeS: c.totalTimeS,
        targetOutG: c.targetOutG,
        targetTimeS: c.targetTimeS,
      ),
    );
  }

  bool _hasMilk(String? drinkType) {
    for (final d in catalog.drinkTypes) {
      if (d.code == drinkType) return d.milk;
    }
    return false;
  }

  /// The grinder of [cup] and the heat source of its method: the kettle
  /// for filter, the machine for espresso.
  EngineGear engineGear(Cup cup, List<GearItem> all, BrewFamily family) {
    GearItem? byId(String? id) {
      for (final g in all) {
        if (g.id == id) return g;
      }
      return null;
    }

    GearItem? first(GearType t) {
      for (final g in all) {
        if (g.type == t) return g;
      }
      return null;
    }

    final grinder = byId(cup.grinderId);
    final heat = family == BrewFamily.espresso
        ? (grinder?.type == GearType.espressoMachine
              ? grinder
              : first(GearType.espressoMachine))
        : first(GearType.kettle);
    final heatCaps = heat == null
        ? null
        : caps.GearCapabilities.decode(heat.capabilitiesJson);

    int? step;
    int? min;
    int? max;
    if (grinder != null) {
      final g = caps.GearCapabilities.decode(grinder.capabilitiesJson);
      if (g.builtInGrinder case final b?) {
        step = b.suggestionStep;
        min = b.min;
        max = b.max;
      } else if (grinder.type == GearType.grinder) {
        final steps = g.extra['suggestionStep'];
        final fromPreset = steps is Map ? steps[family.name] : null;
        step = fromPreset is int
            ? fromPreset
            : (family == BrewFamily.espresso ? 2 : 4);
        min = 0;
        max = grinder.maxSetting ?? (grinder.clicksPerRotation ?? 100) * 10;
      }
    }

    return EngineGear(
      grindStep: step,
      grindMin: min,
      grindMax: max,
      tempControl: switch (heatCaps?.tempControl) {
        caps.TempControl.levels => TempControl.levels,
        caps.TempControl.precise => TempControl.precise,
        _ => TempControl.none,
      },
      tempLevels: [for (final l in heatCaps?.tempLevels ?? const []) l.code],
    );
  }

  /// Records [option] as the start of the next cup of [cup]'s bag and
  /// method. Picking again replaces the earlier pick for that cup.
  Future<Suggestion> choose(Cup cup, EngineOption option) async {
    final previous = await suggestions.byBagAndMethod(
      cup.bagId!,
      cup.methodId!,
    );
    for (final s in previous) {
      final payload = jsonDecode(s.payloadJson) as Map<String, dynamic>;
      if (payload['afterCupId'] == cup.id && s.followedByCupId == null) {
        await suggestions.softDelete(s.id);
      }
    }
    return suggestions.insert(
      SuggestionsCompanion.insert(
        bagId: cup.bagId!,
        methodId: cup.methodId!,
        ruleId: option.ruleId,
        payloadJson: jsonEncode({...option.toJson(), 'afterCupId': cup.id}),
        createdAt: Value(DateTime.now()),
      ),
    );
  }
}
