import 'package:dial/core/db/app_database.dart';
import 'package:dial/domain/tasting/tasting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog/seed_files.dart';

Cup cupWith(CupsCompanion c) => Cup(
  id: 'c',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  kind: CupKind.home,
  brewedAt: DateTime(2026),
  grade: c.grade.value,
  sweetness: c.sweetness.value,
  acidity: c.acidity.value,
  bitterness: c.bitterness.value,
  body: c.body.value,
  clarity: c.clarity.value,
  finish: c.finish.value,
  balance: c.balance.value,
  astringency: c.astringency.value,
  flags: c.flags.value,
  notes: c.notes.value,
  excluded: false,
);

void main() {
  final catalog = seedCatalog();
  final t = catalog.flavours;

  group('flags', () {
    test('bits match tasting.json and never move', () {
      for (final def in catalog.quickFlags) {
        final flag = CupFlag.values.firstWhere((f) => f.code == def.code);
        expect(flag.bit, 1 << def.bit, reason: def.code);
      }
    });

    test('bitmask round-trips through the cup', () {
      final tasting = const Tasting()
          .toggleFlag(CupFlag.sour)
          .toggleFlag(CupFlag.flat)
          .toggleFlag(CupFlag.bitter)
          .toggleFlag(CupFlag.bitter);
      final c = tasting.toCompanion();
      expect(c.flags.value, 0x21);
      expect(Tasting.fromCup(cupWith(c)).flags, {CupFlag.sour, CupFlag.flat});
    });
  });

  group('flavour paths', () {
    test('a note resolves to group and family', () {
      final p = t.pathOf('blueberry')!;
      expect(p.family.code, 'fruity');
      expect(p.group!.code, 'berry');
      expect(p.leaf.code, 'blueberry');
      expect(p.dotted, 'fruity.berry.blueberry');
    });

    test('a group or a family alone', () {
      expect(t.pathOf('berry')!.dotted, 'fruity.berry');
      expect(t.pathOf('berry')!.note, isNull);
      expect(t.pathOf('floral')!.dotted, 'floral');
      expect(t.pathOf('nope'), isNull);
    });

    test('every code is unique across the three levels', () {
      final codes = [
        for (final l in [t.families, t.groups, t.notes])
          for (final i in l) i.code,
      ];
      expect(codes.toSet(), hasLength(codes.length));
    });
  });

  group('unset vs 3', () {
    test('only touched attributes are stored', () {
      final tasting = const Tasting(grade: 3.75)
          .withAttribute('sweetness', 3)
          .withAttribute('body', 4.5)
          .withAttribute('body', null);
      final c = tasting.toCompanion();
      expect(c.sweetness.value, 3);
      expect(c.acidity.present, isTrue, reason: 'written so edits can clear');
      expect(c.acidity.value, isNull);
      expect(c.body.value, isNull);
      final back = Tasting.fromCup(cupWith(c));
      expect(back.grade, 3.75);
      expect(back.attributes, {'sweetness': 3});
    });

    test('an untouched tasting is empty and stores nulls', () {
      const tasting = Tasting(notes: '  ');
      expect(tasting.isEmpty, isTrue);
      final c = tasting.toCompanion();
      expect(c.grade.value, isNull);
      expect(c.notes.value, isNull);
      expect(c.flags.value, 0);
    });

    test('the grade uses 0.25 steps', () {
      expect(catalog.grade.step, 0.25);
    });
  });

  group('compare', () {
    test('matches notes, their group or family', () {
      final c = compareFlavours(
        t,
        {'blueberry', 'jasmine', 'milk_chocolate'},
        {'berry', 'milk_chocolate', 'caramel'},
      );
      expect(c.matched, ['blueberry', 'milk_chocolate']);
      expect(c.missed, ['jasmine']);
      expect(c.extra, ['caramel']);
    });
  });
}
