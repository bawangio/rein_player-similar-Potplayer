import 'package:rein_player/features/playlist/models/playlist_item.dart';

List<PlaylistItem> filterPlaylistItems(
  Iterable<PlaylistItem> items,
  String query,
) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return items.toList();

  return items
      .where(
        (item) =>
            item.name.toLowerCase().contains(normalizedQuery) ||
            item.location.toLowerCase().contains(normalizedQuery),
      )
      .toList();
}
