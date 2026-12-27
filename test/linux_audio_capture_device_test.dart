import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

void main() {
  test('audio capture device parses a valid platform map', () {
    final device = LinuxAudioCaptureDevice.fromPlatformValue({
      'id': 'Audio/Source|USB microphone|device.path=(string)/dev/input',
      'name': 'USB microphone',
    });

    expect(device.id, startsWith('Audio/Source|'));
    expect(device.name, 'USB microphone');
  });

  test('audio capture device rejects incomplete platform values', () {
    expect(
      () => LinuxAudioCaptureDevice.fromPlatformValue({
        'id': '',
        'name': 'USB microphone',
      }),
      throwsFormatException,
    );
    expect(
      () => LinuxAudioCaptureDevice.fromPlatformValue(null),
      throwsFormatException,
    );
  });
}
