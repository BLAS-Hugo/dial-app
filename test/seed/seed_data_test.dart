import 'dart:convert';
import 'dart:io';

import 'package:dial/domain/flavour_family.dart';
import 'package:flutter_test/flutter_test.dart';

const _files = [
  'countries',
  'varieties',
  'processing_and_roast',
  'flavours',
  'tasting',
  'gear',
  'drinks',
  'methods',
  'recipes',
];

Map<String, dynamic> _load(String name) =>
    jsonDecode(File('assets/seed/$name.json').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> _items(Object? list) =>
    (list! as List).cast<Map<String, dynamic>>();

List<String> _duplicates(Iterable<String> codes) {
  final seen = <String>{};
  return [
    for (final code in codes)
      if (!seen.add(code)) code,
  ];
}

/// Every `label` object anywhere in the tree must carry both languages.
void _expectBilingualLabels(Object? node, String path) {
  if (node is Map<String, dynamic>) {
    final label = node['label'];
    if (label is Map<String, dynamic>) {
      expect(label.keys, containsAll(<String>['en', 'fr']), reason: path);
    }
    node.forEach((key, value) => _expectBilingualLabels(value, '$path.$key'));
  } else if (node is List) {
    for (var i = 0; i < node.length; i++) {
      _expectBilingualLabels(node[i], '$path[$i]');
    }
  }
}

void main() {
  test('every seed file parses, is versioned and has bilingual labels', () {
    for (final name in _files) {
      final json = _load(name);
      expect(json['version'], isA<int>(), reason: name);
      _expectBilingualLabels(json, name);
    }
  });

  test('flavour families match FlavourFamily ids', () {
    final families = _items(_load('flavours')['families']);
    expect(
      families.map((f) => f['code']).toSet(),
      FlavourFamily.values.map((f) => f.id).toSet(),
    );
  });

  test('flavour note paths are unique', () {
    final paths = [
      for (final family in _items(_load('flavours')['families']))
        for (final group in _items(family['groups']))
          for (final note in _items(group['notes']))
            '${family['code']}.${group['code']}.${note['code']}',
    ];
    expect(paths, isNotEmpty);
    expect(_duplicates(paths), isEmpty);
  });

  test('varieties have unique codes and known groups', () {
    final json = _load('varieties');
    final groups = _items(json['groups']).map((g) => g['code']).toSet();
    final items = _items(json['items']);
    expect(_duplicates(items.map((i) => i['code'] as String)), isEmpty);
    for (final item in items) {
      expect(groups, contains(item['group']), reason: '${item['code']}');
    }
  });

  test('countries and processes have unique codes', () {
    final countries = _items(_load('countries')['items']);
    expect(_duplicates(countries.map((c) => c['code'] as String)), isEmpty);
    final processes = _items(_load('processing_and_roast')['processes']);
    expect(_duplicates(processes.map((p) => p['code'] as String)), isEmpty);
  });

  test('quick flag bits are unique and stable-sized', () {
    final flags = _items(_load('tasting')['quickFlags']['items']);
    final bits = flags.map((f) => f['bit'] as int).toList();
    expect(bits.toSet().length, bits.length);
    expect(bits.every((b) => b >= 0 && b < 31), isTrue);
  });

  test('recipe phases are ordered and never pour backwards', () {
    for (final recipe in _items(_load('recipes')['items'])) {
      final phases = recipe['phases'];
      if (phases == null) continue;
      final ratio = (recipe['ratio'] as num).toDouble();
      const total = 500.0;
      final dose = total / ratio;
      var lastAt = -1;
      var lastPour = -1.0;
      for (final phase in _items(phases)) {
        final at = phase['atS'] as int;
        expect(at, greaterThanOrEqualTo(lastAt), reason: '${recipe['code']}');
        lastAt = at;
        final pourTo = phase['pourTo'] as Map<String, dynamic>?;
        if (pourTo == null) continue;
        final grams = pourTo.containsKey('doseX')
            ? (pourTo['doseX'] as num) * dose
            : (pourTo['pct'] as num) / 100 * total;
        expect(
          grams,
          greaterThanOrEqualTo(lastPour),
          reason: '${recipe['code']}',
        );
        lastPour = grams.toDouble();
      }
      expect(lastPour, total, reason: '${recipe['code']} must end at 100%');
    }
  });

  test('named recipes credit a source and match their published numbers', () {
    final named = [
      for (final r in _items(_load('recipes')['items']))
        if (r['source'] != null) r,
    ];
    expect(named.length, greaterThanOrEqualTo(6));
    for (final r in named) {
      final code = r['code'];
      final source = r['source'] as Map<String, dynamic>;
      expect(source['author'], isA<String>(), reason: '$code');
      expect(source['title'], isA<String>(), reason: '$code');
      for (final key in ['url', 'via']) {
        if (source[key] == null) continue;
        final url = Uri.parse(source[key] as String);
        expect(url.scheme, 'https', reason: '$code $key');
        expect(url.host, isNotEmpty, reason: '$code $key');
      }
      final original = r['original'] as Map<String, dynamic>;
      final dose = (original['doseG'] as num).toDouble();
      final water = (original['waterG'] as num).toDouble();
      expect(
        water / dose,
        closeTo((r['ratio'] as num).toDouble(), 0.1),
        reason: '$code: ratio must match the published dose and water',
      );
      final temps = original['tempC'] as List;
      expect(temps, isNotEmpty, reason: '$code');
      expect(
        temps.every((t) => t is num && t >= 60 && t <= 100),
        isTrue,
        reason: '$code',
      );
    }
  });
}
