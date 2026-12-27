import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/localization/app_translations.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDirectory;

  setUpAll(() async {
    storageDirectory =
        await Directory.systemTemp.createTemp('rein-player-open-tests-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storageDirectory.path,
    );
    await GetStorage.init();
  });

  tearDownAll(() async {
    await GetStorage().erase();
    await storageDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
  });

  test('Open and Tools actions use the PotPlayer shortcut defaults', () {
    const bindings = KeyboardPreferencesController.defaultBindings;

    expect(bindings['open_file'], LogicalKeyboardKey.keyO);
    expect(
      bindings['add_current_item_to_favorites'],
      LogicalKeyboardKey.insert,
    );
    expect(
      bindings['add_current_folder_to_favorites'],
      LogicalKeyboardKey.insert,
    );
    expect(bindings['open_url'], LogicalKeyboardKey.keyU);
    expect(bindings['open_folder'], LogicalKeyboardKey.f2);
    expect(bindings['open_remote'], LogicalKeyboardKey.f12);
    expect(bindings['open_clipboard'], LogicalKeyboardKey.keyV);
    expect(bindings['reopen_current_item'], LogicalKeyboardKey.keyY);
    expect(bindings['load_subtitle'], LogicalKeyboardKey.keyO);
    expect(bindings['reload_subtitle'], LogicalKeyboardKey.keyY);
    expect(bindings['open_screen_capture'], LogicalKeyboardKey.keyS);
    expect(bindings['open_browser_window'], LogicalKeyboardKey.f9);
    expect(bindings['open_control_panel'], LogicalKeyboardKey.f7);
    expect(
      bindings['open_screen_capture_settings'],
      LogicalKeyboardKey.f5,
    );
    expect(bindings['select_capture_area1'], LogicalKeyboardKey.f1);
    expect(bindings['select_capture_area2'], LogicalKeyboardKey.f2);
    expect(bindings['capture_pip_area1'], LogicalKeyboardKey.f3);
    expect(bindings['capture_pip_area2'], LogicalKeyboardKey.f4);
    expect(bindings['default_open_action'], LogicalKeyboardKey.f12);
    expect(bindings['open_video_device'], LogicalKeyboardKey.keyJ);
    expect(bindings['open_analog_tv'], LogicalKeyboardKey.keyW);
    expect(bindings['open_dvb'], LogicalKeyboardKey.keyK);
    expect(bindings['open_bluray'], LogicalKeyboardKey.keyD);
    expect(bindings['toggle_video_color_controls'], LogicalKeyboardKey.keyQ);
    expect(bindings['decrease_video_brightness'], LogicalKeyboardKey.keyW);
    expect(bindings['increase_video_brightness'], LogicalKeyboardKey.keyE);
    expect(bindings['decrease_video_contrast'], LogicalKeyboardKey.keyR);
    expect(bindings['increase_video_contrast'], LogicalKeyboardKey.keyT);
    expect(bindings['decrease_video_saturation'], LogicalKeyboardKey.keyY);
    expect(bindings['increase_video_saturation'], LogicalKeyboardKey.keyU);
    expect(bindings['decrease_video_hue'], LogicalKeyboardKey.keyI);
    expect(bindings['increase_video_hue'], LogicalKeyboardKey.keyO);
    expect(
      bindings['cycle_video_bottom_margin'],
      LogicalKeyboardKey.keyB,
    );
  });

  test('video shortcuts do not collide with existing modified shortcuts', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyW,
        action: 'decrease_video_brightness',
      ),
      'decrease_video_brightness',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyW,
        action: 'open_analog_tv',
      ),
      'open_analog_tv',
    );
  });

  test('capture and PIP settings persist with usable defaults', () {
    final defaults = Settings.fromJson({});
    expect(defaults.capturePipEnabled, isFalse);
    expect(defaults.capturePipPrimaryArea, 1);
    expect(defaults.capturePipSizePercent, 50);
    expect(defaults.capturePipHorizontalPosition, 50);
    expect(defaults.capturePipVerticalPosition, 50);

    final restored = Settings.fromJson(
      Settings(
        captureArea1X: 10,
        captureArea1Y: 20,
        captureArea1Width: 300,
        captureArea1Height: 200,
        captureArea2X: 400,
        captureArea2Y: 50,
        captureArea2Width: 100,
        captureArea2Height: 80,
        captureOutputDirectory: '/tmp/captures',
        capturePipEnabled: true,
        capturePipPrimaryArea: 2,
        capturePipSizePercent: 40,
        capturePipHorizontalPosition: 75,
        capturePipVerticalPosition: 25,
      ).toJson(),
    );
    expect(restored.captureArea1X, 10);
    expect(restored.captureArea1Y, 20);
    expect(restored.captureArea1Width, 300);
    expect(restored.captureArea1Height, 200);
    expect(restored.captureArea2X, 400);
    expect(restored.captureArea2Y, 50);
    expect(restored.captureArea2Width, 100);
    expect(restored.captureArea2Height, 80);
    expect(restored.captureOutputDirectory, '/tmp/captures');
    expect(restored.capturePipEnabled, isTrue);
    expect(restored.capturePipPrimaryArea, 2);
    expect(restored.capturePipSizePercent, 40);
    expect(restored.capturePipHorizontalPosition, 75);
    expect(restored.capturePipVerticalPosition, 25);
  });

  test('video frame sequence settings default, persist, and validate', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoFrameSequenceCount, 5);
    expect(defaults.videoFrameSequenceIntervalMs, 700);
    expect(
      defaults.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.milliseconds,
    );
    expect(defaults.videoFrameSequenceIntervalFrames, 30);
    expect(defaults.videoFrameSequenceFilenameTemplate, '');

    final restored = Settings.fromJson(
      Settings(
        videoFrameSequenceCount: 10,
        videoFrameSequenceIntervalMs: 250,
        videoFrameSequenceIntervalMode: VideoFrameSequenceIntervalMode.frames,
        videoFrameSequenceIntervalFrames: 12,
        videoFrameSequenceFilenameTemplate: '{media}-{index}',
      ).toJson(),
    );
    expect(restored.videoFrameSequenceCount, 10);
    expect(restored.videoFrameSequenceIntervalMs, 250);
    expect(
      restored.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.frames,
    );
    expect(restored.videoFrameSequenceIntervalFrames, 12);
    expect(restored.videoFrameSequenceFilenameTemplate, '{media}-{index}');

    final invalid = Settings.fromJson({
      RpKeysConstants.videoFrameSequenceCountKey: 4.5,
      RpKeysConstants.videoFrameSequenceIntervalMsKey: 'invalid',
      RpKeysConstants.videoFrameSequenceIntervalModeKey: 'unsupported',
      RpKeysConstants.videoFrameSequenceIntervalFramesKey: 0,
      RpKeysConstants.videoFrameSequenceFilenameTemplateKey: '{unknown}',
    });

    expect(invalid.videoFrameSequenceCount, 5);
    expect(invalid.videoFrameSequenceIntervalMs, 700);
    expect(
      invalid.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.milliseconds,
    );
    expect(invalid.videoFrameSequenceIntervalFrames, 1);
    expect(invalid.videoFrameSequenceFilenameTemplate, '');
  });

  test('thumbnail sheet layout defaults and persists with validation', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoThumbnailSheetWidth, 1472);
    expect(defaults.videoThumbnailSheetColumns, 3);
    expect(defaults.videoThumbnailSheetMargin, 8);
    expect(defaults.videoThumbnailSheetShowTimestamps, isTrue);

    final restored = Settings.fromJson(
      Settings(
        videoThumbnailSheetWidth: 1200,
        videoThumbnailSheetColumns: 4,
        videoThumbnailSheetMargin: 12,
        videoThumbnailSheetShowTimestamps: false,
      ).toJson(),
    );
    expect(restored.videoThumbnailSheetWidth, 1200);
    expect(restored.videoThumbnailSheetColumns, 4);
    expect(restored.videoThumbnailSheetMargin, 12);
    expect(restored.videoThumbnailSheetShowTimestamps, isFalse);

    final invalid = Settings.fromJson({
      RpKeysConstants.videoThumbnailSheetWidthKey: 320,
      RpKeysConstants.videoThumbnailSheetColumnsKey: 6,
      RpKeysConstants.videoThumbnailSheetMarginKey: 64,
    });
    expect(invalid.videoThumbnailSheetWidth, 1472);
    expect(invalid.videoThumbnailSheetColumns, 3);
    expect(invalid.videoThumbnailSheetMargin, 8);
  });

  test('video frame image format defaults and persists safely', () {
    expect(
      Settings.fromJson({}).videoFrameImageFormat,
      VideoFrameImageFormat.png,
    );
    final restored = Settings(
      videoFrameImageFormat: VideoFrameImageFormat.webp,
    ).toJson();
    expect(
      Settings.fromJson(restored).videoFrameImageFormat,
      VideoFrameImageFormat.webp,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.videoFrameImageFormatKey: 'unsupported',
      }).videoFrameImageFormat,
      VideoFrameImageFormat.png,
    );
    expect(VideoFrameImageFormat.jpeg.fileExtension, 'jpg');
    expect(VideoFrameImageFormat.bmp.fileExtension, 'bmp');
    expect(VideoFrameImageFormat.webp.fileExtension, 'webp');
  });

  test('remote connection port defaults track protocol and SSL settings', () {
    final controller = PlaylistController();
    addTearDown(controller.onClose);

    controller.updateRemoteProtocol('webdav');
    expect(controller.remotePort.value, 80);

    controller.updateRemoteUseSsl(true);
    expect(controller.remotePort.value, 443);

    controller.remotePort.value = 8443;
    controller.remotePortController.text = '8443';
    controller.updateRemoteUseSsl(false);
    expect(controller.remotePort.value, 8443);
  });

  test('Open, Tools, and Control Panel labels are localized', () {
    final translations = AppTranslations().keys;

    expect(
      translations['en_US']![LocaleKeys.menuControlPanel],
      'Control Panel',
    );
    expect(
      translations['id']![LocaleKeys.menuControlPanel],
      'Panel Kontrol',
    );
    expect(
      translations['en_US']![LocaleKeys.controlPanelVolume],
      'Volume',
    );
    expect(
      translations['id']![LocaleKeys.controlPanelPlaybackSpeed],
      'Kecepatan pemutaran',
    );
    expect(
      translations['en_US']![LocaleKeys.menuCopyVideoFrameToClipboard],
      'Copy Video Frame to Clipboard',
    );
    expect(
      translations['id']![LocaleKeys.menuCopyVideoFrameToClipboard],
      'Salin Bingkai Video ke Clipboard',
    );
    expect(
      translations['en_US']![LocaleKeys.menuVideoFrameImageFormat],
      'Video Frame Image Format',
    );
    expect(
      translations['id']![LocaleKeys.videoFrameImageFormatWebp],
      'WebP (FFmpeg)',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenRemote],
      'Open Remote Storage',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenRemote],
      'Buka Penyimpanan Jarak Jauh',
    );
    expect(
      translations['id']![LocaleKeys.remotePort],
      'Port',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDigitalTv],
      'Open Digital TV (DVB)',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenDigitalTv],
      'Buka TV Digital (DVB)',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdBrowserWindow],
      'Browser Window',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdOpenControlPanel],
      'Open Control Panel',
    );
    expect(
      translations['id']![LocaleKeys.kbdOpenControlPanel],
      'Buka Panel Kontrol',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdAddCurrentItemToFavorites],
      'Add Current Item to Favorites',
    );
    expect(
      translations['id']![LocaleKeys.kbdAddCurrentFolderToFavorites],
      'Tambahkan Folder Saat Ini ke Favorit',
    );
    expect(
      translations['id']![LocaleKeys.kbdBrowserWindow],
      'Jendela Browser',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdScreenCaptureSettings],
      'Screen Capture Settings',
    );
    expect(
      translations['id']![LocaleKeys.kbdScreenCaptureSettings],
      'Pengaturan Tangkapan Layar',
    );
    expect(
      translations['id']![LocaleKeys.menuBrowserWindow],
      'Jendela Browser',
    );
    expect(
      translations['id']![LocaleKeys.menuScreenCaptureSettings],
      'Pengaturan Tangkapan Layar',
    );
    expect(
      translations['en_US']![LocaleKeys.menuSelectCaptureArea1],
      'Set Capture 1 Area...',
    );
    expect(
      translations['id']![LocaleKeys.menuCapturePipArea2],
      'PIP Layar Utama: Area Tangkapan 2',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdCapturePipArea1],
      'Set PIP Primary to Capture Area 1',
    );
    expect(
      translations['id']![LocaleKeys.kbdCapturePipArea2],
      'Atur Area Tangkapan 2 sebagai Utama PIP',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenIptv],
      'Open IPTV',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenIptv],
      'Buka IPTV',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDvdIso],
      'Open DVD ISO...',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenBluRayIso],
      'Buka ISO Blu-ray...',
    );
    expect(translations['en_US']![LocaleKeys.menuVideo], 'Video');
    expect(
      translations['id']![LocaleKeys.menuDecreaseBrightness],
      'Kurangi Kecerahan 1%',
    );
    expect(
      translations['id']![LocaleKeys.kbdToggleVideoColorControls],
      'Nonaktifkan/Pulihkan Kontrol Warna',
    );
  });
}
