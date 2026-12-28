import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/player_frame/views/navigator_settings_dialog.dart';
import 'package:rein_player/features/player_frame/helpers/linux_mounted_locations.dart';
import 'package:rein_player/features/player_frame/helpers/linux_user_directories.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';
import 'package:rein_player/features/settings/views/menu/menu_items.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _NavigatorSection {
  file(LocaleKeys.navigatorFile, Icons.folder_open),
  album(LocaleKeys.navigatorAlbum, Icons.video_library),
  url(LocaleKeys.navigatorUrl, Icons.language),
  menu(LocaleKeys.navigatorMenu, Icons.menu_book);

  const _NavigatorSection(this.localeKey, this.icon);

  final String localeKey;
  final IconData icon;
}

class NavigatorDialog extends StatefulWidget {
  const NavigatorDialog({
    super.key,
    this.openMenu = false,
    this.initialDirectory,
    this.homeDirectory,
    this.sidebarWidth = Settings.defaultNavigatorSidebarWidth,
    this.opacityPercent = Settings.defaultNavigatorOpacityPercent,
    this.fontScalePercent = Settings.defaultNavigatorFontScalePercent,
    this.showDesktop = true,
    this.showDownloads = true,
    this.showVideos = true,
    this.showMusic = true,
    this.showPictures = true,
    this.showDocuments = true,
    this.showSearch = true,
    this.showMountedLocations = true,
    this.showAlbumSection = true,
    this.showUrlSection = true,
    this.showMenuSection = true,
    this.imagePreviewOnHover = false,
    this.tileView = false,
    this.detailsView = false,
    this.windowSizePreset = NavigatorWindowSizePreset.automatic,
    this.customSizePercent = Settings.defaultNavigatorCustomSizePercent,
    this.backgroundColor = Settings.defaultNavigatorBackgroundColor,
    this.sidebarColor = Settings.defaultNavigatorSidebarColor,
    this.textColor = Settings.defaultNavigatorTextColor,
    this.fontFamily = '',
    this.directoryLoader,
    this.userDirectoryLoader,
    this.mountedLocationsLoader,
  });

  factory NavigatorDialog.fromSettings({bool openMenu = false}) {
    final settings = SettingsController.to.settings;
    final homeDirectory = settings.navigatorHomeDirectory;
    return NavigatorDialog(
      openMenu: openMenu,
      initialDirectory: homeDirectory.isEmpty ? null : homeDirectory,
      homeDirectory: homeDirectory.isEmpty ? null : homeDirectory,
      sidebarWidth: settings.navigatorSidebarWidth,
      opacityPercent: settings.navigatorOpacityPercent,
      fontScalePercent: settings.navigatorFontScalePercent,
      showDesktop: settings.navigatorShowDesktop,
      showDownloads: settings.navigatorShowDownloads,
      showVideos: settings.navigatorShowVideos,
      showMusic: settings.navigatorShowMusic,
      showPictures: settings.navigatorShowPictures,
      showDocuments: settings.navigatorShowDocuments,
      showSearch: settings.navigatorShowSearch,
      showMountedLocations: settings.navigatorShowMountedLocations,
      showAlbumSection: settings.navigatorShowAlbumSection,
      showUrlSection: settings.navigatorShowUrlSection,
      showMenuSection: settings.navigatorShowMenuSection,
      imagePreviewOnHover: settings.navigatorImagePreviewOnHover,
      tileView: settings.navigatorTileView,
      detailsView: settings.navigatorDetailsView,
      windowSizePreset: settings.navigatorWindowSizePreset,
      customSizePercent: settings.navigatorCustomSizePercent,
      backgroundColor: settings.navigatorBackgroundColor,
      sidebarColor: settings.navigatorSidebarColor,
      textColor: settings.navigatorTextColor,
      fontFamily: settings.navigatorFontFamily,
    );
  }

