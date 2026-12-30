import 'dart:async';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

class PlaybackSpeedController extends GetxController {
  static PlaybackSpeedController get to => Get.find();

  final List<double> speedOptions = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0
  ];

  final RxInt currentSpeedIndex = 3.obs;

  final Rx<double> currentSpeed = 1.0.obs;

  final RxBool showOverlay = false.obs;

  Timer? _overlayTimer;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    if (settings.keepPlaybackSpeedChanges) {
      final savedIndex = speedOptions.indexOf(settings.playbackSpeed);
      if (savedIndex >= 0) {
        currentSpeedIndex.value = savedIndex;
        currentSpeed.value = settings.playbackSpeed;
      }
    }
  }

  void increaseSpeed() {
    if (currentSpeedIndex.value < speedOptions.length - 1) {
      currentSpeedIndex.value++;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void decreaseSpeed() {
    if (currentSpeedIndex.value > 0) {
      currentSpeedIndex.value--;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void updateSpeed(double speed) {
    if (SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv &&
        NativePlaybackBackendController.to.hasLiveAudioCapture) {
      return;
    }
    currentSpeed.value = speed;
    final index = speedOptions.indexOf(speed);
    if (index >= 0) currentSpeedIndex.value = index;
    unawaited(SettingsController.to.updatePlaybackSpeed(speed));
    unawaited(_applySpeed(speed));
    showOverlay.value = true;

    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      showOverlay.value = false;
    });
  }

  Future<void> applyCurrentSpeed() async {
    await _applySpeed(currentSpeed.value);
  }

  Future<void> _applySpeed(double speed) async {
    final settings = SettingsController.to.settings;
    if (settings.playbackBackend == PlaybackBackendKind.mpv) {
      final player = VideoPlayer.getInstance.player;
      await VideoPlayer.getInstance.setProperty(
        'audio-pitch-correction',
        settings.audioTimeStretchMode == AudioTimeStretchMode.shiftPitch
            ? 'no'
            : 'yes',
      );
      await player.setRate(speed);
    } else {
      final nativeController = NativePlaybackBackendController.to;
      if (!nativeController.hasLiveAudioCapture) {
        await nativeController.setRate(speed);
      }
    }
  }

  String get speedText => '${currentSpeed.value}x';
}
