import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('rein_player/native_playback');

  test('native backends expose and control subtitle tracks and delay',
      () async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'initialize':
          return 1;
        case 'getState':
          return {
            'isPlaying': false,
            'completed': false,
            'position': 0.0,
            'duration': 60.0,
            'transitionCount': 0,
            'error': '',
            'subtitleTracks': [
              {'id': 0, 'title': ''},
              {'id': 2, 'title': 'English'},
            ],
            'subtitleTrack': 2,
            'subtitleDelaySeconds': 1.25,
          };
        default:
          return null;
      }
    });

    final controller = NativePlaybackBackendController();
    try {
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.open('/tmp/sample.mkv');

      expect(
        controller.availableSubtitleTracks.map((track) => track.id),
        ['0', '2'],
      );
      expect(controller.currentSubtitleTrack.value?.id, '2');
      expect(controller.subtitleDelaySeconds.value, 1.25);

      await controller.setSubtitleTrack(
        const SubtitleTrack('0', 'Subtitle track 1', null),
      );
      await controller.setSubtitleDelay(0.75);

      final trackCall = calls.lastWhere(
        (call) => call.method == 'setSubtitleTrack',
      );
      expect(trackCall.arguments, {'trackId': 0});
      final delayCall = calls.lastWhere(
        (call) => call.method == 'setSubtitleDelay',
      );
      expect(delayCall.arguments, {'delaySeconds': 0.75});
    } finally {
      controller.onClose();
      await Future<void>.delayed(Duration.zero);
      messenger.setMockMethodCallHandler(channel, null);
    }
  });
}
