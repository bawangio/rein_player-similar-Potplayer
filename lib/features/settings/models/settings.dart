import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/core/playback_backend.dart';

class Settings {
  static const minVideoFrameSequenceCount = 1;
  static const maxVideoFrameSequenceCount = 30;
  static const defaultVideoFrameSequenceCount = 5;
  static const minVideoFrameSequenceIntervalMs = 100;
  static const maxVideoFrameSequenceIntervalMs = 5000;
  static const defaultVideoFrameSequenceIntervalMs = 700;

  bool isSubtitleEnabled;
  SubtitleAutoLoadMode subtitleAutoLoadMode;
  String subtitlePreferredLanguages;
  PlaylistType playlistType;
  DoubleClickAction doubleClickAction;
  PlaylistLoadBehavior playlistLoadBehavior;
  PlaylistEndBehavior playlistEndBehavior;
  PlaybackRepeatMode playbackRepeatMode;
  bool shufflePlayback;
  int skipIntroSeconds;
  int skipOutroSeconds;
  bool hideMouseCursorDuringPlayback;
  bool seamlessPlayback;
  PlaybackBackendKind playbackBackend;
  GStreamerVideoSink gstreamerVideoSink;
  GStreamerVideoShader gstreamerVideoShader;
  String gstreamerVideoShaderPath;
  VideoTransform videoTransform;
  VideoCropAspect videoCropAspect;
  int videoCropLeft;
  int videoCropRight;
  int videoCropTop;
  int videoCropBottom;
  int videoBottomMarginPercent;
  VideoDisplayScalingQuality videoDisplayScalingQuality;
  FfmpegVideoRecordingCodec ffmpegVideoRecordingCodec;
  FfmpegRecordingSegmentDuration ffmpegRecordingSegmentDuration;
  bool videoDeinterlaceEnabled;
  double videoGamma;
  double videoEffectSigma;
  VideoStereoLayout videoStereoLayout;
  VideoStereoEye videoStereoEye;
  MpvStereoOutput mpvStereoOutput;
  bool video360Enabled;
  bool video360AutoDetect;
  Video360Projection video360Projection;
  int video360Yaw;
  int video360Pitch;
  bool videoHdrToneMappingEnabled;
  MpvVideoEffect mpvVideoEffect;
  String mpvVapourSynthScriptPath;
  double videoBrightness;
  double videoContrast;
  double videoSaturation;
  double videoHue;
  bool videoColorControlsEnabled;
  int captureArea1X;
  int captureArea1Y;
  int captureArea1Width;
  int captureArea1Height;
  int captureArea2X;
  int captureArea2Y;
  int captureArea2Width;
  int captureArea2Height;
  String captureOutputDirectory;
  bool capturePipEnabled;
  int capturePipPrimaryArea;
  int capturePipSizePercent;
  int capturePipHorizontalPosition;
  int capturePipVerticalPosition;
  int videoFrameSequenceCount;
  int videoFrameSequenceIntervalMs;
  VideoFrameImageFormat videoFrameImageFormat;
  AppLanguage language;
  OpenFileFilter openFileFilter;
  DefaultOpenAction defaultOpenAction;
  List<String> urlHistory;
  bool rememberUrlHistory;
  bool autoPasteUrlFromClipboard;