  final bool openMenu;
  final String? initialDirectory;
  final String? homeDirectory;
  final int sidebarWidth;
  final int opacityPercent;
  final int fontScalePercent;
  final bool showDesktop;
  final bool showDownloads;
  final bool showVideos;
  final bool showMusic;
  final bool showPictures;
  final bool showDocuments;
  final bool showSearch;
  final bool showMountedLocations;
  final bool showAlbumSection;
  final bool showUrlSection;
  final bool showMenuSection;
  final bool imagePreviewOnHover;
  final bool tileView;
  final bool detailsView;
  final NavigatorWindowSizePreset windowSizePreset;
  final int customSizePercent;
  final int backgroundColor;
  final int sidebarColor;
  final int textColor;
  final String fontFamily;
  final Future<List<FileSystemEntity>> Function(String path)? directoryLoader;
  final Future<Map<String, String>> Function(String homeDirectory)?
      userDirectoryLoader;
  final Future<List<LinuxMountedLocation>> Function()? mountedLocationsLoader;

  @override
  State<NavigatorDialog> createState() => _NavigatorDialogState();
}

class _NavigatorDialogState extends State<NavigatorDialog> {
  final _searchController = TextEditingController();
  final _pathController = TextEditingController();
  final _urlController = TextEditingController();
  late String _directoryPath;
  late String _homeDirectory;
  late int _sidebarWidth;
  late int _opacityPercent;
  late int _fontScalePercent;
  late bool _showDesktop;
  late bool _showDownloads;
  late bool _showVideos;
  late bool _showMusic;
  late bool _showPictures;
  late bool _showDocuments;
  late bool _showSearch;
  late bool _showMountedLocations;
  late bool _showAlbumSection;
  late bool _showUrlSection;
  late bool _showMenuSection;
  late bool _imagePreviewOnHover;
  late bool _tileView;
  late bool _detailsView;
  late NavigatorWindowSizePreset _windowSizePreset;
  late int _customSizePercent;
  late int _backgroundColor;
  late int _sidebarColor;
  late int _textColor;
  late String _fontFamily;
  late Future<List<FileSystemEntity>> _directoryContents;
  late Future<List<LinuxMountedLocation>> _mountedLocations;
  late Map<String, String> _quickLocationPaths;
  final Map<String, Future<FileStat>> _fileStats = {};
  _NavigatorSection _section = _NavigatorSection.file;

  @override
  void initState() {
    super.initState();
    if (widget.openMenu) _section = _NavigatorSection.menu;
    _homeDirectory = widget.homeDirectory ?? _systemHomeDirectory;
    _directoryPath = widget.initialDirectory ?? _homeDirectory;
    _sidebarWidth = widget.sidebarWidth;
    _opacityPercent = widget.opacityPercent;
    _fontScalePercent = widget.fontScalePercent;
    _showDesktop = widget.showDesktop;
    _showDownloads = widget.showDownloads;
    _showVideos = widget.showVideos;
    _showMusic = widget.showMusic;
    _showPictures = widget.showPictures;
    _showDocuments = widget.showDocuments;
    _showSearch = widget.showSearch;
    _showMountedLocations = widget.showMountedLocations;
    _showAlbumSection = widget.showAlbumSection;
    _showUrlSection = widget.showUrlSection;
    _showMenuSection = widget.showMenuSection;
    _imagePreviewOnHover = widget.imagePreviewOnHover;
    _tileView = widget.tileView;
    _detailsView = widget.detailsView;
    _windowSizePreset = widget.windowSizePreset;
    _customSizePercent = widget.customSizePercent;
    _backgroundColor = widget.backgroundColor;
    _sidebarColor = widget.sidebarColor;
    _textColor = widget.textColor;
    _fontFamily = widget.fontFamily;
    _pathController.text = _directoryPath;
    _directoryContents = _loadDirectory(_directoryPath);
    _mountedLocations = widget.mountedLocationsLoader?.call() ??
      LinuxMountedLocations.load();
    _quickLocationPaths = LinuxUserDirectories.defaults(_homeDirectory);
    _loadQuickLocationPaths();
  }

  Future<void> _loadQuickLocationPaths() async {
    final homeDirectory = _homeDirectory;
    final locations = widget.userDirectoryLoader == null
        ? await LinuxUserDirectories.load(homeDirectory)
        : await widget.userDirectoryLoader!(homeDirectory);
    if (!mounted || _homeDirectory != homeDirectory) return;
    setState(() => _quickLocationPaths = locations);
  }

