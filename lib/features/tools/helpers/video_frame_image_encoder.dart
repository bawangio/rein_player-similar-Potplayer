import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as image;
import 'package:rein_player/utils/constants/rp_enums.dart';

Future<Uint8List> encodeVideoFrameImage(
  Uint8List pngBytes,
  VideoFrameImageFormat format,
) async {
  if (format == VideoFrameImageFormat.png) return pngBytes;

  if (format == VideoFrameImageFormat.webp) {
    const arguments = [
      '-hide_banner',
      '-loglevel',
      'error',
      '-f',
      'image2pipe',
      '-vcodec',
      'png',
      '-i',
      'pipe:0',
      '-frames:v',
      '1',
      '-an',
      '-c:v',
      'libwebp',
      '-quality',
      '100',
      '-f',
      'webp',
      'pipe:1',
    ];
    final process = await Process.start(
      'ffmpeg',
      arguments,
      runInShell: false,
    );
    final stdoutFuture = process.stdout
        .fold<BytesBuilder>(BytesBuilder(copy: false), (builder, chunk) {
      builder.add(chunk);
      return builder;
    }).then((builder) => builder.takeBytes());
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    process.stdin.add(pngBytes);
    await process.stdin.close();
    final exitCode = await process.exitCode;
    final stdout = await stdoutFuture;
    final stderr = await stderrFuture;
    if (exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        arguments,
        'Could not encode the video frame as WebP: $stderr',
        exitCode,
      );
    }
    if (stdout.isEmpty) {
      throw StateError('FFmpeg returned no WebP image data.');
    }
    return stdout;
  }

  final decoded = image.decodePng(pngBytes);
  if (decoded == null) {
    throw const FormatException('The captured video frame is not a PNG image.');
  }
  return switch (format) {
    VideoFrameImageFormat.jpeg => image.encodeJpg(decoded, quality: 100),
    VideoFrameImageFormat.bmp => image.encodeBmp(decoded),
    VideoFrameImageFormat.png || VideoFrameImageFormat.webp => pngBytes,
  };
}
