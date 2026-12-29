import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackSettingsModal extends StatefulWidget {
  const PlaybackSettingsModal({super.key});

  @override
  State<PlaybackSettingsModal> createState() => _PlaybackSettingsModalState();
}

class _PlaybackSettingsModalState extends State<PlaybackSettingsModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skipIntroController;
  late final TextEditingController _skipOutroController;
  late final TextEditingController _abQuickRepeatController;
  late PlaybackRepeatMode _repeatMode;
  late bool _hideMouseCursor;
  late bool _seamlessPlayback;
  late bool _keepPlaybackSpeedChanges;
  late bool _skipFeatureEnabled;
  late bool _pauseWhenSeekingWithMouse;
  late bool _showSeekThumbnailPreview;
  late bool _showSeekTimeTooltip;

  @override
  void initState() {
    super.initState();
    final settings = SettingsController.to.settings;
    _skipIntroController =
        TextEditingController(text: settings.skipIntroSeconds.toString());
    _skipOutroController =
        TextEditingController(text: settings.skipOutroSeconds.toString());
    _abQuickRepeatController = TextEditingController(
        text: settings.abQuickRepeatIntervalMs.toString());
    _repeatMode = settings.playbackRepeatMode;
    _hideMouseCursor = settings.hideMouseCursorDuringPlayback;
    _seamlessPlayback = settings.seamlessPlayback;
    _keepPlaybackSpeedChanges = settings.keepPlaybackSpeedChanges;
    _skipFeatureEnabled = settings.skipFeatureEnabled;
    _pauseWhenSeekingWithMouse = settings.pauseWhenSeekingWithMouse;
    _showSeekThumbnailPreview = settings.showSeekThumbnailPreview;
    _showSeekTimeTooltip = settings.showSeekTimeTooltip;
  }

  @override
  void dispose() {
    _skipIntroController.dispose();
    _skipOutroController.dispose();
    _abQuickRepeatController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await SettingsController.to.updatePlaybackPreferences(
      repeatMode: _repeatMode,
      shufflePlayback: SettingsController.to.settings.shufflePlayback,
      skipIntroSeconds: int.parse(_skipIntroController.text.trim()),
      skipOutroSeconds: int.parse(_skipOutroController.text.trim()),
      skipFeatureEnabled: _skipFeatureEnabled,
      abQuickRepeatIntervalMs: int.parse(_abQuickRepeatController.text.trim()),
      hideMouseCursorDuringPlayback: _hideMouseCursor,
      seamlessPlayback: _seamlessPlayback,
      keepPlaybackSpeedChanges: _keepPlaybackSpeedChanges,
      pauseWhenSeekingWithMouse: _pauseWhenSeekingWithMouse,
      showSeekThumbnailPreview: _showSeekThumbnailPreview,
      showSeekTimeTooltip: _showSeekTimeTooltip,
      playbackSpeed: PlaybackSpeedController.to.currentSpeed.value,
    );
    if (Get.isRegistered<VideoAndControlController>()) {
      await VideoAndControlController.to.refreshSeamlessQueue();
    }
    RpSnackbar.success(message: LocaleKeys.playbackSettingsSaved.tr);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.playbackSettingsTitle.tr,
                    style: const TextStyle(
                      color: RpColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<PlaybackRepeatMode>(
                    initialValue: _repeatMode,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackRepeatMode.tr,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.off,
                        child: Text(LocaleKeys.playbackRepeatOff.tr),
                      ),
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.playlist,
                        child: Text(LocaleKeys.playbackRepeatPlaylist.tr),
                      ),
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.currentItem,
                        child: Text(LocaleKeys.playbackRepeatCurrentItem.tr),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _repeatMode = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSkipEnabled.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _skipFeatureEnabled,
                    onChanged: (value) =>
                        setState(() => _skipFeatureEnabled = value),
                  ),
                  TextFormField(
                    controller: _skipIntroController,
                    keyboardType: TextInputType.number,
                    enabled: _skipFeatureEnabled,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackSkipIntroSeconds.tr,
                      suffixText: 's',
                    ),
                    validator: _validateSeconds,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _skipOutroController,
                    keyboardType: TextInputType.number,
                    enabled: _skipFeatureEnabled,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackSkipOutroSeconds.tr,
                      suffixText: 's',
                    ),
                    validator: _validateSeconds,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _abQuickRepeatController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackABQuickRepeatInterval.tr,
                      suffixText: 'ms',
                    ),
                    validator: _validateQuickRepeatInterval,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackHideMouseCursor.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _hideMouseCursor,
                    onChanged: (value) =>
                        setState(() => _hideMouseCursor = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeekThumbnailPreview.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _showSeekThumbnailPreview,
                    onChanged: (value) =>
                        setState(() => _showSeekThumbnailPreview = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeekTimeTooltip.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _showSeekTimeTooltip,
                    onChanged: (value) =>
                        setState(() => _showSeekTimeTooltip = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackPauseWhenSeekingWithMouse.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _pauseWhenSeekingWithMouse,
                    onChanged: (value) =>
                        setState(() => _pauseWhenSeekingWithMouse = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackKeepSpeedChanges.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _keepPlaybackSpeedChanges,
                    onChanged: (value) =>
                        setState(() => _keepPlaybackSpeedChanges = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeamless.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: Text(
                      LocaleKeys.playbackSeamlessHelp.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                    value: _seamlessPlayback,
                    onChanged: (value) =>
                        setState(() => _seamlessPlayback = value),
                  ),
                  Text(
                    LocaleKeys.playbackSkipHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: Get.back,
                        child: Text(
                          LocaleKeys.cancel.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _save,
                        child: Text(LocaleKeys.save.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateSeconds(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    if (seconds == null || seconds < 0 || seconds > 3600) {
      return LocaleKeys.playbackSecondsValidation.tr;
    }
    return null;
  }

  String? _validateQuickRepeatInterval(String? value) {
    final milliseconds = int.tryParse(value?.trim() ?? '');
    if (milliseconds == null || milliseconds < 100 || milliseconds > 600000) {
      return LocaleKeys.playbackABQuickRepeatValidation.tr;
    }
    return null;
  }
}
