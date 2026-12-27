import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class RemoteSubtitleLoader {
  RemoteSubtitleLoader({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const maximumSubtitleBytes = 16 * 1024 * 1024;
  static const _supportedExtensions = {'srt', 'vtt', 'ass', 'ssa'};
  static const _requestTimeout = Duration(seconds: 30);

  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<String> load(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        !uri.hasAuthority ||
        uri.host.isEmpty) {
      throw const FormatException('Enter a valid HTTP or HTTPS subtitle URL.');
    }
    final extension =
        path.extension(uri.path).toLowerCase().replaceFirst('.', '');
    if (!_supportedExtensions.contains(extension)) {
      throw const FormatException(
        'Subtitle URLs must end in .srt, .vtt, .ass, or .ssa.',
      );
    }

    final response =
        await _client.send(http.Request('GET', uri)).timeout(_requestTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Remote subtitle request returned HTTP ${response.statusCode}.',
        uri: uri,
      );
    }
    final contentLength = int.tryParse(
      response.headers[HttpHeaders.contentLengthHeader] ?? '',
    );
    if (contentLength != null && contentLength > maximumSubtitleBytes) {
      throw const FormatException('Remote subtitle exceeds the 16 MiB limit.');
    }

    final bytes = BytesBuilder(copy: false);
    var totalBytes = 0;
    await for (final chunk in response.stream.timeout(_requestTimeout)) {
      totalBytes += chunk.length;
      if (totalBytes > maximumSubtitleBytes) {
        throw const FormatException(
          'Remote subtitle exceeds the 16 MiB limit.',
        );
      }
      bytes.add(chunk);
    }
    if (totalBytes == 0) {
      throw const FormatException('Remote subtitle is empty.');
    }
    return utf8.decode(bytes.takeBytes(), allowMalformed: false);
  }
}
