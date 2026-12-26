import 'dart:convert';
import 'dart:io';

List<String> normalizeSubtitleSearchPaths(Iterable<String> paths) {
  final normalized = <String>[];
  final seen = <String>{};

  for (final path in paths) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) continue;
    if (trimmed.contains('\u0000')) {
      throw const FormatException('Subtitle folder paths cannot contain NUL.');
    }

    final absolutePath = Directory(trimmed).absolute.path;
    if (seen.add(absolutePath)) normalized.add(absolutePath);
  }

  return normalized;
}

String encodeMpvSubtitleSearchPaths(Iterable<String> paths) {
  return normalizeSubtitleSearchPaths(paths)
      .map((path) => '%${utf8.encode(path).length}%$path')
      .join(Platform.isWindows ? ';' : ':');
}

String mergeMpvSubtitleSearchPaths(
  String existingPaths,
  Iterable<String> additionalPaths,
) {
  final encodedAdditionalPaths = encodeMpvSubtitleSearchPaths(additionalPaths);
  if (encodedAdditionalPaths.isEmpty) return existingPaths;
  if (existingPaths.isEmpty) return encodedAdditionalPaths;
  return '$existingPaths${Platform.isWindows ? ';' : ':'}$encodedAdditionalPaths';
}
