import 'localized_text.dart';

/// One picklist value from the seed: a stable [code] and its labels.
class CatalogItem {
  const CatalogItem({
    required this.code,
    required this.label,
    this.hint,
    this.group,
    this.popular = false,
    this.aliases = const [],
  });

  factory CatalogItem.fromJson(Map<String, dynamic> json, {String? group}) =>
      CatalogItem(
        code: json['code'] as String,
        // Proper nouns (most varieties) only carry a `name`.
        label: json['label'] == null
            ? LocalizedText.same(json['name'] as String)
            : LocalizedText.fromJson(json['label']),
        hint: json['hint'] == null
            ? null
            : LocalizedText.fromJson(json['hint']),
        group:
            group ??
            (json['group'] ?? json['family'] ?? json['continent']) as String?,
        popular: json['popular'] as bool? ?? false,
        aliases: [...?(json['aliases'] as List?)?.cast<String>()],
      );

  final String code;
  final LocalizedText label;
  final LocalizedText? hint;

  /// Parent code: continent, variety group, process family, flavour group...
  final String? group;
  final bool popular;

  /// Other names people type, matched by search.
  final List<String> aliases;

  /// Case- and accent-insensitive match on labels, code and aliases.
  bool matches(String query) {
    final q = foldForSearch(query);
    if (q.isEmpty) return true;
    return [
      label.en,
      label.fr,
      code,
      ...aliases,
    ].any((s) => foldForSearch(s).contains(q));
  }
}

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', //
  'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', 'ó': 'o', //
  'ô': 'o', 'ö': 'o', 'õ': 'o', 'ú': 'u', 'ù': 'u', //
  'û': 'u', 'ü': 'u', 'œ': 'oe', '_': ' ', //
};

/// Lowercases and strips common Latin accents, so "eth" finds "Éthiopie".
String foldForSearch(String s) {
  final lower = s.trim().toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    out.write(_accents[ch] ?? ch);
  }
  return out.toString();
}
