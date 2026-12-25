String normalizeSubtitlePreferredLanguages(String value) {
  if (value.length > 512) {
    throw const FormatException('Subtitle language preferences are too long.');
  }

  final languages = <String>[];
  final seen = <String>{};
  for (final entry in value.split(',')) {
    final language = entry.trim();
    if (language.isEmpty) continue;
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,15}$').hasMatch(language)) {
      throw FormatException('Invalid subtitle language code: $language');
    }
    if (seen.add(language.toLowerCase())) {
      languages.add(language);
    }
  }
  return languages.join(',');
}
