List<String> parseChapterSkipKeywords(String value) => value
    .split(RegExp(r'[,;\n]'))
    .map((keyword) => keyword.trim().toLowerCase())
    .where((keyword) => keyword.isNotEmpty)
    .toList(growable: false);

bool shouldSkipChapterTitle({
  required String title,
  required Iterable<String> keywords,
}) {
  final normalizedTitle = title.trim().toLowerCase();
  if (normalizedTitle.isEmpty) return false;
  return keywords.any(
    (keyword) =>
        keyword.trim().isNotEmpty &&
        normalizedTitle.contains(keyword.trim().toLowerCase()),
  );
}
