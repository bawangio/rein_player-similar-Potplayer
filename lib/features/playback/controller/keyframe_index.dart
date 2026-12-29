import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

List<Duration> parseKeyframeTimestamps(String output) {
  final timestamps = <int>{};
  for (final line in output.split(RegExp(r'\r?\n'))) {
    final seconds = double.tryParse(line.trim());
    if (seconds == null || !seconds.isFinite || seconds < 0) continue;
    final milliseconds = (seconds * 1000).round();
    if (milliseconds >= 0) timestamps.add(milliseconds);
  }
  final sorted = timestamps.toList()..sort();
  return sorted
      .map((milliseconds) => Duration(milliseconds: milliseconds))
      .toList();
}

int? adjacentKeyframeIndex({
  required List<Duration> keyframes,
  required Duration position,
  required bool forward,
}) {
  if (forward) {
    for (var index = 0; index < keyframes.length; index++) {
      if (keyframes[index] > position) return index;
    }
    return null;
  }
  for (var index = keyframes.length - 1; index >= 0; index--) {
    if (keyframes[index] < position) return index;
  }
  return null;
}

String? localMediaPath(String location) {
  final uri = Uri.tryParse(location);
  if (uri == null) return null;
  if (uri.scheme == 'file') return uri.toFilePath();
  if (uri.hasScheme || !path.isAbsolute(location)) return null;
  return location;
}

class KeyframeIndexLoader {
  const KeyframeIndexLoader();

  static const _maxOutputCharacters = 4 * 1024 * 1024;
  static const _timeout = Duration(seconds: 30);

  Future<List<Duration>> load(String location) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Keyframe indexing is supported on Linux only.');
    }
    final filePath = localMediaPath(location);
    if (filePath == null) {
      throw UnsupportedError(
        'Keyframe indexing currently requires a local media file.',
      );
    }
    if (!await File(filePath).exists()) {
      throw FileSystemException('Media file does not exist.', filePath);
    }

    final arguments = [
      '-v',
      'error',
      '-select_streams',
      'v:0',
      '-skip_frame',
      'nokey',
      '-show_frames',
      '-show_entries',
      'frame=best_effort_timestamp_time',
      '-of',
      'default=noprint_wrappers=1:nokey=1',
      filePath,
    ];
    final process = await Process.start('ffprobe', arguments);
    final output = StringBuffer();
    final errorOutput = StringBuffer();
    var outputExceededLimit = false;
    final stdoutDone = process.stdout.transform(utf8.decoder).listen((chunk) {
      if (output.length + chunk.length > _maxOutputCharacters) {
        outputExceededLimit = true;
        process.kill();
        return;
      }
      output.write(chunk);
    }).asFuture<void>();
    final stderrDone = process.stderr.transform(utf8.decoder).listen((chunk) {
      if (errorOutput.length < 4096) {
        final remaining = 4096 - errorOutput.length;
        errorOutput.write(
          chunk.length > remaining ? chunk.substring(0, remaining) : chunk,
        );
      }
    }).asFuture<void>();

    late final int exitCode;
    try {
      exitCode = await process.exitCode.timeout(
        _timeout,
        onTimeout: () {
          process.kill();
          throw TimeoutException(
            'Indexing video keyframes exceeded $_timeout.',
          );
        },
      );
    } on TimeoutException {
      await process.exitCode;
      rethrow;
    }
    await Future.wait([stdoutDone, stderrDone]);

    if (outputExceededLimit) {
      throw const FormatException('Keyframe index output exceeded 4 MiB.');
    }
    if (exitCode != 0) {
      throw ProcessException(
        'ffprobe',
        arguments,
        errorOutput.toString().trim(),
        exitCode,
      );
    }
    return parseKeyframeTimestamps(output.toString());
  }
}
