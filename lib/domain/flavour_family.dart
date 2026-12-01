/// Top-level flavour families used by the flavour picker and wheel.
///
/// [id] values are the stable keys used in seed data and the database.
/// Colours live in the theme (see `DialTokens.flavour`), never in data.
enum FlavourFamily {
  fruity('fruity'),
  floral('floral'),
  sweet('sweet'),
  nuttyCocoa('nutty_cocoa'),
  spice('spice'),
  roasted('roasted'),
  greenVegetal('green_vegetal'),
  sourFermented('sour_fermented'),
  other('other');

  const FlavourFamily(this.id);

  final String id;

  static FlavourFamily fromId(String id) =>
      values.firstWhere((f) => f.id == id, orElse: () => other);
}
