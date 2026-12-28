import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/models/blu_ray_playlist_info.dart';

void main() {
  test('parses playlist metadata from the native bridge', () {
    final playlist = BluRayPlaylistInfo.fromPlatformValue({
      'playlistId': 42,
      'durationSeconds': 5400,
      'chapterCount': 12,
      'clipCount': 1,
      'isMainTitle': true,
    });

    expect(playlist.formattedPlaylistId, '00042');
    expect(playlist.duration, const Duration(minutes: 90));
    expect(playlist.chapterCount, 12);
    expect(playlist.clipCount, 1);
    expect(playlist.isMainTitle, isTrue);
  });

  test('rejects malformed or out-of-range playlist metadata', () {
    expect(
      () => BluRayPlaylistInfo.fromPlatformValue({
        'playlistId': 100000,
        'durationSeconds': 1,
        'chapterCount': 1,
        'clipCount': 1,
        'isMainTitle': false,
      }),
      throwsFormatException,
    );
    expect(
      () => BluRayPlaylistInfo.fromPlatformValue({
        'playlistId': 42,
        'durationSeconds': -1,
        'chapterCount': 1,
        'clipCount': 1,
        'isMainTitle': false,
      }),
      throwsFormatException,
    );
  });
}
