import 'dart:io';

import 'package:path/path.dart' as p;

class LinuxUserDirectories {
  static const desktop = 'desktop';
  static const downloads = 'downloads';
  static const videos = 'videos';
  static const music = 'music';
  static const pictures = 'pictures';
  static const documents = 'documents';

  static const _xdgKeys = {
    'XDG_DESKTOP_DIR': desktop,
    'XDG_DOWNLOAD_DIR': downloads,
    'XDG_VIDEOS_DIR': videos,
    'XDG_MUSIC_DIR': music,
    'XDG_PICTURES_DIR': pictures,
    'XDG_DOCUMENTS_DIR': documents,
  };

  static Map<String, String> defaults(String homeDirectory) => {
        desktop: p.join(homeDirectory, 'Desktop'),
        downloads: p.join(homeDirectory, 'Downloads'),
        videos: p.join(homeDirectory, 'Videos'),
        music: p.join(homeDirectory, 'Music'),
        pictures: p.join(homeDirectory, 'Pictures'),
        documents: p.join(homeDirectory, 'Documents'),
      };

  static Future<Map<String, String>> load(
    String homeDirectory, {
    String? configDirectory,
  }) async {
    final locations = defaults(homeDirectory);
    if (!Platform.isLinux) return locations;

    final environmentConfig = Platform.environment['XDG_CONFIG_HOME']?.trim();
    final resolvedConfigDirectory = configDirectory ??
        (environmentConfig != null &&
                environmentConfig.isNotEmpty &&
                p.isAbsolute(environmentConfig)
            ? environmentConfig
            : p.join(homeDirectory, '.config'));
    try {
      return parse(
        homeDirectory,
        await File(p.join(resolvedConfigDirectory, 'user-dirs.dirs'))
            .readAsLines(),
      );
    } on FileSystemException {
      return locations;
    } on FormatException {
      return locations;
    }
  }

  static Map<String, String> parse(
    String homeDirectory,
    Iterable<String> lines,
  ) {
    final locations = defaults(homeDirectory);
    final assignmentPattern = RegExp(
      r'^\s*(XDG_(?:DESKTOP|DOWNLOAD|VIDEOS|MUSIC|PICTURES|DOCUMENTS)_DIR)\s*=\s*"((?:[^"\\]|\\.)*)"\s*(?:#.*)?$',
    );

    for (final line in lines) {
      final assignment = assignmentPattern.firstMatch(line);
      if (assignment == null) continue;
      final locationKey = _xdgKeys[assignment.group(1)];
      if (locationKey == null) continue;

      final configuredPath = _resolvePath(
        homeDirectory,
        assignment.group(2)!.replaceAll(r'\"', '"').replaceAll(r'\\', '\\'),
      );
      if (configuredPath != null) locations[locationKey] = configuredPath;
    }
    return locations;
  }

  static String? _resolvePath(String homeDirectory, String value) {
    if (value == r'$HOME' || value == r'${HOME}') return p.normalize(homeDirectory);
    if (value.startsWith(r'$HOME/')) {
      value = p.join(homeDirectory, value.substring(r'$HOME/'.length));
    } else if (value.startsWith(r'${HOME}/')) {
      value = p.join(homeDirectory, value.substring(r'${HOME}/'.length));
    } else if (!p.isAbsolute(value)) {
      return null;
    }
    if (value.contains(r'$')) return null;
    return p.normalize(value);
  }
}