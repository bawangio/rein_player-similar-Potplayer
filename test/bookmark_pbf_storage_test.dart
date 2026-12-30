import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/helpers/bookmark_pbf_storage.dart';
import 'package:rein_player/features/playback/models/video_bookmark.dart';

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

  test('round trips ordered bookmarks and retains other PBF sections',
      () async {
    final mediaPath = '${temporaryDirectory.path}/sample.mkv';
    final pbfFile = File(storage.filePathForMedia(mediaPath)!);
    await pbfFile.writeAsString(
      '[PlayRepeat]\n0=0-1000\n\n[Other]\nvalue=preserve\n',
    );

    final bookmarks = [
      VideoBookmark(timestamp: 45, name: 'Opening', sortOrder: 0),
      VideoBookmark(timestamp: 12, name: 'Scene*two', sortOrder: 1),
    ];
    await storage.write(mediaPath, bookmarks);

    final content = await pbfFile.readAsString();
    expect(content, contains('[PlayRepeat]'));
    expect(content, contains('value=preserve'));
    expect(await storage.read(mediaPath), [
      isA<VideoBookmark>()
          .having((bookmark) => bookmark.timestamp, 'timestamp', 45)
          .having((bookmark) => bookmark.name, 'name', 'Opening'),
      isA<VideoBookmark>()
          .having((bookmark) => bookmark.timestamp, 'timestamp', 12)
          .having((bookmark) => bookmark.name, 'name', 'Scene*two'),
    ]);
  });

  test('does not replace a PBF bookmark section it cannot parse', () async {
    final mediaPath = '${temporaryDirectory.path}/sample.mkv';
    final pbfFile = File(storage.filePathForMedia(mediaPath)!);
    const original = '[Bookmark]\n0=00:00:12.000*PotPlayer bookmark\n';
    await pbfFile.writeAsString(original);

    expect(await storage.read(mediaPath), isNull);
    await expectLater(
      storage.write(mediaPath, const []),
      throwsA(isA<FormatException>()),
    );
    expect(await pbfFile.readAsString(), original);
  });
}
