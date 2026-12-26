import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:rein_player/features/tools/models/capture_region.dart';

Future<Uint8List> resizeVideoThumbnailFramePng(
  Uint8List frameBytes, {
  int targetWidth = 480,
}) async {
  final codec = await ui.instantiateImageCodec(
    frameBytes,
    targetWidth: targetWidth,
  );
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
  int sheetWidth = 1472,
  int columns = 3,
  int margin = 8,
  bool includeTimestamps = true,
  String? mediaName,
  bool showMediaName = false,
  int labelFontSize = 14,
  bool boldLabels = false,
  bool showPlayerMark = false,
}) async {
  if (frameBytes.isEmpty ||
      frameBytes.length != positions.length ||
      frameBytes.length > 12) {
    throw ArgumentError(
      'Thumbnail frames and positions must contain between 1 and 12 entries.',
    );
  }

  if (sheetWidth < 320 ||
      sheetWidth > 4096 ||
      columns < 1 ||
      columns > 6 ||
      margin < 0 ||
      margin > 64 ||
      labelFontSize < 8 ||
      labelFontSize > 32) {
    throw ArgumentError('The selected video thumbnail layout is invalid.');
  }
  final frameWidth = videoThumbnailSheetFrameWidth(sheetWidth, columns, margin);
  if (frameWidth < 80) {
    throw ArgumentError(
        'The selected layout leaves thumbnail frames too narrow.');
  }
  final frameHeight = frameWidth * 9 / 16;
  final labelHeight = includeTimestamps ? labelFontSize + 16.0 : 0.0;
  final mediaLabel = showMediaName
      ? mediaName?.trim().replaceAll(RegExp(r'[\r\n]+'), ' ')
      : '';
  final hasHeader = (mediaLabel?.isNotEmpty ?? false) || showPlayerMark;
  final headerHeight =
      hasHeader ? (labelFontSize + 16).clamp(36, 48).toDouble() : 0.0;
  final gutter = margin.toDouble();
  final rows = (frameBytes.length / columns).ceil();
  final width = sheetWidth.toDouble();
  final height =
      headerHeight + rows * (frameHeight + labelHeight) + (rows + 1) * gutter;
  final decodedFrames = <ui.Image>[];

  try {
    for (final bytes in frameBytes) {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: frameWidth.round(),
      );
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

    if (headerHeight > 0) {
      const horizontalPadding = 8.0;
      final markDiameter = (headerHeight - 8).clamp(20.0, 32.0).toDouble();
      final markSpace = showPlayerMark ? markDiameter + horizontalPadding : 0.0;
      if (mediaLabel?.isNotEmpty ?? false) {
        final paragraph = _buildThumbnailLabel(
          mediaLabel!,
          fontSize: labelFontSize,
          bold: boldLabels,
          maxWidth: width - gutter * 2 - horizontalPadding - markSpace,
        );
        canvas.drawParagraph(
          paragraph,
          ui.Offset(
            gutter + horizontalPadding,
            (headerHeight - paragraph.height) / 2,
          ),
        );
      }
      if (showPlayerMark) {
        final center = ui.Offset(
          width - gutter - markDiameter / 2,
          headerHeight / 2,
        );
        canvas.drawCircle(
          center,
          markDiameter / 2,
          ui.Paint()..color = const ui.Color(0xFF4C8BF5),
        );
        final play = ui.Path()
          ..moveTo(
              center.dx - markDiameter * 0.12, center.dy - markDiameter * 0.23)
          ..lineTo(center.dx + markDiameter * 0.22, center.dy)
          ..lineTo(
              center.dx - markDiameter * 0.12, center.dy + markDiameter * 0.23)
          ..close();
        canvas.drawPath(
          play,
          ui.Paint()..color = const ui.Color(0xFFFFFFFF),
        );
      }
    }

    for (var index = 0; index < decodedFrames.length; index++) {
      final column = index % columns;
      final row = index ~/ columns;
      final left = gutter + column * (frameWidth + gutter);
      final top =
          headerHeight + gutter + row * (frameHeight + labelHeight + gutter);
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

      if (includeTimestamps) {
        final label = positions[index].toString().split('.').first;
        final paragraph = _buildThumbnailLabel(
          label,
          fontSize: labelFontSize,
          bold: boldLabels,
          maxWidth: frameWidth,
        );
        canvas.drawParagraph(
          paragraph,
          ui.Offset(left + 8,
              top + frameHeight + (labelHeight - paragraph.height) / 2),
        );
      }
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

double videoThumbnailSheetFrameWidth(
  int sheetWidth,
  int columns,
  int margin,
) =>
    (sheetWidth - (columns + 1) * margin) / columns;

ui.Paragraph _buildThumbnailLabel(
  String text, {
  required int fontSize,
  required bool bold,
  required double maxWidth,
}) {
  final paragraphBuilder = ui.ParagraphBuilder(
    ui.ParagraphStyle(
      fontSize: fontSize.toDouble(),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    ),
  )
    ..pushStyle(
      ui.TextStyle(
        color: const ui.Color(0xFFFFFFFF),
        fontWeight: bold ? ui.FontWeight.bold : ui.FontWeight.normal,
      ),
    )
    ..addText(text);
  return paragraphBuilder.build()
    ..layout(ui.ParagraphConstraints(width: maxWidth));
}
