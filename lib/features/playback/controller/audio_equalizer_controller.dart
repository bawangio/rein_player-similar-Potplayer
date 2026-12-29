import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/models/audio_equalizer_preset.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';

class AudioEqualizerController extends GetxController {
  static AudioEqualizerController get to => Get.find();

  final enabled = false.obs;
  final selectedPreset = 'default'.obs;
  final gains = <double>[...AudioEqualizerPreset.values.first.gains].obs;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    enabled.value = settings.audioEqualizerEnabled;
    selectedPreset.value = settings.audioEqualizerPreset == 'custom' ||
            AudioEqualizerPreset.byId(settings.audioEqualizerPreset) != null
        ? settings.audioEqualizerPreset
        : 'default';
    gains.assignAll(settings.audioEqualizerGains);
  }

  void setBandGain(int index, double gain) {
    if (index < 0 || index >= gains.length) {
      throw RangeError.index(index, gains);
    }
    if (!gain.isFinite) {
      throw ArgumentError.value(gain, 'gain', 'Gain must be finite.');
    }
    gains[index] = gain.clamp(-20, 20).toDouble();
    selectedPreset.value = 'custom';
  }

  Future<void> setEnabled(bool value) async {
    final nextGains = List<double>.of(gains);
    await _apply(value, nextGains);
    await _save(value, selectedPreset.value, nextGains);
    enabled.value = value;
  }

  Future<void> selectPreset(String id) async {
    final preset = AudioEqualizerPreset.byId(id);
    if (preset == null) {
      throw ArgumentError.value(id, 'id', 'Unknown audio equalizer preset.');
    }
    final nextGains = List<double>.of(preset.gains);
    await _apply(enabled.value, nextGains);
    await _save(enabled.value, preset.id, nextGains);
    gains.assignAll(nextGains);
    selectedPreset.value = preset.id;
  }

  Future<void> applyAndSaveCustomGains() async {
    final nextGains = List<double>.of(gains);
    await _apply(enabled.value, nextGains);
    await _save(enabled.value, 'custom', nextGains);
    selectedPreset.value = 'custom';
  }

  Future<void> applyCurrentSettings() => _apply(enabled.value, gains.toList());

  Future<void> _save(
    bool isEnabled,
    String preset,
    List<double> nextGains,
  ) =>
      SettingsController.to.updateAudioEqualizer(
        enabled: isEnabled,
        preset: preset,
        gains: nextGains,
      );

  Future<void> _apply(bool isEnabled, List<double> nextGains) async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      await VideoProcessingController.to.applyMpvAudioFilter(
        graph: _mpvEqualizerFilter(nextGains),
        enabled: isEnabled && nextGains.any((gain) => gain != 0),
      );
      return;
    }
    await NativePlaybackBackendController.to.setAudioEqualizer(
      enabled: isEnabled,
      gains: nextGains,
    );
  }

  String _mpvEqualizerFilter(List<double> values) {
    final filters = <String>[];
    for (var index = 0; index < values.length; index++) {
      final gain = values[index];
      if (gain == 0) continue;
      final frequency = AudioEqualizerPreset.bandFrequencies[index].round();
      filters.add(
        'equalizer=f=$frequency:width_type=o:width=1:g=${gain.toStringAsFixed(1)}',
      );
    }
    return filters.isEmpty ? '' : 'lavfi=[${filters.join(',')}]';
  }
}
