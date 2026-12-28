import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';

enum PlaylistSortCriterion {
  name,
  extension,
  duration,
  size,
  modified,
  random,
}

int comparePlaylistItems(
  PlaylistItem first,
  PlaylistItem second, {
  required PlaylistSortCriterion criterion,
  required bool ascending,
  FileStat? firstStat,
  FileStat? secondStat,
}) {
  if (first.isDirectory != second.isDirectory) {
    return first.isDirectory ? -1 : 1;
  }

  final direction = ascending ? 1 : -1;
  if (first.isDirectory || criterion == PlaylistSortCriterion.name) {
    return direction * _compareNames(first, second);
  }

  final comparison = switch (criterion) {
    PlaylistSortCriterion.extension => direction *
        path
            .extension(first.name)
            .toLowerCase()
            .compareTo(path.extension(second.name).toLowerCase()),
    PlaylistSortCriterion.duration => _compareNullable(
        _durationSeconds(first.duration.value),
        _durationSeconds(second.duration.value),
        direction,
        (first, second) => first.compareTo(second),
      ),
    PlaylistSortCriterion.size => _compareNullable(
        firstStat?.size,
        secondStat?.size,
        direction,
        (first, second) => first.compareTo(second),
      ),
    PlaylistSortCriterion.modified => _compareNullable(
        firstStat?.modified,
        secondStat?.modified,
        direction,
        (first, second) => first.compareTo(second),
      ),
    PlaylistSortCriterion.name || PlaylistSortCriterion.random => 0,
  };
  return comparison != 0
      ? comparison
      : direction * _compareNames(first, second);
}

int _compareNames(PlaylistItem first, PlaylistItem second) {
  final naturalComparison = RpMediaHelper.sortMediaFiles(first, second);
  return naturalComparison != 0
      ? naturalComparison
      : first.location.compareTo(second.location);
}

int? _durationSeconds(String value) {
  if (value.isEmpty) return null;
  final parts = value.split(':');
  if (parts.length < 2 || parts.length > 3) return null;

  var seconds = 0;
  for (final part in parts) {
    final number = int.tryParse(part);
    if (number == null || number < 0) return null;
    seconds = seconds * 60 + number;
  }
  return seconds;
}

int _compareNullable<T>(
  T? first,
  T? second,
  int direction,
  int Function(T, T) compareValues,
) {
  if (first == null) return second == null ? 0 : 1;
  if (second == null) return -1;
  return direction * compareValues(first, second);
}
