import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/subtitle_cue_browser.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';

void main() {
  test('finds the active cue at its half-open playback time range', () {
    final document = SubtitleDocument.parse(
      '1\n00:00:01,000 --> 00:00:03,000\nFirst\n\n'
      '2\n00:00:02,000 --> 00:00:04,000\nOverlapping',
      format: SubtitleDocumentFormat.srt,
    );

    expect(activeSubtitleCueIndex(document.cues, 999), -1);
    expect(activeSubtitleCueIndex(document.cues, 1000), 0);
    expect(activeSubtitleCueIndex(document.cues, 2500), 1);
    expect(activeSubtitleCueIndex(document.cues, 4000), -1);
  });

  test('formats cue timestamps with millisecond precision', () {
    expect(formatSubtitleCueTimestamp(3723456), '01:02:03,456');
    expect(formatSubtitleCueTimestamp(-1), '00:00:00,000');
  });
}
