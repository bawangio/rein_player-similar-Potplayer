import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rein_player/utils/helpers/subtitle_translation_api.dart';

void main() {
  test('LibreTranslate-compatible manual provider sends text and languages',
      () async {
    http.Request? captured;
    final api = SubtitleTranslationApi(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({'translatedText': 'Hola'}),
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.manual,
      endpoint: 'http://localhost:5000',
      sourceLanguage: 'en',
      targetLanguage: 'es',
      texts: const ['Hello'],
    );

    expect(result, ['Hola']);
    expect(captured?.url.path, '/translate');
    expect(jsonDecode(captured!.body), {
      'q': 'Hello',
      'source': 'en',
      'target': 'es',
      'format': 'text',
    });
  });

  test('Microsoft Translator sends its user key and region', () async {
    http.Request? captured;
    final api = SubtitleTranslationApi(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode([
            {
              'translations': [
                {'text': 'Bonjour'},
              ],
            },
          ]),
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.microsoft,
      apiKey: 'user-key',
      regionOrFolderId: 'westus',
      targetLanguage: 'fr',
      texts: const ['Hello'],
    );

    expect(result, ['Bonjour']);
    expect(captured?.headers['Ocp-Apim-Subscription-Key'], 'user-key');
    expect(captured?.headers['Ocp-Apim-Subscription-Region'], 'westus');
    expect(captured?.url.queryParameters['to'], 'fr');
  });

  test('DeepL uses the caller endpoint and API authorization', () async {
    http.Request? captured;
    final api = SubtitleTranslationApi(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'translations': [
              {'text': 'Bonjour'},
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.deepl,
      endpoint: 'https://api.example.test',
      apiKey: 'user-key',
      targetLanguage: 'fr',
      texts: const ['Hello'],
    );

    expect(result, ['Bonjour']);
    expect(captured?.url.path, '/v2/translate');
    expect(captured?.headers['Authorization'], 'DeepL-Auth-Key user-key');
  });

  test('Google Translate decodes translated HTML entities', () async {
    final api = SubtitleTranslationApi(
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'data': {
                'translations': [
                  {'translatedText': 'Tom &amp; Jerry'},
                ],
              },
            }),
            200,
          )),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.google,
      apiKey: 'user-key',
      targetLanguage: 'fr',
      texts: const ['Tom & Jerry'],
    );
    expect(result, ['Tom & Jerry']);
  });

  test('LibreTranslate permits local servers without an API key', () async {
    final api = SubtitleTranslationApi(
      client: MockClient((_) async => http.Response(
            jsonEncode({'translatedText': 'Hola'}),
            200,
          )),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.libreTranslate,
      endpoint: 'http://localhost:5000',
      targetLanguage: 'es',
      texts: const ['Hello'],
    );
    expect(result, ['Hola']);
  });

  test('LM Studio uses OpenAI-compatible chat completions', () async {
    http.Request? captured;
    final api = SubtitleTranslationApi(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'Hola'},
              },
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.lmStudio,
      endpoint: 'http://localhost:1234/v1',
      model: 'local-model',
      targetLanguage: 'es',
      texts: const ['Hello'],
    );
    expect(result, ['Hola']);
    expect(captured?.url.path, '/v1/chat/completions');
  });

  test('Yandex Cloud request includes folder and target language', () async {
    http.Request? captured;
    final api = SubtitleTranslationApi(
      client: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'translations': [
              {'text': 'Hola'},
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.translate(
      provider: SubtitleTranslationProvider.yandex,
      apiKey: 'iam-token',
      regionOrFolderId: 'folder-id',
      targetLanguage: 'es',
      texts: const ['Hello'],
    );
    expect(result, ['Hola']);
    expect(jsonDecode(captured!.body), {
      'folderId': 'folder-id',
      'texts': ['Hello'],
      'targetLanguageCode': 'es',
    });
  });

  test('rejects insecure external endpoints before making a request', () async {
    var requested = false;
    final api = SubtitleTranslationApi(
      client: MockClient((_) async {
        requested = true;
        return http.Response('{}', 200);
      }),
    );
    addTearDown(api.close);

    await expectLater(
      api.translate(
        provider: SubtitleTranslationProvider.manual,
        endpoint: 'http://translate.example.com',
        targetLanguage: 'fr',
        texts: const ['Hello'],
      ),
      throwsA(isA<FormatException>()),
    );
    expect(requested, isFalse);
  });

  test('requires a credential for hosted providers', () async {
    final api = SubtitleTranslationApi(
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    addTearDown(api.close);

    await expectLater(
      api.translate(
        provider: SubtitleTranslationProvider.google,
        targetLanguage: 'fr',
        texts: const ['Hello'],
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
