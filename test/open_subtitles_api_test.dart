import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rein_player/utils/helpers/open_subtitles_api.dart';

void main() {
  test('search sends the user API key and parses downloadable results',
      () async {
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      baseUri: 'https://api.test/api/v1',
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/subtitles');
        expect(request.url.queryParameters, {
          'query': 'Sample Movie',
          'languages': 'eng',
        });
        expect(request.headers['Api-Key'], 'user-api-key');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'attributes': {
                  'release': 'Sample.Movie.2025',
                  'language': 'eng',
                  'format': 'srt',
                  'download_count': 123,
                  'files': [
                    {'file_id': 42, 'file_name': 'sample.srt'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );

    final results = await api.search(query: ' Sample Movie ', language: 'ENG');
    expect(results, hasLength(1));
    expect(results.single.release, 'Sample.Movie.2025');
    expect(results.single.fileId, 42);
    expect(results.single.downloadCount, 123);
    api.close();
  });

  test('hash search sends only file hash, size, and language parameters',
      () async {
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      baseUri: 'https://api.test/api/v1',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/subtitles');
        expect(request.url.queryParameters, {
          'moviehash': '0000000000020003',
          'moviebytesize': '131072',
          'languages': 'eng',
        });
        expect(request.headers['Api-Key'], 'user-api-key');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'attributes': {
                  'release': 'Sample.Movie.2025',
                  'language': 'eng',
                  'format': 'srt',
                  'files': [
                    {'file_id': 42, 'file_name': 'sample.srt'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );

    final results = await api.searchByHash(
      movieHash: '0000000000020003',
      movieByteSize: 131072,
      language: 'ENG',
    );
    expect(results.single.fileId, 42);
    api.close();
  });

  test('download logs in, obtains a secure link, and fetches the subtitle',
      () async {
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      baseUri: 'https://api.test/api/v1',
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/login':
            expect(jsonDecode(request.body), {
              'username': 'person',
              'password': 'secret',
            });
            expect(request.headers['Api-Key'], 'user-api-key');
            return http.Response(jsonEncode({'token': 'session-token'}), 200);
          case '/api/v1/download':
            expect(request.headers['Authorization'], 'Bearer session-token');
            expect(jsonDecode(request.body), {'file_id': 42});
            return http.Response(
              jsonEncode({
                'link': 'https://dl.opensubtitles.com/files/42',
                'file_name': 'sample.srt',
              }),
              200,
            );
          case '/files/42':
            return http.Response(
              '1\n00:00:01,000 --> 00:00:02,000\nHello',
              200,
            );
          default:
            fail('Unexpected OpenSubtitles request: ${request.url.path}');
        }
      }),
    );

    final result = await api.download(
      fileId: 42,
      username: 'person',
      password: 'secret',
    );
    expect(result.fileName, 'sample.srt');
    expect(result.contents, contains('Hello'));
    api.close();
  });

  test('rejects invalid language codes before issuing a request', () async {
    var requestCount = 0;
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      client: MockClient((_) async {
        requestCount++;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      api.search(query: 'Movie', language: 'english'),
      throwsFormatException,
    );
    expect(requestCount, 0);
    api.close();
  });

  test('rejects invalid hash parameters before issuing a request', () async {
    var requestCount = 0;
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      client: MockClient((_) async {
        requestCount++;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      api.searchByHash(
        movieHash: 'not-a-hash',
        movieByteSize: 100,
        language: 'eng',
      ),
      throwsFormatException,
    );
    await expectLater(
      api.searchByHash(
        movieHash: '0000000000000000',
        movieByteSize: 0,
        language: 'eng',
      ),
      throwsFormatException,
    );
    expect(requestCount, 0);
    api.close();
  });

  test('rejects download URLs that are not on OpenSubtitles HTTPS hosts',
      () async {
    final api = OpenSubtitlesApi(
      apiKey: 'user-api-key',
      baseUri: 'https://api.test/api/v1',
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          return http.Response(jsonEncode({'token': 'token'}), 200);
        }
        return http.Response(
          jsonEncode({
            'link': 'http://example.test/unsafe.srt',
            'file_name': 'unsafe.srt',
          }),
          200,
        );
      }),
    );

    await expectLater(
      api.download(fileId: 1, username: 'person', password: 'secret'),
      throwsFormatException,
    );
    api.close();
  });
}
