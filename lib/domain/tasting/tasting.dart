import 'package:drift/drift.dart' show Value;

import '../../core/db/app_database.dart';
import '../catalog/seed_catalog.dart';

/// The tasting part of a cup. Null scores mean "not rated", never 3.
class Tasting {
  const Tasting({
    this.grade,
    this.attributes = const {},
    this.flags = const {},
    this.flavours = const {},
    this.notes,
  });

  factory Tasting.fromCup(Cup cup, {Set<String> flavours = const {}}) =>
      Tasting(
        grade: cup.grade,
        attributes: {for (final c in attributeColumns) c: ?_read(cup, c)},
        flags: CupFlag.decode(cup.flags),
        flavours: flavours,
        notes: cup.notes,
      );

  /// Overall rating, 1 to 5 in 0.25 steps.
  final double? grade;

  /// Guided scores by column (`sweetness`...), 1 to 5 in 0.5 steps.
  final Map<String, double> attributes;
  final Set<CupFlag> flags;

  /// Flavour codes: a note, a group or a family.
  final Set<String> flavours;
  final String? notes;

  static const attributeColumns = [
    'sweetness',
    'acidity',
    'bitterness',
    'body',
    'clarity',
    'finish',
    'balance',
    'astringency',
  ];

  bool get isEmpty =>
      grade == null &&
      attributes.isEmpty &&
      flags.isEmpty &&
      flavours.isEmpty &&
      (notes == null || notes!.trim().isEmpty);

  Tasting copyWith({
    Value<double?>? grade,
    Map<String, double>? attributes,
    Set<CupFlag>? flags,
    Set<String>? flavours,
    Value<String?>? notes,
  }) => Tasting(
    grade: grade == null ? this.grade : grade.value,
    attributes: attributes ?? this.attributes,
    flags: flags ?? this.flags,
    flavours: flavours ?? this.flavours,
    notes: notes == null ? this.notes : notes.value,
  );

  /// Sets or clears one guided score.
  Tasting withAttribute(String column, double? value) => copyWith(
    attributes: value == null
        ? ({...attributes}..remove(column))
        : {...attributes, column: value},
  );

  Tasting toggleFlag(CupFlag flag) => copyWith(
    flags: flags.contains(flag) ? ({...flags}..remove(flag)) : {...flags, flag},
  );

  Tasting toggleFlavour(String code) => copyWith(
    flavours: flavours.contains(code)
        ? ({...flavours}..remove(code))
        : {...flavours, code},
  );

  /// Tasting columns of `cups`, every one written so an edit can clear.
  CupsCompanion toCompanion() {
    Value<double?> a(String c) => Value(attributes[c]);
    final text = notes?.trim();
    return CupsCompanion(
      grade: Value(grade),
      sweetness: a('sweetness'),
      acidity: a('acidity'),
      bitterness: a('bitterness'),
      body: a('body'),
      clarity: a('clarity'),
      finish: a('finish'),
      balance: a('balance'),
      astringency: a('astringency'),
      flags: Value(CupFlag.encode(flags)),
      notes: Value(text == null || text.isEmpty ? null : text),
    );
  }

  static double? _read(Cup cup, String column) => switch (column) {
    'sweetness' => cup.sweetness,
    'acidity' => cup.acidity,
    'bitterness' => cup.bitterness,
    'body' => cup.body,
    'clarity' => cup.clarity,
    'finish' => cup.finish,
    'balance' => cup.balance,
    'astringency' => cup.astringency,
    _ => null,
  };
}

/// Roaster notes against your flavours, for the compare panel. A roaster
/// note matches when you tasted it, or its group or family.
class FlavourComparison {
  const FlavourComparison({
    required this.matched,
    required this.missed,
    required this.extra,
  });

  final List<String> matched;
  final List<String> missed;
  final List<String> extra;
}

/// Compares [roaster] notes with the flavours you picked ([mine]).
FlavourComparison compareFlavours(
  FlavourTaxonomy taxonomy,
  Set<String> roaster,
  Set<String> mine,
) {
  Set<String> lineage(String code) {
    final p = taxonomy.pathOf(code);
    return {code, ?p?.group?.code, ?p?.family.code};
  }

  final matched = <String>[];
  final missed = <String>[];
  final covering = <String>{};
  for (final r in roaster) {
    final hits = lineage(r).intersection(mine);
    if (hits.isEmpty) {
      missed.add(r);
    } else {
      matched.add(r);
      covering.addAll(hits);
    }
  }
  return FlavourComparison(
    matched: matched,
    missed: missed,
    extra: [
      for (final m in mine)
        if (!covering.contains(m)) m,
    ],
  );
}
