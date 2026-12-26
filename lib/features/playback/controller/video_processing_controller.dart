import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum VideoColorControl { brightness, contrast, saturation, hue }

class VideoProcessingController extends GetxController {
  static VideoProcessingController get to => Get.find();

  final brightness = 0.0.obs;
  final contrast = 0.0.obs;
  final saturation = 0.0.obs;
  final hue = 0.0.obs;
  final colorControlsEnabled = true.obs;
  final videoTransform = VideoTransform.identity.obs;
  final videoCropAspect = VideoCropAspect.original.obs;
  final videoCropLeft = 0.obs;
  final videoCropRight = 0.obs;
  final videoCropTop = 0.obs;
  final videoCropBottom = 0.obs;
  final videoBottomMarginPercent = 0.obs;
  final videoDisplayScalingQuality =
      VideoDisplayScalingQuality.backendDefault.obs;
  final deinterlaceEnabled = false.obs;
  final gamma = 1.0.obs;
  final effectSigma = 0.0.obs;
  final stereoLayout = VideoStereoLayout.disabled.obs;
  final stereoEye = VideoStereoEye.left.obs;
  final mpvStereoOutput = MpvStereoOutput.mono.obs;
  final video360Enabled = false.obs;
  final video360AutoDetect = false.obs;
  final video360Projection = Video360Projection.equirectangular.obs;
  final video360Yaw = 0.obs;
  final video360Pitch = 0.obs;
  final videoHdrToneMappingEnabled = false.obs;
  final mpvVideoEffect = MpvVideoEffect.none.obs;
  final mpvVapourSynthScriptPath = ''.obs;

