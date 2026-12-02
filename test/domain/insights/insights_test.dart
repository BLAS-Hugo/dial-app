import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/insights/insights.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fixed journal, counted by hand in the comments.
void main() {
  var n = 0;
  InsightCup cup(
    String? bean, {
    CupKind kind = CupKind.home,
    String method = 'v60',
    double? dose,
    double? grade,
    int grind = 100,
    DateTime? at,
    bool excluded = false,
    bool deleted = false,
  }) {
    final when = at ?? DateTime(2026, 11, 10);
    final facts = switch (bean) {
      'kenya' => (
        roaster: 'A',
        process: 'washed',
        step: 2,
        countries: {'KE'},
        varieties: {'sl28'},
      ),
      'ethiopia' => (
        roaster: 'B',
        process: 'natural',
        step: 1,
        countries: {'ET'},
        varieties: <String>{},
      ),
      'blend' => (
        roaster: 'B',
        process: 'washed',
        step: 3,
        countries: {'ET', 'CO'},
        varieties: <String>{},
      ),
      _ => null,
    };
    return InsightCup(
      Cup(
        id: 'c${n++}',
        createdAt: when,
        updatedAt: when,
        deletedAt: deleted ? when : null,
        kind: kind,
        methodId: kind == CupKind.home ? method : null,
        brewedAt: when,
        doseG: dose,
        grinderId: kind == CupKind.home ? 'k6' : null,
        grindSetting: kind == CupKind.home ? grind : null,
        grade: grade,
        excluded: excluded,
        flags: 0,
      ),
      beanId: bean,
      roasterId: facts?.roaster,
      process: facts?.process,
      roastStep: facts?.step,
      countries: facts?.countries ?? const {},
      varieties: facts?.varieties ?? const {},
    );
  }

  final oct = DateTime(2026, 10, 3);
  final sep = DateTime(2026, 9, 20);
  final journal = [
    cup('kenya', dose: 15, grade: 4),
    cup('kenya', dose: 15, grade: 4.5),
    cup('kenya', dose: 15, grade: 5, grind: 96),
    cup('ethiopia', method: 'espresso', dose: 18, grade: 3, at: oct),
    cup('ethiopia', method: 'espresso', dose: 18, grade: 3.5, at: oct),
    // Left out: counts nowhere.
    cup('ethiopia', method: 'espresso', dose: 18, grade: 1, excluded: true),
    cup('blend', dose: 16, grade: 4, at: sep),
    cup(null, kind: CupKind.cafe, grade: 4.5),
    cup('blend', dose: 16),
    // Deleted: counts nowhere.
    cup('kenya', dose: 15, grade: 1, deleted: true),
  ];
  final insights = computeInsights(journal, now: DateTime(2026, 12, 1));

  test('totals', () {
    final t = insights.totals;
    expect(t.cups, 8);
    expect(t.homeCups, 7);
    expect(t.cafeCups, 1);
    // 3 × 15 + 2 × 18 + 2 × 16; café cups use none of your coffee.
    expect(t.gramsBrewed, 113);
    expect(t.beans, 3);
    expect(t.roasters, 2);
    expect(t.gradedCups, 7);
    expect(t.meanGrade, closeTo(28.5 / 7, 1e-9));
  });

  test('rankings need 3 graded cups, best first', () {
    List<(String, int, double)> rows(RankBy by) => [
      for (final e in insights.rankings[by]!) (e.key, e.cups, e.meanGrade),
    ];
    expect(rows(RankBy.roaster), [('A', 3, 4.5), ('B', 3, 3.5)]);
    // Natural has 2 graded cups only.
    expect(rows(RankBy.process), [('washed', 4, 4.375)]);
    // The blend counts for Ethiopia and Colombia; Colombia has 1 cup.
    expect(rows(RankBy.country), [('KE', 3, 4.5), ('ET', 3, 3.5)]);
    expect(rows(RankBy.variety), [('sl28', 3, 4.5)]);
    expect(rows(RankBy.roastStep), [('2', 3, 4.5)]);
  });

  test('recipes to brew again: best recipe per bean and method', () {
    expect(
      [
        for (final r in insights.remakes)
          (r.beanId, r.methodId, r.best.cups, r.best.meanGrade),
      ],
      [('kenya', 'v60', 2, 4.25), ('ethiopia', 'espresso', 2, 3.25)],
    );
  });

  test('12 calendar months, empty ones included', () {
    final m = insights.months;
    expect(m, hasLength(12));
    expect(m.first.month, DateTime(2026, 1));
    expect(m.last.month, DateTime(2026, 12));
    (int, double) at(int month) {
      final s = m.singleWhere((s) => s.month == DateTime(2026, month));
      return (s.cups, s.grams);
    }

    expect(at(11), (5, 61.0));
    expect(at(10), (2, 36.0));
    expect(at(9), (1, 16.0));
    expect(at(12), (0, 0.0));
  });

  test('months cross the year boundary', () {
    final i = computeInsights(
      [cup('kenya', dose: 15, at: DateTime(2025, 12, 31))],
      now: DateTime(2026, 2, 10),
      months: 3,
    );
    expect(
      [for (final s in i.months) (s.month, s.cups)],
      [(DateTime(2025, 12), 1), (DateTime(2026), 0), (DateTime(2026, 2), 0)],
    );
  });

  test('an empty journal', () {
    final i = computeInsights(const [], now: DateTime(2026, 12, 1));
    expect(i.isEmpty, isTrue);
    expect(i.totals.meanGrade, isNull);
    expect(i.rankings[RankBy.roaster], isEmpty);
    expect(i.remakes, isEmpty);
  });
}
