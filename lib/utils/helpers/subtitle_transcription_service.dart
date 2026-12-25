import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class SubtitleTranscriptionService {
  const SubtitleTranscriptionService();

  static const maximumRemoteAudioBytes = 24 * 1024 * 1024;

  Future<String> extractAudio({
    required String mediaPath,
    required String outputPath,
  }) async {
    final result = await Process.run(
      'ffmpeg',
      [
        '-nostdin',
        '-v',
        'error',
        '-i',
        mediaPath,
        '-vn',
        '-ac',
        '1',
        '-ar',
        '16000',
        '-b:a',
        '32k',
        '-y',
        outputPath,
      ],
      runInShell: false,
    );
    if (result.exitCode != 0) {
      throw StateError(
        'ffmpeg could not extract audio: ${_shortError(result.stderr)}',
      );
    }
    final file = File(outputPath);
    if (!await file.exists() || await file.length() == 0) {
      throw StateError('ffmpeg produced an empty audio file.');
    }
    return outputPath;
  }

  Future<String> runWhisperCpp({
    required String executable,
    required String modelPath,
    required String audioPath,
    required String outputBase,
    String language = 'auto',
  }) async {
    if (executable.trim().isEmpty || modelPath.trim().isEmpty) {
      throw const FormatException(
        'Configure the whisper.cpp executable and model file first.',
      );
    }
    final args = [
      '-m',
      modelPath,
      '-f',
      audioPath,
      '--output-srt',
      '--output-file',
      outputBase,
      if (language != 'auto') ...['-l', language],
    ];
    await _runProcess(executable, args);
    return _readSrt('$outputBase.srt');
  }

  Future<String> runCustomCli({
    required String executable,
    required String argumentTemplate,
    required String audioPath,
    required String outputBase,
    String modelPath = '',
  }) async {
    if (executable.trim().isEmpty) {
      throw const FormatException('Configure the local CLI executable first.');
    }
    if (!argumentTemplate.contains('{input}') ||
        !argumentTemplate.contains('{output}')) {
      throw const FormatException(
        'Custom CLI arguments must include {input} and {output}.',
      );
    }
    final args = parseArgumentTemplate(
      argumentTemplate,
      inputPath: audioPath,
      outputBase: outputBase,
      modelPath: modelPath,
    );
    if (args.isEmpty) {
      throw const FormatException('Enter one command argument per line.');
    }
    await _runProcess(executable, args);
    return _readSrt('$outputBase.srt');
  }

  static List<String> parseArgumentTemplate(
    String template, {
    required String inputPath,
    required String outputBase,
    required String modelPath,
  }) {
    return [
      for (final line in template.split('\n'))
        if (line.trim().isNotEmpty)
          line
              .trim()
              .replaceAll('{input}', inputPath)
              .replaceAll('{output}', outputBase)
              .replaceAll('{model}', modelPath),
    ];
  }

  static Future<String> _readSrt(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw StateError('The transcription engine did not create an SRT file.');
    }
    final contents = await file.readAsString();
    if (contents.trim().isEmpty) {
      throw StateError('The transcription engine returned an empty subtitle.');
    }
    return contents;
  }

  static Future<void> _runProcess(
    String executable,
    List<String> arguments,
  ) async {
    final result = await Process.run(
      executable,
      arguments,
      runInShell: false,
    );
    if (result.exitCode != 0) {
      throw StateError(
        'Transcription command failed: ${_shortError(result.stderr)}',
      );
    }
  }

  static String _shortError(Object? error) {
    final message = error?.toString().trim() ?? '';
    if (message.isEmpty) return 'No error details were provided.';
    return message.length <= 500 ? message : '${message.substring(0, 500)}…';
  }
}

class OpenAiTranscriptionApi {
  OpenAiTranscriptionApi({
    required this.apiKey,
    http.Client? client,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final String apiKey;
  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<String> transcribe({
    required String audioPath,
    String language = 'auto',
  }) async {
    if (apiKey.trim().isEmpty) {
      throw const FormatException('Enter an OpenAI API key.');
    }
    final audio = File(audioPath);
    final size = await audio.length();
    if (size == 0 ||
        size > SubtitleTranscriptionService.maximumRemoteAudioBytes) {
      throw const FormatException(
        'Remote audio must be between 1 byte and 24 MiB.',
      );
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.openai.com/v1/audio/transcriptions'),
    )
      ..headers['Authorization'] = 'Bearer ${apiKey.trim()}'
      ..fields['model'] = 'whisper-1'
      ..fields['response_format'] = 'srt'
      ..files.add(await http.MultipartFile.fromPath('file', audioPath));
    if (language != 'auto') request.fields['language'] = language;

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String details;
      try {
        final decoded = jsonDecode(response.body);
        final error = decoded is Map ? decoded['error'] : null;
        details = error is Map ? (error['message']?.toString() ?? '') : '';
      } on FormatException {
        details = '';
      }
      throw StateError(
        'OpenAI transcription returned HTTP ${response.statusCode}'
        '${details.isEmpty ? '.' : ': $details'}',
      );
    }
    if (response.body.trim().isEmpty) {
      throw const FormatException('OpenAI returned an empty subtitle.');
    }
    return response.body;
  }
}
