import 'dart:io';
import 'dart:typed_data';

class OpenSubtitlesFileHash {
  const OpenSubtitlesFileHash({
    required this.movieHash,
    required this.byteSize,
  });

  final String movieHash;
  final int byteSize;
}

class OpenSubtitlesHash {
  static const chunkSize = 64 * 1024;
  static const minimumFileSize = chunkSize * 2;
  static final _uint64Mask = (BigInt.one << 64) - BigInt.one;

  static Future<OpenSubtitlesFileHash> fromFile(File file) async {
    final byteSize = await file.length();
    if (byteSize < minimumFileSize) {
      throw const FormatException(
        'The media file is too small for OpenSubtitles hash search.',
      );
    }

    final randomAccessFile = await file.open(mode: FileMode.read);
    try {
      final firstChunk = await _readChunk(randomAccessFile, 0, file.path);
      final lastChunk = await _readChunk(
        randomAccessFile,
        byteSize - chunkSize,
        file.path,
      );
      if (await file.length() != byteSize) {
        throw FileSystemException(
          'The media file changed while its hash was being calculated.',
          file.path,
        );
      }

      var hash = BigInt.from(byteSize);
      hash += _sumLittleEndianWords(firstChunk);
      hash += _sumLittleEndianWords(lastChunk);
      return OpenSubtitlesFileHash(
        movieHash: (hash & _uint64Mask).toRadixString(16).padLeft(16, '0'),
        byteSize: byteSize,
      );
    } finally {
      await randomAccessFile.close();
    }
  }

  static Future<Uint8List> _readChunk(
    RandomAccessFile file,
    int position,
    String filePath,
  ) async {
    await file.setPosition(position);
    final bytes = await file.read(chunkSize);
    if (bytes.length != chunkSize) {
      throw FileSystemException(
        'Could not read the complete OpenSubtitles hash block.',
        filePath,
      );
    }
    return bytes;
  }

  static BigInt _sumLittleEndianWords(Uint8List bytes) {
    var sum = BigInt.zero;
    for (var offset = 0; offset < bytes.length; offset += 8) {
      var word = BigInt.zero;
      for (var byteIndex = 0; byteIndex < 8; byteIndex++) {
        word |= BigInt.from(bytes[offset + byteIndex]) << (byteIndex * 8);
      }
      sum += word;
    }
    return sum;
  }
}
