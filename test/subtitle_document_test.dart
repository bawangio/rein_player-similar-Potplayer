import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';

void main() {
  test('SRT cues can be edited without losing identifiers or line endings', () {
    const source = '1\r\n00:00:01,000 --> 00:00:02,000\r\nHello\r\n\r\n'
        '2\r\n00:00:03,000 --> 00:00:04,000\r\nWorld';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.srt,
    );

    expect(document.cues, hasLength(2));
    document.cues.first
      ..startMilliseconds = 1500
      ..text = 'Edited';

    expect(
      document.serialize(),
      '1\r\n00:00:01,500 --> 00:00:02,000\r\nEdited\r\n\r\n'
      '2\r\n00:00:03,000 --> 00:00:04,000\r\nWorld',
    );
  });

  test('WebVTT cue identifiers, settings, and metadata are preserved', () {
    const source = 'WEBVTT\n\nSTYLE\n::cue { color: lime; }\n\n'
        'chapter-1\n00:01.000 --> 00:02.000 align:start\nHello';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.webvtt,
    );
    document.cues.single.text = 'Hi';

    expect(
      document.serialize(),
      'WEBVTT\n\nSTYLE\n::cue { color: lime; }\n\n'
      'chapter-1\n00:01.000 --> 00:02.000 align:start\nHi',
    );
  });

  test('an SRT cue can be added to an empty file and removed', () {
    final document = SubtitleDocument.parse(
      '',
      format: SubtitleDocumentFormat.srt,
    );
    final added = document.addCue()..text = 'New cue';

    expect(
      document.serialize(),
      '00:00:00,000 --> 00:00:02,000\nNew cue',
    );
    document.removeCue(added);
    expect(document.serialize(), isEmpty);
  });

  test('ASS dialogue edits preserve event fields and comma-containing text',
      () {
    const source = '[Script Info]\nTitle: Example\n\n[V4+ Styles]\n'
        'Format: Name, Fontname, Fontsize\nStyle: Default,Arial,20\n\n'
        '[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, '
        'MarginR, MarginV, Effect, Text\n'
        'Dialogue: 0,0:00:01.00,0:00:02.00,Default,Speaker,0,0,0,,Hello, world';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.ass,
    );
    document.cues.single
      ..endMilliseconds = 2500
      ..text = 'Edited, with comma';

    expect(
      document.serialize(),
      contains(
        'Dialogue: 0,0:00:01.00,0:00:02.50,Default,Speaker,0,0,0,,'
        'Edited, with comma',
      ),
    );
    expect(document.serialize(), contains('[V4+ Styles]'));
  });

  test('cue shifts preserve structure and reject invalid time ranges', () {
    const source = '1\n00:00:01,000 --> 00:00:02,000\nHello';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.srt,
    );

    document.shiftAllCues(500);
    expect(
      document.serialize(),
      '1\n00:00:01,500 --> 00:00:02,500\nHello',
    );

    expect(() => document.shiftAllCues(-2000), throwsFormatException);
    expect(
      document.serialize(),
      '1\n00:00:01,500 --> 00:00:02,500\nHello',
    );
  });

  test('SSA cues can be added and deleted while retaining their format fields',
      () {
    const source = '[Events]\nFormat: Marked, Start, End, Style, Name, '
        'MarginL, MarginR, MarginV, Effect, Text\n'
        'Dialogue: Marked=0,0:00:01.00,0:00:02.00,Default,,0,0,0,,One\n';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.ssa,
    );
    final added = document.addCue()..text = 'Two';

    final saved = document.serialize();
    expect(saved, contains('Dialogue: Marked=0,0:00:00.00,0:00:02.00'));
    expect(saved, contains(',,Two'));
    expect(saved, endsWith('\n'));

    document.removeCue(added);
    expect(document.cues, hasLength(1));
    expect(document.serialize(), source);
  });

  test('new ASS cues are inserted before later sections', () {
    const source = '[Events]\nFormat: Layer, Start, End, Text\n'
        'Dialogue: 0,0:00:01.00,0:00:02.00,One\n'
        '[Fonts]\nfontname: example';
    final document = SubtitleDocument.parse(
      source,
      format: SubtitleDocumentFormat.ass,
    );
    final added = document.addCue();
    added.text = 'Two';

    final saved = document.serialize();
    expect(saved.indexOf('Dialogue: 0,0:00:00.00'),
        lessThan(saved.indexOf('[Fonts]')));
    expect(saved, contains('fontname: example'));
    expect(saved, isNot(endsWith('\n')));
  });

  test('malformed ASS event formats are rejected instead of rewritten', () {
    expect(
      () => SubtitleDocument.parse(
        '[Events]\nFormat: Layer, Start, End, Style\n',
        format: SubtitleDocumentFormat.ass,
      ),
      throwsFormatException,
    );
  });
}
