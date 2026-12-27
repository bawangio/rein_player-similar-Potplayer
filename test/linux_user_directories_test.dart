import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/features/player_frame/helpers/linux_user_directories.dart';

void main() {
  test('resolves configured XDG folders and preserves safe fallbacks', () {
    final locations = LinuxUserDirectories.parse('/home/alex', [
      r'XDG_DESKTOP_DIR="$HOME/Schreibtisch"',
      'XDG_DOWNLOAD_DIR="/data/downloads"',
      r'XDG_VIDEOS_DIR="$OTHER/Videos"',
      r'XDG_DOCUMENTS_DIR="$HOME/Dokumente"',
      'XDG_MUSIC_DIR=Music',
    ]);

    expect(locations[LinuxUserDirectories.desktop], '/home/alex/Schreibtisch');
    expect(locations[LinuxUserDirectories.downloads], '/data/downloads');
    expect(locations[LinuxUserDirectories.videos], '/home/alex/Videos');
    expect(locations[LinuxUserDirectories.music], '/home/alex/Music');
    expect(locations[LinuxUserDirectories.pictures], '/home/alex/Pictures');
    expect(locations[LinuxUserDirectories.documents], '/home/alex/Dokumente');
  });

  test('loads user directories from the XDG configuration file', () async {
    final home = await Directory.systemTemp.createTemp('rein-xdg-user-dirs-');
    addTearDown(() => home.delete(recursive: true));
    final config = Directory(p.join(home.path, 'settings'));
    await config.create();
    await File(p.join(config.path, 'user-dirs.dirs')).writeAsString(
      'XDG_PICTURES_DIR="\$HOME/Images and Photos"\n'
      'XDG_DOCUMENTS_DIR="/data/docs"\n',
    );

    final locations = await LinuxUserDirectories.load(
      home.path,
      configDirectory: config.path,
    );

    expect(
      locations[LinuxUserDirectories.pictures],
      p.join(home.path, 'Images and Photos'),
    );
    expect(locations[LinuxUserDirectories.documents], '/data/docs');
  });
}