import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:rein_player/core/playback_backend.dart';

class FfmpegStreamRecorder {
  Process? _process;
  StreamSubscription<String>? _stderrSubscription;
  final List<String> _stderrLines = [];
  String? _outputPath;
  bool _segmentHourly = false;

  bool get isRunning => _process != null;

  String get errorOutput => _stderrLines.join('\n');

  static bool shouldUseFfmpegForVideoRecording({
    required PlaybackBackendKind backend,
    required FfmpegVideoRecordingCodec videoCodec,
    required FfmpegRecordingSegmentDuration segmentDuration,
    required bool audioOnly,
  }) =>
      backend != PlaybackBackendKind.mpv ||
      audioOnly ||
      videoCodec != FfmpegVideoRecordingCodec.streamCopy ||
      segmentDuration != FfmpegRecordingSegmentDuration.off;

  Future<void> start({
    required String source,
    required String outputPath,
    required Duration position,
    FfmpegVideoRecordingCodec videoCodec = FfmpegVideoRecordingCodec.streamCopy,
    FfmpegRecordingSegmentDuration segmentDuration =
        FfmpegRecordingSegmentDuration.off,
    bool audioOnly = false,
  }) async {
    if (_process != null) {
      throw StateError('An FFmpeg source recording is already active.');
    }
    if (source.trim().isEmpty) {
      throw ArgumentError.value(
          source, 'source', 'A media source is required.');
    }

    _stderrLines.clear();
    final process = await Process.start(
      'ffmpeg',
      recordingArguments(
        source: source,
        outputPath: outputPath,
        position: position,
        videoCodec: videoCodec,
        segmentDuration: segmentDuration,
        audioOnly: audioOnly,
      ),
      runInShell: false,
    );
    _process = process;
    _stderrSubscription = process.stderr
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
      if (_stderrLines.length == 12) _stderrLines.removeAt(0);
      _stderrLines.add(line.length > 500 ? line.substring(0, 500) : line);
    });
    final startupExitCode = await Future.any<int?>([
      process.exitCode.then<int?>((code) => code),
      Future<void>.delayed(const Duration(milliseconds: 300))
          .then<int?>((_) => null),
    ]);
    if (startupExitCode != null) {
      _process = null;
      await _stderrSubscription?.cancel();
      _stderrSubscription = null;
      final details = errorOutput;
      throw ProcessException(
        'ffmpeg',
        recordingArguments(
          source: source,
          outputPath: outputPath,
          position: position,
          videoCodec: videoCodec,
          segmentDuration: segmentDuration,
          audioOnly: audioOnly,
        ),
        details.isEmpty
            ? 'FFmpeg exited with status $startupExitCode.'
            : details,
        startupExitCode,
      );
    }
    _outputPath = outputPath;
    _segmentHourly = segmentDuration == FfmpegRecordingSegmentDuration.oneHour;
  }

  Future<int> stop() async {
    final process = _process;
    if (process == null) {
      throw StateError('No FFmpeg source recording is active.');
    }
    _process = null;
    process.kill(ProcessSignal.sigint);
    try {
      return await process.exitCode.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      process.kill(ProcessSignal.sigkill);
      throw TimeoutException('FFmpeg did not finalize the recording in time.');
    } finally {
      await _stderrSubscription?.cancel();
      _stderrSubscription = null;
    }
  }

  Future<List<File>> outputFiles() async {
    final outputPath = _outputPath;
    if (outputPath == null) {
      throw StateError('No FFmpeg recording output is available.');
    }
    return outputFilesForPath(
      outputPath: outputPath,
      segmentDuration: _segmentHourly
          ? FfmpegRecordingSegmentDuration.oneHour
          : FfmpegRecordingSegmentDuration.off,
    );
  }

  static Future<List<File>> outputFilesForPath({
    required String outputPath,
    required FfmpegRecordingSegmentDuration segmentDuration,
  }) async {
    if (segmentDuration == FfmpegRecordingSegmentDuration.off) {
      return [File(outputPath)];
    }
    final expectedFile = File(outputPath);
    final fileName = expectedFile.uri.pathSegments.last;
    final extensionIndex = fileName.lastIndexOf('.');
    final stem =
        extensionIndex < 0 ? fileName : fileName.substring(0, extensionIndex);
    final extension =
        extensionIndex < 0 ? '' : fileName.substring(extensionIndex);
    final segmentName = RegExp(
      '^${RegExp.escape(stem)}-(\\d{3,})${RegExp.escape(extension)}\$',
    );
    final files = <File>[];
    await for (final entity in expectedFile.parent.list(followLinks: false)) {
      if (entity is File &&
          segmentName.hasMatch(entity.uri.pathSegments.last)) {
        files.add(entity);
      }
    }
    int segmentNumber(File file) {
      final match = segmentName.firstMatch(file.uri.pathSegments.last);
      if (match == null) {
        throw StateError('A matched FFmpeg segment lost its numeric index.');
      }
      return int.parse(match.group(1)!);
    }

    files.sort((first, second) => segmentNumber(first).compareTo(
          segmentNumber(second),
        ));
    return files;
  }

  static List<String> recordingArguments({
    required String source,
    required String outputPath,
    required Duration position,
    FfmpegVideoRecordingCodec videoCodec = FfmpegVideoRecordingCodec.streamCopy,
    FfmpegRecordingSegmentDuration segmentDuration =
        FfmpegRecordingSegmentDuration.off,
    bool audioOnly = false,
  }) {
    final uri = Uri.tryParse(source);
    final isLocalSource = uri == null || !uri.hasScheme || uri.scheme == 'file';
    final arguments = <String>[
      '-hide_banner',
      '-loglevel',
      'error',
      '-nostdin',
      '-y',
    ];
    if (isLocalSource) {
      arguments.add('-re');
      if (position > Duration.zero) {
        arguments
          ..add('-ss')
          ..add((position.inMilliseconds / 1000).toStringAsFixed(3));
      }
    }
    arguments.addAll(['-i', source]);
    if (audioOnly) {
      arguments.addAll([
        '-map',
        '0:a:0?',
        '-vn',
        '-c:a',
        'copy',
      ]);
    } else {
      arguments.addAll([
        '-map',
        '0:v:0?',
        '-map',
        '0:a?',
      ]);
      switch (videoCodec) {
        case FfmpegVideoRecordingCodec.streamCopy:
          arguments.addAll(['-c', 'copy']);
        case FfmpegVideoRecordingCodec.mpeg4:
          arguments.addAll([
            '-c:v',
            'mpeg4',
            '-b:v',
            '2000k',
            '-c:a',
            'copy',
          ]);
        case FfmpegVideoRecordingCodec.h264:
          arguments.addAll([
            '-c:v',
            'libx264',
            '-preset',
            'veryfast',
            '-crf',
            '23',
            '-c:a',
            'copy',
          ]);
      }
    }
    if (segmentDuration == FfmpegRecordingSegmentDuration.oneHour) {
      if (!audioOnly && videoCodec != FfmpegVideoRecordingCodec.streamCopy) {
        arguments.addAll([
          '-force_key_frames',
          'expr:gte(t,n_forced*3600)',
        ]);
      }
      return arguments
        ..addAll([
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
          outputPatternFor(outputPath, segmentDuration),
        ]);
    }
    return arguments..addAll(['-f', 'matroska', outputPath]);
  }

  static String outputPatternFor(
    String outputPath,
    FfmpegRecordingSegmentDuration segmentDuration,
  ) {
    if (segmentDuration == FfmpegRecordingSegmentDuration.off) {
      return outputPath;
    }
    final extensionIndex = outputPath.lastIndexOf('.');
    final separatorIndex = outputPath.lastIndexOf('/');
    if (extensionIndex <= separatorIndex) {
      return '$outputPath-%03d';
    }
    return '${outputPath.substring(0, extensionIndex)}-%03d'
        '${outputPath.substring(extensionIndex)}';
  }
}
