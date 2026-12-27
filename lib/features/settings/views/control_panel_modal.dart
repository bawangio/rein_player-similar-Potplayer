import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/audio_track_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/views/subtitle_settings_modal.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class ControlPanelModal extends StatelessWidget {
  const ControlPanelModal({super.key});

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    return DefaultTabController(
      length: 4,
      child: Dialog(
        backgroundColor: RpColors.gray_900,
        child: SizedBox(
          width: viewport.width < 600 ? viewport.width * 0.92 : 520,
          height: viewport.height < 640 ? viewport.height * 0.82 : 500,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        LocaleKeys.menuControlPanel.tr,
                        style: const TextStyle(
                          color: RpColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.close.tr,
                      onPressed: Get.back,
                      icon: const Icon(Icons.close, color: RpColors.white),
                    ),
                  ],
                ),
                TabBar(
                  indicatorColor: RpColors.accent,
                  labelColor: RpColors.accent,
                  unselectedLabelColor: RpColors.white_300,
                  tabs: [
                    Tab(text: LocaleKeys.menuAudio.tr),
                    Tab(text: LocaleKeys.menuVideo.tr),
                    Tab(text: LocaleKeys.menuSubtitles.tr),
                    Tab(text: LocaleKeys.menuPlayback.tr),
                  ],
                ),
                const SizedBox(height: 12),
                const Expanded(
                  child: TabBarView(
                    children: [
                      _AudioTab(),
                      _VideoTab(),
                      _SubtitleTab(),
                      _PlaybackTab(),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: Get.back,
                    child: Text(
                      LocaleKeys.close.tr,
                      style: const TextStyle(color: RpColors.accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioTab extends StatelessWidget {
  const _AudioTab();

  @override
  Widget build(BuildContext context) {
    final audioController = AudioTrackController.to;
    final volumeController = VolumeController.to;
    final supportsExternalAudio =
        SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv;

    return Column(
      children: [
        Obx(() {
          final volume = volumeController.currentVolume.value;
          final hasVideo =
              VideoAndControlController.to.currentVideoUrl.isNotEmpty;
          return Row(
            children: [
              SizedBox(
                width: 88,
                child: Text(
                  LocaleKeys.controlPanelVolume.tr,
                  style: const TextStyle(color: RpColors.white),
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.kbdToggleMute.tr,
                onPressed: volumeController.toggleVolumeMuteState,
                icon: Icon(
                  volume == 0 ? Icons.volume_off : Icons.volume_up,
                  color: RpColors.white_300,
                ),
              ),
              Expanded(
                child: Slider(
                  value: volume.clamp(0.0, 1.0),
                  min: 0,
                  max: 1,
                  divisions: 100,
                  activeColor: RpColors.accent,
                  onChanged: hasVideo
                      ? (value) => volumeController.updateVolume(value)
                      : null,
                  onChangeEnd: hasVideo
                      ? (_) => volumeController.dumpVolumeToStorage()
                      : null,
                ),
              ),
              SizedBox(
                width: 42,
                child: Text(
                  '${(volume * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              ),
            ],
          );
        }),
        if (supportsExternalAudio)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: audioController.loadExternalAudio,
              icon: const Icon(Icons.audio_file),
              label: Text(LocaleKeys.menuLoadExternalAudio.tr),
            ),
          ),
        const Divider(color: RpColors.white_300),
        Expanded(
          child: Obx(() {
            final tracks = audioController.availableAudioTracks;
            if (tracks.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.menuNoAdditionalTracks.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              );
            }
            return ListView(
              children: [
                for (final track in tracks)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      audioController.isTrackSelected(track)
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: RpColors.accent,
                    ),
                    title: Text(
                      audioController.getAudioTrackDisplayName(track),
                      style: const TextStyle(color: RpColors.white),
                    ),
                    onTap: () => audioController.selectAudioTrack(track),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _VideoTab extends StatelessWidget {
  const _VideoTab();

  @override
  Widget build(BuildContext context) {
    final controller = VideoProcessingController.to;
    return Obx(
      () => Column(
        children: [
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelBrightness.tr,
            value: controller.brightness.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(brightness: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelContrast.tr,
            value: controller.contrast.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(contrast: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelSaturation.tr,
            value: controller.saturation.value,
            min: -100,
            max: 100,
            onChanged: (value) => controller.updateValues(saturation: value),
            onChangeEnd: (_) => controller.save(),
          ),
          _AdjustmentSlider(
            label: LocaleKeys.controlPanelHue.tr,
            value: controller.hue.value,
            min: -180,
            max: 180,
            onChanged: (value) => controller.updateValues(hue: value),
            onChangeEnd: (_) => controller.save(),
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: controller.reset,
              icon: const Icon(Icons.restore),
              label: Text(LocaleKeys.controlPanelReset.tr),
              style: TextButton.styleFrom(foregroundColor: RpColors.white_300),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtitleTab extends StatelessWidget {
  const _SubtitleTab();

  @override
  Widget build(BuildContext context) {
    final subtitleController = SubtitleController.to;
    final isMpv = SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv;

    return Column(
      children: [
        Obx(
          () => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              LocaleKeys.menuSubtitles.tr,
              style: const TextStyle(color: RpColors.white),
            ),
            value: subtitleController.isSubtitleEnabled.value,
            activeThumbColor: RpColors.accent,
            onChanged: (_) => subtitleController.toggleSubtitle(),
          ),
        ),
        const Divider(color: RpColors.white_300),
        Expanded(
          child: Obx(() {
            final currentTrack = subtitleController.currentSubtitleTrack.value;
            final tracks = subtitleController.availableSubtitleTracks;
            return ListView(
              children: [
                if (isMpv)
                  _subtitleTrackTile(
                    track: SubtitleTrack.auto(),
                    title: LocaleKeys.menuSubtitleTrackAuto.tr,
                    currentTrack: currentTrack,
                    onSelected: subtitleController.selectSubtitleTrack,
                  ),
                _subtitleTrackTile(
                  track: SubtitleTrack.no(),
                  title: LocaleKeys.menuDisableSubtitle.tr,
                  currentTrack: currentTrack,
                  onSelected: subtitleController.selectSubtitleTrack,
                ),
                for (final track in tracks)
                  if (track.id != SubtitleTrack.no().id &&
                      track.id != SubtitleTrack.auto().id)
                    _subtitleTrackTile(
                      track: track,
                      title: SubtitleController.subtitleTrackDisplayName(track),
                      currentTrack: currentTrack,
                      onSelected: subtitleController.selectSubtitleTrack,
                    ),
                if (tracks.isEmpty && !isMpv)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      LocaleKeys.menuNoAdditionalTracks.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                  ),
              ],
            );
          }),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncEarlier.tr,
              onPressed: subtitleController.showSubtitleEarlier,
              icon: const Icon(Icons.fast_rewind),
            ),
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncLater.tr,
              onPressed: subtitleController.showSubtitleLater,
              icon: const Icon(Icons.fast_forward),
            ),
            IconButton(
              tooltip: LocaleKeys.menuSubtitleSyncReset.tr,
              onPressed: subtitleController.resetSubtitleSync,
              icon: const Icon(Icons.restart_alt),
            ),
            TextButton.icon(
              onPressed: () => Get.dialog(const SubtitleSettingsModal()),
              icon: const Icon(Icons.text_fields),
              label: Text(LocaleKeys.menuSubtitleSettings.tr),
            ),
          ],
        ),
      ],
    );
  }

  Widget _subtitleTrackTile({
    required SubtitleTrack track,
    required String title,
    required SubtitleTrack? currentTrack,
    required ValueChanged<SubtitleTrack> onSelected,
  }) {
    final selected = currentTrack?.id == track.id;
    return ListTile(
      dense: true,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: RpColors.accent,
      ),
      title: Text(title, style: const TextStyle(color: RpColors.white)),
      onTap: () => onSelected(track),
    );
  }
}

class _PlaybackTab extends StatelessWidget {
  const _PlaybackTab();

  @override
  Widget build(BuildContext context) {
    final controls = ControlsController.to;
    final speedController = PlaybackSpeedController.to;

    return Column(
      children: [
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: controls.seekBackward,
              icon: const Icon(Icons.fast_rewind),
              label: Text(LocaleKeys.kbdSeekBackward.tr),
            ),
            TextButton.icon(
              onPressed: controls.seekForward,
              icon: const Icon(Icons.fast_forward),
              label: Text(LocaleKeys.kbdSeekForward.tr),
            ),
          ],
        ),
        const Divider(color: RpColors.white_300),
        const SizedBox(height: 12),
        Text(
          LocaleKeys.controlPanelPlaybackSpeed.tr,
          style: const TextStyle(color: RpColors.white),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: LocaleKeys.kbdDecreaseSpeed.tr,
                onPressed: speedController.decreaseSpeed,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 72,
                child: Text(
                  speedController.speedText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: RpColors.white, fontSize: 18),
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.kbdIncreaseSpeed.tr,
                onPressed: speedController.increaseSpeed,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        const Spacer(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: ABLoopController.to.showAddSegmentModal,
            icon: const Icon(Icons.add),
            label: Text(LocaleKeys.menuAddSegmentAtCurrentPosition.tr),
          ),
        ),
      ],
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: const TextStyle(color: RpColors.white)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: (max - min).round(),
            activeColor: RpColors.accent,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.end,
            style: const TextStyle(color: RpColors.white_300),
          ),
        ),
      ],
    );
  }
}