  Settings({
    this.isSubtitleEnabled = true,
    this.subtitleAutoLoadMode = SubtitleAutoLoadMode.fuzzy,
    this.subtitlePreferredLanguages = '',
    this.playlistType = PlaylistType.defaultPlaylistType,
    this.doubleClickAction = DoubleClickAction.toggleWindowSize,
    this.playlistLoadBehavior = PlaylistLoadBehavior.clearAndReplace,
    this.playlistEndBehavior = PlaylistEndBehavior.showHomeScreen,
    this.playbackRepeatMode = PlaybackRepeatMode.off,
    this.shufflePlayback = false,
    this.skipIntroSeconds = 0,
    this.skipOutroSeconds = 0,
    this.hideMouseCursorDuringPlayback = false,
    this.seamlessPlayback = false,
    this.playbackBackend = PlaybackBackendKind.mpv,
    this.gstreamerVideoSink = GStreamerVideoSink.flutterTexture,
    this.gstreamerVideoShader = GStreamerVideoShader.off,
    this.gstreamerVideoShaderPath = '',
    this.videoTransform = VideoTransform.identity,
    this.videoCropAspect = VideoCropAspect.original,
    this.videoCropLeft = 0,
    this.videoCropRight = 0,
    this.videoCropTop = 0,
    this.videoCropBottom = 0,
    this.videoBottomMarginPercent = 0,
    this.videoDisplayScalingQuality = VideoDisplayScalingQuality.backendDefault,
    this.ffmpegVideoRecordingCodec = FfmpegVideoRecordingCodec.streamCopy,
    this.ffmpegRecordingSegmentDuration = FfmpegRecordingSegmentDuration.off,
    this.videoDeinterlaceEnabled = false,
    this.videoGamma = 1,
    this.videoEffectSigma = 0,
    this.videoStereoLayout = VideoStereoLayout.disabled,
    this.videoStereoEye = VideoStereoEye.left,
    this.mpvStereoOutput = MpvStereoOutput.mono,
    this.video360Enabled = false,
    this.video360AutoDetect = false,
    this.video360Projection = Video360Projection.equirectangular,
    this.video360Yaw = 0,
    this.video360Pitch = 0,
    this.videoHdrToneMappingEnabled = false,
    this.mpvVideoEffect = MpvVideoEffect.none,
    this.mpvVapourSynthScriptPath = '',
    this.videoBrightness = 0,
    this.videoContrast = 0,
    this.videoSaturation = 0,
    this.videoHue = 0,
    this.videoColorControlsEnabled = true,
    this.captureArea1X = 0,
    this.captureArea1Y = 0,
    this.captureArea1Width = 0,
    this.captureArea1Height = 0,
    this.captureArea2X = 0,
    this.captureArea2Y = 0,
    this.captureArea2Width = 0,
    this.captureArea2Height = 0,
    this.captureOutputDirectory = '',
    this.capturePipEnabled = false,
    this.capturePipPrimaryArea = 1,
    this.capturePipSizePercent = 50,
    this.capturePipHorizontalPosition = 50,
    this.capturePipVerticalPosition = 50,
    this.videoFrameSequenceCount = defaultVideoFrameSequenceCount,
    this.videoFrameSequenceIntervalMs = defaultVideoFrameSequenceIntervalMs,
    this.videoFrameImageFormat = VideoFrameImageFormat.png,
    this.language = AppLanguage.english,
    this.openFileFilter = OpenFileFilter.supported,
    this.defaultOpenAction = DefaultOpenAction.files,
    this.urlHistory = const [],
    this.rememberUrlHistory = true,
    this.autoPasteUrlFromClipboard = false,
  });

