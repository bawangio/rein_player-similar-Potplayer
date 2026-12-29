import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/playback_jump_policy.dart';
import 'package:rein_player/features/playback/models/video_bookmark.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class BookmarkEditorModal extends StatefulWidget {
  const BookmarkEditorModal({super.key});

  @override
  State<BookmarkEditorModal> createState() => _BookmarkEditorModalState();
}

class _BookmarkEditorModalState extends State<BookmarkEditorModal> {
  final _storage = RpLocalStorage();
  final _searchController = TextEditingController();
  final _selectedEntries = <_BookmarkEntry>{};
  List<_BookmarkEntry> _entries = [];
  bool _currentFileOnly = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    final currentLocation =
        VideoAndControlController.to.currentVideo.value?.location;
    final locations = <String>{};
    if (currentLocation != null) locations.add(currentLocation);
    if (!_currentFileOnly && Get.isRegistered<AlbumContentController>()) {
      locations.addAll(
        AlbumContentController.to.currentContent.map((item) => item.location),
      );
    }

    final stored =
        _storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};
    final loaded = <_BookmarkEntry>[];
    for (final location in locations) {
      final values = stored[location];
      if (values is! List) continue;
      for (final value in values) {
        if (value is Map) {
          loaded.add(
            _BookmarkEntry(
              location,
              VideoBookmark.fromJson(Map<String, dynamic>.from(value)),
            ),
          );
        }
      }
    }
    loaded.sort((a, b) {
      final byLocation = a.location.compareTo(b.location);
      return byLocation != 0
          ? byLocation
          : a.bookmark.timestamp.compareTo(b.bookmark.timestamp);
    });
    if (!mounted) return;
    setState(() {
      _entries = loaded;
      _selectedEntries.clear();
      _loading = false;
    });
  }

  List<_BookmarkEntry> get _visibleEntries {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _entries;
    return _entries.where((entry) {
      return entry.bookmark.name.toLowerCase().contains(query) ||
          entry.bookmark.formattedTimestamp.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _saveLocations(Set<String> locations) async {
    try {
      final allBookmarks =
          _storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};
      for (final location in locations) {
        final bookmarks = _entries
            .where((entry) => entry.location == location)
            .map((entry) => entry.bookmark)
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
        if (bookmarks.isEmpty) {
          allBookmarks.remove(location);
        } else {
          allBookmarks[location] =
              bookmarks.map((bookmark) => bookmark.toJson()).toList();
        }
      }
      await _storage.saveData(RpKeysConstants.videoBookmarksKey, allBookmarks);
      final currentLocation =
          VideoAndControlController.to.currentVideo.value?.location;
      if (currentLocation != null && locations.contains(currentLocation)) {
        BookmarkController.to.loadBookmarksForVideo(currentLocation);
      }
    } catch (error) {
      RpSnackbar.error(
        message:
            LocaleKeys.bookmarkSaveFailed.trParams({'error': error.toString()}),
      );
      await _loadEntries();
    }
  }

  Future<void> _editTime(_BookmarkEntry entry) async {
    final value = await _askForValue(
      title: LocaleKeys.bookmarkEditTime.tr,
      label: LocaleKeys.playbackJumpTimeLabel.tr,
      initialValue: entry.bookmark.formattedTimestamp,
      validator: (text) => parsePlaybackJumpTime(text) == null
          ? LocaleKeys.playbackJumpTimeInvalid.tr
          : null,
    );
    if (value == null) return;
    final timestamp = parsePlaybackJumpTime(value)!.inSeconds;
    final duplicate = _entries.any(
      (candidate) =>
          candidate != entry &&
          candidate.location == entry.location &&
          candidate.bookmark.timestamp == timestamp,
    );
    if (duplicate) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkTimeAlreadyExists.tr);
      return;
    }
    final wasSelected = _selectedEntries.remove(entry);
    final updatedEntry = _BookmarkEntry(
      entry.location,
      entry.bookmark.copyWith(timestamp: timestamp),
    );
    setState(() {
      final index = _entries.indexOf(entry);
      _entries[index] = updatedEntry;
      _entries
          .sort((a, b) => a.bookmark.timestamp.compareTo(b.bookmark.timestamp));
      if (wasSelected) _selectedEntries.add(updatedEntry);
    });
    await _saveLocations({entry.location});
  }

  Future<void> _editName(_BookmarkEntry entry) async {
    final value = await _askForValue(
      title: LocaleKeys.bookmarkEditNameTooltip.tr,
      label: LocaleKeys.bookmarkEnterName.tr,
      initialValue: entry.bookmark.name,
    );
    if (value == null) return;
    final wasSelected = _selectedEntries.remove(entry);
    final updatedEntry = _BookmarkEntry(
      entry.location,
      entry.bookmark.copyWith(name: value.trim()),
    );
    setState(() {
      final index = _entries.indexOf(entry);
      _entries[index] = updatedEntry;
      if (wasSelected) _selectedEntries.add(updatedEntry);
    });
    await _saveLocations({entry.location});
  }

  Future<void> _batchShiftTimes() async {
    if (_selectedEntries.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkSelectForBatch.tr);
      return;
    }
    final value = await _askForValue(
      title: LocaleKeys.bookmarkBatchChangeTime.tr,
      label: LocaleKeys.bookmarkBatchOffsetLabel.tr,
      initialValue: '0',
      validator: (text) {
        final offset = int.tryParse(text.trim());
        return offset == null || offset.abs() > 86400
            ? LocaleKeys.bookmarkBatchOffsetInvalid.tr
            : null;
      },
    );
    if (value == null) return;
    final offset = int.parse(value.trim());
    final selected = _entries
        .where(_selectedEntries.contains)
        .map(
          (entry) => _BookmarkEntry(
            entry.location,
            entry.bookmark.copyWith(
              timestamp: entry.bookmark.timestamp + offset,
            ),
          ),
        )
        .toList();
    if (selected.any((entry) => entry.bookmark.timestamp < 0)) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkBatchOffsetInvalid.tr);
      return;
    }
    final changedEntries = [
      ..._entries.where((entry) => !_selectedEntries.contains(entry)),
      ...selected,
    ]..sort((a, b) {
        final byLocation = a.location.compareTo(b.location);
        return byLocation != 0
            ? byLocation
            : a.bookmark.timestamp.compareTo(b.bookmark.timestamp);
      });
    final timestampKeys = changedEntries
        .map((entry) => '${entry.location}\u0000${entry.bookmark.timestamp}')
        .toList();
    if (timestampKeys.toSet().length != timestampKeys.length) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkTimeAlreadyExists.tr);
      return;
    }

    final changedLocations = selected.map((entry) => entry.location).toSet();
    setState(() {
      _entries = changedEntries;
      _selectedEntries.clear();
    });
    await _saveLocations(changedLocations);
  }

  Future<void> _deleteEntry(_BookmarkEntry entry) async {
    setState(() {
      _entries.remove(entry);
      _selectedEntries.remove(entry);
    });
    await _saveLocations({entry.location});
  }

  Future<String?> _askForValue({
    required String title,
    required String label,
    required String initialValue,
    String? Function(String)? validator,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final formKey = GlobalKey<FormState>();
    final result = await Get.dialog<String>(
      AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: Text(title, style: const TextStyle(color: RpColors.white)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: RpColors.white),
            decoration: InputDecoration(labelText: label),
            validator: (value) => validator?.call(value ?? ''),
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Get.back(result: controller.text);
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Get.back(result: controller.text);
              }
            },
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final visibleEntries = _visibleEntries;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: SizedBox(
        width: 720,
        height: 520,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.bookmarkEditorTitle.tr,
                      style: const TextStyle(
                        color: RpColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DropdownButton<bool>(
                    value: _currentFileOnly,
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _currentFileOnly = value;
                        _loading = true;
                      });
                      _loadEntries();
                    },
                    items: [
                      DropdownMenuItem(
                        value: true,
                        child: Text(LocaleKeys.bookmarkCurrentFile.tr),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text(LocaleKeys.bookmarkCurrentPlaylist.tr),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: LocaleKeys.bookmarkSearch.tr,
                  suffixIcon: IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.clear),
                  ),
                ),
                onChanged: (_) {
                  setState(() {
                    _selectedEntries.removeWhere(
                        (entry) => !_visibleEntries.contains(entry));
                  });
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _batchShiftTimes,
                  icon: const Icon(Icons.schedule),
                  label: Text(LocaleKeys.bookmarkBatchChangeTime.tr),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : visibleEntries.isEmpty
                        ? Center(
                            child: Text(
                              LocaleKeys.bookmarkNoResults.tr,
                              style: const TextStyle(color: RpColors.white_300),
                            ),
                          )
                        : ListView.builder(
                            itemCount: visibleEntries.length,
                            itemBuilder: (context, index) {
                              final entry = visibleEntries[index];
                              final key =
                                  '${entry.location}\u0000${entry.bookmark.timestamp}';
                              return CheckboxListTile(
                                value: _selectedEntries.any(
                                  (selected) =>
                                      '${selected.location}\u0000${selected.bookmark.timestamp}' ==
                                      key,
                                ),
                                onChanged: (selected) {
                                  setState(() {
                                    if (selected == true) {
                                      _selectedEntries.add(entry);
                                    } else {
                                      _selectedEntries.removeWhere(
                                        (candidate) =>
                                            candidate.location ==
                                                entry.location &&
                                            candidate.bookmark.timestamp ==
                                                entry.bookmark.timestamp,
                                      );
                                    }
                                  });
                                },
                                title: Text(
                                  entry.bookmark.name.isEmpty
                                      ? entry.bookmark.formattedTimestamp
                                      : entry.bookmark.name,
                                  style: const TextStyle(color: RpColors.white),
                                ),
                                subtitle: Text(
                                  '${path.basename(entry.location)} · ${entry.bookmark.formattedTimestamp}',
                                  style: const TextStyle(
                                    color: RpColors.white_300,
                                  ),
                                ),
                                secondary: PopupMenuButton<String>(
                                  onSelected: (action) async {
                                    switch (action) {
                                      case 'name':
                                        await _editName(entry);
                                        break;
                                      case 'time':
                                        await _editTime(entry);
                                        break;
                                      case 'delete':
                                        await _deleteEntry(entry);
                                        break;
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'name',
                                      child: Text(
                                        LocaleKeys.bookmarkEditNameTooltip.tr,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'time',
                                      child: Text(
                                        LocaleKeys.bookmarkEditTime.tr,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(LocaleKeys.delete.tr),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(LocaleKeys.close.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkEntry {
  final String location;
  final VideoBookmark bookmark;

  const _BookmarkEntry(this.location, this.bookmark);
}
