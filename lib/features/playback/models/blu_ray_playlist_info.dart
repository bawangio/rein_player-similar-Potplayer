class BluRayPlaylistInfo {
  const BluRayPlaylistInfo({
    required this.playlistId,
    required this.durationSeconds,
    required this.chapterCount,
    required this.clipCount,
    required this.isMainTitle,
  });

  final int playlistId;
  final int durationSeconds;
  final int chapterCount;
  final int clipCount;
  final bool isMainTitle;

  String get formattedPlaylistId => playlistId.toString().padLeft(5, '0');

  Duration get duration => Duration(seconds: durationSeconds);

  static BluRayPlaylistInfo fromPlatformValue(Object? value) {
    if (value is! Map) {
      throw const FormatException('Blu-ray playlist data is not a map.');
    }

    int readNonNegativeInt(String key) {
      final item = value[key];
      if (item is! num ||
          !item.isFinite ||
          item % 1 != 0 ||
          item < 0 ||
          item > 0x7fffffff) {
        throw FormatException('Invalid Blu-ray playlist value for "$key".');
      }
      return item.toInt();
    }

    final isMainTitle = value['isMainTitle'];
    if (isMainTitle is! bool) {
      throw const FormatException('Invalid Blu-ray main-title marker.');
    }
    final playlist = BluRayPlaylistInfo(
      playlistId: readNonNegativeInt('playlistId'),
      durationSeconds: readNonNegativeInt('durationSeconds'),
      chapterCount: readNonNegativeInt('chapterCount'),
      clipCount: readNonNegativeInt('clipCount'),
      isMainTitle: isMainTitle,
    );
    if (playlist.playlistId > 99999) {
      throw const FormatException('Blu-ray playlist ID is out of range.');
    }
    return playlist;
  }
}
