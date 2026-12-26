import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/video_frame_sequence_filename.dart';

void main() {
  test('default sequence names preserve the existing timestamp pattern', () {
    expect(
      videoFrameSequenceFilename(
        template: '',
        capturedAt: DateTime(2026, 12, 26, 13, 15),
        mediaName: 'clip',
        index: 2,
        format: VideoFrameImageFormat.jpeg,
        fallbackTimestamp: '2026-12-26T13-15-00',
      ),
      'rein-player-sequence-2026-12-26T13-15-00-2.jpg',
    );
  });

  test('custom names expand supported tokens and sanitize path separators', () {
    expect(
      videoFrameSequenceFilename(
        template: '{date}_{time}_{media}_{index}',
        capturedAt: DateTime(2026, 12, 26, 13, 15, 7),
        mediaName: '../clip:one',
        index: 2,
        format: VideoFrameImageFormat.png,
        fallbackTimestamp: 'unused',
      ),
      '2026-12-26_13-15-07_..-clip-one_2.png',
    );
  });

  test('rejects unknown tokens and whitespace-only templates', () {
    expect(
      videoFrameSequenceFilenameTemplateError('capture-{unknown}'),
      isNotNull,
    );
    expect(
      videoFrameSequenceFilenameTemplateError('   '),
      isNotNull,
    );
  });
}
