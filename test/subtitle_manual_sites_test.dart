import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/subtitle_manual_sites.dart';

void main() {
  test('manual translation links cover the requested providers', () {
    final sitesByName = {
      for (final site in subtitleTranslationManualSites) site.name: site,
    };

    expect(
      sitesByName.keys,
      containsAll([
        'Bing Translator',
        'DeepL',
        'Google Translate',
        'LibreTranslate',
        'LM Studio (local app)',
        'Naver Papago',
        'Yandex Translate',
      ]),
    );
    for (final site in subtitleTranslationManualSites) {
      expect(Uri.parse(site.url).scheme, 'https', reason: site.name);
    }
  });

  test('manual subtitle search links include each named site securely', () {
    final sitesByName = {
      for (final site in subtitleSearchManualSites) site.name: site,
    };

    expect(
      sitesByName.keys,
      containsAll([
        'Napisy24',
        'Podnapisi',
        'SubDL',
        'Titlovi',
        'YSUB / YIFY Subtitles (possible match)',
      ]),
    );
    for (final site in subtitleSearchManualSites) {
      expect(Uri.parse(site.url).scheme, 'https', reason: site.name);
    }
  });
}
