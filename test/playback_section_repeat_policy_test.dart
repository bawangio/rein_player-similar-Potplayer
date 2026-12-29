import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_policy.dart';
import 'package:rein_player/features/playback/models/ab_loop_segment.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';

void main() {
  final subtitles = SubtitleDocument.parse(
    '1\n00:00:01,000 --> 00:00:02,000\none\n\n'
    '2\n00:00:03,000 --> 00:00:04,000\ntwo\n\n'
    '3\n00:00:05,000 --> 00:00:06,000\nthree\n',
    format: SubtitleDocumentFormat.srt,
  ).cues;

  final markedSections = [
    ABLoopSegment(
      sequenceIndex: 0,
      startTimeMs: 1000,
      durationMs: 1000,
      loopCount: 0,
    ),
    ABLoopSegment(
      sequenceIndex: 1,
      startTimeMs: 3000,
      durationMs: 1000,
      loopCount: 0,
    ),
    ABLoopSegment(
      sequenceIndex: 2,
      startTimeMs: 5000,
      durationMs: 1000,
      loopCount: 0,
    ),
  ];

  test('subtitle repeat selects current, previous, and next cues', () {
    expect(
      subtitleCueIndexForRepeat(
        cues: subtitles,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.current,
      ),
      1,
    );
    expect(
      subtitleCueIndexForRepeat(
        cues: subtitles,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.previous,
      ),
      0,
    );
    expect(
      subtitleCueIndexForRepeat(
        cues: subtitles,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.next,
      ),
      2,
    );
  });

  test('marked-section repeat follows the same timeline navigation policy', () {
    expect(
      markedSectionIndexForRepeat(
        sections: markedSections,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.current,
      ),
      1,
    );
    expect(
      markedSectionIndexForRepeat(
        sections: markedSections,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.previous,
      ),
      0,
    );
    expect(
      markedSectionIndexForRepeat(
        sections: markedSections,
        positionMilliseconds: 3500,
        navigation: SectionRepeatNavigation.next,
      ),
      2,
    );
  });

  test('navigation returns null outside available section boundaries', () {
    expect(
      subtitleCueIndexForRepeat(
        cues: subtitles,
        positionMilliseconds: 0,
        navigation: SectionRepeatNavigation.previous,
      ),
      isNull,
    );
    expect(
      markedSectionIndexForRepeat(
        sections: markedSections,
        positionMilliseconds: 7000,
        navigation: SectionRepeatNavigation.next,
      ),
      isNull,
    );
  });
}
