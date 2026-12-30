import 'dart:async';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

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
    unawaited(
      _applySpeed(speed).catchError((Object error) {
        RpSnackbar.error(
          message: LocaleKeys.playbackAudioAlgorithmUnavailable
              .trParams({'error': error.toString()}),
        );
      }),
    );
    showOverlay.value = true;

    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      showOverlay.value = false;
    });
  }

  Future<void> applyCurrentSpeed({AudioTimeStretchMode? mode}) async {
    await _applySpeed(currentSpeed.value, mode: mode);
  }

  Future<void> _applySpeed(
    double speed, {
    AudioTimeStretchMode? mode,
  }) async {
    final settings = SettingsController.to.settings;
    if (settings.playbackBackend == PlaybackBackendKind.mpv) {
      final player = VideoPlayer.getInstance.player;
      switch (mode ?? settings.audioTimeStretchMode) {
        case AudioTimeStretchMode.preservePitch:
          await VideoPlayer.getInstance.setProperty('af', '');
          await VideoPlayer.getInstance.setProperty(
            'audio-pitch-correction',
            'yes',
          );
        case AudioTimeStretchMode.shiftPitch:
          await VideoPlayer.getInstance.setProperty('af', '');
          await VideoPlayer.getInstance.setProperty(
            'audio-pitch-correction',
            'no',
          );
        case AudioTimeStretchMode.rubberband:
          await VideoPlayer.getInstance.setProperty(
            'af',
            'rubberband=tempo=${speed.toStringAsFixed(2)}',
          );
          await VideoPlayer.getInstance.setProperty(
            'audio-pitch-correction',
            'no',
          );
        case AudioTimeStretchMode.ffmpegAtempo:
          await VideoPlayer.getInstance.setProperty(
            'af',
            _ffmpegAtempoFilter(speed),
          );
          await VideoPlayer.getInstance.setProperty(
            'audio-pitch-correction',
            'no',
          );
      }
      await player.setRate(speed);
    } else {
      final nativeController = NativePlaybackBackendController.to;
      if (!nativeController.hasLiveAudioCapture) {
        await nativeController.setRate(speed);
      }
    }
  }

  String _ffmpegAtempoFilter(double speed) {
    var remaining = speed;
    final factors = <double>[];
    while (remaining < 0.5) {
      factors.add(0.5);
      remaining /= 0.5;
    }
    while (remaining > 2) {
      factors.add(2);
      remaining /= 2;
    }
    factors.add(remaining);
    final filters = factors
        .map((factor) => 'atempo=${factor.toStringAsFixed(2)}')
        .join(',');
    return 'lavfi=[$filters]';
  }

  String get speedText => '${currentSpeed.value}x';
}
