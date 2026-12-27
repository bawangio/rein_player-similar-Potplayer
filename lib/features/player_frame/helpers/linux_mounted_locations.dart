import 'dart:io';

import 'package:path/path.dart' as p;

class LinuxMountedLocation {
  const LinuxMountedLocation(this.path);

  final String path;

  String get name => p.basename(path);
}

class LinuxMountedLocations {
  static Future<List<LinuxMountedLocation>> load() async {
    if (!Platform.isLinux) return const [];

    final mountInfo = await File('/proc/self/mountinfo').readAsLines();
    final locations = parseMountInfo(mountInfo);
    final existing = <LinuxMountedLocation>[];
    for (final location in locations) {
      if (await Directory(location.path).exists()) existing.add(location);
    }
    return existing;
  }

  static List<LinuxMountedLocation> parseMountInfo(Iterable<String> lines) {
    final mountPaths = <String>{};
    for (final line in lines) {
      final fields = line.split(' ');
      final separator = fields.indexOf('-');
      if (separator < 6 || separator + 2 >= fields.length) {
        throw FormatException('Malformed mountinfo line.', line);
      }

      final mountPath = _unescapeMountField(fields[4]);
      final fileSystem = fields[separator + 1].toLowerCase();
      if (_isUserVisibleMount(mountPath, fileSystem)) {
        mountPaths.add(mountPath);
      }
    }

    final locations =
        mountPaths.map(LinuxMountedLocation.new).toList(growable: false);
    locations.sort(
      (left, right) => left.path.toLowerCase().compareTo(
            right.path.toLowerCase(),
          ),
    );
    return locations;
  }

  static bool _isUserVisibleMount(String mountPath, String fileSystem) {
    if (mountPath == '/media' ||
        mountPath.startsWith('/media/') ||
        mountPath == '/mnt' ||
        mountPath.startsWith('/mnt/') ||
        mountPath == '/run/media' ||
        mountPath.startsWith('/run/media/')) {
      return true;
    }

    const networkFileSystems = {
      'nfs',
      'nfs4',
      'cifs',
      'smb3',
      'sshfs',
      'davfs',
      'ceph',
      '9p',
      'glusterfs',
      'fuse.sshfs',
      'fuse.rclone',
      'fuse.curlftpfs',
    };
    return networkFileSystems.contains(fileSystem);
  }

  static String _unescapeMountField(String value) {
    return value.replaceAllMapped(RegExp(r'\\(040|011|012|134)'), (match) {
      return switch (match.group(1)) {
        '040' => ' ',
        '011' => '\t',
        '012' => '\n',
        '134' => r'\',
        _ => match[0]!,
      };
    });
  }
}
