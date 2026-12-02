import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';

import '../../core/db/app_database.dart';
import '../../domain/bags/bag_stock.dart';
import '../../domain/cups/cup_values.dart';
import '../../domain/methods/variable_def.dart';
import '../repositories/bags_repository.dart';
import '../repositories/catalog_repositories.dart';
import '../repositories/cups_repository.dart';
import '../repositories/stock_repository.dart';

/// The last-dose options of a bag, on the method it was last brewed with.
class LastDosePlan {
  const LastDosePlan(this.method, this.remainingG, this.options);

  final MethodDefinition method;
  final double remainingG;
  final List<LastDoseOption> options;
}

/// Finds how to finish a bag with no leftover: the engine's split of the
/// remaining grams, with the ratio of the last cup and the method's dose
/// range.
class LastDoseService {
  LastDoseService(this.cups, this.methods, this.bags, this.stock);

  final CupsRepository cups;
  final MethodsRepository methods;
  final BagsRepository bags;
  final StockRepository stock;

  /// Null when the bag has 3 usual doses or more, isn't open, or was
  /// never brewed at home.
  Future<LastDosePlan?> planFor(Bag bag) async {
    if (bag.status != BagStatus.open) return null;
    final history = await cups.byBag(bag.id);
    final last = history
        .where((c) => c.kind == CupKind.home && c.methodId != null)
        .fold<Cup?>(
          null,
          (a, c) => a == null || c.brewedAt.isAfter(a.brewedAt) ? c : a,
        );
    if (last == null) return null;
    final method = await methods.byId(last.methodId!);
    if (method == null || method.kind == MethodKind.cafe) return null;
    final vars = parseVariables(jsonDecode(method.variablesJson) as List);
    final dose = byRole(vars, 'dose');
    final remaining = await stock.remainingG(bag.id);
    final usual = typicalDose(await bags.recentDoses(bag.id));
    final out = last.targetOutG ?? last.waterOrYieldG;
    final ratio = last.doseG != null && out != null ? out / last.doseG! : 16.0;
    final options = lastDoses(
      remainingG: remaining,
      usualDoseG: method.kind == MethodKind.espresso && last.doseG != null
          ? last.doseG!
          : usual,
      ratio: double.parse(ratio.toStringAsFixed(1)),
      family: method.kind == MethodKind.espresso
          ? BrewFamily.espresso
          : BrewFamily.filter,
      minDoseG: dose?.min ?? 5,
      maxDoseG: dose?.max ?? 40,
    );
    return options.isEmpty ? null : LastDosePlan(method, remaining, options);
  }
}
