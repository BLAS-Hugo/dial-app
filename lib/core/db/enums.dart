import 'package:drift/drift.dart';

/// An enum stored by its stable seed code (snake_case), not its Dart name,
/// so renaming a Dart identifier never breaks stored rows or seed files.
abstract interface class Coded {
  String get code;
}

/// Stores a [Coded] enum as its [Coded.code].
class CodeConverter<E extends Enum> extends TypeConverter<E, String> {
  const CodeConverter(this.values);

  final List<E> values;

  @override
  E fromSql(String fromDb) => values.firstWhere(
    (v) => (v as Coded).code == fromDb,
    orElse: () => throw ArgumentError.value(fromDb, 'code', 'Unknown $E'),
  );

  @override
  String toSql(E value) => (value as Coded).code;
}

/// What the roaster designed the bean for.
enum RoastIntent implements Coded {
  filter('filter'),
  omni('omni'),
  espresso('espresso');

  const RoastIntent(this.code);
  @override
  final String code;
}

enum BagStatus implements Coded {
  sealed('sealed'),
  open('open'),
  frozen('frozen'),
  finished('finished');

  const BagStatus(this.code);
  @override
  final String code;
}

/// Why a stock movement exists. Stock is always the sum of the ledger.
enum StockReason implements Coded {
  initial('initial'),
  cup('cup'),
  correction('correction'),
  split('split');

  const StockReason(this.code);
  @override
  final String code;
}

/// Matches `gearTypes` in `assets/seed/gear.json`.
enum GearType implements Coded {
  grinder('grinder'),
  brewer('brewer'),
  espressoMachine('espresso_machine'),
  kettle('kettle'),
  scale('scale'),
  filterPaper('filter_paper'),
  water('water');

  const GearType(this.code);
  @override
  final String code;
}

/// Matches `kind` in `assets/seed/methods.json`.
enum MethodKind implements Coded {
  pourOver('pour_over'),
  hybrid('hybrid'),
  espresso('espresso'),
  cafe('cafe'),
  custom('custom');

  const MethodKind(this.code);
  @override
  final String code;
}

enum CupKind implements Coded {
  home('home'),
  cafe('cafe');

  const CupKind(this.code);
  @override
  final String code;
}

/// Where the cup's recipe came from when logging started.
enum StartKind implements Coded {
  best('best'),
  recipe('recipe'),
  suggestion('suggestion'),
  last('last'),

  /// A new bag's start from the most similar past beans.
  similar('similar'),
  blank('blank');

  const StartKind(this.code);
  @override
  final String code;
}

/// How the cup after a followed suggestion compared to the one before.
enum SuggestionOutcome implements Coded {
  better('better'),
  same('same'),
  worse('worse');

  const SuggestionOutcome(this.code);
  @override
  final String code;
}

/// Quick tasting flags, stored as a bitmask in `cups.flags`.
/// The bit is the enum index: never reorder, only append.
enum CupFlag implements Coded {
  sour('sour'),
  bitter('bitter'),
  light('light'),
  heavy('heavy'),
  astringent('astringent'),
  flat('flat');

  const CupFlag(this.code);
  @override
  final String code;

  int get bit => 1 << index;

  static int encode(Iterable<CupFlag> flags) =>
      flags.fold(0, (mask, f) => mask | f.bit);

  static Set<CupFlag> decode(int mask) => {
    for (final f in values)
      if (mask & f.bit != 0) f,
  };
}
