import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/ass_subtitle_text_translation.dart';

void main() {
  test('ASS formatting and line breaks survive translated text', () {
    final protected = AssSubtitleTextTranslation.protect(
      r'{\i1}Hello\N{\i0}',
      cueIndex: 3,
    );

    expect(protected.hasTranslatableText, isTrue);
    expect(
      protected.restore(protected.text.replaceFirst('Hello', 'Hola')),
      r'{\i1}Hola\N{\i0}',
    );
  });

  test('ASS markup-only cues are not sent for translation', () {
    final protected = AssSubtitleTextTranslation.protect(
      r'{\pos(10,20)}\N',
      cueIndex: 0,
    );

    expect(protected.hasTranslatableText, isFalse);
  });

  test('changed ASS formatting placeholders reject the translation', () {
    final protected = AssSubtitleTextTranslation.protect(
      r'{\b1}Hello{\b0}',
      cueIndex: 0,
    );

    expect(
      () => protected.restore('Hola'),
      throwsFormatException,
    );
  });
}
