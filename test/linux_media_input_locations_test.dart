import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';

void main() {
  test('disc sources are identified by supported playback schemes', () {
    expect(LinuxMediaInputLocations.isOpticalDisc('dvd://'), isTrue);
    expect(LinuxMediaInputLocations.isOpticalDisc('bd://'), isTrue);
    expect(
      LinuxMediaInputLocations.isOpticalDisc('bluray:///dev/sr0'),
      isTrue,
    );
    expect(LinuxMediaInputLocations.isOpticalDisc('/tmp/video.mkv'), isFalse);
    expect(
      LinuxMediaInputLocations.isOpticalDisc('https://example.test/video'),
      isFalse,
    );
  });
}
