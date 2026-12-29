import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_extensions.dart';

class FavoriteFileFilter {
  FavoriteFileFilter._();

  static List<String>? allowedExtensions(OpenFileFilter filter) =>
      switch (filter) {
        OpenFileFilter.supported => [
          ...RpFileExtensions.mediaFileExtensions.map(
            (extension) => extension.substring(1),
          ),
          'm3u',
          'm3u8',
          'pls',
        ],
        OpenFileFilter.video =>
          RpFileExtensions.videoExtensions
              .map((extension) => extension.substring(1))
              .toList(),
        OpenFileFilter.audio =>
          RpFileExtensions.audioExtensions
              .map((extension) => extension.substring(1))
              .toList(),
        OpenFileFilter.playlists => const ['m3u', 'm3u8', 'pls'],
        OpenFileFilter.all => null,
      };
}
