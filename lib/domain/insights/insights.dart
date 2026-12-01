import '../../core/db/app_database.dart';
import '../cups/start_points.dart';

/// One cup as the stats read it: the cup and what its bean says.
class InsightCup {
  const InsightCup(
    this.cup, {
    this.beanId,
    this.roasterId,
    this.process,
    this.roastStep,
    this.countries = const {},
    this.varieties = const {},
  });

  final Cup cup;
  final String? beanId;
  final String? roasterId;

  /// Process code.
  final String? process;

  /// 1 (very light) to 6 (dark).
  final int? roastStep;

  /// Country codes (a blend has several).
  final Set<String> countries;

  /// Variety codes.
  final Set<String> varieties;
}

/// Totals over every counted cup.
class InsightTotals {
  const InsightTotals({
    required this.cups,
    required this.homeCups,
    required this.cafeCups,
    required this.gramsBrewed,
    required this.beans,
    required this.roasters,
    required this.gradedCups,
    this.meanGrade,
  });

  final int cups;
  final int homeCups;
  final int cafeCups;

  /// Coffee used at home (sum of doses), in grams.
  final double gramsBrewed;

  /// Distinct beans and roasters with at least one cup.
  final int beans;
  final int roasters;

  /// Cups with a grade.
  final int gradedCups;

  /// Mean grade of the graded cups, or null without any.
  final double? meanGrade;
}

/// What a ranking groups by.
enum RankBy { roaster, process, variety, country, roastStep }

/// One line of a ranking: a key (roaster id, process code, country code,
/// variety code or roast step) with its graded cups.
class RankEntry {
  const RankEntry(this.key, {required this.cups, required this.meanGrade});

  final String key;
  final int cups;
  final double meanGrade;
}

/// The best recipe of a bean on a method, worth brewing again.
class RemakeRecipe {
  const RemakeRecipe({
    required this.beanId,
    required this.methodId,
    required this.best,
  });

  final String beanId;
  final String methodId;
  final BestRecipe best;
}

/// Cups and grams brewed in one calendar month.
class MonthStat {
  const MonthStat(this.month, {required this.cups, required this.grams});

  /// First day of the month.
  final DateTime month;
  final int cups;
  final double grams;
}

class Insights {
  const Insights({
    required this.totals,
    required this.rankings,
    required this.remakes,
    required this.months,
  });

  final InsightTotals totals;

  /// Best first; only keys with at least [minRankCups] graded cups.
  final Map<RankBy, List<RankEntry>> rankings;

  /// Best first.
  final List<RemakeRecipe> remakes;

  /// Oldest first, one entry per month, empty months included.
  final List<MonthStat> months;

  bool get isEmpty => totals.cups == 0;
}

/// Graded cups a group needs before it is ranked.
const minRankCups = 3;

/// Computes the Insights tab from [cups]. Deleted and left-out cups don't
/// count anywhere. Rankings and the mean read graded cups only; a blend
/// counts for each of its countries and varieties. [months] calendar
/// months up to [now] are listed.
Insights computeInsights(
  Iterable<InsightCup> cups, {
  required DateTime now,
  int months = 12,
  int maxRemakes = 5,
  int minCups = minRankCups,
}) {
  final counted = [
    for (final c in cups)
      if (c.cup.deletedAt == null && !c.cup.excluded) c,
  ];
  final graded = [
    for (final c in counted)
      if (c.cup.grade != null) c,
  ];
  double grams(Cup c) => c.kind == CupKind.home ? (c.doseG ?? 0) : 0;

  final totals = InsightTotals(
    cups: counted.length,
    homeCups: counted.where((c) => c.cup.kind == CupKind.home).length,
    cafeCups: counted.where((c) => c.cup.kind == CupKind.cafe).length,
    gramsBrewed: counted.fold(0, (sum, c) => sum + grams(c.cup)),
    beans: {for (final c in counted) ?c.beanId}.length,
    roasters: {for (final c in counted) ?c.roasterId}.length,
    gradedCups: graded.length,
    meanGrade: graded.isEmpty
        ? null
        : graded.fold<double>(0, (s, c) => s + c.cup.grade!) / graded.length,
  );

  Iterable<String> keysOf(InsightCup c, RankBy by) => switch (by) {
    RankBy.roaster => [?c.roasterId],
    RankBy.process => [?c.process],
    RankBy.variety => c.varieties,
    RankBy.country => c.countries,
    RankBy.roastStep => [if (c.roastStep case final s?) '$s'],
  };

  final rankings = <RankBy, List<RankEntry>>{};
  for (final by in RankBy.values) {
    final groups = <String, List<double>>{};
    for (final c in graded) {
      for (final k in keysOf(c, by)) {
        (groups[k] ??= []).add(c.cup.grade!);
      }
    }
    rankings[by] = [
      for (final MapEntry(:key, :value) in groups.entries)
        if (value.length >= minCups)
          RankEntry(
            key,
            cups: value.length,
            meanGrade: value.reduce((a, b) => a + b) / value.length,
          ),
    ]..sort(_byGrade);
  }

  final byBeanMethod = <(String, String), List<Cup>>{};
  for (final c in counted) {
    final bean = c.beanId;
    final method = c.cup.methodId;
    if (c.cup.kind != CupKind.home || bean == null || method == null) continue;
    (byBeanMethod[(bean, method)] ??= []).add(c.cup);
  }
  final remakes =
      [
        for (final MapEntry(key: (bean, method), :value)
            in byBeanMethod.entries)
          if (bestRecipe(value) case final best?)
            RemakeRecipe(beanId: bean, methodId: method, best: best),
      ]..sort((a, b) {
        final g = b.best.meanGrade.compareTo(a.best.meanGrade);
        return g != 0 ? g : b.best.cup.brewedAt.compareTo(a.best.cup.brewedAt);
      });

  final first = DateTime(now.year, now.month - (months - 1));
  final monthly = [
    for (var i = 0; i < months; i++) DateTime(first.year, first.month + i),
  ];
  final perMonth = {for (final m in monthly) m: (0, 0.0)};
  for (final c in counted) {
    final m = DateTime(c.cup.brewedAt.year, c.cup.brewedAt.month);
    if (perMonth[m] case (final n, final g)) {
      perMonth[m] = (n + 1, g + grams(c.cup));
    }
  }

  return Insights(
    totals: totals,
    rankings: rankings,
    remakes: remakes.take(maxRemakes).toList(),
    months: [
      for (final m in monthly)
        MonthStat(m, cups: perMonth[m]!.$1, grams: perMonth[m]!.$2),
    ],
  );
}

int _byGrade(RankEntry a, RankEntry b) {
  final g = b.meanGrade.compareTo(a.meanGrade);
  if (g != 0) return g;
  final n = b.cups.compareTo(a.cups);
  return n != 0 ? n : a.key.compareTo(b.key);
}
