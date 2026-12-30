import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:rein_player/features/playback/models/video_bookmark.dart';
import 'package:rein_player/utils/parsers/pbf_text_codec.dart';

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
    final bytes = await file.readAsBytes();
    return parse(
      PbfTextCodec.decode(bytes),
      potPlayerFormat: PbfTextCodec.hasUtf16Bom(bytes),
    );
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
    final existingBytes = await file.exists() ? await file.readAsBytes() : null;
    final content =
        existingBytes == null ? '' : PbfTextCodec.decode(existingBytes);
    if (_hasBookmarkSection(content) &&
        parse(
              content,
              potPlayerFormat: existingBytes != null &&
                  PbfTextCodec.hasUtf16Bom(existingBytes),
            ) ==
            null) {
      throw FormatException(
        'The existing PBF bookmark section uses an unsupported format.',
        filePath,
      );
    }
    final ordered = List<VideoBookmark>.of(bookmarks)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final lines = <String>['[Bookmark]'];
    for (var index = 0; index < ordered.length; index++) {
      final bookmark = ordered[index];
      final name = bookmark.name
          .replaceAll('*', ' ')
          .replaceAll('\r', ' ')
          .replaceAll('\n', ' ');
      lines.add('$index=${bookmark.timestampMilliseconds}*$name*');
    }
    lines.add('${ordered.length}=');
    final output = PbfTextCodec.replaceSection(
      content,
      header: '[Bookmark]',
      lines: lines,
      trailingEmptyLines: 2,
    );

    await file.parent.create(recursive: true);
    final temporaryFile = File('${file.path}.tmp');
    try {
      await temporaryFile.writeAsBytes(PbfTextCodec.encode(output),
          flush: true);
      await temporaryFile.rename(file.path);
    } catch (_) {
      if (await temporaryFile.exists()) await temporaryFile.delete();
      rethrow;
    }
  }

  List<VideoBookmark>? parse(
    String content, {
    bool potPlayerFormat = false,
  }) {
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
      if (RegExp(r'^\d+=$').hasMatch(trimmed)) continue;
      final match = RegExp(r'^(\d+)=(\d+)\*(.*)$').firstMatch(trimmed);
      if (match == null) return null;
      final milliseconds = int.tryParse(match.group(2)!);
      if (milliseconds == null) return null;
      final fields = match.group(3)!.split('*');
      final name = potPlayerFormat
          ? fields.first
          : fields.length > 1 && fields.last.isEmpty
              ? fields.sublist(0, fields.length - 1).join('*')
              : fields.join('*');
      bookmarks.add(
        VideoBookmark(
          timestamp: milliseconds ~/ 1000,
          timestampMilliseconds: milliseconds,
          name: name.trim(),
          sortOrder: bookmarks.length,
        ),
      );
    }
    if (!foundBookmarkSection) return null;
    return bookmarks;
  }

  bool _hasBookmarkSection(String content) =>
      content.split(RegExp(r'\r\n|\n|\r')).any(
            (line) => line.trim() == '[Bookmark]',
          );
}
