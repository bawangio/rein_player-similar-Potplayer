import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/open_subtitles_hash.dart';

void main() {
  test('calculates the 64-bit hash from file size and boundary blocks',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('rein-opensubtitles-hash-');
    addTearDown(() => directory.delete(recursive: true));
    final contents = Uint8List(OpenSubtitlesHash.minimumFileSize);
    contents[0] = 1;
    contents[contents.length - OpenSubtitlesHash.chunkSize] = 2;
    final file = File('${directory.path}/sample.mkv');
    await file.writeAsBytes(contents);

    final hash = await OpenSubtitlesHash.fromFile(file);

    expect(hash.movieHash, '0000000000020003');
    expect(hash.byteSize, OpenSubtitlesHash.minimumFileSize);
  });

  test('rejects files smaller than the two boundary blocks', () async {
    final directory =
        await Directory.systemTemp.createTemp('rein-opensubtitles-small-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/tiny.mkv');
    await file.writeAsBytes(
      Uint8List(OpenSubtitlesHash.minimumFileSize - 1),
    );

    await expectLater(
      OpenSubtitlesHash.fromFile(file),
      throwsFormatException,
    );
  });
}
