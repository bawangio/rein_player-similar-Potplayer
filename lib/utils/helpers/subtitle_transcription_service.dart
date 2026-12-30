import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:rein_player/utils/helpers/subtitle_document.dart';

class SubtitleTranscriptionService {
  const SubtitleTranscriptionService();

  static const maximumRemoteAudioBytes = 24 * 1024 * 1024;
  static const defaultLiveChunkDuration = Duration(seconds: 5);
  static const liveChunkOverlap = Duration(milliseconds: 700);
  static const maximumAudioStreamIndex = 99;
  static const whisperModelVariants = [
    'tiny',
    'tiny.en',
    'base',
    'base.en',
    'small',
    'small.en',
    'medium',
    'medium.en',
    'large',
    'large-v1',
    'large-v2',
    'large-v3',
    'large-v3-turbo',
  ];
  static const whisperLanguages = <SubtitleTranscriptionLanguage>[
    SubtitleTranscriptionLanguage('auto', 'Auto'),
    SubtitleTranscriptionLanguage('en', 'English'),
    SubtitleTranscriptionLanguage('zh', 'Chinese'),
    SubtitleTranscriptionLanguage('de', 'German'),
    SubtitleTranscriptionLanguage('es', 'Spanish'),
    SubtitleTranscriptionLanguage('ru', 'Russian'),
    SubtitleTranscriptionLanguage('ko', 'Korean'),
    SubtitleTranscriptionLanguage('fr', 'French'),
    SubtitleTranscriptionLanguage('ja', 'Japanese'),
    SubtitleTranscriptionLanguage('pt', 'Portuguese'),
    SubtitleTranscriptionLanguage('tr', 'Turkish'),
    SubtitleTranscriptionLanguage('pl', 'Polish'),
    SubtitleTranscriptionLanguage('ca', 'Catalan'),
    SubtitleTranscriptionLanguage('nl', 'Dutch'),
    SubtitleTranscriptionLanguage('ar', 'Arabic'),
    SubtitleTranscriptionLanguage('sv', 'Swedish'),
    SubtitleTranscriptionLanguage('it', 'Italian'),
    SubtitleTranscriptionLanguage('id', 'Indonesian'),
    SubtitleTranscriptionLanguage('hi', 'Hindi'),
    SubtitleTranscriptionLanguage('fi', 'Finnish'),
    SubtitleTranscriptionLanguage('vi', 'Vietnamese'),
    SubtitleTranscriptionLanguage('he', 'Hebrew'),
    SubtitleTranscriptionLanguage('uk', 'Ukrainian'),
    SubtitleTranscriptionLanguage('el', 'Greek'),
    SubtitleTranscriptionLanguage('ms', 'Malay'),
    SubtitleTranscriptionLanguage('cs', 'Czech'),
    SubtitleTranscriptionLanguage('ro', 'Romanian'),
    SubtitleTranscriptionLanguage('da', 'Danish'),
    SubtitleTranscriptionLanguage('hu', 'Hungarian'),
    SubtitleTranscriptionLanguage('ta', 'Tamil'),
    SubtitleTranscriptionLanguage('no', 'Norwegian'),
    SubtitleTranscriptionLanguage('th', 'Thai'),
    SubtitleTranscriptionLanguage('ur', 'Urdu'),
    SubtitleTranscriptionLanguage('hr', 'Croatian'),
    SubtitleTranscriptionLanguage('bg', 'Bulgarian'),
    SubtitleTranscriptionLanguage('lt', 'Lithuanian'),
    SubtitleTranscriptionLanguage('mi', 'Maori'),
    SubtitleTranscriptionLanguage('ml', 'Malayalam'),
    SubtitleTranscriptionLanguage('cy', 'Welsh'),
    SubtitleTranscriptionLanguage('sk', 'Slovak'),
    SubtitleTranscriptionLanguage('te', 'Telugu'),
    SubtitleTranscriptionLanguage('fa', 'Persian'),
    SubtitleTranscriptionLanguage('lv', 'Latvian'),
    SubtitleTranscriptionLanguage('bn', 'Bengali'),
    SubtitleTranscriptionLanguage('sr', 'Serbian'),
    SubtitleTranscriptionLanguage('az', 'Azerbaijani'),
    SubtitleTranscriptionLanguage('sl', 'Slovenian'),
    SubtitleTranscriptionLanguage('kn', 'Kannada'),
    SubtitleTranscriptionLanguage('et', 'Estonian'),
    SubtitleTranscriptionLanguage('mk', 'Macedonian'),
    SubtitleTranscriptionLanguage('eu', 'Basque'),
    SubtitleTranscriptionLanguage('is', 'Icelandic'),
    SubtitleTranscriptionLanguage('hy', 'Armenian'),
    SubtitleTranscriptionLanguage('ne', 'Nepali'),
    SubtitleTranscriptionLanguage('mn', 'Mongolian'),
    SubtitleTranscriptionLanguage('bs', 'Bosnian'),
    SubtitleTranscriptionLanguage('kk', 'Kazakh'),
    SubtitleTranscriptionLanguage('sq', 'Albanian'),
    SubtitleTranscriptionLanguage('sw', 'Swahili'),
    SubtitleTranscriptionLanguage('gl', 'Galician'),
    SubtitleTranscriptionLanguage('mr', 'Marathi'),
    SubtitleTranscriptionLanguage('pa', 'Punjabi'),
    SubtitleTranscriptionLanguage('si', 'Sinhala'),
    SubtitleTranscriptionLanguage('km', 'Khmer'),
    SubtitleTranscriptionLanguage('sn', 'Shona'),
    SubtitleTranscriptionLanguage('yo', 'Yoruba'),
    SubtitleTranscriptionLanguage('so', 'Somali'),
    SubtitleTranscriptionLanguage('af', 'Afrikaans'),
    SubtitleTranscriptionLanguage('oc', 'Occitan'),
    SubtitleTranscriptionLanguage('ka', 'Georgian'),
    SubtitleTranscriptionLanguage('be', 'Belarusian'),
    SubtitleTranscriptionLanguage('tg', 'Tajik'),
    SubtitleTranscriptionLanguage('sd', 'Sindhi'),
    SubtitleTranscriptionLanguage('gu', 'Gujarati'),
    SubtitleTranscriptionLanguage('am', 'Amharic'),
    SubtitleTranscriptionLanguage('yi', 'Yiddish'),
    SubtitleTranscriptionLanguage('lo', 'Lao'),
    SubtitleTranscriptionLanguage('uz', 'Uzbek'),
    SubtitleTranscriptionLanguage('fo', 'Faroese'),
    SubtitleTranscriptionLanguage('ht', 'Haitian Creole'),
    SubtitleTranscriptionLanguage('ps', 'Pashto'),
    SubtitleTranscriptionLanguage('tk', 'Turkmen'),
    SubtitleTranscriptionLanguage('nn', 'Nynorsk'),
    SubtitleTranscriptionLanguage('mt', 'Maltese'),
    SubtitleTranscriptionLanguage('sa', 'Sanskrit'),
    SubtitleTranscriptionLanguage('lb', 'Luxembourgish'),
    SubtitleTranscriptionLanguage('my', 'Myanmar'),
    SubtitleTranscriptionLanguage('bo', 'Tibetan'),
    SubtitleTranscriptionLanguage('tl', 'Tagalog'),
    SubtitleTranscriptionLanguage('mg', 'Malagasy'),
    SubtitleTranscriptionLanguage('as', 'Assamese'),
    SubtitleTranscriptionLanguage('tt', 'Tatar'),
    SubtitleTranscriptionLanguage('haw', 'Hawaiian'),
    SubtitleTranscriptionLanguage('ln', 'Lingala'),
    SubtitleTranscriptionLanguage('ha', 'Hausa'),
    SubtitleTranscriptionLanguage('ba', 'Bashkir'),
    SubtitleTranscriptionLanguage('jw', 'Javanese'),
    SubtitleTranscriptionLanguage('su', 'Sundanese'),
    SubtitleTranscriptionLanguage('yue', 'Cantonese'),
  ];