  String get _systemHomeDirectory =>
      Platform.environment['HOME']?.trim().isNotEmpty == true
          ? Platform.environment['HOME']!
          : Directory.current.path;

  Future<List<FileSystemEntity>> _loadDirectory(String directoryPath) async {
    final loadedEntities = widget.directoryLoader == null
        ? await Directory(directoryPath).list(followLinks: false).toList()
        : await widget.directoryLoader!(directoryPath);
    final entities = loadedEntities
        .where((entity) =>
            entity is Directory ||
            (entity is File &&
                (RpMediaHelper.isMediaFile(entity.path) ||
                    (_imagePreviewOnHover &&
                        _isPreviewableImage(entity.path)))))
        .toList();
    entities.sort((first, second) {
      if ((first is Directory) != (second is Directory)) {
        return first is Directory ? -1 : 1;
      }
      return path
          .basename(first.path)
          .toLowerCase()
          .compareTo(path.basename(second.path).toLowerCase());
    });
    return entities;
  }

  void _navigateTo(String directoryPath) {
    final trimmedPath = directoryPath.trim();
    if (trimmedPath.isEmpty) return;
    setState(() {
      _directoryPath = path.normalize(trimmedPath);
      _pathController.text = _directoryPath;
      _directoryContents = _loadDirectory(_directoryPath);
      _fileStats.clear();
    });
  }

