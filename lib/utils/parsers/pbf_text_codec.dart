import 'dart:convert';

class PbfTextCodec {
  const PbfTextCodec._();

  static bool hasUtf16Bom(List<int> bytes) =>
      bytes.length >= 2 &&
      ((bytes[0] == 0xff && bytes[1] == 0xfe) ||
          (bytes[0] == 0xfe && bytes[1] == 0xff));

  static String decode(List<int> bytes) {
    if (bytes.length >= 2 && bytes[0] == 0xff && bytes[1] == 0xfe) {
      return _decodeUtf16(bytes, littleEndian: true);
    }
    if (bytes.length >= 2 && bytes[0] == 0xfe && bytes[1] == 0xff) {
      return _decodeUtf16(bytes, littleEndian: false);
    }
    final hasUtf8Bom = bytes.length >= 3 &&
        bytes[0] == 0xef &&
        bytes[1] == 0xbb &&
        bytes[2] == 0xbf;
    final utf8Bytes = hasUtf8Bom ? bytes.sublist(3) : bytes;
    return utf8.decode(utf8Bytes);
  }

  static List<int> encode(String content) {
    final bytes = <int>[0xff, 0xfe];
    for (final unit in content.codeUnits) {
      bytes
        ..add(unit & 0xff)
        ..add(unit >> 8);
    }
    return bytes;
  }

  static String replaceSection(
    String content, {
    required String header,
    required List<String> lines,
    int trailingEmptyLines = 1,
  }) {
    final sourceLines =
        content.isEmpty ? <String>[] : content.split(RegExp(r'\r\n|\n|\r'));
    final outputLines = <String>[];
    var inSection = false;
    var sectionFound = false;

    for (final line in sourceLines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        if (trimmed == header) {
          outputLines.addAll(lines);
          outputLines.addAll(List<String>.filled(trailingEmptyLines, ''));
          inSection = true;
          sectionFound = true;
          continue;
        }
        inSection = false;
      }
      if (!inSection) outputLines.add(line);
    }

    if (!sectionFound) {
      while (outputLines.isNotEmpty && outputLines.last.isEmpty) {
        outputLines.removeLast();
      }
      outputLines.addAll(lines);
      outputLines.addAll(List<String>.filled(trailingEmptyLines, ''));
    }
    return outputLines.join('\r\n');
  }

  static String _decodeUtf16(
    List<int> bytes, {
    required bool littleEndian,
  }) {
    if ((bytes.length - 2).isOdd) {
      throw const FormatException(
        'PBF UTF-16 data has an incomplete code unit.',
      );
    }

    final codePoints = <int>[];
    for (var offset = 2; offset < bytes.length; offset += 2) {
      final first = littleEndian
          ? bytes[offset] | (bytes[offset + 1] << 8)
          : (bytes[offset] << 8) | bytes[offset + 1];
      if (first >= 0xd800 && first <= 0xdbff) {
        if (offset + 3 < bytes.length) {
          final second = littleEndian
              ? bytes[offset + 2] | (bytes[offset + 3] << 8)
              : (bytes[offset + 2] << 8) | bytes[offset + 3];
          if (second >= 0xdc00 && second <= 0xdfff) {
            codePoints.add(
              0x10000 + ((first - 0xd800) << 10) + (second - 0xdc00),
            );
            offset += 2;
            continue;
          }
        }
        codePoints.add(0xfffd);
      } else if (first >= 0xdc00 && first <= 0xdfff) {
        codePoints.add(0xfffd);
      } else {
        codePoints.add(first);
      }
    }
    return String.fromCharCodes(codePoints);
  }
}
