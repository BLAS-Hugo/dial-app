import 'dart:ui' show Locale;

/// A seed label in both shipped languages.
class LocalizedText {
  const LocalizedText({required this.en, required this.fr});

  factory LocalizedText.fromJson(Object? json) {
    final map = json! as Map<String, dynamic>;
    return LocalizedText(en: map['en'] as String, fr: map['fr'] as String);
  }

  /// Same text in both languages (proper nouns).
  const LocalizedText.same(String text) : en = text, fr = text;

  final String en;
  final String fr;

  /// French for `fr*` locales, English otherwise.
  String of(Locale locale) => locale.languageCode == 'fr' ? fr : en;

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.en == en && other.fr == fr;

  @override
  int get hashCode => Object.hash(en, fr);

  @override
  String toString() => en;
}
