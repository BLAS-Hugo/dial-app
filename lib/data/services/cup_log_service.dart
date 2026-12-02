import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../domain/cups/cup_values.dart';
import '../../domain/cups/start_points.dart';
import '../../domain/methods/variable_def.dart';
import '../../domain/tasting/tasting.dart';
import '../repositories/bags_repository.dart';
import '../repositories/catalog_repositories.dart';
import '../repositories/cups_repository.dart';
import '../repositories/stock_repository.dart';

/// What the log flow saves: the cup's context and its form values.
class CupDraft {
  const CupDraft({
    required this.kind,
    this.bagId,
    this.beanId,
    this.venueId,
    this.methodId,
    required this.brewedAt,
    this.startKind,
    this.startRefId,
    this.values = const {},
    this.actuals = const {},
    this.variables = const [],
    this.tasting = const Tasting(),
  });

  final CupKind kind;
  final String? bagId;
  final String? beanId;
  final String? venueId;
  final String? methodId;
  final DateTime brewedAt;
  final StartKind? startKind;
  final String? startRefId;

  /// The recipe, with targets for the result variables.
  final Map<String, Object?> values;

  /// What the brew did: actual yield and time, by variable key.
  final Map<String, Object?> actuals;
  final List<VariableDef> variables;
  final Tasting tasting;

  CupsCompanion toCompanion() =>
      _merge(
        cupRecipeColumns(values, variables, actuals: actuals),
        tasting.toCompanion(),
      ).copyWith(
        kind: Value(kind),
        bagId: Value(bagId),
        beanId: Value(beanId),
        venueId: Value(venueId),
        methodId: Value(methodId),
        brewedAt: Value(brewedAt),
        startKind: Value(startKind),
        startRefId: Value(startRefId),
      );
}

/// Recipe columns from [recipe], tasting columns from [taste].
CupsCompanion _merge(CupsCompanion recipe, CupsCompanion taste) =>
    recipe.copyWith(
      grade: taste.grade,
      sweetness: taste.sweetness,
      acidity: taste.acidity,
      bitterness: taste.bitterness,
      body: taste.body,
      clarity: taste.clarity,
      finish: taste.finish,
      balance: taste.balance,
      astringency: taste.astringency,
      flags: taste.flags,
      notes: taste.notes,
    );

/// Saves, edits and deletes cups and keeps the bag's stock in step:
/// a home cup with a bag deducts its dose, editing re-books it, deleting
/// puts it back. Café cups never touch stock. A cup that starts from a
/// suggestion marks it followed, with its outcome.
class CupLogService {
  CupLogService(this.db, this.cups, this.stock, this.bags, this.suggestions);

  final AppDatabase db;
  final CupsRepository cups;
  final StockRepository stock;
  final BagsRepository bags;
  final SuggestionsRepository suggestions;

  Future<Cup> log(CupDraft draft) => db.transaction(() async {
    final cup = await cups.insert(draft.toCompanion());
    await _book(cup);
    await _follow(cup);
    if (draft.tasting.flavours.isNotEmpty) {
      await cups.setFlavours(cup.id, draft.tasting.flavours);
    }
    return cup;
  });

  /// Rewrites the cup's recipe and context, and its stock movement.
  Future<Cup> edit(String cupId, CupDraft draft) => db.transaction(() async {
    await cups.update(cupId, draft.toCompanion());
    await stock.softDeleteForCup(cupId);
    await cups.setFlavours(cupId, draft.tasting.flavours);
    final cup = (await cups.byId(cupId))!;
    await _book(cup);
    await suggestions.unfollowCup(cupId);
    await _follow(cup);
    return cup;
  });

  /// Soft-deletes the cup; its dose goes back into the bag.
  Future<void> delete(String cupId) => db.transaction(() async {
    await cups.softDelete(cupId);
    await stock.softDeleteForCup(cupId);
    await suggestions.unfollowCup(cupId);
  });

  /// Links the suggestion [cup] started from, comparing its grade with the
  /// cup the suggestion followed.
  Future<void> _follow(Cup cup) async {
    final id = cup.startRefId;
    if (cup.startKind != StartKind.suggestion || id == null) return;
    final s = await suggestions.byId(id);
    if (s == null) return;
    final payload = jsonDecode(s.payloadJson) as Map<String, dynamic>;
    final before = payload['afterCupId'] is String
        ? await cups.byId(payload['afterCupId'] as String)
        : null;
    await suggestions.follow(id, cup.id, outcomeOf(before?.grade, cup.grade));
  }

  Future<void> _book(Cup cup) async {
    final bagId = cup.bagId;
    final dose = cup.doseG;
    if (cup.kind != CupKind.home || bagId == null) return;
    if (dose != null && dose > 0) {
      await stock.record(
        bagId: bagId,
        deltaG: -dose,
        reason: StockReason.cup,
        cupId: cup.id,
      );
    }
    await bags.openIfSealed(bagId, at: cup.brewedAt);
  }
}
