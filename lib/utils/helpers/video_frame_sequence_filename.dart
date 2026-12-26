import 'package:rein_player/utils/constants/rp_enums.dart';

const maxVideoFrameSequenceFilenameTemplateLength = 120;

String? videoFrameSequenceFilenameTemplateError(String template) {
  if (template.isNotEmpty && template.trim().isEmpty) {
    return 'Filename templates cannot contain only whitespace.';
  }
  if (template.length > maxVideoFrameSequenceFilenameTemplateLength) {
    return 'Filename templates must be 120 characters or fewer.';
  }
  final withoutTokens = template.replaceAll(
    RegExp(r'\{(?:date|time|media|index)\}'),
    '',
  );
  if (RegExp(r'[{}]').hasMatch(withoutTokens)) {
    return 'Supported filename tokens are {date}, {time}, {media}, and {index}.';
  }
  return null;
}

String videoFrameSequenceFilename({
  required String template,
  required DateTime capturedAt,
  required String mediaName,
  required int index,
  required VideoFrameImageFormat format,
  required String fallbackTimestamp,
}) {
  if (template.isEmpty) {
    return 'rein-player-sequence-$fallbackTimestamp-$index.'
        '${format.fileExtension}';
  }
  final error = videoFrameSequenceFilenameTemplateError(template);
  if (error != null) throw FormatException(error);

  final expanded = template
      .replaceAll('{date}', _datePart(capturedAt))
      .replaceAll('{time}', _timePart(capturedAt))
      .replaceAll('{media}', mediaName)
      .replaceAll('{index}', '$index');
  final safeName = expanded
      .replaceAll(RegExp(r'[\x00-\x1f]'), '')
      .replaceAll(RegExp(r'[\\/:*?"<>|]+'), '-')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[ .]+|[ .]+$'), '');
  if (safeName.isEmpty || safeName == '.' || safeName == '..') {
    throw const FormatException(
        'The filename template produced an empty name.');
  }
  final boundedName =
      safeName.length > 160 ? safeName.substring(0, 160) : safeName;
  return '$boundedName.${format.fileExtension}';
}

String _datePart(DateTime dateTime) =>
    '${dateTime.year.toString().padLeft(4, '0')}-'
    '${dateTime.month.toString().padLeft(2, '0')}-'
    '${dateTime.day.toString().padLeft(2, '0')}';

String _timePart(DateTime dateTime) =>
    '${dateTime.hour.toString().padLeft(2, '0')}-'
    '${dateTime.minute.toString().padLeft(2, '0')}-'
    '${dateTime.second.toString().padLeft(2, '0')}';
