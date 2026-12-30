import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

class AudioProcessingController extends GetxController {
  static AudioProcessingController get to => Get.find();

  Future<void> applyAll() async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message:
            'Advanced audio processing is currently available for the mpv backend.',
      );
      return;
    }
    final settings = SettingsController.to.settings;
    try {
      await VideoPlayer.getInstance.setProperty(
        'audio-delay',
        (settings.audioSyncMs / 1000).toStringAsFixed(3),
      );
      final graph = VideoProcessingController.mpvAudioProcessingFilterGraph(
        channelMode: settings.audioChannelMode,
        leftBalancePercent: settings.audioLeftBalancePercent,
        rightBalancePercent: settings.audioRightBalancePercent,
        outputLayout: settings.audioOutputLayout,
        sampleRateMode: settings.audioSampleRateMode,
        voiceRemovalEnabled: settings.audioVoiceRemovalEnabled,
        voiceEmphasisEnabled: settings.audioVoiceEmphasisEnabled,
        pitchPercent: settings.audioPitchPercent,
      );
      await VideoProcessingController.to.applyMpvAudioProcessingFilter(
        graph: graph ?? '',
        enabled: graph != null,
      );
    } catch (error) {
      RpSnackbar.error(
        message: 'Could not apply Linux audio processing: $error',
      );
      rethrow;
    }
  }

  Future<void> reset() async {
    await SettingsController.to.updateAudioProcessing(
      channelMode: AudioChannelMode.both,
      syncMs: Settings.defaultAudioSyncMs,
      leftBalancePercent: Settings.defaultAudioBalancePercent,
      rightBalancePercent: Settings.defaultAudioBalancePercent,
      outputLayout: AudioOutputLayout.sameAsInput,
      sampleRateMode: AudioSampleRateMode.sameAsInput,
      voiceRemovalEnabled: false,
      voiceEmphasisEnabled: false,
      pitchPercent: Settings.defaultAudioPitchPercent,
    );
    await applyAll();
  }
}
