import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/app_languages.dart';

import '../../../utils/constants/rp_keys.dart';

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  final storage = RpLocalStorage();
  final hideMouseCursorDuringPlayback = false.obs;

  late Settings settings;

  @override
  void onInit() async {
    super.onInit();

    final storedSettings = storage.readData(RpKeysConstants.settingsKey);
    dynamic settingsJson = storedSettings ?? (Settings()).defaultSettings();
    settings = Settings.fromJson(settingsJson);
    hideMouseCursorDuringPlayback.value =
        settings.hideMouseCursorDuringPlayback;

    // Use the stored language when available, otherwise resolve the
    // closest supported device language for the initial launch.
    if (storedSettings == null ||
        storedSettings[RpKeysConstants.languageKey] == null) {
      settings.language = AppLanguage.fromDeviceLocale(Get.deviceLocale);
    }
    Get.updateLocale(settings.language.locale);
  }

  Future<void> updateLanguage(AppLanguage language) async {
    settings.language = language;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    Get.updateLocale(language.locale);
    update();
  }

  Future<void> updateDoubleClickAction(DoubleClickAction action) async {
    settings.doubleClickAction = action;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaylistLoadBehavior(PlaylistLoadBehavior behavior) async {
    settings.playlistLoadBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaylistEndBehavior(PlaylistEndBehavior behavior) async {
    settings.playlistEndBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaybackRepeatMode(PlaybackRepeatMode mode) async {
    settings.playbackRepeatMode = mode;
    await _saveSettings();
  }

  Future<void> updateShufflePlayback(bool enabled) async {
    settings.shufflePlayback = enabled;
    await _saveSettings();
  }

  Future<void> updatePlaybackPreferences({
    required PlaybackRepeatMode repeatMode,
    required bool shufflePlayback,
    required int skipIntroSeconds,
    required int skipOutroSeconds,
    required bool hideMouseCursorDuringPlayback,
    required bool seamlessPlayback,
  }) async {
    if (skipIntroSeconds < 0 || skipIntroSeconds > 3600) {
      throw RangeError.range(skipIntroSeconds, 0, 3600, 'skipIntroSeconds');
    }
    if (skipOutroSeconds < 0 || skipOutroSeconds > 3600) {
      throw RangeError.range(skipOutroSeconds, 0, 3600, 'skipOutroSeconds');
    }
    settings.playbackRepeatMode = repeatMode;
    settings.shufflePlayback = shufflePlayback;
    settings.skipIntroSeconds = skipIntroSeconds;
    settings.skipOutroSeconds = skipOutroSeconds;
    settings.hideMouseCursorDuringPlayback = hideMouseCursorDuringPlayback;
    settings.seamlessPlayback = seamlessPlayback;
    this.hideMouseCursorDuringPlayback.value = hideMouseCursorDuringPlayback;
    await _saveSettings();
  }

  Future<void> updatePlaybackBackend(PlaybackBackendKind backend) async {
    settings.playbackBackend = backend;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoSink(GStreamerVideoSink sink) async {
    settings.gstreamerVideoSink = sink;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoShader(
    GStreamerVideoShader shader, {
    String customShaderPath = '',
  }) async {
    settings.gstreamerVideoShader = shader;
    settings.gstreamerVideoShaderPath = customShaderPath;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoTransform({
    required VideoTransform transform,
    required VideoCropAspect cropAspect,
    required int cropLeft,
    required int cropRight,
    required int cropTop,
    required int cropBottom,
    required int bottomMarginPercent,
    required bool deinterlaceEnabled,
  }) async {
    settings.videoTransform = transform;
    settings.videoCropAspect = cropAspect;
    settings.videoCropLeft = cropLeft;
    settings.videoCropRight = cropRight;
    settings.videoCropTop = cropTop;
    settings.videoCropBottom = cropBottom;
    settings.videoBottomMarginPercent = bottomMarginPercent;
    settings.videoDeinterlaceEnabled = deinterlaceEnabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoDisplayScalingQuality(
    VideoDisplayScalingQuality quality,
  ) async {
    settings.videoDisplayScalingQuality = quality;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateFfmpegVideoRecordingCodec(
    FfmpegVideoRecordingCodec codec,
  ) async {
    settings.ffmpegVideoRecordingCodec = codec;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateFfmpegRecordingSegmentDuration(
    FfmpegRecordingSegmentDuration duration,
  ) async {
    settings.ffmpegRecordingSegmentDuration = duration;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoEffects({
    required double gamma,
    required double sigma,
  }) async {
    settings.videoGamma = gamma;
    settings.videoEffectSigma = sigma;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoStereoMode({
    required VideoStereoLayout layout,
    required VideoStereoEye eye,
    MpvStereoOutput? mpvOutput,
  }) async {
    settings.videoStereoLayout = layout;
    settings.videoStereoEye = eye;
    if (mpvOutput != null) settings.mpvStereoOutput = mpvOutput;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideo360AutoDetect(bool enabled) async {
    settings.video360AutoDetect = enabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideo360({
    required bool enabled,
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) async {
    settings.video360Enabled = enabled;
    settings.video360Projection = projection;
    settings.video360Yaw = yaw;
    settings.video360Pitch = pitch;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMpvVideoProcessing({
    required bool hdrToneMappingEnabled,
    required MpvVideoEffect effect,
  }) async {
    settings.videoHdrToneMappingEnabled = hdrToneMappingEnabled;
    settings.mpvVideoEffect = effect;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMpvVapourSynthScriptPath(String path) async {
    settings.mpvVapourSynthScriptPath = path;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateSubtitleLoadingPreferences({
    required SubtitleAutoLoadMode autoLoadMode,
    required String preferredLanguages,
  }) async {
    settings.subtitleAutoLoadMode = autoLoadMode;
    settings.subtitlePreferredLanguages = preferredLanguages;
    await _saveSettings();
  }

  Future<void> updateOpenFileFilter(OpenFileFilter filter) async {
    settings.openFileFilter = filter;
    await _saveSettings();
  }

  Future<void> updateDefaultOpenAction(DefaultOpenAction action) async {
    settings.defaultOpenAction = action;
    await _saveSettings();
  }

  Future<void> updateUrlHistoryOptions({
    required bool rememberHistory,
    required bool autoPasteFromClipboard,
  }) async {
    settings.rememberUrlHistory = rememberHistory;
    settings.autoPasteUrlFromClipboard = autoPasteFromClipboard;
    await _saveSettings();
  }

  Future<void> addUrlToHistory(String url) async {
    if (!settings.rememberUrlHistory) return;
    settings.urlHistory
      ..remove(url)
      ..insert(0, url);
    if (settings.urlHistory.length > 20) {
      settings.urlHistory.removeRange(20, settings.urlHistory.length);
    }
    await _saveSettings();
  }

  Future<void> clearUrlHistory() async {
    settings.urlHistory.clear();
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoProcessing({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
    bool? colorControlsEnabled,
  }) async {
    settings.videoBrightness = brightness;
    settings.videoContrast = contrast;
    settings.videoSaturation = saturation;
    settings.videoHue = hue;
    if (colorControlsEnabled != null) {
      settings.videoColorControlsEnabled = colorControlsEnabled;
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateCaptureSettings({
    required int area1X,
    required int area1Y,
    required int area1Width,
    required int area1Height,
    required int area2X,
    required int area2Y,
    required int area2Width,
    required int area2Height,
    required String outputDirectory,
    required bool pipEnabled,
    required int pipPrimaryArea,
    required int pipSizePercent,
    required int pipHorizontalPosition,
    required int pipVerticalPosition,
  }) async {
    settings.captureArea1X = area1X;
    settings.captureArea1Y = area1Y;
    settings.captureArea1Width = area1Width;
    settings.captureArea1Height = area1Height;
    settings.captureArea2X = area2X;
    settings.captureArea2Y = area2Y;
    settings.captureArea2Width = area2Width;
    settings.captureArea2Height = area2Height;
    settings.captureOutputDirectory = outputDirectory;
    settings.capturePipEnabled = pipEnabled;
    settings.capturePipPrimaryArea = pipPrimaryArea;
    settings.capturePipSizePercent = pipSizePercent;
    settings.capturePipHorizontalPosition = pipHorizontalPosition;
    settings.capturePipVerticalPosition = pipVerticalPosition;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateCapturePipPrimaryArea(int areaNumber) async {
    settings.capturePipPrimaryArea = areaNumber;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoFrameSequenceSettings({
    required int count,
    required int intervalMs,
  }) async {
    if (count < Settings.minVideoFrameSequenceCount ||
        count > Settings.maxVideoFrameSequenceCount) {
      throw RangeError.range(
        count,
        Settings.minVideoFrameSequenceCount,
        Settings.maxVideoFrameSequenceCount,
        'count',
      );
    }
    if (intervalMs < Settings.minVideoFrameSequenceIntervalMs ||
        intervalMs > Settings.maxVideoFrameSequenceIntervalMs) {
      throw RangeError.range(
        intervalMs,
        Settings.minVideoFrameSequenceIntervalMs,
        Settings.maxVideoFrameSequenceIntervalMs,
        'intervalMs',
      );
    }
    settings.videoFrameSequenceCount = count;
    settings.videoFrameSequenceIntervalMs = intervalMs;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoFrameImageFormat(
    VideoFrameImageFormat format,
  ) async {
    settings.videoFrameImageFormat = format;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }
}
