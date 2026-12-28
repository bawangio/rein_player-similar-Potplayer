import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LinuxDiscSettingsDialog {
  LinuxDiscSettingsDialog._();

  static Future<void> show(BuildContext context) async {
    if (!Platform.isLinux) {
      RpSnackbar.warning(message: LocaleKeys.linuxMediaInputOnly.tr);
      return;
    }
    final languagesController = TextEditingController(
      text: SettingsController.to.settings.discPreferredAudioLanguages,
    );
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.linuxDiscSettings.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: languagesController,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.linuxDiscAudioLanguages.tr,
                    hintText: 'eng,ind',
                  ),
                  style: const TextStyle(color: RpColors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  LocaleKeys.linuxDiscAudioLanguagesHelp.tr,
                  style: const TextStyle(color: RpColors.white_300),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await SettingsController.to.updateDiscPreferredAudioLanguages(
                    languagesController.text,
                  );
                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  RpSnackbar.success(
                    message: LocaleKeys.linuxDiscSettingsSaved.tr,
                  );
                } catch (error) {
                  RpSnackbar.error(message: error.toString());
                }
              },
              child: Text(LocaleKeys.save.tr),
            ),
          ],
        ),
      );
    } finally {
      languagesController.dispose();
    }
  }
}
