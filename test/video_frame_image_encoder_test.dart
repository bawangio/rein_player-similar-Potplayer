import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:rein_player/features/tools/helpers/video_frame_image_encoder.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

void main() {
  final frame = image.Image(width: 2, height: 2)
    ..setPixelRgb(0, 0, 230, 40, 20)
    ..setPixelRgb(1, 0, 30, 210, 80)
    ..setPixelRgb(0, 1, 25, 50, 220)
    ..setPixelRgb(1, 1, 180, 160, 35);
  final pngBytes = image.encodePng(frame);

  test('encodes captured PNG data to PNG, JPEG, and BMP', () async {
    final png = await encodeVideoFrameImage(
      pngBytes,
      VideoFrameImageFormat.png,
    );
    final jpeg = await encodeVideoFrameImage(
      pngBytes,
      VideoFrameImageFormat.jpeg,
    );
    final bmp = await encodeVideoFrameImage(
      pngBytes,
      VideoFrameImageFormat.bmp,
    );

    expect(png, pngBytes);
    expect(jpeg.sublist(0, 2), [0xFF, 0xD8]);
    expect(String.fromCharCodes(bmp.sublist(0, 2)), 'BM');
  });

  test('encodes captured PNG data to WebP using the packaged FFmpeg path',
      () async {
    final webp = await encodeVideoFrameImage(
      pngBytes,
      VideoFrameImageFormat.webp,
    );

    expect(String.fromCharCodes(webp.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(webp.sublist(8, 12)), 'WEBP');
  });

  test('rejects invalid source PNG data for formats needing decoding',
      () async {
    await expectLater(
      encodeVideoFrameImage(
        Uint8List.fromList([0, 1, 2]),
        VideoFrameImageFormat.jpeg,
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
