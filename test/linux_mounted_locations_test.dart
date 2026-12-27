import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/helpers/linux_mounted_locations.dart';

void main() {
  test('includes removable and supported network mounts only', () {
    final locations = LinuxMountedLocations.parseMountInfo([
      r'36 25 8:1 / /media/alex/USB\040Drive rw,nosuid - vfat /dev/sdb1 rw',
      '37 25 0:45 / /home/alex/shared rw - nfs4 server:/export rw',
      '38 25 0:46 / /run/user/1000 rw - fuse.portal portal rw',
      '39 25 0:47 / /sys rw - sysfs sysfs rw',
      '40 25 8:2 / /mnt/archive rw - ext4 /dev/sdc1 rw',
    ]);

    expect(
      locations.map((location) => location.path),
      [
        '/home/alex/shared',
        '/media/alex/USB Drive',
        '/mnt/archive',
      ],
    );
    expect(locations[1].name, 'USB Drive');
  });

  test('reports malformed mount records instead of silently hiding them', () {
    expect(
      () => LinuxMountedLocations.parseMountInfo(['not a mount record']),
      throwsFormatException,
    );
  });
}
