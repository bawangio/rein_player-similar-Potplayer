import 'dart:convert';

import 'package:http/http.dart' as http;

enum SubtitleTranslationProvider {
  microsoft,
  deepl,
  google,
  libreTranslate,
  lmStudio,
  yandex,
  manual,
}

class SubtitleTranslationApi {
  SubtitleTranslationApi({
    http.Client? client,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<List<String>> translate({
    required SubtitleTranslationProvider provider,
    required List<String> texts,
    required String targetLanguage,
    String sourceLanguage = 'auto',
    String apiKey = '',
    String endpoint = '',
    String model = '',
    String regionOrFolderId = '',
  }) async {
    final target = targetLanguage.trim();
    if (target.isEmpty) {
      throw const FormatException('Choose a target language.');
    }
    if (texts.any((text) => text.trim().isEmpty)) {
      throw const FormatException('Subtitle cues cannot be empty.');
    }
    if (provider != SubtitleTranslationProvider.lmStudio &&
        provider != SubtitleTranslationProvider.libreTranslate &&
        provider != SubtitleTranslationProvider.manual &&
        apiKey.trim().isEmpty) {
      throw const FormatException('Enter the provider API credential.');
    }
    if (provider == SubtitleTranslationProvider.lmStudio &&
        model.trim().isEmpty) {
      throw const FormatException('Enter the LM Studio model identifier.');
    }
    if ((provider == SubtitleTranslationProvider.libreTranslate ||
            provider == SubtitleTranslationProvider.lmStudio ||
            provider == SubtitleTranslationProvider.manual) &&
        endpoint.trim().isEmpty) {
      throw const FormatException('Enter the provider endpoint.');
    }
    if (provider == SubtitleTranslationProvider.yandex &&
        regionOrFolderId.trim().isEmpty) {
      throw const FormatException('Enter the Yandex Cloud folder ID.');
    }

    final translated = <String>[];
    for (final text in texts) {
      translated.add(
        await _translateOne(
          provider: provider,
          text: text,
          sourceLanguage: sourceLanguage,
          targetLanguage: target,
          apiKey: apiKey.trim(),
          endpoint: endpoint.trim(),
          model: model.trim(),
          regionOrFolderId: regionOrFolderId.trim(),
        ),
      );
    }
    return translated;
  }

  Future<String> _translateOne({
    required SubtitleTranslationProvider provider,
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
    required String apiKey,
    required String endpoint,
    required String model,
    required String regionOrFolderId,
  }) async {
    switch (provider) {
      case SubtitleTranslationProvider.microsoft:
        final uri = Uri.parse(
          'https://api.cognitive.microsofttranslator.com/translate',
        ).replace(queryParameters: {
          'api-version': '3.0',
          'to': targetLanguage,
          if (sourceLanguage != 'auto') 'from': sourceLanguage,
        });
        final response = await _client.post(
          uri,
          headers: {
            'Ocp-Apim-Subscription-Key': apiKey,
            if (regionOrFolderId.isNotEmpty)
              'Ocp-Apim-Subscription-Region': regionOrFolderId,
            'Content-Type': 'application/json',
          },
          body: jsonEncode([
            {'Text': text},
          ]),
        );
        final decoded = _decodeResponse(response);
        final dynamic translations;
        if (decoded is List && decoded.isNotEmpty) {
          translations = (decoded.first as Map?)?['translations'];
        } else {
          translations = null;
        }
        if (translations is! List || translations.isEmpty) {
          throw const FormatException(
            'Microsoft Translator returned no translation.',
          );
        }
        return _stringField((translations.first as Map?)?['text']);

      case SubtitleTranslationProvider.deepl:
        final deeplUri = endpoint.isEmpty
            ? Uri.parse(apiKey.endsWith(':fx')
                ? 'https://api-free.deepl.com/v2/translate'
                : 'https://api.deepl.com/v2/translate')
            : _safeEndpoint(endpoint, suffix: '/v2/translate');
        final response = await _client.post(
          deeplUri,
          headers: {
            'Authorization': 'DeepL-Auth-Key $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'text': [text],
            'target_lang': targetLanguage.toUpperCase(),
            if (sourceLanguage != 'auto')
              'source_lang': sourceLanguage.toUpperCase(),
          }),
        );
        final decoded = _decodeResponse(response);
        final translations = (decoded as Map?)?['translations'];
        if (translations is! List || translations.isEmpty) {
          throw const FormatException('DeepL returned no translation.');
        }
        return _stringField((translations.first as Map?)?['text']);

      case SubtitleTranslationProvider.google:
        final uri = Uri.parse(
          'https://translation.googleapis.com/language/translate/v2',
        ).replace(queryParameters: {'key': apiKey});
        final response = await _client.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'q': text,
            'target': targetLanguage,
            if (sourceLanguage != 'auto') 'source': sourceLanguage,
            'format': 'text',
          }),
        );
        final decoded = _decodeResponse(response);
        final translations =
            ((decoded as Map?)?['data'] as Map?)?['translations'];
        if (translations is! List || translations.isEmpty) {
          throw const FormatException(
              'Google Translate returned no translation.');
        }
        return _decodeHtmlEntities(
          _stringField((translations.first as Map?)?['translatedText']),
        );

