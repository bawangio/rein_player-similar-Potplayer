import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playlist/models/playlist_filter.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';

void main() {
  final items = [
    PlaylistItem(
      name: 'Episode 01.mkv',
      location: '/media/Series/episode-01.mkv',
      isDirectory: false,
    ),
    PlaylistItem(
      name: 'Concert.mp4',
      location: '/media/Music/concert.mp4',
      isDirectory: false,
    ),
  ];

  test('filters case-insensitively by displayed name or location', () {
    expect(filterPlaylistItems(items, 'EPISODE'), [items.first]);
    expect(filterPlaylistItems(items, 'music'), [items.last]);
    expect(filterPlaylistItems(items, '  '), items);
  });

  test('filtering leaves the source collection unchanged', () {
    filterPlaylistItems(items, 'concert');

    expect(items, hasLength(2));
    expect(items.first.name, 'Episode 01.mkv');
  });
}
