import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';

import '../../../utils/constants/rp_colors.dart';
import '../../../utils/localization/locale_keys.dart';

class RpVideoCollectionSources extends StatelessWidget {
  const RpVideoCollectionSources({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RpColors.gray_900,
      child: Row(
        children: [
          InkWell(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 29, vertical: 13),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(width: 1, color: RpColors.black),
                  right: BorderSide(width: 0.5, color: RpColors.black),
                  bottom: BorderSide(width: 1, color: RpColors.black),
                ),
              ),
              child: Center(
                child: Text(
                  LocaleKeys.menuPlaylist.tr,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: RpColors.black_300),
                ),
              ),
            ),
          ),
          const Spacer(),
          Obx(
            () => IconButton(
              tooltip: LocaleKeys.playlistSort.tr,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 28, height: 32),
              icon: Icon(
                AlbumContentController.to.sortAscending.value
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                size: 15,
                color: RpColors.black_300,
              ),
              onPressed: AlbumContentController.to.sortCriterion.value ==
                      PlaylistSortCriterion.random
                  ? null
                  : AlbumContentController.to.toggleSortDirection,
            ),
          ),
          PopupMenuButton<PlaylistSortCriterion>(
            tooltip: LocaleKeys.playlistSort.tr,
            icon: const Icon(Icons.sort, size: 18),
            onSelected: AlbumContentController.to.sortPlaylistContent,
            itemBuilder: (context) => [
              _sortMenuItem(
                PlaylistSortCriterion.name,
                LocaleKeys.playlistSortName.tr,
              ),
              _sortMenuItem(
                PlaylistSortCriterion.extension,
                LocaleKeys.playlistSortExtension.tr,
              ),
              _sortMenuItem(
                PlaylistSortCriterion.duration,
                LocaleKeys.playlistSortDuration.tr,
              ),
              _sortMenuItem(
                PlaylistSortCriterion.size,
                LocaleKeys.playlistSortSize.tr,
              ),
              _sortMenuItem(
                PlaylistSortCriterion.modified,
                LocaleKeys.playlistSortModified.tr,
              ),
              _sortMenuItem(
                PlaylistSortCriterion.random,
                LocaleKeys.playlistSortRandom.tr,
              ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<PlaylistSortCriterion> _sortMenuItem(
    PlaylistSortCriterion criterion,
    String label,
  ) {
    return PopupMenuItem(
      value: criterion,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: AlbumContentController.to.sortCriterion.value == criterion
                ? const Icon(Icons.check, size: 16)
                : null,
          ),
          Text(label),
        ],
      ),
    );
  }
}
