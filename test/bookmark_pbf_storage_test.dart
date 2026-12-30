import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/helpers/bookmark_pbf_storage.dart';
import 'package:rein_player/features/playback/models/video_bookmark.dart';
import 'package:rein_player/utils/parsers/pbf_text_codec.dart';

void main() {
  late Directory temporaryDirectory;
  const storage = BookmarkPbfStorage();

  setUp(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('rein-player-bookmarks-');
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('reads PotPlayer UTF-16LE bookmarks with millisecond precision',
      () async {
    final mediaPath = '${temporaryDirectory.path}/sample.mkv';
    final pbfFile = File(storage.filePathForMedia(mediaPath)!);
    await pbfFile.writeAsBytes(
      PbfTextCodec.encode(
        '[PlayRepeat]\r\n'
        '0=0*1000*2\r\n'
        '\r\n'
        '[Bookmark]\r\n'
        '0=12345*Opening 日本語 😀*thumbnail.png\r\n'
        '1=12345*Same frame*\r\n'
        '2=\r\n'
        '\r\n'
        '[Other]\r\n'
        'value=preserve\r\n',
      ),
    );

    final bookmarks = await storage.read(mediaPath);
    expect(bookmarks, [
      isA<VideoBookmark>()
          .having((bookmark) => bookmark.timestamp, 'timestamp', 12)
          .having((bookmark) => bookmark.timestampMilliseconds,
              'timestampMilliseconds', 12345)
          .having((bookmark) => bookmark.name, 'name', 'Opening 日本語 😀'),
      isA<VideoBookmark>()
          .having((bookmark) => bookmark.timestampMilliseconds,
              'timestampMilliseconds', 12345)
          .having((bookmark) => bookmark.name, 'name', 'Same frame'),
    ]);

    await storage.write(mediaPath, bookmarks!);
    final bytes = await pbfFile.readAsBytes();
    expect(bytes.take(2), [0xff, 0xfe]);
    final content = PbfTextCodec.decode(bytes);
    expect(content, contains('[PlayRepeat]'));
    expect(content, contains('[Other]'));
    expect(content, contains('value=preserve'));
    expect(content, contains('0=12345*Opening 日本語 😀*'));
    expect(content, contains('1=12345*Same frame*'));
    expect(content, contains('2=\r\n\r\n'));
  });

  test('reads legacy UTF-8 sidecars and writes PotPlayer field delimiters',
      () async {
    final mediaPath = '${temporaryDirectory.path}/sample.mkv';
    final pbfFile = File(storage.filePathForMedia(mediaPath)!);
    await pbfFile.writeAsString('[Bookmark]\n0=12000*Scene*two\n');

    final bookmarks = await storage.read(mediaPath);
    expect(bookmarks?.single.name, 'Scene*two');
    await storage.write(
      mediaPath,
      [VideoBookmark(timestamp: 12, name: 'Scene*two')],
    );

    final content = PbfTextCodec.decode(await pbfFile.readAsBytes());
    expect(content, contains('0=12000*Scene two*'));
    expect(content, contains('1='));
  });

  test('bookmark JSON preserves imported milliseconds', () {
    final restored = VideoBookmark.fromJson(
      VideoBookmark(
        timestamp: 12,
        timestampMilliseconds: 12345,
        name: 'Opening',
      ).toJson(),
    );
    expect(restored.timestamp, 12);
    expect(restored.timestampMilliseconds, 12345);
  });

  test('does not replace a PBF bookmark section it cannot parse', () async {
    final mediaPath = '${temporaryDirectory.path}/sample.mkv';
    final pbfFile = File(storage.filePathForMedia(mediaPath)!);
    const original = '[Bookmark]\n0=00:00:12.000*PotPlayer bookmark\n';
    await pbfFile.writeAsBytes(PbfTextCodec.encode(original));

    expect(await storage.read(mediaPath), isNull);
    await expectLater(
      storage.write(mediaPath, const []),
      throwsA(isA<FormatException>()),
    );
    expect(PbfTextCodec.decode(await pbfFile.readAsBytes()), original);
  });
}
