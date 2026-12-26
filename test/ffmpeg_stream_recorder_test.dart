import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/tools/helpers/ffmpeg_stream_recorder.dart';

void main() {
  test('mpv keeps native recording unless FFmpeg options are selected', () {
    bool shouldUse({
      FfmpegVideoRecordingCodec codec = FfmpegVideoRecordingCodec.streamCopy,
      FfmpegRecordingSegmentDuration segment =
          FfmpegRecordingSegmentDuration.off,
      bool audioOnly = false,
      PlaybackBackendKind backend = PlaybackBackendKind.mpv,
    }) =>
        FfmpegStreamRecorder.shouldUseFfmpegForVideoRecording(
          backend: backend,
          videoCodec: codec,
          segmentDuration: segment,
          audioOnly: audioOnly,
        );

    expect(shouldUse(), isFalse);
    expect(shouldUse(codec: FfmpegVideoRecordingCodec.h264), isTrue);
    expect(
      shouldUse(segment: FfmpegRecordingSegmentDuration.oneHour),
      isTrue,
    );
    expect(shouldUse(audioOnly: true), isTrue);
    expect(shouldUse(backend: PlaybackBackendKind.gstreamer), isTrue);
  });

  test('local source recording starts at the playback position in real time',
      () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/video file.mkv',
      outputPath: '/tmp/recording.mkv',
      position: const Duration(milliseconds: 12345),
    );

    expect(arguments, containsAllInOrder(['-re', '-ss', '12.345', '-i']));
    expect(
        arguments,
        containsAllInOrder([
          '-map',
          '0:v:0?',
          '-map',
          '0:a?',
          '-c',
          'copy',
          '-f',
          'matroska',
          '/tmp/recording.mkv',
        ]));
  });

  test('network input is remuxed without input pacing or seek options', () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: 'https://media.example/video.m3u8',
      outputPath: '/tmp/recording.mkv',
      position: const Duration(seconds: 30),
    );

    expect(arguments, isNot(contains('-re')));
    expect(arguments, isNot(contains('-ss')));
    expect(arguments,
        containsAllInOrder(['-i', 'https://media.example/video.m3u8']));
  });

  test('audio-only recording maps just the source audio without encoding', () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mka',
      position: const Duration(seconds: 12),
      videoCodec: FfmpegVideoRecordingCodec.h264,
      audioOnly: true,
    );

    expect(
      arguments,
      containsAllInOrder([
        '-map',
        '0:a:0?',
        '-vn',
        '-c:a',
        'copy',
        '-f',
        'matroska',
        '/tmp/recording.mka',
      ]),
    );
    expect(arguments, isNot(contains('0:v:0?')));
    expect(arguments, isNot(contains('libx264')));
  });

  test('MPEG-4 recording re-encodes video at the documented bitrate', () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mkv',
      position: Duration.zero,
      videoCodec: FfmpegVideoRecordingCodec.mpeg4,
    );

    expect(
      arguments,
      containsAllInOrder([
        '-c:v',
        'mpeg4',
        '-b:v',
        '2000k',
        '-c:a',
        'copy',
        '-f',
        'matroska',
      ]),
    );
  });

  test('H.264 recording selects libx264 with a bounded speed and quality mode',
      () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mkv',
      position: Duration.zero,
      videoCodec: FfmpegVideoRecordingCodec.h264,
    );

    expect(
      arguments,
      containsAllInOrder([
        '-c:v',
        'libx264',
        '-preset',
        'veryfast',
        '-crf',
        '23',
        '-c:a',
        'copy',
      ]),
    );
  });

  test('hourly segmentation produces Matroska segments at keyframes', () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mkv',
      position: Duration.zero,
      videoCodec: FfmpegVideoRecordingCodec.h264,
      segmentDuration: FfmpegRecordingSegmentDuration.oneHour,
    );

    expect(
      arguments,
      containsAllInOrder([
        '-force_key_frames',
        'expr:gte(t,n_forced*3600)',
        '-f',
        'segment',
        '-segment_time',
        '3600',
        '-reset_timestamps',
        '1',
        '-segment_start_number',
        '0',
        '-segment_format',
        'matroska',
        '/tmp/recording-%03d.mkv',
      ]),
    );
  });

  test('stream-copy segmentation uses source keyframes without re-encoding',
      () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mkv',
      position: Duration.zero,
      segmentDuration: FfmpegRecordingSegmentDuration.oneHour,
    );

    expect(arguments, containsAllInOrder(['-c', 'copy', '-f', 'segment']));
    expect(arguments, isNot(contains('-force_key_frames')));
  });

  test('audio-only hourly segments do not require video keyframes', () {
    final arguments = FfmpegStreamRecorder.recordingArguments(
      source: '/media/input.mkv',
      outputPath: '/tmp/recording.mka',
      position: Duration.zero,
      videoCodec: FfmpegVideoRecordingCodec.h264,
      segmentDuration: FfmpegRecordingSegmentDuration.oneHour,
      audioOnly: true,
    );

    expect(arguments, containsAllInOrder(['-map', '0:a:0?', '-vn']));
    expect(
        arguments,
        containsAllInOrder([
          '-f',
          'segment',
          '-segment_time',
          '3600',
          '-segment_format',
          'matroska',
          '/tmp/recording-%03d.mka',
        ]));
    expect(arguments, isNot(contains('-force_key_frames')));
  });

  test('segment file discovery matches only this recording and sorts indices',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('rein-player-segments-');
    addTearDown(() => directory.delete(recursive: true));
    final outputPath = '${directory.path}/recording.mkv';
    for (final name in [
      'recording-1000.mkv',
      'recording-002.mkv',
      'recording-010.mkv',
      'recording-old.mkv',
      'other-001.mkv',
    ]) {
      await File('${directory.path}/$name').writeAsBytes([]);
    }

    final files = await FfmpegStreamRecorder.outputFilesForPath(
      outputPath: outputPath,
      segmentDuration: FfmpegRecordingSegmentDuration.oneHour,
    );

    expect(
      files.map((file) => file.uri.pathSegments.last),
      ['recording-002.mkv', 'recording-010.mkv', 'recording-1000.mkv'],
    );
  });
}
