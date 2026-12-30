import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/models/ab_loop_segment.dart';
import 'package:rein_player/features/playback/models/pbf_bookmark_file.dart';
import 'package:rein_player/utils/parsers/pbf_parser.dart';
import 'package:rein_player/utils/parsers/pbf_text_codec.dart';

void main() {
  late Directory temporaryDirectory;

  setUp(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('rein-player-pbf-');
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('reads and updates UTF-16LE PBF without losing bookmark sections',
      () async {
    final filePath = '${temporaryDirectory.path}/sample.pbf';
    final file = File(filePath);
    await file.writeAsBytes(
      PbfTextCodec.encode(
        '[Bookmark]\r\n0=12345*Opening*\r\n1=\r\n\r\n',
      ),
    );

    final source = PBFBookmarkFile(
      videoPath: '${temporaryDirectory.path}/sample.mkv',
      segments: [
        ABLoopSegment(
          sequenceIndex: 0,
          startTimeMs: 1000,
          durationMs: 500,
          loopCount: 2,
        ),
      ],
    );
    await PBFParser.exportToFile(source, filePath);

    final bytes = await file.readAsBytes();
    expect(bytes.take(2), [0xff, 0xfe]);
    final content = PbfTextCodec.decode(bytes);
    expect(content, contains('[Bookmark]'));
    expect(content, contains('0=12345*Opening*'));
    expect(content, contains('[PlayRepeat]'));

    final parsed = await PBFParser.parseFile(filePath);
    expect(parsed.segments.single.startTimeMs, 1000);
    expect(parsed.segments.single.durationMs, 500);
  });
}
