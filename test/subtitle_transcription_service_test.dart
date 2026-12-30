import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rein_player/utils/helpers/subtitle_transcription_service.dart';

void main() {
  test('ffprobe audio streams preserve language and track ordering', () {
    final streams = SubtitleTranscriptionService.parseAudioStreams(
      '{"streams":[{"index":1,"codec_name":"aac","tags":'
      '{"language":"eng","title":"Main"}},'
      '{"index":3,"codec_name":"ac3","tags":{"language":"jpn"}}]}',
    );

    expect(streams, hasLength(2));
    expect(streams.first.audioIndex, 0);
    expect(streams.first.streamIndex, 1);
    expect(streams.first.language, 'eng');
    expect(streams.first.title, 'Main');
    expect(streams.last.audioIndex, 1);
    expect(streams.last.label, contains('ac3'));
  });

  test('custom CLI arguments substitute paths without shell parsing', () {
    final args = SubtitleTranscriptionService.parseArgumentTemplate(
      '--input\n{input}\n--output\n{output}\n--model\n{model}\n'
      '--language\n{language}',
      inputPath: '/tmp/video with spaces.mp3',
      outputBase: '/tmp/generated',
      modelPath: '/models/whisper.bin',
      language: 'id',
    );

    expect(args, [
      '--input',
      '/tmp/video with spaces.mp3',
      '--output',
      '/tmp/generated',
      '--model',
      '/models/whisper.bin',
      '--language',
      'id',
    ]);
  });

  test('English-only Whisper models reject non-English language codes',
      () async {
    await expectLater(
      const SubtitleTranscriptionService().runWhisperCpp(
        executable: 'whisper-cli',
        modelPath: '/models/ggml-tiny.en.bin',
        audioPath: '/tmp/audio.wav',
        outputBase: '/tmp/output',
        language: 'id',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('live subtitle cues are offset and serialized in media time', () {
    final cues = SubtitleTranscriptionService.parseSrtCues(
      '1\n00:00:00,500 --> 00:00:01,250\nHello\n',
      offset: const Duration(seconds: 10),
    );

    expect(cues.single.startMilliseconds, 10500);
    expect(cues.single.endMilliseconds, 11250);
    expect(
      SubtitleTranscriptionService.serializeSrtCues(cues),
      '1\n00:00:10,500 --> 00:00:11,250\nHello\n',
    );
  });

  test('OpenAI transcription uploads audio and requests SRT output', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'subtitle-transcription-test-',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));
    final audioFile = File('${tempDirectory.path}/sample.mp3');
    await audioFile.writeAsBytes([1, 2, 3, 4]);
    var sawMultipart = false;
    final api = OpenAiTranscriptionApi(
      apiKey: 'user-token',
      client: MockClient((request) async {
        expect(request.url.path, '/v1/audio/transcriptions');
        expect(request.headers['authorization'], 'Bearer user-token');
        expect(
            request.headers['content-type'], startsWith('multipart/form-data'));
        sawMultipart = true;
        return http.Response(
          '1\n00:00:00,000 --> 00:00:01,000\nHello\n',
          200,
        );
      }),
    );
    addTearDown(api.close);

    final result = await api.transcribe(audioPath: audioFile.path);
    expect(sawMultipart, isTrue);
    expect(result, contains('Hello'));
  });

  test('OpenAI transcription rejects oversized audio before upload', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'subtitle-transcription-test-',
    );
    addTearDown(() => tempDirectory.delete(recursive: true));
    final audioFile = File('${tempDirectory.path}/large.mp3');
    await audioFile.writeAsBytes(
      List<int>.filled(
        SubtitleTranscriptionService.maximumRemoteAudioBytes + 1,
        0,
      ),
    );
    var requested = false;
    final api = OpenAiTranscriptionApi(
      apiKey: 'user-token',
      client: MockClient((_) async {
        requested = true;
        return http.Response('', 200);
      }),
    );
    addTearDown(api.close);

    await expectLater(
      api.transcribe(audioPath: audioFile.path),
      throwsA(isA<FormatException>()),
    );
    expect(requested, isFalse);
  });
}
