import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class VideoFrameSequenceSettingsDialog extends StatefulWidget {
  const VideoFrameSequenceSettingsDialog({super.key});

  @override
  State<VideoFrameSequenceSettingsDialog> createState() =>
      _VideoFrameSequenceSettingsDialogState();
}

class _VideoFrameSequenceSettingsDialogState
    extends State<VideoFrameSequenceSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _countController = TextEditingController(
    text: '${SettingsController.to.settings.videoFrameSequenceCount}',
  );
  late final _intervalController = TextEditingController(
    text: '${SettingsController.to.settings.videoFrameSequenceIntervalMs}',
  );

  @override
  void dispose() {
    _countController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    try {
      await SettingsController.to.updateVideoFrameSequenceSettings(
        count: int.parse(_countController.text.trim()),
        intervalMs: int.parse(_intervalController.text.trim()),
      );
      RpSnackbar.success(
          message: LocaleKeys.videoFrameSequenceSettingsSaved.tr);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameSequenceSettingsFailed.trParams(
          {'error': '$error'},
        ),
      );
    }
  }

  String? _validateInteger(
    String? value, {
    required int min,
    required int max,
    required String errorKey,
  }) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < min || number > max) {
      return errorKey.tr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: Text(
          LocaleKeys.videoFrameSequenceSettingsTitle.tr,
          style: const TextStyle(color: RpColors.white),
        ),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _countController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoFrameSequenceCount.tr,
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoFrameSequenceCount,
                  max: Settings.maxVideoFrameSequenceCount,
                  errorKey: LocaleKeys.videoFrameSequenceCountValidation,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.videoFrameSequenceInterval.tr,
                  suffixText: 'ms',
                ),
                validator: (value) => _validateInteger(
                  value,
                  min: Settings.minVideoFrameSequenceIntervalMs,
                  max: Settings.maxVideoFrameSequenceIntervalMs,
                  errorKey: LocaleKeys.videoFrameSequenceIntervalValidation,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(LocaleKeys.cancel.tr),
          ),
          ElevatedButton(
            onPressed: _save,
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      );
}
