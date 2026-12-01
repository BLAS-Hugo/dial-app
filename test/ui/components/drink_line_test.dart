import 'package:dial/core/db/app_database.dart';
import 'package:dial/core/di.dart';
import 'package:dial/domain/catalog/seed_catalog.dart';
import 'package:dial/ui/components/cup_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';

void main() {
  setUp(setupTestLocator);
  tearDown(() => getIt.reset());

  Cup cup({String? drink, String? milk, double? milkG}) {
    final at = DateTime(2026, 12, 1);
    return Cup(
      id: 'c',
      createdAt: at,
      updatedAt: at,
      kind: CupKind.home,
      brewedAt: at,
      excluded: false,
      flags: 0,
      drinkType: drink,
      milkType: milk,
      milkG: milkG,
    );
  }

  String? line(Cup c, [String lang = 'en']) =>
      drinkLine(c, getIt<SeedCatalog>(), Locale(lang));

  test('milk drinks show the milk and its amount', () {
    expect(
      line(cup(drink: 'flat_white', milk: 'oat', milkG: 150)),
      'Flat white, oat 150 g',
    );
    expect(line(cup(drink: 'latte', milkG: 220.5)), 'Latte, 220.5 g');
    expect(line(cup(drink: 'cappuccino')), 'Cappuccino');
  });

  test('plain espresso and filter cups show nothing', () {
    expect(line(cup(drink: 'espresso')), isNull);
    expect(line(cup()), isNull);
    expect(line(cup(drink: 'americano')), 'Americano');
  });
}
