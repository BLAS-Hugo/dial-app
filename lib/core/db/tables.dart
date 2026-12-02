import 'package:drift/drift.dart';

import 'enums.dart';
import 'ids.dart';

/// Shared by every synced table: UUID v7 id, timestamps, soft delete and a
/// future owner. Rows are never hard-deleted; set [deletedAt] instead.
mixin Syncable on Table {
  TextColumn get id => text().clientDefault(newId)();

  /// Null until accounts exist (phase D).
  TextColumn get ownerId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('Roaster')
class Roasters extends Table with Syncable {
  TextColumn get name => text().withLength(min: 1)();

  /// ISO 3166-1 alpha-2, from `countries.json`.
  TextColumn get country => text().nullable()();
  TextColumn get city => text().nullable()();
}

@DataClassName('Bean')
@TableIndex(name: 'beans_roaster', columns: {#roasterId})
class Beans extends Table with Syncable {
  TextColumn get roasterId => text().references(Roasters, #id)();
  TextColumn get name => text().withLength(min: 1)();

  /// Learned picklists: free text the first time, suggested afterwards.
  TextColumn get region => text().nullable()();
  TextColumn get farm => text().nullable()();

  /// Process code from `processing_and_roast.json`, e.g. `anaerobic_natural`.
  TextColumn get process => text().nullable()();
  TextColumn get roastIntent =>
      text().map(const CodeConverter(RoastIntent.values)).nullable()();

  /// 1 (very light) to 6 (dark), see `processing_and_roast.json`.
  IntColumn get roastStep => integer().nullable()();
  IntColumn get agtron => integer().nullable()();
  BoolColumn get decaf => boolean().withDefault(const Constant(false))();
  TextColumn get decafMethod => text().nullable()();

  /// A regular you rebuy; offers "rebuy" when its last bag runs out.
  BoolColumn get staple => boolean().withDefault(const Constant(false))();
  IntColumn get lowStockDoses => integer().withDefault(const Constant(2))();

  /// Altitude, producer, harvest and other optional details.
  TextColumn get extraJson => text().nullable()();
}

/// Origin countries of a bean (several for blends), by ISO code.
class BeanCountries extends Table {
  TextColumn get beanId =>
      text().references(Beans, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text()();

  @override
  Set<Column<Object>> get primaryKey => {beanId, code};
}

/// Varieties of a bean, by code from `varieties.json`.
class BeanVarieties extends Table {
  TextColumn get beanId =>
      text().references(Beans, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text()();

  @override
  Set<Column<Object>> get primaryKey => {beanId, code};
}

/// Flavour notes printed by the roaster, by code from `flavours.json`.
class BeanRoasterNotes extends Table {
  TextColumn get beanId =>
      text().references(Beans, #id, onDelete: KeyAction.cascade)();
  TextColumn get flavour => text()();

  @override
  Set<Column<Object>> get primaryKey => {beanId, flavour};
}

@DataClassName('Bag')
@TableIndex(name: 'bags_bean', columns: {#beanId})
class Bags extends Table with Syncable {
  TextColumn get beanId => text().references(Beans, #id)();

  /// Set when a bag is split (e.g. half frozen).
  TextColumn get parentBagId => text().nullable().references(Bags, #id)();
  DateTimeColumn get roastDate => dateTime()();
  IntColumn get initialWeightG =>
      // ignore: recursive_getters, drift reads the column reference here.
      integer().check(initialWeightG.isBiggerThanValue(0))();
  TextColumn get status => text()
      .map(const CodeConverter(BagStatus.values))
      .withDefault(const Constant('sealed'))();
  DateTimeColumn get openedAt => dateTime().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

@DataClassName('FreezePeriod')
@TableIndex(name: 'freeze_periods_bag', columns: {#bagId})
class FreezePeriods extends Table with Syncable {
  TextColumn get bagId => text().references(Bags, #id)();
  DateTimeColumn get frozenAt => dateTime()();
  DateTimeColumn get thawedAt => dateTime().nullable()();
}

/// The stock ledger. Remaining stock is never stored: it is the sum of the
/// live movements of a bag (+250 initial, -15 cup, +3 correction).
@DataClassName('StockMovement')
@TableIndex(name: 'stock_movements_bag', columns: {#bagId})
@TableIndex(name: 'stock_movements_cup', columns: {#cupId})
class StockMovements extends Table with Syncable {
  TextColumn get bagId => text().references(Bags, #id)();
  RealColumn get deltaG => real()();
  TextColumn get reason =>
      text().map(const CodeConverter(StockReason.values))();
  TextColumn get cupId => text().nullable().references(Cups, #id)();
}

@DataClassName('GearItem')
class Gear extends Table with Syncable {
  TextColumn get type => text().map(const CodeConverter(GearType.values))();
  TextColumn get name => text().withLength(min: 1)();

  /// Preset code from `gear.json` when added from a preset.
  TextColumn get presetCode => text().nullable()();

  /// `tempControl: none|levels|precise`, `levels`, `builtInGrinder`...
  TextColumn get capabilitiesJson => text().withDefault(const Constant('{}'))();

  /// Grinder only.
  IntColumn get clicksPerRotation => integer().nullable()();
  IntColumn get maxSetting => integer().nullable()();
}

@DataClassName('MethodDefinition')
class MethodDefinitions extends Table with Syncable {
  /// Seed code (`v60`, `switch`...) for built-ins, null for custom methods.
  TextColumn get code => text().nullable().unique()();
  TextColumn get kind => text().map(const CodeConverter(MethodKind.values))();
  TextColumn get customName => text().nullable()();

  /// `List<VariableDef>` as JSON, same format as `methods.json`.
  TextColumn get variablesJson => text()();
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();

  /// Seed version the built-in was last upserted from.
  IntColumn get version => integer().withDefault(const Constant(1))();
}

@DataClassName('Recipe')
@TableIndex(name: 'recipes_method', columns: {#methodId})
class Recipes extends Table with Syncable {
  /// Seed code for templates, null for your own recipes.
  TextColumn get code => text().nullable().unique()();
  TextColumn get methodId => text().references(MethodDefinitions, #id)();
  TextColumn get name => text().withLength(min: 1)();

  /// 16.7 means 1:16.7.
  RealColumn get ratio => real()();

  /// Fixed dose, mostly for espresso recipes; filter recipes scale.
  RealColumn get doseG => real().nullable()();

  /// Target total brew time (filter) or shot time window (espresso).
  /// Filter templates give one time, so min equals max.
  IntColumn get targetTimeMinS => integer().nullable()();
  IntColumn get targetTimeMaxS => integer().nullable()();

  /// `none`, `swirl`, `stir`... from the `agitation` variable options.
  TextColumn get agitation => text().nullable()();

  /// Relative phases, same format as `recipes.json`.
  TextColumn get phasesJson => text().withDefault(const Constant('[]'))();
}

@DataClassName('Venue')
class Venues extends Table with Syncable {
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get city => text().nullable()();
}

@DataClassName('Cup')
@TableIndex(name: 'cups_bag_brewed', columns: {#bagId, #brewedAt})
@TableIndex(name: 'cups_brewed', columns: {#brewedAt})
class Cups extends Table with Syncable {
  TextColumn get kind => text().map(const CodeConverter(CupKind.values))();

  /// Home cups.
  TextColumn get bagId => text().nullable().references(Bags, #id)();

  /// Café cups, when the bean is known.
  TextColumn get beanId => text().nullable().references(Beans, #id)();
  TextColumn get venueId => text().nullable().references(Venues, #id)();
  TextColumn get methodId =>
      text().nullable().references(MethodDefinitions, #id)();
  DateTimeColumn get brewedAt => dateTime()();
  TextColumn get startKind =>
      text().map(const CodeConverter(StartKind.values)).nullable()();
  TextColumn get startRefId => text().nullable()();

  // Core recipe, typed so stats and the engine can query it.
  RealColumn get doseG => real().nullable()();

  /// Filter: the water poured (the recipe). Espresso: the yield actually
  /// pulled; the recipe's is [targetOutG].
  RealColumn get waterOrYieldG => real().nullable()();

  /// Espresso: the yield the recipe asked for. Null on filter and on cups
  /// logged before targets existed (schema 2).
  RealColumn get targetOutG => real().nullable()();

  /// The time the recipe asked for; [totalTimeS] is what the brew did.
  IntColumn get targetTimeS => integer().nullable()();
  @ReferenceName('groundCups')
  TextColumn get grinderId => text().nullable().references(Gear, #id)();

  /// Total clicks for stepped grinders, or the machine's own setting.
  IntColumn get grindSetting => integer().nullable()();

  /// Precise kettles and machines only.
  RealColumn get tempC => real().nullable()();

  /// Level-based machines only.
  TextColumn get tempLevel => text().nullable()();

  /// The time the brew actually took.
  IntColumn get totalTimeS => integer().nullable()();
  @ReferenceName('paperCups')
  TextColumn get paperId => text().nullable().references(Gear, #id)();
  @ReferenceName('waterCups')
  TextColumn get waterId => text().nullable().references(Gear, #id)();

  /// Method-specific values, validated against the method definition.
  TextColumn get valuesJson => text().nullable()();

  // Milk drinks.
  TextColumn get drinkType => text().nullable()();
  TextColumn get milkType => text().nullable()();
  RealColumn get milkG => real().nullable()();

  // Tasting. Null means "not rated", never a default 3.
  RealColumn get grade => real().nullable()();
  RealColumn get sweetness => real().nullable()();
  RealColumn get acidity => real().nullable()();
  RealColumn get bitterness => real().nullable()();
  RealColumn get body => real().nullable()();
  RealColumn get clarity => real().nullable()();
  RealColumn get finish => real().nullable()();
  RealColumn get balance => real().nullable()();
  RealColumn get astringency => real().nullable()();

  /// [CupFlag] bitmask.
  IntColumn get flags => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();

  /// Left out of suggestions and stats (a botched cup, a guest's cup).
  BoolColumn get excluded => boolean().withDefault(const Constant(false))();
}

/// Flavours tasted in a cup, by code from `flavours.json`.
class CupFlavours extends Table {
  TextColumn get cupId =>
      text().references(Cups, #id, onDelete: KeyAction.cascade)();
  TextColumn get flavour => text()();

  @override
  Set<Column<Object>> get primaryKey => {cupId, flavour};
}

/// The feedback loop: what was suggested and whether it helped.
@DataClassName('Suggestion')
@TableIndex(name: 'suggestions_bag_method', columns: {#bagId, #methodId})
class Suggestions extends Table with Syncable {
  TextColumn get bagId => text().references(Bags, #id)();
  TextColumn get methodId => text().references(MethodDefinitions, #id)();
  TextColumn get ruleId => text()();

  /// e.g. `{"variable": "grindSetting", "delta": -4}`.
  TextColumn get payloadJson => text()();
  TextColumn get followedByCupId => text().nullable().references(Cups, #id)();
  TextColumn get outcome =>
      text().map(const CodeConverter(SuggestionOutcome.values)).nullable()();
}

/// Device preferences as key/value. Not synced: each phone keeps its own.
@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
