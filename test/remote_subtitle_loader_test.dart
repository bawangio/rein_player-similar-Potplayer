import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rein_player/utils/helpers/remote_subtitle_loader.dart';

void main() {
  test('downloads a supported subtitle URL', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/media/movie.srt');
      return http.Response('1\n00:00:01,000 --> 00:00:02,000\nHello\n', 200);
    });
    final loader = RemoteSubtitleLoader(client: client);

    expect(
      await loader.load('https://example.test/media/movie.srt?token=private'),
      '1\n00:00:01,000 --> 00:00:02,000\nHello\n',
    );

    loader.close();
    client.close();
  });

  test('rejects non-HTTP and unsupported subtitle URLs', () async {
    final client = MockClient((_) async {
      fail('Invalid URLs must not issue a request.');
    });
    final loader = RemoteSubtitleLoader(client: client);

    await expectLater(
      loader.load('file:///tmp/subtitle.srt'),
      throwsFormatException,
    );
    await expectLater(
      loader.load('https://example.test/movie.mp4'),
      throwsFormatException,
    );

    loader.close();
    client.close();
  });

  test('rejects failed and oversized subtitle responses', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('.ssa')) {
        return http.Response('not found', 404);
      }
      return http.Response(
        'subtitle',
        200,
        headers: {
          'content-length': '${RemoteSubtitleLoader.maximumSubtitleBytes + 1}',
        },
      );
    });
    final loader = RemoteSubtitleLoader(client: client);

    await expectLater(
      loader.load('https://example.test/missing.ssa'),
      throwsA(isA<HttpException>()),
    );
    await expectLater(
      loader.load('https://example.test/large.vtt'),
      throwsFormatException,
    );

    loader.close();
    client.close();
  });
}
