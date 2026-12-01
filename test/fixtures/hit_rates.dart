import 'dart:convert';

import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/data/repositories/catalog_repositories.dart';
import 'package:dial/data/repositories/cups_repository.dart';

/// Past outcomes of one kind of option, as if you had followed it
/// [better] + [worse] times on [bagId] with [methodId]. Each follow-up is
/// a café cup, so the engine never reads them as brews.
Future<void> seedOutcomes({
  required String bagId,
  required String methodId,
  required String ruleId,
  required String variable,
  required String towards,
  int better = 0,
  int worse = 0,
}) async {
  final cups = getIt<CupsRepository>();
  final suggestions = getIt<SuggestionsRepository>();
  for (var i = 0; i < better + worse; i++) {
    final cup = await cups.insert(
      CupsCompanion.insert(
        kind: CupKind.cafe,
        brewedAt: DateTime(2026, 1, 1, 8, i),
      ),
    );
    final s = await suggestions.insert(
      SuggestionsCompanion.insert(
        bagId: bagId,
        methodId: methodId,
        ruleId: ruleId,
        payloadJson: jsonEncode({'variable': variable, 'towards': towards}),
      ),
    );
    await suggestions.follow(
      s.id,
      cup.id,
      i < better ? SuggestionOutcome.better : SuggestionOutcome.worse,
    );
  }
}
