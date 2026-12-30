import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class VideoThumbnailLoader {
  const VideoThumbnailLoader();

  static const _maxOutputBytes = 2 * 1024 * 1024;
  static const _timeout = Duration(seconds: 12);

  Future<Uint8List> load(
    String filePath, {
    Duration timestamp = Duration.zero,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Video file does not exist.', filePath);
    }

    final arguments = <String>[
      '-hide_banner',
      '-loglevel',
      'error',
      '-nostdin',
      '-threads',
      '1',
      '-ss',
      (timestamp.inMilliseconds / 1000).toStringAsFixed(3),
    ];
    final processArguments = [
      ...arguments,
      '-i',
      filePath,
      '-map',
      '0:v:0',
      '-an',
      '-sn',
      '-dn',
      '-frames:v',
      '1',
      '-vf',
      'scale=320:180:force_original_aspect_ratio=decrease',
      '-f',
      'image2pipe',
      '-vcodec',
      'mjpeg',
      'pipe:1',
    ];
    final process = await Process.start('ffmpeg', processArguments);
    final output = BytesBuilder(copy: false);
    final errorOutput = StringBuffer();
    var outputLength = 0;
    var outputExceededLimit = false;

    final stdoutDone = process.stdout.listen((chunk) {
      outputLength += chunk.length;
      if (outputLength > _maxOutputBytes) {
        outputExceededLimit = true;
        process.kill();
        return;
      }
      output.add(chunk);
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
            'Generating a video thumbnail exceeded $_timeout.',
          );
        },
      );
    } on TimeoutException {
      await process.exitCode;
      rethrow;
    }
    await Future.wait([stdoutDone, stderrDone]);

    if (outputExceededLimit) {
      throw const FormatException('Video thumbnail output exceeded 2 MiB.');
    }
    if (exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        processArguments,
        errorOutput.toString().trim(),
        exitCode,
      );
    }
    final bytes = output.takeBytes();
    if (bytes.isEmpty) {
      throw const FormatException('ffmpeg returned an empty thumbnail.');
    }
    return Uint8List.fromList(bytes);
  }
}