  factory Settings.fromJson(Map<String, dynamic> json) {
    PlaylistType savedPlaylistType = PlaylistType.values.byName(
        json[RpKeysConstants.playlistTypeStorageKey] ??
            PlaylistType.defaultPlaylistType.name);

    DoubleClickAction savedDoubleClickAction = DoubleClickAction.values.byName(
        json[RpKeysConstants.doubleClickActionKey] ??
            DoubleClickAction.toggleWindowSize.name);

    PlaylistLoadBehavior savedPlaylistLoadBehavior = PlaylistLoadBehavior.values
        .byName(json[RpKeysConstants.playlistLoadBehaviorKey] ??
            PlaylistLoadBehavior.clearAndReplace.name);

    PlaylistEndBehavior savedPlaylistEndBehavior = PlaylistEndBehavior.values
        .byName(json[RpKeysConstants.playlistEndBehaviorKey] ??
            PlaylistEndBehavior.showHomeScreen.name);

    final playbackRepeatMode = _enumSetting(
      PlaybackRepeatMode.values,
      json[RpKeysConstants.playbackRepeatModeKey],
      PlaybackRepeatMode.off,
    );

    PlaybackBackendKind savedPlaybackBackend = PlaybackBackendKind.values
        .byName(json[RpKeysConstants.playbackBackendKey] ??
            PlaybackBackendKind.mpv.name);

    return Settings(
      isSubtitleEnabled:
          json[RpKeysConstants.subtitleEnabledStorageKey] as bool? ?? false,
      subtitleAutoLoadMode: _enumSetting(
        SubtitleAutoLoadMode.values,
        json[RpKeysConstants.subtitleAutoLoadModeKey],
        SubtitleAutoLoadMode.fuzzy,
      ),
      subtitlePreferredLanguages:
          json[RpKeysConstants.subtitlePreferredLanguagesKey] as String? ?? '',
      playlistType: savedPlaylistType,
      doubleClickAction: savedDoubleClickAction,
      playlistLoadBehavior: savedPlaylistLoadBehavior,
      playlistEndBehavior: savedPlaylistEndBehavior,
      playbackRepeatMode: playbackRepeatMode,
      shufflePlayback:
          json[RpKeysConstants.shufflePlaybackKey] as bool? ?? false,
      skipIntroSeconds: _nonNegativeSeconds(
        json[RpKeysConstants.skipIntroSecondsKey],
      ),
      skipOutroSeconds: _nonNegativeSeconds(
        json[RpKeysConstants.skipOutroSecondsKey],
      ),
      hideMouseCursorDuringPlayback:
          json[RpKeysConstants.hideMouseCursorDuringPlaybackKey] as bool? ??
              false,
      seamlessPlayback:
          json[RpKeysConstants.seamlessPlaybackKey] as bool? ?? false,
      playbackBackend: savedPlaybackBackend,
      gstreamerVideoSink: _enumSetting(
        GStreamerVideoSink.values,
        json[RpKeysConstants.gstreamerVideoSinkKey],
        GStreamerVideoSink.flutterTexture,
      ),
      gstreamerVideoShader: _enumSetting(
        GStreamerVideoShader.values,
        json[RpKeysConstants.gstreamerVideoShaderKey],
        GStreamerVideoShader.off,
      ),
      gstreamerVideoShaderPath:
          json[RpKeysConstants.gstreamerVideoShaderPathKey] as String? ?? '',
      videoTransform: _enumSetting(
        VideoTransform.values,
        json[RpKeysConstants.videoTransformKey],
        VideoTransform.identity,
      ),
      videoCropAspect: _enumSetting(
        VideoCropAspect.values,
        json[RpKeysConstants.videoCropAspectKey],
        VideoCropAspect.original,
      ),
      videoCropLeft: _videoCropMargin(
        json[RpKeysConstants.videoCropLeftKey],
      ),
      videoCropRight: _videoCropMargin(
        json[RpKeysConstants.videoCropRightKey],
      ),
      videoCropTop: _videoCropMargin(
        json[RpKeysConstants.videoCropTopKey],
      ),
      videoCropBottom: _videoCropMargin(
        json[RpKeysConstants.videoCropBottomKey],
      ),
      videoBottomMarginPercent: _videoBottomMarginPercent(
        json[RpKeysConstants.videoBottomMarginPercentKey],
      ),
      videoDisplayScalingQuality: _enumSetting(
        VideoDisplayScalingQuality.values,
        json[RpKeysConstants.videoDisplayScalingQualityKey],
        VideoDisplayScalingQuality.backendDefault,
      ),
      ffmpegVideoRecordingCodec: _enumSetting(
        FfmpegVideoRecordingCodec.values,
        json[RpKeysConstants.ffmpegVideoRecordingCodecKey],
        FfmpegVideoRecordingCodec.streamCopy,
      ),
      ffmpegRecordingSegmentDuration: _enumSetting(
        FfmpegRecordingSegmentDuration.values,
        json[RpKeysConstants.ffmpegRecordingSegmentDurationKey],
        FfmpegRecordingSegmentDuration.off,
      ),
      videoDeinterlaceEnabled:
          json[RpKeysConstants.videoDeinterlaceEnabledKey] as bool? ?? false,
      videoGamma: _videoGammaSetting(json[RpKeysConstants.videoGammaKey]),
      videoEffectSigma:
          _videoEffectSigmaSetting(json[RpKeysConstants.videoEffectSigmaKey]),
      videoStereoLayout: _enumSetting(
        VideoStereoLayout.values,
        json[RpKeysConstants.videoStereoLayoutKey],
        VideoStereoLayout.disabled,
      ),
      videoStereoEye: _enumSetting(
        VideoStereoEye.values,
        json[RpKeysConstants.videoStereoEyeKey],
        VideoStereoEye.left,
      ),
      mpvStereoOutput: _enumSetting(
        MpvStereoOutput.values,
        json[RpKeysConstants.mpvStereoOutputKey],
        MpvStereoOutput.mono,
      ),
      video360Enabled: json[RpKeysConstants.video360EnabledKey] is bool
          ? json[RpKeysConstants.video360EnabledKey] as bool
          : false,
      video360AutoDetect: json[RpKeysConstants.video360AutoDetectKey] is bool
          ? json[RpKeysConstants.video360AutoDetectKey] as bool
          : false,
      video360Projection: _enumSetting(
        Video360Projection.values,
        json[RpKeysConstants.video360ProjectionKey],
        Video360Projection.equirectangular,
      ),
      video360Yaw: _video360Angle(json[RpKeysConstants.video360YawKey], 180),
      video360Pitch: _video360Angle(json[RpKeysConstants.video360PitchKey], 90),
      videoHdrToneMappingEnabled:
          json[RpKeysConstants.videoHdrToneMappingEnabledKey] is bool
              ? json[RpKeysConstants.videoHdrToneMappingEnabledKey] as bool
              : false,
      mpvVideoEffect: _enumSetting(
        MpvVideoEffect.values,
        json[RpKeysConstants.mpvVideoEffectKey],
        MpvVideoEffect.none,
      ),
      mpvVapourSynthScriptPath:
          json[RpKeysConstants.mpvVapourSynthScriptPathKey] as String? ?? '',
      videoBrightness:
          (json[RpKeysConstants.videoBrightnessKey] as num?)?.toDouble() ?? 0,
      videoContrast:
          (json[RpKeysConstants.videoContrastKey] as num?)?.toDouble() ?? 0,
      videoSaturation:
          (json[RpKeysConstants.videoSaturationKey] as num?)?.toDouble() ?? 0,
      videoHue: (json[RpKeysConstants.videoHueKey] as num?)?.toDouble() ?? 0,
      videoColorControlsEnabled:
          json[RpKeysConstants.videoColorControlsEnabledKey] as bool? ?? true,
      captureArea1X:
          (json[RpKeysConstants.captureArea1XKey] as num?)?.toInt() ?? 0,
      captureArea1Y:
          (json[RpKeysConstants.captureArea1YKey] as num?)?.toInt() ?? 0,
      captureArea1Width:
          (json[RpKeysConstants.captureArea1WidthKey] as num?)?.toInt() ?? 0,
      captureArea1Height:
          (json[RpKeysConstants.captureArea1HeightKey] as num?)?.toInt() ?? 0,
      captureArea2X:
          (json[RpKeysConstants.captureArea2XKey] as num?)?.toInt() ?? 0,
      captureArea2Y:
          (json[RpKeysConstants.captureArea2YKey] as num?)?.toInt() ?? 0,
      captureArea2Width:
          (json[RpKeysConstants.captureArea2WidthKey] as num?)?.toInt() ?? 0,
      captureArea2Height:
          (json[RpKeysConstants.captureArea2HeightKey] as num?)?.toInt() ?? 0,
      captureOutputDirectory:
          json[RpKeysConstants.captureOutputDirectoryKey] as String? ?? '',
      capturePipEnabled:
          json[RpKeysConstants.capturePipEnabledKey] as bool? ?? false,
      capturePipPrimaryArea:
          (json[RpKeysConstants.capturePipPrimaryAreaKey] as num?)?.toInt() ??
              1,
      capturePipSizePercent:
          (json[RpKeysConstants.capturePipSizePercentKey] as num?)?.toInt() ??
              50,
      capturePipHorizontalPosition:
          (json[RpKeysConstants.capturePipHorizontalPositionKey] as num?)
                  ?.toInt() ??
              50,
      capturePipVerticalPosition:
          (json[RpKeysConstants.capturePipVerticalPositionKey] as num?)
                  ?.toInt() ??
              50,
      videoFrameSequenceCount: _boundedIntegerSetting(
        json[RpKeysConstants.videoFrameSequenceCountKey],
        min: minVideoFrameSequenceCount,
        max: maxVideoFrameSequenceCount,
        fallback: defaultVideoFrameSequenceCount,
      ),
      videoFrameSequenceIntervalMs: _boundedIntegerSetting(
        json[RpKeysConstants.videoFrameSequenceIntervalMsKey],
        min: minVideoFrameSequenceIntervalMs,
        max: maxVideoFrameSequenceIntervalMs,
        fallback: defaultVideoFrameSequenceIntervalMs,
      ),
      videoFrameImageFormat: _enumSetting(
        VideoFrameImageFormat.values,
        json[RpKeysConstants.videoFrameImageFormatKey],
        VideoFrameImageFormat.png,
      ),
      language:
          AppLanguage.fromCode(json[RpKeysConstants.languageKey] as String?),
      openFileFilter: _enumSetting(
        OpenFileFilter.values,
        json[RpKeysConstants.openFileFilterKey],
        OpenFileFilter.supported,
      ),
      defaultOpenAction: _enumSetting(
        DefaultOpenAction.values,
        json[RpKeysConstants.defaultOpenActionKey],
        DefaultOpenAction.files,
      ),
      urlHistory: (json[RpKeysConstants.urlHistoryKey] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      rememberUrlHistory:
          json[RpKeysConstants.rememberUrlHistoryKey] as bool? ?? true,
      autoPasteUrlFromClipboard:
          json[RpKeysConstants.autoPasteUrlFromClipboardKey] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      RpKeysConstants.subtitleEnabledStorageKey: isSubtitleEnabled,
      RpKeysConstants.subtitleAutoLoadModeKey: subtitleAutoLoadMode.name,
      RpKeysConstants.subtitlePreferredLanguagesKey: subtitlePreferredLanguages,
      RpKeysConstants.playlistTypeStorageKey: playlistType.name,
      RpKeysConstants.doubleClickActionKey: doubleClickAction.name,
      RpKeysConstants.playlistLoadBehaviorKey: playlistLoadBehavior.name,
      RpKeysConstants.playlistEndBehaviorKey: playlistEndBehavior.name,
      RpKeysConstants.playbackRepeatModeKey: playbackRepeatMode.name,
      RpKeysConstants.shufflePlaybackKey: shufflePlayback,
      RpKeysConstants.skipIntroSecondsKey: skipIntroSeconds,
      RpKeysConstants.skipOutroSecondsKey: skipOutroSeconds,
      RpKeysConstants.hideMouseCursorDuringPlaybackKey:
          hideMouseCursorDuringPlayback,
      RpKeysConstants.seamlessPlaybackKey: seamlessPlayback,
      RpKeysConstants.playbackBackendKey: playbackBackend.name,
      RpKeysConstants.gstreamerVideoSinkKey: gstreamerVideoSink.name,
      RpKeysConstants.gstreamerVideoShaderKey: gstreamerVideoShader.name,
      RpKeysConstants.gstreamerVideoShaderPathKey: gstreamerVideoShaderPath,
      RpKeysConstants.videoTransformKey: videoTransform.name,
      RpKeysConstants.videoCropAspectKey: videoCropAspect.name,
      RpKeysConstants.videoCropLeftKey: videoCropLeft,
      RpKeysConstants.videoCropRightKey: videoCropRight,
      RpKeysConstants.videoCropTopKey: videoCropTop,
      RpKeysConstants.videoCropBottomKey: videoCropBottom,
      RpKeysConstants.videoBottomMarginPercentKey: videoBottomMarginPercent,
      RpKeysConstants.videoDisplayScalingQualityKey:
          videoDisplayScalingQuality.name,
      RpKeysConstants.ffmpegVideoRecordingCodecKey:
          ffmpegVideoRecordingCodec.name,
      RpKeysConstants.ffmpegRecordingSegmentDurationKey:
          ffmpegRecordingSegmentDuration.name,
      RpKeysConstants.videoDeinterlaceEnabledKey: videoDeinterlaceEnabled,
      RpKeysConstants.videoGammaKey: videoGamma,
      RpKeysConstants.videoEffectSigmaKey: videoEffectSigma,
      RpKeysConstants.videoStereoLayoutKey: videoStereoLayout.name,
      RpKeysConstants.videoStereoEyeKey: videoStereoEye.name,
      RpKeysConstants.mpvStereoOutputKey: mpvStereoOutput.name,
      RpKeysConstants.video360EnabledKey: video360Enabled,
      RpKeysConstants.video360AutoDetectKey: video360AutoDetect,
      RpKeysConstants.video360ProjectionKey: video360Projection.name,
      RpKeysConstants.video360YawKey: video360Yaw,
      RpKeysConstants.video360PitchKey: video360Pitch,
      RpKeysConstants.videoHdrToneMappingEnabledKey: videoHdrToneMappingEnabled,
      RpKeysConstants.mpvVideoEffectKey: mpvVideoEffect.name,
      RpKeysConstants.mpvVapourSynthScriptPathKey: mpvVapourSynthScriptPath,
      RpKeysConstants.videoBrightnessKey: videoBrightness,
      RpKeysConstants.videoContrastKey: videoContrast,
      RpKeysConstants.videoSaturationKey: videoSaturation,
      RpKeysConstants.videoHueKey: videoHue,
      RpKeysConstants.videoColorControlsEnabledKey: videoColorControlsEnabled,
      RpKeysConstants.captureArea1XKey: captureArea1X,
      RpKeysConstants.captureArea1YKey: captureArea1Y,
      RpKeysConstants.captureArea1WidthKey: captureArea1Width,
      RpKeysConstants.captureArea1HeightKey: captureArea1Height,
      RpKeysConstants.captureArea2XKey: captureArea2X,
      RpKeysConstants.captureArea2YKey: captureArea2Y,
      RpKeysConstants.captureArea2WidthKey: captureArea2Width,
      RpKeysConstants.captureArea2HeightKey: captureArea2Height,
      RpKeysConstants.captureOutputDirectoryKey: captureOutputDirectory,
      RpKeysConstants.capturePipEnabledKey: capturePipEnabled,
      RpKeysConstants.capturePipPrimaryAreaKey: capturePipPrimaryArea,
      RpKeysConstants.capturePipSizePercentKey: capturePipSizePercent,
      RpKeysConstants.capturePipHorizontalPositionKey:
          capturePipHorizontalPosition,
      RpKeysConstants.capturePipVerticalPositionKey: capturePipVerticalPosition,
      RpKeysConstants.videoFrameSequenceCountKey: videoFrameSequenceCount,
      RpKeysConstants.videoFrameSequenceIntervalMsKey:
          videoFrameSequenceIntervalMs,
      RpKeysConstants.videoFrameImageFormatKey: videoFrameImageFormat.name,
      RpKeysConstants.languageKey: language.code,
      RpKeysConstants.openFileFilterKey: openFileFilter.name,
      RpKeysConstants.defaultOpenActionKey: defaultOpenAction.name,
      RpKeysConstants.urlHistoryKey: urlHistory,
      RpKeysConstants.rememberUrlHistoryKey: rememberUrlHistory,
      RpKeysConstants.autoPasteUrlFromClipboardKey: autoPasteUrlFromClipboard,
    };
  }

  Map<String, dynamic> defaultSettings() {
    return toJson();
  }
}

T _enumSetting<T extends Enum>(List<T> values, dynamic value, T fallback) {
  for (final item in values) {
    if (item.name == value) return item;
  }
  return fallback;
}

int _nonNegativeSeconds(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(0, 3600).toInt();
}

double _videoGammaSetting(dynamic value) {
  if (value is! num || !value.isFinite) return 1;
  return value.toDouble().clamp(0.1, 4).toDouble();
}

double _videoEffectSigmaSetting(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toDouble().clamp(-20, 20).toDouble();
}

int _video360Angle(dynamic value, int limit) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(-limit, limit).toInt();
}

int _videoCropMargin(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(0, 4096).toInt();
}

int _videoBottomMarginPercent(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  final percent = value.toInt();
  return value == percent && percent >= 0 && percent <= 30 && percent % 5 == 0
      ? percent
      : 0;
}

int _boundedIntegerSetting(
  dynamic value, {
  required int min,
  required int max,
  required int fallback,
}) {
  if (value is! num || !value.isFinite || value != value.toInt()) {
    return fallback;
  }
  return value.toInt().clamp(min, max).toInt();
}
