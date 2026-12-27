import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/reopen_item_policy.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';

void main() {
  final current = VideoOrAudioItem('current', '/media/current.mp4');
  final last = VideoOrAudioItem('last', '/media/last.mp4');

  test('reopens the active item before the session fallback', () {
    expect(
      resolveReopenItem(currentItem: current, lastItem: last),
      current,
    );
  });

  test('falls back to the last successfully opened item', () {
    expect(resolveReopenItem(currentItem: null, lastItem: last), last);
  });

  test('has no item to reopen before any successful media load', () {
    expect(resolveReopenItem(currentItem: null, lastItem: null), isNull);
  });

  test('persists absolute local paths but rejects URLs and relative paths', () {
    expect(
      persistableLocalMediaPath('/media/movie.mp4'),
      '/media/movie.mp4',
    );
    expect(
      persistableLocalMediaPath('https://user:secret@example.com/movie.mp4'),
      isNull,
    );
    expect(persistableLocalMediaPath('s3://bucket/movie.mp4'), isNull);
    expect(persistableLocalMediaPath('movie.mp4'), isNull);
  });
}
