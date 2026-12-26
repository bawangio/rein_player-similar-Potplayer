import 'dart:convert';

import 'package:http/http.dart' as http;

class OpenSubtitleSearchResult {
  const OpenSubtitleSearchResult({
    required this.release,
    required this.language,
    required this.format,
    required this.downloadCount,
    required this.fileId,
    required this.fileName,
  });

  final String release;
  final String language;
  final String format;
  final int downloadCount;
  final int fileId;
  final String fileName;
}

class OpenSubtitleDownload {
  const OpenSubtitleDownload({
    required this.fileName,
    required this.contents,
  });

  final String fileName;
  final String contents;
}

class OpenSubtitlesApi {
  OpenSubtitlesApi({
    required this.apiKey,
    http.Client? client,
    this.baseUri = _defaultBaseUri,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const _defaultBaseUri = 'https://api.opensubtitles.com/api/v1';
  static const _userAgent = 'ReinPlayer subtitle client';
  static const _maximumSubtitleBytes = 16 * 1024 * 1024;

  final String apiKey;
  final http.Client _client;
  final bool _ownsClient;
  final String baseUri;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<List<OpenSubtitleSearchResult>> search({
    required String query,
    required String language,
  }) async {
    final trimmedQuery = query.trim();
    final trimmedLanguage = language.trim();
    if (trimmedQuery.isEmpty) {
      throw const FormatException('Enter a title to search.');
    }
    _validateLanguage(trimmedLanguage);
    _requireApiKey();
    final uri = Uri.parse('$baseUri/subtitles').replace(
      queryParameters: {
        'query': trimmedQuery,
        'languages': trimmedLanguage.toLowerCase(),
      },
    );
    final response = await _client.get(uri, headers: _headers);
    return _parseSearchResults(response, trimmedLanguage);
  }

  Future<List<OpenSubtitleSearchResult>> searchByHash({
    required String movieHash,
    required int movieByteSize,
    required String language,
  }) async {
    final trimmedHash = movieHash.trim().toLowerCase();
    final trimmedLanguage = language.trim();
    if (!RegExp(r'^[0-9a-f]{16}$').hasMatch(trimmedHash)) {
      throw const FormatException(
        'The media file hash must be 16 hexadecimal characters.',
      );
    }
    if (movieByteSize < 1) {
      throw const FormatException('The media file size must be positive.');
    }
    _validateLanguage(trimmedLanguage);
    _requireApiKey();
    final uri = Uri.parse('$baseUri/subtitles').replace(
      queryParameters: {
        'moviehash': trimmedHash,
        'moviebytesize': movieByteSize.toString(),
        'languages': trimmedLanguage.toLowerCase(),
      },
    );
    final response = await _client.get(uri, headers: _headers);
    return _parseSearchResults(response, trimmedLanguage);
  }

  List<OpenSubtitleSearchResult> _parseSearchResults(
    http.Response response,
    String fallbackLanguage,
  ) {
    _requireSuccess(response);
    final body = _decodeObject(response.bodyBytes);
    final data = body['data'];
    if (data is! List) {
      throw const FormatException(
          'OpenSubtitles returned an invalid result list.');
    }

    final results = <OpenSubtitleSearchResult>[];
    for (final item in data) {
      if (item is! Map) continue;
      final attributes = item['attributes'];
      if (attributes is! Map) continue;
      final files = attributes['files'];
      if (files is! List || files.isEmpty || files.first is! Map) continue;
      final file = files.first as Map;
      final fileId = _intValue(file['file_id']);
      if (fileId == null || fileId <= 0) continue;
      results.add(
        OpenSubtitleSearchResult(
          release: _stringValue(attributes['release'], 'Unknown release'),
          language: _stringValue(attributes['language'], fallbackLanguage),
          format: _stringValue(attributes['format'], 'srt'),
          downloadCount: _intValue(attributes['download_count']) ?? 0,
          fileId: fileId,
          fileName: _stringValue(file['file_name'], 'subtitle.srt'),
        ),
      );
    }
    return results;
  }

  static void _validateLanguage(String language) {
    if (!RegExp(r'^[A-Za-z]{3}$').hasMatch(language)) {
      throw const FormatException(
        'Use a three-letter OpenSubtitles language code, such as eng or spa.',
      );
    }
  }

  Future<OpenSubtitleDownload> download({
    required int fileId,
    required String username,
    required String password,
  }) async {
    _requireApiKey();
    if (fileId <= 0) {
      throw const FormatException(
          'The selected subtitle has an invalid file ID.');
    }
    if (username.trim().isEmpty || password.isEmpty) {
      throw const FormatException(
        'OpenSubtitles account credentials are required to download subtitles.',
      );
    }
    final loginResponse = await _client.post(
      Uri.parse('$baseUri/login'),
      headers: _headers,
      body: jsonEncode({'username': username.trim(), 'password': password}),
    );
    _requireSuccess(loginResponse);
    final loginBody = _decodeObject(loginResponse.bodyBytes);
    final token = loginBody['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException(
        'OpenSubtitles login did not return an authentication token.',
      );
    }

    final downloadResponse = await _client.post(
      Uri.parse('$baseUri/download'),
      headers: {
        ..._headers,
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'file_id': fileId}),
    );
    _requireSuccess(downloadResponse);
    final downloadBody = _decodeObject(downloadResponse.bodyBytes);
    final link = downloadBody['link'];
    final downloadUri = link is String ? Uri.tryParse(link) : null;
    if (downloadUri == null ||
        downloadUri.scheme != 'https' ||
        downloadUri.host.isEmpty ||
        downloadUri.userInfo.isNotEmpty ||
        !(downloadUri.host == 'opensubtitles.com' ||
            downloadUri.host.endsWith('.opensubtitles.com'))) {
      throw const FormatException(
        'OpenSubtitles returned an unsupported download URL.',
      );
    }

    final fileResponse = await _client.get(downloadUri);
    _requireSuccess(fileResponse);
    if (fileResponse.bodyBytes.isEmpty ||
        fileResponse.bodyBytes.length > _maximumSubtitleBytes) {
      throw const FormatException(
        'The downloaded subtitle is empty or exceeds the 16 MiB limit.',
      );
    }
    final fileName = _stringValue(downloadBody['file_name'], 'subtitle.srt')
        .split(RegExp(r'[/\\]'))
        .last;
    return OpenSubtitleDownload(
      fileName: fileName,
      contents: utf8.decode(fileResponse.bodyBytes, allowMalformed: false),
    );
  }

  Map<String, String> get _headers => {
        'Api-Key': apiKey,
        'User-Agent': _userAgent,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  void _requireApiKey() {
    if (apiKey.trim().isEmpty) {
      throw StateError(
        'Add your OpenSubtitles API key in Subtitle API Settings.',
      );
    }
  }

  static void _requireSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'OpenSubtitles returned HTTP ${response.statusCode}.',
      );
    }
  }

  static Map<String, dynamic> _decodeObject(List<int> bytes) {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('OpenSubtitles returned invalid JSON.');
    }
    return decoded;
  }

  static String _stringValue(Object? value, String fallback) =>
      value is String && value.isNotEmpty ? value : fallback;

  static int? _intValue(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