      case SubtitleTranslationProvider.libreTranslate:
      case SubtitleTranslationProvider.manual:
        final uri = _safeEndpoint(endpoint, suffix: '/translate');
        final response = await _client.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'q': text,
            'source': sourceLanguage,
            'target': targetLanguage,
            'format': 'text',
            if (apiKey.isNotEmpty) 'api_key': apiKey,
          }),
        );
        final decoded = _decodeResponse(response);
        return _stringField((decoded as Map?)?['translatedText']);

      case SubtitleTranslationProvider.lmStudio:
        final uri = _lmStudioEndpoint(endpoint);
        final response = await _client.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode({
            'model': model,
            'messages': [
              {
                'role': 'system',
                'content': 'Translate the user text from '
                    '${sourceLanguage == 'auto' ? 'the detected source language' : sourceLanguage} '
                    'into $targetLanguage. Return only the translation, with '
                    'no explanation.',
              },
              {'role': 'user', 'content': text},
            ],
            'temperature': 0,
          }),
        );
        final decoded = _decodeResponse(response);
        final choices = (decoded as Map?)?['choices'];
        final dynamic content;
        if (choices is List && choices.isNotEmpty) {
          content = ((choices.first as Map?)?['message'] as Map?)?['content'];
        } else {
          content = null;
        }
        return _stringField(content);

      case SubtitleTranslationProvider.yandex:
        final uri = endpoint.isEmpty
            ? Uri.parse(
                'https://translate.api.cloud.yandex.net/translate/v2/translate',
              )
            : _safeEndpoint(endpoint);
        final response = await _client.post(
          uri,
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'folderId': regionOrFolderId,
            'texts': [text],
            'targetLanguageCode': targetLanguage,
            if (sourceLanguage != 'auto') 'sourceLanguageCode': sourceLanguage,
          }),
        );
        final decoded = _decodeResponse(response);
        final translations = (decoded as Map?)?['translations'];
        if (translations is! List || translations.isEmpty) {
          throw const FormatException(
              'Yandex Translate returned no translation.');
        }
        return _stringField((translations.first as Map?)?['text']);
    }
  }

  static dynamic _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
          'Translation provider returned HTTP ${response.statusCode}.');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  static String _stringField(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('Translation provider returned empty text.');
    }
    return value;
  }

  static String _decodeHtmlEntities(String text) {
    return text.replaceAllMapped(
      RegExp(r'&(#x[0-9A-Fa-f]+|#\d+|amp|lt|gt|quot|apos);'),
      (match) {
        final entity = match[1]!;
        return switch (entity) {
          'amp' => '&',
          'lt' => '<',
          'gt' => '>',
          'quot' => '"',
          'apos' => "'",
          _ when entity.startsWith('#x') =>
            String.fromCharCode(int.parse(entity.substring(2), radix: 16)),
          _ when entity.startsWith('#') =>
            String.fromCharCode(int.parse(entity.substring(1))),
          _ => match[0]!,
        };
      },
    );
  }

  static Uri _safeEndpoint(String rawEndpoint, {String suffix = ''}) {
    final parsed = Uri.tryParse(rawEndpoint);
    if (parsed == null ||
        parsed.userInfo.isNotEmpty ||
        parsed.host.isEmpty ||
        !(parsed.scheme == 'https' ||
            (parsed.scheme == 'http' &&
                const {'localhost', '127.0.0.1', '::1'}
                    .contains(parsed.host)))) {
      throw const FormatException(
        'Use an HTTPS endpoint, or HTTP on localhost only.',
      );
    }
    if (suffix.isEmpty || parsed.path.endsWith(suffix)) return parsed;
    final path = parsed.path.endsWith('/')
        ? parsed.path.substring(0, parsed.path.length - 1)
        : parsed.path;
    return parsed.replace(path: '$path$suffix');
  }

  static Uri _lmStudioEndpoint(String endpoint) {
    final parsed = _safeEndpoint(endpoint);
    if (parsed.path.endsWith('/v1/chat/completions')) return parsed;
    final suffix = parsed.path.endsWith('/v1')
        ? '/chat/completions'
        : '/v1/chat/completions';
    final path = parsed.path.endsWith('/')
        ? parsed.path.substring(0, parsed.path.length - 1)
        : parsed.path;
    return parsed.replace(path: '$path$suffix');
  }
}
