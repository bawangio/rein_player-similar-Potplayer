import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:rein_player/features/playback/models/video_bookmark.dart';

class BookmarkPbfStorage {
  const BookmarkPbfStorage();

  String? filePathForMedia(String mediaPath) {
    if (!path.isAbsolute(mediaPath)) return null;
    return path.setExtension(mediaPath, '.pbf');
  }

  Future<List<VideoBookmark>?> read(String mediaPath) async {
    final filePath = filePathForMedia(mediaPath);
    if (filePath == null) return null;
    final file = File(filePath);
    if (!await file.exists()) return null;
    return parse(await file.readAsString());
  }

  Future<void> write(
    String mediaPath,
    List<VideoBookmark> bookmarks,
  ) async {
    final filePath = filePathForMedia(mediaPath);
    if (filePath == null) {
      throw ArgumentError.value(
          mediaPath, 'mediaPath', 'Must be a local path.');
    }
    final file = File(filePath);
    final content = await file.exists() ? await file.readAsString() : '';
    if (_hasBookmarkSection(content) && parse(content) == null) {
      throw FormatException(
        'The existing PBF bookmark section uses an unsupported format.',
        filePath,
      );
    }
    final retainedLines = <String>[];
    var skippingBookmarks = false;
    for (final line in content.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        skippingBookmarks = trimmed == '[Bookmark]';
      }
      if (!skippingBookmarks) retainedLines.add(line);
    }
    while (retainedLines.isNotEmpty && retainedLines.last.trim().isEmpty) {
      retainedLines.removeLast();
    }
    final output = StringBuffer();
    if (retainedLines.isNotEmpty) {
      output
        ..write(retainedLines.join('\n'))
        ..writeln()
        ..writeln();
    }
    output.writeln('[Bookmark]');
    final ordered = List<VideoBookmark>.of(bookmarks)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (var index = 0; index < ordered.length; index++) {
      final bookmark = ordered[index];
      output.writeln(
        '$index=${bookmark.timestamp * 1000}*${bookmark.name.replaceAll('\n', ' ')}',
      );
    }

    await file.parent.create(recursive: true);
    final temporaryFile = File('${file.path}.tmp');
    try {
      await temporaryFile.writeAsString(output.toString(), flush: true);
      await temporaryFile.rename(file.path);
    } catch (_) {
      if (await temporaryFile.exists()) await temporaryFile.delete();
      rethrow;
    }
  }

  List<VideoBookmark>? parse(String content) {
    final bookmarks = <VideoBookmark>[];
    var inBookmarkSection = false;
    var foundBookmarkSection = false;
    for (final line in content.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        inBookmarkSection = trimmed == '[Bookmark]';
        foundBookmarkSection |= inBookmarkSection;
        continue;
      }
      if (!inBookmarkSection || trimmed.isEmpty) continue;
      final match = RegExp(r'^(\d+)=(\d+)\*(.*)$').firstMatch(trimmed);
      if (match == null) return null;
      final milliseconds = int.tryParse(match.group(2)!);
      if (milliseconds == null) return null;
      bookmarks.add(
        VideoBookmark(
          timestamp: milliseconds ~/ 1000,
          name: match.group(3)!.trim(),
          sortOrder: bookmarks.length,
        ),
      );
    }
    if (!foundBookmarkSection) return null;
    final seenTimestamps = <int>{};
    return bookmarks
        .where((bookmark) => seenTimestamps.add(bookmark.timestamp))
        .toList(growable: false);
  }

  bool _hasBookmarkSection(String content) =>
      content.split('\n').any((line) => line.trim() == '[Bookmark]');
}
