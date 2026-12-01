import 'dart:convert';
import 'dart:io';

import 'package:dial/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeConverter', () {
    const converter = CodeConverter(GearType.values);

    test('round-trips every value by code', () {
      for (final t in GearType.values) {
        expect(converter.fromSql(converter.toSql(t)), t);
      }
      expect(converter.toSql(GearType.espressoMachine), 'espresso_machine');
    });

    test('throws on an unknown code', () {
      expect(() => converter.fromSql('toaster'), throwsArgumentError);
    });
  });

  group('CupFlag', () {
    test('encode and decode are inverse', () {
      final flags = {CupFlag.bitter, CupFlag.flat};
      final mask = CupFlag.encode(flags);
      expect(mask, 0x02 | 0x20);
      expect(CupFlag.decode(mask), flags);
      expect(CupFlag.decode(0), isEmpty);
    });
  });

  group('enum codes match the seed', () {
    Map<String, dynamic> seed(String name) =>
        jsonDecode(File('assets/seed/$name.json').readAsStringSync())
            as Map<String, dynamic>;

    test('gear types', () {
      final codes = [
        for (final t in seed('gear')['gearTypes'] as List) t['code'],
      ];
      expect(GearType.values.map((t) => t.code), unorderedEquals(codes));
    });

    test('method kinds cover every seeded method', () {
      final kinds = {
        for (final m in seed('methods')['methods'] as List) m['kind'],
      };
      expect(MethodKind.values.map((k) => k.code), containsAll(kinds));
    });

    test('flag bits match tasting.json', () {
      for (final f in seed('tasting')['quickFlags']['items'] as List) {
        final flag = CupFlag.values.firstWhere((v) => v.code == f['code']);
        expect(flag.index, f['bit'], reason: f['code'] as String);
      }
    });
  });
}