  Timer? _applyTimer;
  Timer? _video360DragTimer;
  StreamSubscription? _videoParamsSubscription;
  final Map<String, String> _appliedMpvFilters = {};
  Future<void> _video360FilterQueue = Future<void>.value();
  double _video360YawRemainder = 0;
  double _video360PitchRemainder = 0;
  bool _video360DragChanged = false;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    brightness.value = settings.videoBrightness;
    contrast.value = settings.videoContrast;
    saturation.value = settings.videoSaturation;
    hue.value = settings.videoHue;
    colorControlsEnabled.value = settings.videoColorControlsEnabled;
    videoTransform.value = settings.videoTransform;
    videoCropAspect.value = settings.videoCropAspect;
    videoCropLeft.value = settings.videoCropLeft;
    videoCropRight.value = settings.videoCropRight;
    videoCropTop.value = settings.videoCropTop;
    videoCropBottom.value = settings.videoCropBottom;
    videoBottomMarginPercent.value = settings.videoBottomMarginPercent;
    videoDisplayScalingQuality.value = settings.videoDisplayScalingQuality;
    deinterlaceEnabled.value = settings.videoDeinterlaceEnabled;
    gamma.value = settings.videoGamma;
    effectSigma.value = settings.videoEffectSigma;
    stereoLayout.value = settings.videoStereoLayout;
    stereoEye.value = settings.videoStereoEye;
    mpvStereoOutput.value = settings.mpvStereoOutput;
    video360Enabled.value = settings.video360Enabled;
    video360AutoDetect.value = settings.video360AutoDetect;
    video360Projection.value = settings.video360Projection;
    video360Yaw.value = settings.video360Yaw;
    video360Pitch.value = settings.video360Pitch;
    videoHdrToneMappingEnabled.value = settings.videoHdrToneMappingEnabled;
    mpvVideoEffect.value = settings.mpvVideoEffect;
    mpvVapourSynthScriptPath.value = settings.mpvVapourSynthScriptPath;
    if (video360AutoDetect.value) _startVideo360AutoDetect();
  }

  void updateValues({
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
  }) {
    if (brightness != null) this.brightness.value = brightness;
    if (contrast != null) this.contrast.value = contrast;
    if (saturation != null) this.saturation.value = saturation;
    if (hue != null) this.hue.value = hue;
    _applyTimer?.cancel();
    _applyTimer = Timer(
      const Duration(milliseconds: 40),
      () => unawaited(applyToActiveBackend()),
    );
  }

  Future<void> save() async {
    _applyTimer?.cancel();
    final settings = SettingsController.to;
    await settings.updateVideoProcessing(
      brightness: brightness.value,
      contrast: contrast.value,
      saturation: saturation.value,
      hue: hue.value,
      colorControlsEnabled: colorControlsEnabled.value,
    );
    await applyToActiveBackend();
  }

  Future<void> adjustColor(VideoColorControl control, int amount) async {
    final currentValue = switch (control) {
      VideoColorControl.brightness => brightness.value,
      VideoColorControl.contrast => contrast.value,
      VideoColorControl.saturation => saturation.value,
      VideoColorControl.hue => hue.value,
    };
    final updatedValue = adjustedColorValue(control, currentValue, amount);

    switch (control) {
      case VideoColorControl.brightness:
        updateValues(brightness: updatedValue);
      case VideoColorControl.contrast:
        updateValues(contrast: updatedValue);
      case VideoColorControl.saturation:
        updateValues(saturation: updatedValue);
      case VideoColorControl.hue:
        updateValues(hue: updatedValue);
    }
    await save();
  }

  static double adjustedColorValue(
    VideoColorControl control,
    double currentValue,
    int amount,
  ) {
    final limit = control == VideoColorControl.hue ? 180.0 : 100.0;
    return (currentValue + amount).clamp(-limit, limit).toDouble();
  }

  static int nextVideoBottomMarginPercent(int current) {
    const values = [0, 5, 10, 15, 20, 25, 30];
    final index = values.indexOf(current);
    return values[(index + 1) % values.length];
  }

  Future<void> cycleVideoBottomMargin() async {
    final next = nextVideoBottomMarginPercent(
      videoBottomMarginPercent.value,
    );
    await updateVideoTransform(bottomMarginPercent: next);
    if (videoBottomMarginPercent.value == next) {
      RpSnackbar.info(
        message: LocaleKeys.menuVideoBottomMarginSelected.trParams(
          {'percent': '$next'},
        ),
      );
    }
  }

  Future<void> toggleColorControls() async {
    colorControlsEnabled.toggle();
    await save();
  }

  Future<void> updateVideoTransform({
    VideoTransform? transform,
    VideoCropAspect? cropAspect,
    int? cropLeft,
    int? cropRight,
    int? cropTop,
    int? cropBottom,
    int? bottomMarginPercent,
    bool? deinterlace,
  }) async {
    final nextTransform = transform ?? videoTransform.value;
    final nextCropAspect = cropAspect ?? videoCropAspect.value;
    final nextCropLeft = cropLeft ?? videoCropLeft.value;
    final nextCropRight = cropRight ?? videoCropRight.value;
    final nextCropTop = cropTop ?? videoCropTop.value;
    final nextCropBottom = cropBottom ?? videoCropBottom.value;
    final nextBottomMarginPercent =
        bottomMarginPercent ?? videoBottomMarginPercent.value;
    final nextDeinterlace = deinterlace ?? deinterlaceEnabled.value;
    final margins = [
      nextCropLeft,
      nextCropRight,
      nextCropTop,
      nextCropBottom,
    ];
    if (margins.any((margin) => margin < 0 || margin > 4096)) {
      RpSnackbar.error(message: LocaleKeys.menuVideoCropMarginsInvalid.tr);
      return;
    }
    if (nextBottomMarginPercent < 0 ||
        nextBottomMarginPercent > 30 ||
        nextBottomMarginPercent % 5 != 0) {
      RpSnackbar.error(message: LocaleKeys.menuVideoBottomMarginInvalid.tr);
      return;
    }
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      if (backend == PlaybackBackendKind.mpv) {
        final graph = mpvVideoGeometryFilterGraph(
          transform: nextTransform,
          cropAspect: nextCropAspect,
          cropLeft: nextCropLeft,
          cropRight: nextCropRight,
          cropTop: nextCropTop,
          cropBottom: nextCropBottom,
          bottomMarginPercent: nextBottomMarginPercent,
          deinterlaceEnabled: nextDeinterlace,
        );
        await _applyMpvFilter(
          name: 'reinplayer-geometry',
          graph: graph ?? '',
          enabled: graph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoTransform(
          transform: nextTransform,
          cropAspect: nextCropAspect,
          cropLeft: nextCropLeft,
          cropRight: nextCropRight,
          cropTop: nextCropTop,
          cropBottom: nextCropBottom,
          bottomMarginPercent: nextBottomMarginPercent,
          deinterlaceEnabled: nextDeinterlace,
        );
      }
      videoTransform.value = nextTransform;
      videoCropAspect.value = nextCropAspect;
      videoCropLeft.value = nextCropLeft;
      videoCropRight.value = nextCropRight;
      videoCropTop.value = nextCropTop;
      videoCropBottom.value = nextCropBottom;
      videoBottomMarginPercent.value = nextBottomMarginPercent;
      deinterlaceEnabled.value = nextDeinterlace;
      await SettingsController.to.updateVideoTransform(
        transform: nextTransform,
        cropAspect: nextCropAspect,
        cropLeft: nextCropLeft,
        cropRight: nextCropRight,
        cropTop: nextCropTop,
        cropBottom: nextCropBottom,
        bottomMarginPercent: nextBottomMarginPercent,
        deinterlaceEnabled: nextDeinterlace,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video geometry: $error');
    }
  }

  Future<void> updateVideoDisplayScalingQuality(
    VideoDisplayScalingQuality quality,
  ) async {
    await SettingsController.to.updateVideoDisplayScalingQuality(quality);
    videoDisplayScalingQuality.value = quality;
  }

  static FilterQuality displayFilterQuality(
    VideoDisplayScalingQuality quality, {
    required bool nativeTexture,
  }) =>
      switch (quality) {
        VideoDisplayScalingQuality.backendDefault =>
          nativeTexture ? FilterQuality.medium : FilterQuality.low,
        VideoDisplayScalingQuality.nearest => FilterQuality.none,
        VideoDisplayScalingQuality.low => FilterQuality.low,
        VideoDisplayScalingQuality.medium => FilterQuality.medium,
        VideoDisplayScalingQuality.high => FilterQuality.high,
      };

  Future<void> updateGamma(double value) async {
    try {
      await NativePlaybackBackendController.to.setVideoEffects(
        gamma: value,
        sigma: effectSigma.value,
      );
      gamma.value = value;
      await SettingsController.to.updateVideoEffects(
        gamma: value,
        sigma: effectSigma.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply gamma correction: $error');
    }
  }

  Future<void> updateEffectSigma(double value) async {
    try {
      await NativePlaybackBackendController.to.setVideoEffects(
        gamma: gamma.value,
        sigma: value,
      );
      effectSigma.value = value;
      await SettingsController.to.updateVideoEffects(
        gamma: gamma.value,
        sigma: value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video effect: $error');
    }
  }

  Future<void> updateVideoStereoMode({
    VideoStereoLayout? layout,
    VideoStereoEye? eye,
    MpvStereoOutput? output,
  }) async {
    final nextLayout = layout ?? stereoLayout.value;
    final nextEye = eye ?? stereoEye.value;
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      final nextOutput = output ?? mpvStereoOutput.value;
      if (backend == PlaybackBackendKind.mpv) {
        final graph = mpvStereoFilterGraph(
          layout: nextLayout,
          eye: nextEye,
          output: nextOutput,
        );
        await _applyMpvFilter(
          name: 'reinplayer-stereo',
          graph: graph ?? '',
          enabled: graph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoStereoMode(
          layout: nextLayout,
          eye: nextEye,
        );
      }
      stereoLayout.value = nextLayout;
      stereoEye.value = nextEye;
      mpvStereoOutput.value = nextOutput;
      await SettingsController.to.updateVideoStereoMode(
        layout: nextLayout,
        eye: nextEye,
        mpvOutput: nextOutput,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply stereo video mode: $error');
    }
  }

  static String? mpvStereoFilterGraph({
    required VideoStereoLayout layout,
    required VideoStereoEye eye,
    required MpvStereoOutput output,
  }) {
    if (layout == VideoStereoLayout.disabled) return null;
    final input = switch (layout) {
      VideoStereoLayout.disabled => '',
      VideoStereoLayout.sideBySide => 'sbs2l',
      VideoStereoLayout.topBottom => 'tb2l',
    };
    final outputFormat = switch (output) {
      MpvStereoOutput.mono => eye == VideoStereoEye.left ? 'ml' : 'mr',
      MpvStereoOutput.sideBySide => 'sbsl',
      MpvStereoOutput.topBottom => 'abl',
      MpvStereoOutput.redCyanAnaglyph => 'arcd',
      MpvStereoOutput.rowInterleaved => 'irl',
    };
    return 'lavfi=[stereo3d=in=$input:out=$outputFormat]';
  }

  Future<void> updateVideo360({
    bool? enabled,
    Video360Projection? projection,
    int? yaw,
    int? pitch,
  }) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: '360-degree projection currently requires the mpv backend.',
      );
      return;
    }
    final nextEnabled = enabled ?? video360Enabled.value;
    final nextProjection = projection ?? video360Projection.value;
    final nextYaw = _wrap360Yaw(yaw ?? video360Yaw.value);
    final nextPitch = (pitch ?? video360Pitch.value).clamp(-90, 90).toInt();
    try {
      await _applyVideo360Filter(
        enabled: nextEnabled,
        projection: nextProjection,
        yaw: nextYaw,
        pitch: nextPitch,
      );
      video360Enabled.value = nextEnabled;
      video360Projection.value = nextProjection;
      video360Yaw.value = nextYaw;
      video360Pitch.value = nextPitch;
      await SettingsController.to.updateVideo360(
        enabled: nextEnabled,
        projection: nextProjection,
        yaw: nextYaw,
        pitch: nextPitch,
      );
    } catch (error) {
      RpSnackbar.error(
          message: 'Could not apply 360-degree projection: $error');
    }
  }

  static Video360Projection? detectVideo360Projection({
    required int? width,
    required int? height,
  }) {
    if (width == null || height == null || width < 2560 || height < 650) {
      return null;
    }
    final aspect = width / height;
    if (width >= 4096 && (aspect - 6).abs() <= 0.1) {
      return Video360Projection.cubeMap6x1;
    }
    if ((aspect - 2).abs() <= 0.03) {
      return Video360Projection.equirectangular;
    }
    if ((aspect - 1.5).abs() <= 0.03) {
      return Video360Projection.cubeMap3x2;
    }
    return null;
  }

  Future<void> setVideo360AutoDetect(bool enabled) async {
    video360AutoDetect.value = enabled;
    await SettingsController.to.updateVideo360AutoDetect(enabled);
    if (enabled) {
      _startVideo360AutoDetect();
      final params = VideoPlayer.getInstance.player.state.videoParams;
      _applyDetectedVideo360(params.w, params.h);
    } else {
      await _videoParamsSubscription?.cancel();
      _videoParamsSubscription = null;
    }
  }

  void _startVideo360AutoDetect() {
    if (_videoParamsSubscription != null) return;
    _videoParamsSubscription =
        VideoPlayer.getInstance.player.stream.videoParams.listen((params) {
      _applyDetectedVideo360(params.w, params.h);
    });
  }

  void _applyDetectedVideo360(int? width, int? height) {
    if (!video360AutoDetect.value || width == null || height == null) return;
    final detected = detectVideo360Projection(width: width, height: height);
    if (detected == null) {
      if (video360Enabled.value) {
        unawaited(updateVideo360(enabled: false));
      }
      return;
    }
    if (!video360Enabled.value || video360Projection.value != detected) {
      unawaited(updateVideo360(enabled: true, projection: detected));
    }
  }

  static int _wrap360Yaw(int yaw) => (yaw + 180 + 360) % 360 - 180;

  static ({int yaw, int pitch}) adjustedVideo360Angles({
    required int yaw,
    required int pitch,
    required int yawDelta,
    required int pitchDelta,
  }) =>
      (
        yaw: _wrap360Yaw(yaw + yawDelta),
        pitch: (pitch + pitchDelta).clamp(-90, 90).toInt(),
      );

  void updateVideo360FromPointer({
    required double deltaX,
    required double deltaY,
  }) {
    if (!video360Enabled.value ||
        SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv) {
      return;
    }

    _video360YawRemainder += deltaX * 0.25;
    _video360PitchRemainder -= deltaY * 0.25;
    final yawDelta = _video360YawRemainder.truncate();
    final pitchDelta = _video360PitchRemainder.truncate();
    _video360YawRemainder -= yawDelta;
    _video360PitchRemainder -= pitchDelta;
    if (yawDelta == 0 && pitchDelta == 0) return;

    final angles = adjustedVideo360Angles(
      yaw: video360Yaw.value,
      pitch: video360Pitch.value,
      yawDelta: yawDelta,
      pitchDelta: pitchDelta,
    );
    video360Yaw.value = angles.yaw;
    video360Pitch.value = angles.pitch;
    _video360DragChanged = true;
    _video360DragTimer ??= Timer.periodic(
      const Duration(milliseconds: 40),
      (_) => _queueVideo360Filter(),
    );
  }

  void _queueVideo360Filter() {
    final yaw = video360Yaw.value;
    final pitch = video360Pitch.value;
    _video360FilterQueue = _video360FilterQueue
        .then(
      (_) => _applyVideo360Filter(
        enabled: true,
        projection: video360Projection.value,
        yaw: yaw,
        pitch: pitch,
      ),
    )
        .catchError((Object error) {
      RpSnackbar.error(message: 'Could not update 360-degree view: $error');
    });
  }

  Future<void> finishVideo360PointerPan() async {
    _video360DragTimer?.cancel();
    _video360DragTimer = null;
    if (!_video360DragChanged) return;
    _video360DragChanged = false;
    _video360YawRemainder = 0;
    _video360PitchRemainder = 0;
    try {
      await _video360FilterQueue;
      await _applyVideo360Filter(
        enabled: video360Enabled.value,
        projection: video360Projection.value,
        yaw: video360Yaw.value,
        pitch: video360Pitch.value,
      );
      final stereoGraph = mpvStereoFilterGraph(
        layout: stereoLayout.value,
        eye: stereoEye.value,
        output: mpvStereoOutput.value,
      );
      await _applyMpvFilter(
        name: 'reinplayer-stereo',
        graph: stereoGraph ?? '',
        enabled: stereoGraph != null,
      );
      await SettingsController.to.updateVideo360(
        enabled: video360Enabled.value,
        projection: video360Projection.value,
        yaw: video360Yaw.value,
        pitch: video360Pitch.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not save 360-degree view: $error');
    }
  }

  static String video360FilterGraph({
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) {
    final inputProjection = switch (projection) {
      Video360Projection.equirectangular => 'equirect',
      Video360Projection.cubeMap3x2 => 'c3x2',
      Video360Projection.cubeMap6x1 => 'c6x1',
      Video360Projection.equiAngularCubeMap => 'eac',
      Video360Projection.dualFisheye => 'dfisheye',
    };
    return 'lavfi=[v360=input=$inputProjection:output=flat:yaw=$yaw:'
        'pitch=$pitch:h_fov=90:v_fov=90]';
  }

  static const hdrToneMappingFilterGraph =
      'lavfi=[zscale=transfer=linear:npl=100,format=gbrpf32le,'
      'tonemap=tonemap=hable:desat=0,'
      'zscale=transfer=bt709:matrix=bt709:primaries=bt709:range=limited,'
      'format=yuv420p]';

  static String? mpvVideoEffectFilterGraph(MpvVideoEffect effect) {
    final filter = switch (effect) {
      MpvVideoEffect.none => null,
      MpvVideoEffect.grayscale => 'hue=s=0',
      MpvVideoEffect.invert => 'negate',
      MpvVideoEffect.sharpen => 'unsharp=5:5:0.8:5:5:0',
      MpvVideoEffect.denoise => 'hqdn3d=2:1.5:3:3',
      MpvVideoEffect.deblock => 'deblock=filter=strong:block=8',
      MpvVideoEffect.deband =>
        'deband=1thr=0.02:2thr=0.02:3thr=0.02:range=16:blur=1',
      MpvVideoEffect.soften => 'gblur=sigma=1.5',
      MpvVideoEffect.autoLevels =>
        'normalize=blackpt=black:whitept=white:smoothing=10',
    };
    return filter == null ? null : 'lavfi=[$filter]';
  }

  static String? mpvVideoGeometryFilterGraph({
    required VideoTransform transform,
    required VideoCropAspect cropAspect,
    required int cropLeft,
    required int cropRight,
    required int cropTop,
    required int cropBottom,
    int bottomMarginPercent = 0,
    required bool deinterlaceEnabled,
  }) {
    final filters = <String>[
      switch (transform) {
        VideoTransform.identity => '',
        VideoTransform.rotate90 => 'transpose=clock',
        VideoTransform.rotate180 => 'hflip,vflip',
        VideoTransform.rotate270 => 'transpose=cclock',
        VideoTransform.flipHorizontal => 'hflip',
        VideoTransform.flipVertical => 'vflip',
        VideoTransform.transpose => 'transpose=clock_flip',
        VideoTransform.transverse => 'transpose=cclock_flip',
      },
    ];
    final aspect = switch (cropAspect) {
      VideoCropAspect.original => null,
      VideoCropAspect.ratio4x3 => '4/3',
      VideoCropAspect.ratio16x9 => '16/9',
      VideoCropAspect.ratio21x9 => '21/9',
      VideoCropAspect.square => '1',
    };
    if (cropLeft > 0 ||
        cropRight > 0 ||
        cropTop > 0 ||
        cropBottom > 0 ||
        bottomMarginPercent > 0) {
      final cropHeight = bottomMarginPercent == 0
          ? "max(2,ih-$cropTop-$cropBottom)"
          : "max(2,ih-$cropTop-$cropBottom-ih*$bottomMarginPercent/100)";
      filters.add(
        "crop=w='max(2,iw-$cropLeft-$cropRight)':"
        "h='$cropHeight':"
        "x='min($cropLeft,iw-2)':y='min($cropTop,ih-2)'",
      );
    }
    if (aspect != null) {
      filters.add(
        "crop=w='min(iw,ih*$aspect)':h='min(ih,iw/($aspect))'",
      );
    }
    if (deinterlaceEnabled) filters.add('bwdif=mode=send_frame');
    filters.removeWhere((filter) => filter.isEmpty);
    return filters.isEmpty ? null : 'lavfi=[${filters.join(',')}]';
  }

  Future<void> _applyVideo360Filter({
    required bool enabled,
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) async {
    final filterGraph = video360FilterGraph(
      projection: projection,
      yaw: yaw,
      pitch: pitch,
    );
    await _applyMpvFilter(
      name: 'reinplayer360',
      graph: filterGraph,
      enabled: enabled,
    );
  }

  Future<void> _applyMpvFilter({
    required String name,
    required String graph,
    required bool enabled,
  }) async {
    final videoPlayer = VideoPlayer.getInstance;
    final appliedGraph = _appliedMpvFilters[name];
    if (!enabled) {
      if (appliedGraph != null) {
        await videoPlayer.command(['vf', 'remove', '@$name']);
        _appliedMpvFilters.remove(name);
      }
      return;
    }
    if (videoPlayer.player.state.playlist.medias.isEmpty) return;
    if (appliedGraph == graph) return;
    if (appliedGraph != null) {
      await videoPlayer.command(['vf', 'remove', '@$name']);
      _appliedMpvFilters.remove(name);
    }
    await videoPlayer.command(['vf', 'add', '@$name:$graph']);
    _appliedMpvFilters[name] = graph;
  }

  static String vapourSynthFilterGraph(String scriptPath) {
    final escapedPath = scriptPath
        .replaceAll(r'\', r'\\')
        .replaceAll(']', r'\]')
        .replaceAll(':', r'\:')
        .replaceAll(',', r'\,');
    return 'vapoursynth=file=[$escapedPath]';
  }

  Future<void> setMpvVapourSynthScript(String? scriptPath) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.menuMpvVapourSynthMpvOnly.tr,
      );
      return;
    }

    final normalizedPath = scriptPath ?? '';
    if (normalizedPath.isNotEmpty) {
      final script = File(normalizedPath);
      if (!normalizedPath.toLowerCase().endsWith('.vpy') ||
          !await script.exists()) {
        RpSnackbar.error(
          message: LocaleKeys.menuMpvVapourSynthInvalidScript.tr,
        );
        return;
      }
    }

    try {
      await _applyMpvFilter(
        name: 'reinplayer-vapoursynth',
        graph: normalizedPath.isEmpty
            ? ''
            : vapourSynthFilterGraph(normalizedPath),
        enabled: normalizedPath.isNotEmpty,
      );
      await SettingsController.to
          .updateMpvVapourSynthScriptPath(normalizedPath);
      mpvVapourSynthScriptPath.value = normalizedPath;
    } catch (error) {
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvVapourSynthUnavailable.tr}: $error',
      );
    }
  }

  Future<void> updateMpvVideoProcessing({
    bool? hdrToneMappingEnabled,
    MpvVideoEffect? effect,
  }) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: 'These video processing options currently require mpv.',
      );
      return;
    }
    final nextHdr = hdrToneMappingEnabled ?? videoHdrToneMappingEnabled.value;
    final nextEffect = effect ?? mpvVideoEffect.value;
    try {
      if (hdrToneMappingEnabled != null) {
        await _applyMpvFilter(
          name: 'reinplayer-hdr',
          graph: hdrToneMappingFilterGraph,
          enabled: nextHdr,
        );
        videoHdrToneMappingEnabled.value = nextHdr;
      }
      if (effect != null) {
        final effectGraph = mpvVideoEffectFilterGraph(nextEffect);
        await _applyMpvFilter(
          name: 'reinplayer-effect',
          graph: effectGraph ?? '',
          enabled: effectGraph != null,
        );
        mpvVideoEffect.value = nextEffect;
      }
      await SettingsController.to.updateMpvVideoProcessing(
        hdrToneMappingEnabled: videoHdrToneMappingEnabled.value,
        effect: mpvVideoEffect.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply mpv video processing: $error');
    }
  }

  Future<void> reset() async {
    updateValues(brightness: 0, contrast: 0, saturation: 0, hue: 0);
    _applyTimer?.cancel();
    await save();
  }

  Future<void> applyToActiveBackend() async {
    try {
      final appliedBrightness =
          colorControlsEnabled.value ? brightness.value : 0.0;
      final appliedContrast = colorControlsEnabled.value ? contrast.value : 0.0;
      final appliedSaturation =
          colorControlsEnabled.value ? saturation.value : 0.0;
      final appliedHue = colorControlsEnabled.value ? hue.value : 0.0;

      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        final player = VideoPlayer.getInstance;
        await player.setProperty(
          'brightness',
          appliedBrightness.round().toString(),
        );
        await player.setProperty(
          'contrast',
          appliedContrast.round().toString(),
        );
        await player.setProperty(
          'saturation',
          appliedSaturation.round().toString(),
        );
        await player.setProperty('hue', appliedHue.round().toString());
        await _applyVideo360Filter(
          enabled: video360Enabled.value,
          projection: video360Projection.value,
          yaw: video360Yaw.value,
          pitch: video360Pitch.value,
        );
        final geometryGraph = mpvVideoGeometryFilterGraph(
          transform: videoTransform.value,
          cropAspect: videoCropAspect.value,
          cropLeft: videoCropLeft.value,
          cropRight: videoCropRight.value,
          cropTop: videoCropTop.value,
          cropBottom: videoCropBottom.value,
          bottomMarginPercent: videoBottomMarginPercent.value,
          deinterlaceEnabled: deinterlaceEnabled.value,
        );
        await _applyMpvFilter(
          name: 'reinplayer-geometry',
          graph: geometryGraph ?? '',
          enabled: geometryGraph != null,
        );
        final vapourSynthPath =
            SettingsController.to.settings.mpvVapourSynthScriptPath;
        try {
          await _applyMpvFilter(
            name: 'reinplayer-vapoursynth',
            graph: vapourSynthPath.isEmpty
                ? ''
                : vapourSynthFilterGraph(vapourSynthPath),
            enabled: vapourSynthPath.isNotEmpty,
          );
        } catch (error) {
          RpSnackbar.error(
            message: '${LocaleKeys.menuMpvVapourSynthUnavailable.tr}: $error',
          );
        }
        await _applyMpvFilter(
          name: 'reinplayer-hdr',
          graph: hdrToneMappingFilterGraph,
          enabled: videoHdrToneMappingEnabled.value,
        );
        final effectGraph = mpvVideoEffectFilterGraph(mpvVideoEffect.value);
        await _applyMpvFilter(
          name: 'reinplayer-effect',
          graph: effectGraph ?? '',
          enabled: effectGraph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoProperties(
          brightness: appliedBrightness,
          contrast: appliedContrast,
          saturation: appliedSaturation,
          hue: appliedHue,
        );
      }
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video adjustments: $error');
    }
  }

  @override
  void onClose() {
    _applyTimer?.cancel();
    _video360DragTimer?.cancel();
    unawaited(_videoParamsSubscription?.cancel());
    super.onClose();
  }
}
