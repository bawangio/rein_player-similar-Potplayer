import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:rein_player/features/tools/models/capture_region.dart';

Future<Uint8List> resizeVideoThumbnailFramePng(Uint8List frameBytes) async {
  final codec = await ui.instantiateImageCodec(frameBytes, targetWidth: 480);
  try {
    final frame = await codec.getNextFrame();
    try {
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Could not encode the resized video thumbnail.');
      }
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

Future<Uint8List> composePictureInPicturePng({
  required Uint8List screenshotBytes,
  required CaptureRegion primaryRegion,
  required CaptureRegion secondaryRegion,
  required int sizePercent,
  required int horizontalPosition,
  required int verticalPosition,
}) async {
  final codec = await ui.instantiateImageCodec(screenshotBytes);
  final frame = await codec.getNextFrame();
  final screenshot = frame.image;
  codec.dispose();

  try {
    final imageSize = ui.Size(
      screenshot.width.toDouble(),
      screenshot.height.toDouble(),
    );
    if (!primaryRegion.fitsWithin(imageSize) ||
        !secondaryRegion.fitsWithin(imageSize)) {
      throw StateError('A configured PIP area is outside the captured screen.');
    }

    if (sizePercent < 10 || sizePercent > 90) {
      throw RangeError.range(sizePercent, 10, 90, 'sizePercent');
    }
    if (horizontalPosition < 0 ||
        horizontalPosition > 100 ||
        verticalPosition < 0 ||
        verticalPosition > 100) {
      throw RangeError('PIP positions must be between 0 and 100.');
    }

    final primary = primaryRegion.toRect();
    final secondary = secondaryRegion.toRect();
    final outputSize = ui.Size(primary.width, primary.height);
    final targetLimit = outputSize.shortestSide * sizePercent / 100;
    final scale = targetLimit /
        (secondary.width > secondary.height
            ? secondary.width
            : secondary.height);
    final pipSize = ui.Size(secondary.width * scale, secondary.height * scale);
    final center = ui.Offset(
      outputSize.width * horizontalPosition / 100,
      outputSize.height * verticalPosition / 100,
    );
    final left = (center.dx - pipSize.width / 2)
        .clamp(0.0, outputSize.width - pipSize.width)
        .toDouble();
    final top = (center.dy - pipSize.height / 2)
        .clamp(0.0, outputSize.height - pipSize.height)
        .toDouble();
    final pipRect = ui.Rect.fromLTWH(left, top, pipSize.width, pipSize.height);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final outputRect =
        ui.Rect.fromLTWH(0, 0, outputSize.width, outputSize.height);
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.high;
    canvas.drawImageRect(screenshot, primary, outputRect, paint);
    canvas.drawImageRect(screenshot, secondary, pipRect, paint);
    canvas.drawRect(
      pipRect,
      ui.Paint()
        ..color = const ui.Color(0xFFFFFFFF)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(
          outputSize.width.ceil(), outputSize.height.ceil());
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) {
          throw StateError('Could not encode the PIP screenshot.');
        }
        return data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    screenshot.dispose();
  }
}

Future<Uint8List> composeVideoThumbnailSheetPng({
  required List<Uint8List> frameBytes,
  required List<Duration> positions,
}) async {
  if (frameBytes.isEmpty ||
      frameBytes.length != positions.length ||
      frameBytes.length > 12) {
    throw ArgumentError(
      'Thumbnail frames and positions must contain between 1 and 12 entries.',
    );
  }

  const columns = 3;
  const frameWidth = 480.0;
  const frameHeight = 270.0;
  const labelHeight = 30.0;
  const gutter = 8.0;
  final rows = (frameBytes.length / columns).ceil();
  const width = columns * frameWidth + (columns + 1) * gutter;
  final height = rows * (frameHeight + labelHeight) + (rows + 1) * gutter;
  final decodedFrames = <ui.Image>[];

  try {
    for (final bytes in frameBytes) {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 480);
      try {
        decodedFrames.add((await codec.getNextFrame()).image);
      } finally {
        codec.dispose();
      }
    }

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawColor(const ui.Color(0xFF101010), ui.BlendMode.src);
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.high;

    for (var index = 0; index < decodedFrames.length; index++) {
      final column = index % columns;
      final row = index ~/ columns;
      final left = gutter + column * (frameWidth + gutter);
      final top = gutter + row * (frameHeight + labelHeight + gutter);
      final image = decodedFrames[index];
      final source = ui.Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      final widthScale = frameWidth / image.width;
      final heightScale = frameHeight / image.height;
      final scale = widthScale < heightScale ? widthScale : heightScale;
      final fittedWidth = image.width * scale;
      final fittedHeight = image.height * scale;
      final fittedRect = ui.Rect.fromLTWH(
        left + (frameWidth - fittedWidth) / 2,
        top + (frameHeight - fittedHeight) / 2,
        fittedWidth,
        fittedHeight,
      );
      canvas.drawImageRect(image, source, fittedRect, paint);

      final label = positions[index].toString().split('.').first;
      final paragraphBuilder = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          fontSize: 14,
          textDirection: ui.TextDirection.ltr,
        ),
      )
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFFFFFFF)))
        ..addText(label);
      final paragraph = paragraphBuilder.build()
        ..layout(const ui.ParagraphConstraints(width: frameWidth));
      canvas.drawParagraph(
        paragraph,
        ui.Offset(left + 8, top + frameHeight + 6),
      );
    }

    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(width.ceil(), height.ceil());
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) {
          throw StateError('Could not encode the video thumbnail sheet.');
        }
        return data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    for (final image in decodedFrames) {
      image.dispose();
    }
  }
}
