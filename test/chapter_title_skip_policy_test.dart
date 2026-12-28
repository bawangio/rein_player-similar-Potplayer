import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/chapter_title_skip_policy.dart';

void main() {
  test('parses comma, semicolon, and newline-separated keywords', () {
    expect(
      parseChapterSkipKeywords(' Intro, recap;\nCredits '),
      ['intro', 'recap', 'credits'],
    );
  });

  test('matches configured chapter title keywords case-insensitively', () {
    expect(
      shouldSkipChapterTitle(
        title: 'Opening Credits',
        keywords: parseChapterSkipKeywords('intro, opening'),
      ),
      isTrue,
    );
    expect(
      shouldSkipChapterTitle(
        title: 'Main Feature',
        keywords: parseChapterSkipKeywords('intro, opening'),
      ),
      isFalse,
    );
    expect(
      shouldSkipChapterTitle(title: '', keywords: ['intro']),
      isFalse,
    );
  });
}