  Future<List<SubtitleAudioStream>> listAudioStreams({
    required String mediaPath,
  }) async {
    final mediaFile = File(mediaPath);
    if (mediaPath.trim().isEmpty || !await mediaFile.exists()) {
      throw const FormatException('Choose an existing local media file.');
    }
    final result = await Process.run(
      'ffprobe',
      [
        '-v',
        'error',
        '-select_streams',
        'a',
        '-show_entries',
        'stream=index,codec_name:stream_tags=language,title',
        '-of',
        'json',
        mediaPath,
      ],
      runInShell: false,
    );
    if (result.exitCode != 0) {
      throw StateError(
        'ffprobe could not list audio streams: ${_shortError(result.stderr)}',
      );
    }
    return parseAudioStreams(result.stdout as String);
  }

  static List<SubtitleAudioStream> parseAudioStreams(String json) {
    final decoded = jsonDecode(json);
    final streams = decoded is Map ? decoded['streams'] : null;
    if (streams is! List) {
      throw const FormatException('ffprobe returned an invalid stream list.');
    }
    final audioStreams = <SubtitleAudioStream>[];
    for (final stream in streams) {
      if (stream is! Map || stream['index'] is! int) continue;
      final tags = stream['tags'];
      audioStreams.add(
        SubtitleAudioStream(
          audioIndex: audioStreams.length,
          streamIndex: stream['index'] as int,
          codec: stream['codec_name'] is String
              ? stream['codec_name'] as String
              : '',
          language: tags is Map && tags['language'] is String
              ? tags['language'] as String
              : '',
          title: tags is Map && tags['title'] is String
              ? tags['title'] as String
              : '',
        ),
      );
    }
    return audioStreams;
  }