  Future<void> _openFile(FileSystemEntity entity) async {
    if (entity is Directory) {
      _navigateTo(entity.path);
      return;
    }
    if (entity is! File) return;

    try {
      await ControlsController.to.openFilePath(entity.path);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenFile.trParams({
          'file': path.basename(entity.path),
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> _addDirectoryFiles(List<FileSystemEntity> entities) async {
    final files = entities.whereType<File>().toList();
    if (files.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.navigatorNoMediaInFolder.tr);
      return;
    }
    AlbumContentController.to.addItemsToPlaylistContent(
      files
          .map(
            (file) => PlaylistItem(
              name: path.basename(file.path),
              location: file.path,
              isDirectory: false,
              type: RpMediaHelper.getPlaylistItemType(file.path),
            ),
          )
          .toList(),
    );
    RpSnackbar.success(
      message: LocaleKeys.navigatorAddedFilesToPlaylist
          .trParams({'count': files.length.toString()}),
    );
  }

  Future<void> _openUrlNavigatorEntry(Album album) async {
    final albums = AlbumController.to.albums;
    final index = albums.indexWhere((candidate) => candidate.id == album.id);
    if (index < 0) return;
    await AlbumController.to.updateSelectedAlbumIndex(index);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _openEnteredUrl() async {
    try {
      await ControlsController.to.openUrl(_urlController.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenUrl
            .trParams({'error': error.toString()}),
      );
    }
  }

  Future<void> _openSettings() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const NavigatorSettingsDialog(),
    );
    if (saved != true || !mounted) return;
    final settings = SettingsController.to.settings;
    final configuredHome = settings.navigatorHomeDirectory;
    setState(() {
      _homeDirectory =
          configuredHome.isEmpty ? _systemHomeDirectory : configuredHome;
      _sidebarWidth = settings.navigatorSidebarWidth;
      _opacityPercent = settings.navigatorOpacityPercent;
      _fontScalePercent = settings.navigatorFontScalePercent;
      _showDesktop = settings.navigatorShowDesktop;
      _showDownloads = settings.navigatorShowDownloads;
      _showVideos = settings.navigatorShowVideos;
      _showMusic = settings.navigatorShowMusic;
      _showPictures = settings.navigatorShowPictures;
      _showDocuments = settings.navigatorShowDocuments;
      _showSearch = settings.navigatorShowSearch;
      _showMountedLocations = settings.navigatorShowMountedLocations;
      _showAlbumSection = settings.navigatorShowAlbumSection;
      _showUrlSection = settings.navigatorShowUrlSection;
      _showMenuSection = settings.navigatorShowMenuSection;
      _imagePreviewOnHover = settings.navigatorImagePreviewOnHover;
      _tileView = settings.navigatorTileView;
      _detailsView = settings.navigatorDetailsView;
      _windowSizePreset = settings.navigatorWindowSizePreset;
      _customSizePercent = settings.navigatorCustomSizePercent;
      _backgroundColor = settings.navigatorBackgroundColor;
      _sidebarColor = settings.navigatorSidebarColor;
      _textColor = settings.navigatorTextColor;
      _fontFamily = settings.navigatorFontFamily;
      if (!_isSectionVisible(_section)) _section = _NavigatorSection.file;
    });
    if (!_showSearch) _searchController.clear();
    _loadQuickLocationPaths();
    _navigateTo(_homeDirectory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pathController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final automaticSize =
        _windowSizePreset == NavigatorWindowSizePreset.automatic;
    final fullscreen =
        _windowSizePreset == NavigatorWindowSizePreset.fullscreen;
    final targetSize = switch (_windowSizePreset) {
      NavigatorWindowSizePreset.automatic => Size(
          (screenSize.width - 40).clamp(280.0, 1100.0),
          (screenSize.height - 60).clamp(300.0, 720.0),
        ),
      NavigatorWindowSizePreset.size640x480 => const Size(640, 480),
      NavigatorWindowSizePreset.size800x600 => const Size(800, 600),
      NavigatorWindowSizePreset.size1024x768 => const Size(1024, 768),
      NavigatorWindowSizePreset.size1280x1024 => const Size(1280, 1024),
      NavigatorWindowSizePreset.size1920x1080 => const Size(1920, 1080),
      NavigatorWindowSizePreset.fullscreen =>
        Size(screenSize.width, screenSize.height),
      NavigatorWindowSizePreset.custom => Size(
          screenSize.width * _customSizePercent / 100,
          screenSize.height * _customSizePercent / 100,
        ),
    };
    final dialogWidth = automaticSize || fullscreen
        ? targetSize.width
        : _fitDimension(targetSize.width, screenSize.width - 80, 280);
    final dialogHeight = automaticSize || fullscreen
        ? targetSize.height
        : _fitDimension(targetSize.height, screenSize.height - 48, 300);
    final sidebarWidth = _sidebarWidth
        .toDouble()
        .clamp(120.0, (dialogWidth - 180).clamp(120.0, 440.0).toDouble())
        .toDouble();
    final textScale = _fontScalePercent / 100;
    final fontFamily = _fontFamily.isEmpty ? null : _fontFamily;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme
            .apply(fontSizeFactor: textScale, fontFamily: fontFamily),
        primaryTextTheme: theme.primaryTextTheme
            .apply(fontSizeFactor: textScale, fontFamily: fontFamily),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: Color(_textColor),
          fontSize: 14 * textScale,
          fontFamily: fontFamily,
        ),
        child: Opacity(
          opacity: _opacityPercent / 100,
          child: Dialog(
            insetPadding: fullscreen ? EdgeInsets.zero : null,
            backgroundColor: Color(_backgroundColor),
            child: SizedBox(
              width: dialogWidth,
              height: dialogHeight,
              child: Column(
                children: [
                  _buildTitleBar(),
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: sidebarWidth,
                          child: Container(
                            key: const ValueKey('navigator-sidebar'),
                            color: Color(_sidebarColor),
                            child: _buildSectionList(),
                          ),
                        ),
                        const VerticalDivider(
                          width: 1,
                          color: RpColors.black_600,
                        ),
                        Expanded(child: _buildSelectedSection()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _fitDimension(double desired, double available, double minimum) {
    final maximum = available > 0 ? available : minimum;
    final lowerBound = maximum < minimum ? maximum : minimum;
    return desired.clamp(lowerBound, maximum).toDouble();
  }

  Widget _buildTitleBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: RpColors.gray_800,
        border: Border(bottom: BorderSide(color: RpColors.black_600)),
      ),
      child: Row(
        children: [
          Text(
            _section.localeKey.tr,
            style: TextStyle(
              color: Color(_textColor),
              fontSize: 16 * _fontScalePercent / 100,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: LocaleKeys.navigatorSettings.tr,
            onPressed: _openSettings,
            icon: const Icon(
              Icons.settings_outlined,
              color: RpColors.white_300,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: RpColors.white_300, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionList() {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      children: [
        for (final section in _NavigatorSection.values)
          if (_isSectionVisible(section))
          ListTile(
            selected: _section == section,
            selectedTileColor: RpColors.black_600,
            leading: Icon(section.icon, color: RpColors.white_300),
            title: Text(
              section.localeKey.tr,
              style: TextStyle(color: Color(_textColor)),
            ),
            onTap: () => setState(() => _section = section),
          ),
      ],
    );
  }

  bool _isSectionVisible(_NavigatorSection section) => switch (section) {
        _NavigatorSection.file => true,
        _NavigatorSection.album => _showAlbumSection,
        _NavigatorSection.url => _showUrlSection,
        _NavigatorSection.menu => _showMenuSection,
      };

  Widget _buildSelectedSection() {
    return switch (_section) {
      _NavigatorSection.file => _buildFileNavigator(),
      _NavigatorSection.album => _buildAlbumNavigator(),
      _NavigatorSection.url => _buildUrlNavigator(),
      _NavigatorSection.menu => _buildMenuNavigator(),
    };
  }

  Widget _buildFileNavigator() {
    final home = _homeDirectory;
    final quickLocations = <({String label, String path, bool visible})>[
      (label: LocaleKeys.navigatorHome.tr, path: home, visible: true),
      (
        label: LocaleKeys.navigatorDesktop.tr,
        path: _quickLocationPaths[LinuxUserDirectories.desktop]!,
        visible: _showDesktop,
      ),
      (
        label: LocaleKeys.navigatorDownloads.tr,
        path: _quickLocationPaths[LinuxUserDirectories.downloads]!,
        visible: _showDownloads,
      ),
      (
        label: LocaleKeys.navigatorVideos.tr,
        path: _quickLocationPaths[LinuxUserDirectories.videos]!,
        visible: _showVideos,
      ),
      (
        label: LocaleKeys.navigatorMusic.tr,
        path: _quickLocationPaths[LinuxUserDirectories.music]!,
        visible: _showMusic,
      ),
      (
        label: LocaleKeys.navigatorPictures.tr,
        path: _quickLocationPaths[LinuxUserDirectories.pictures]!,
        visible: _showPictures,
      ),
      (
        label: LocaleKeys.navigatorDocuments.tr,
        path: _quickLocationPaths[LinuxUserDirectories.documents]!,
        visible: _showDocuments,
      ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Wrap(
            spacing: 4,
            children: [
              for (final location in quickLocations)
                if (location.visible && Directory(location.path).existsSync())
                  TextButton(
                    onPressed: () => _navigateTo(location.path),
                    child: Text(location.label),
                  ),
              if (_showMountedLocations)
                FutureBuilder<List<LinuxMountedLocation>>(
                  future: _mountedLocations,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        LocaleKeys.navigatorCouldNotListMountedLocations
                            .trParams({'error': snapshot.error.toString()}),
                        style: const TextStyle(color: RpColors.white_300),
                      );
                    }
                    if (!snapshot.hasData) return const SizedBox.shrink();
                    return Wrap(
                      spacing: 4,
                      children: [
                        for (final location in snapshot.data!)
                          Tooltip(
                            message: location.path,
                            child: TextButton.icon(
                              onPressed: () => _navigateTo(location.path),
                              icon: const Icon(Icons.storage, size: 16),
                              label: Text(location.name),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: LocaleKeys.navigatorParentFolder.tr,
                onPressed: () {
                  final parent = path.dirname(_directoryPath);
                  if (parent != _directoryPath) _navigateTo(parent);
                },
                icon: const Icon(Icons.arrow_upward),
              ),
              Expanded(
                child: TextField(
                  controller: _pathController,
                  style: TextStyle(color: Color(_textColor)),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorLocation.tr,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: _navigateTo,
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorGoToLocation.tr,
                onPressed: () => _navigateTo(_pathController.text),
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorAddSupportedFiles.tr,
                onPressed: () async {
                  final entities = await _directoryContents;
                  if (mounted) await _addDirectoryFiles(entities);
                },
                icon: const Icon(Icons.playlist_add),
              ),
            ],
          ),
        ),
        if (_showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Color(_textColor)),
              decoration: InputDecoration(
                isDense: true,
                hintText: LocaleKeys.navigatorSearchFilesFolders.tr,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<FileSystemEntity>>(
            future: _directoryContents,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      LocaleKeys.navigatorCouldNotList.trParams({
                        'path': _directoryPath,
                        'error': snapshot.error.toString(),
                      }),
                      style: const TextStyle(color: RpColors.white_300),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final query = _searchController.text.trim().toLowerCase();
              final entities = (snapshot.data ?? const <FileSystemEntity>[])
                  .where((entity) =>
                      path.basename(entity.path).toLowerCase().contains(query))
                  .toList();
              if (entities.isEmpty) {
                return Center(
                  child: Text(
                    LocaleKeys.navigatorNoSupportedItems.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                );
              }
              if (_detailsView) {
                return ListView.builder(
                  itemCount: entities.length,
                  itemBuilder: (context, index) =>
                      _withImagePreview(
                        entities[index],
                        _buildFileDetailsTile(entities[index]),
                      ),
                );
              }
              return _tileView
                  ? GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 180,
                        childAspectRatio: 1.35,
                      ),
                      itemCount: entities.length,
                      itemBuilder: (context, index) =>
                          _withImagePreview(
                            entities[index],
                            _buildFileTile(entities[index]),
                          ),
                    )
                  : ListView.builder(
                      itemCount: entities.length,
                      itemBuilder: (context, index) =>
                          _withImagePreview(
                            entities[index],
                            _buildFileListTile(entities[index]),
                          ),
                    );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFileListTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    return ListTile(
      dense: true,
      leading: Icon(
        isDirectory ? Icons.folder : Icons.play_circle_outline,
        color: isDirectory ? Colors.amber : RpColors.white_300,
      ),
      title: Text(
        path.basename(entity.path),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Color(_textColor)),
      ),
      subtitle: isDirectory
          ? null
          : Text(
              path.extension(entity.path).toUpperCase(),
              style: const TextStyle(color: RpColors.white_300),
            ),
      onTap: () => _openFile(entity),
    );
  }

  Widget _buildFileTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    return Card(
      color: RpColors.gray_800,
      child: InkWell(
        onTap: () => _openFile(entity),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isDirectory ? Icons.folder : Icons.play_circle_outline,
                color: isDirectory ? Colors.amber : RpColors.white_300,
                size: 30,
              ),
              const SizedBox(height: 6),
              Text(
                path.basename(entity.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(_textColor)),
              ),
              if (!isDirectory)
                Text(
                  path.extension(entity.path).toUpperCase(),
                  style: const TextStyle(color: RpColors.white_300),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileDetailsTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    final stat = _fileStats.putIfAbsent(entity.path, () => entity.stat());
    return FutureBuilder<FileStat>(
      future: stat,
      builder: (context, snapshot) {
        final extension = path.extension(entity.path).replaceFirst('.', '');
        final size = snapshot.hasData
            ? _formatFileSize(snapshot.data!.size)
            : snapshot.hasError
                ? '--'
                : '...';
        final modified = snapshot.hasData
          ? _formatFileModified(snapshot.data!.modified)
          : '...';
        return ListTile(
          dense: true,
          leading: Icon(
            isDirectory ? Icons.folder : Icons.play_circle_outline,
            color: isDirectory ? Colors.amber : RpColors.white_300,
          ),
          title: Text(
            path.basename(entity.path),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Color(_textColor)),
          ),
          subtitle: Text(
            isDirectory
                ? '${LocaleKeys.navigatorFolderItem.tr} | $modified'
                : '${extension.toUpperCase()} | $size | $modified',
            style: const TextStyle(color: RpColors.white_300),
          ),
          onTap: () => _openFile(entity),
        );
      },
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatFileModified(DateTime modified) {
    final local = modified.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  static const _previewableImageExtensions = {
    '.bmp',
    '.gif',
    '.jpeg',
    '.jpg',
    '.png',
    '.webp',
  };

  bool _isPreviewableImage(String filePath) =>
      _previewableImageExtensions.contains(path.extension(filePath).toLowerCase());

  Widget _withImagePreview(FileSystemEntity entity, Widget child) {
    if (!_imagePreviewOnHover ||
        entity is! File ||
        !_isPreviewableImage(entity.path)) {
      return child;
    }

    return Tooltip(
      waitDuration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: 280),
      richMessage: TextSpan(
        style: TextStyle(color: Color(_textColor)),
        children: [
          TextSpan(text: path.basename(entity.path)),
          const TextSpan(text: '\n'),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: SizedBox(
              width: 240,
              height: 160,
              child: Image.file(
                entity,
                fit: BoxFit.contain,
                cacheWidth: 480,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image_outlined,
                  color: RpColors.white_300,
                  size: 40,
                ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildAlbumNavigator() {
    return Obx(() {
      final albums = AlbumController.to.albums;
      final content = AlbumContentController.to.currentContent;
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return ListTile(
                  dense: true,
                  selected:
                      AlbumController.to.selectedAlbumIndex.value == index,
                  leading: const Icon(Icons.folder, color: Colors.amber),
                  title: Text(
                    album.name,
                    style: TextStyle(color: Color(_textColor)),
                  ),
                  subtitle: Text(
                    album.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  onTap: () =>
                      AlbumController.to.updateSelectedAlbumIndex(index),
                );
              },
            ),
          ),
          const Divider(height: 1, color: RpColors.black_600),
          Expanded(
            child: content.isEmpty
                ? Center(
                    child: Text(
                      LocaleKeys.navigatorNoAlbumItems.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  )
                : ListView.builder(
                    itemCount: content.length,
                    itemBuilder: (context, index) {
                      final item = content[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          item.isDirectory
                              ? Icons.folder
                              : Icons.play_circle_outline,
                          color: item.isDirectory
                              ? Colors.amber
                              : RpColors.white_300,
                        ),
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Color(_textColor)),
                        ),
                        onTap: () =>
                            AlbumContentController.to.handleItemOnTap(item),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  Widget _buildUrlNavigator() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: TextStyle(color: Color(_textColor)),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorMediaUrl.tr,
                    hintText: 'https://example.com/video.mp4',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _openEnteredUrl(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _openEnteredUrl,
                child: Text(LocaleKeys.navigatorOpen.tr),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: Obx(() {
            final albums = AlbumController.to.albums
                .where((album) =>
                    album.type == AlbumType.remoteFileNavigator ||
                    album.type == AlbumType.externalPlaylist)
                .toList();
            if (albums.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.navigatorNoSavedNavigators.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              );
            }
            return ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return ListTile(
                  leading:
                      const Icon(Icons.language, color: RpColors.white_300),
                  title: Text(
                    album.name,
                    style: TextStyle(color: Color(_textColor)),
                  ),
                  subtitle: Text(
                    album.remoteHost.isNotEmpty
                        ? '${album.remoteProtocol}://${album.remoteHost}'
                        : album.externalSource,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  onTap: () => _openUrlNavigatorEntry(album),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMenuNavigator() {
    final menuItems = defaultMenuData
        .where((item) => item.text != LocaleKeys.menuNavigate.tr)
        .toList();
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final item in menuItems) _buildMenuEntry(item),
      ],
    );
  }

  Widget _buildMenuEntry(RpMenuItem item) {
    if (item.hasSubMenu) {
      return ExpansionTile(
        leading: item.icon == null ? null : Icon(item.icon),
        title: Text(item.text, style: TextStyle(color: Color(_textColor))),
        children: [
          for (final child in item.subMenuItems!) _buildMenuEntry(child),
        ],
      );
    }
    return ListTile(
      dense: true,
      leading: item.icon == null ? null : Icon(item.icon),
      title: Text(item.text, style: TextStyle(color: Color(_textColor))),
      enabled: item.enabled,
      onTap: item.enabled
          ? () {
              final action = item.onTap;
              Navigator.of(context).pop();
              action?.call();
            }
          : null,
    );
  }
}