  Future<String> extractAudio({
    required String mediaPath,
    required String outputPath,
    int? audioStreamIndex,
  }) async {
    _validateAudioStreamIndex(audioStreamIndex);
    final result = await Process.run(
      'ffmpeg',
      [
        '-nostdin',
        '-v',
        'error',
        '-i',
        mediaPath,
        if (audioStreamIndex != null) ...['-map', '0:a:$audioStreamIndex'],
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

  Future<String> extractAudioSegment({
    required String mediaPath,
    required String outputPath,
    required Duration start,
    required Duration duration,
    int audioStreamIndex = 0,
  }) async {
    if (start.isNegative || duration <= Duration.zero) {
      throw RangeError('Audio segment start and duration must be positive.');
    }
    _validateAudioStreamIndex(audioStreamIndex);
    final result = await Process.run(
      'ffmpeg',
      [
        '-nostdin',
        '-v',
        'error',
        '-ss',
        (start.inMilliseconds / 1000).toStringAsFixed(3),
        '-i',
        mediaPath,
        '-t',
        (duration.inMilliseconds / 1000).toStringAsFixed(3),
        '-map',
        '0:a:$audioStreamIndex',
        '-vn',
        '-ac',
        '1',
        '-ar',
        '16000',
        '-c:a',
        'pcm_s16le',
        '-y',
        outputPath,
      ],
      runInShell: false,
    );
    if (result.exitCode != 0) {
      throw StateError(
        'ffmpeg could not capture the audio segment: '
        '${_shortError(result.stderr)}',
      );
    }

    final file = File(outputPath);
    if (!await file.exists() || await file.length() == 0) {
      throw StateError('ffmpeg produced an empty audio segment.');
    }

    return outputPath;
  }

  static void _validateAudioStreamIndex(int? index) {
    if (index != null && (index < 0 || index > maximumAudioStreamIndex)) {
      throw RangeError.range(
        index,
        0,
        maximumAudioStreamIndex,
        'audioStreamIndex',
      );
    }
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
    if (RegExp(r'\.en(?:\.|$)', caseSensitive: false).hasMatch(modelPath) &&
        language != 'auto' &&
        language != 'en') {
      throw const FormatException(
        'English-only Whisper models require English or Auto language.',
      );
    }
    if (!await File(modelPath).exists()) {
      throw const FormatException('Choose an existing whisper.cpp model file.');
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
    String language = 'auto',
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
      language: language,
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
    String language = 'auto',
  }) {
    return [
      for (final line in template.split('\n'))
        if (line.trim().isNotEmpty)
          line
              .trim()
              .replaceAll('{input}', inputPath)
              .replaceAll('{output}', outputBase)
              .replaceAll('{model}', modelPath)
              .replaceAll('{language}', language),
    ];
  }

  static List<TranscribedSubtitleCue> parseSrtCues(
    String contents, {
    Duration offset = Duration.zero,
  }) {
    final document = SubtitleDocument.parse(
      contents,
      format: SubtitleDocumentFormat.srt,
    );
    return [
      for (final cue in document.cues)
        if (cue.text.trim().isNotEmpty)
          TranscribedSubtitleCue(
            startMilliseconds: cue.startMilliseconds + offset.inMilliseconds,
            endMilliseconds: cue.endMilliseconds + offset.inMilliseconds,
            text: cue.text.trim(),
          ),
    ];
  }

  static String serializeSrtCues(Iterable<TranscribedSubtitleCue> cues) {
    final sorted = cues.toList()
      ..sort((left, right) =>
          left.startMilliseconds.compareTo(right.startMilliseconds));
    final output = <String>[];
    var index = 1;
    for (final cue in sorted) {
      if (cue.text.trim().isEmpty ||
          cue.startMilliseconds < 0 ||
          cue.endMilliseconds <= cue.startMilliseconds) {
        continue;
      }
      output
        ..add('$index')
        ..add(
          '${_formatSrtTimestamp(cue.startMilliseconds)} --> '
          '${_formatSrtTimestamp(cue.endMilliseconds)}',
        )
        ..add(cue.text.trim())
        ..add('');
      index++;
    }
    return output.join('\n');
  }

  static String _formatSrtTimestamp(int milliseconds) {
    final hours = milliseconds ~/ 3600000;
    final minutes = (milliseconds ~/ 60000) % 60;
    final seconds = (milliseconds ~/ 1000) % 60;
    final fraction = milliseconds % 1000;
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(hours)}:${twoDigits(minutes)}:'
        '${twoDigits(seconds)},${fraction.toString().padLeft(3, '0')}';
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

class SubtitleTranscriptionLanguage {
  const SubtitleTranscriptionLanguage(this.code, this.name);

  final String code;
  final String name;
}

class SubtitleAudioStream {
  const SubtitleAudioStream({
    required this.audioIndex,
    required this.streamIndex,
    required this.codec,
    required this.language,
    required this.title,
  });

  final int audioIndex;
  final int streamIndex;
  final String codec;
  final String language;
  final String title;

  String get label {
    final details = [
      if (title.isNotEmpty) title,
      if (language.isNotEmpty) language,
      if (codec.isNotEmpty) codec,
    ];
    final description = details.isEmpty ? 'Audio' : details.join(' · ');
    return 'Audio ${audioIndex + 1} (stream $streamIndex, $description)';
  }
}

class TranscribedSubtitleCue {
  const TranscribedSubtitleCue({
    required this.startMilliseconds,
    required this.endMilliseconds,
    required this.text,
  });

  final int startMilliseconds;
  final int endMilliseconds;
  final String text;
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
