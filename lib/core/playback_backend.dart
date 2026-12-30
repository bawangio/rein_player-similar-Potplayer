enum PlaybackBackendKind {
  mpv,
  gstreamer,
  vlc,
}

enum GStreamerVideoSink {
  flutterTexture,
  glimagesink,
  vulkansink,
}

enum GStreamerVideoShader {
  off,
  grayscale,
  invert,
  custom,
  stack,
}

enum VideoTransform {
  identity,
  rotate90,
  rotate180,
  rotate270,
  flipHorizontal,
  flipVertical,
  transpose,
  transverse,
}

enum VideoCropAspect {
  original,
  ratio4x3,
  ratio16x9,
  ratio21x9,
  ratio16x10,
  ratio185x100,
  ratio235x100,
  square,
}

enum VideoDisplayScalingQuality {
  backendDefault,
  nearest,
  low,
  medium,
  high,
}

enum VideoResizeCondition {
  never,
  smallerThanTarget,
  largerThanTarget,
  always,
}

enum VideoResizer {
  backendDefault,
  fastBilinear,
  bilinear,
  bicubic,
  gauss,
  lanczos,
  spline,
}

enum FfmpegVideoRecordingCodec {
  streamCopy,
  mpeg4,
  h264,
}

enum FfmpegRecordingSegmentDuration {
  off,
  oneHour,
}

enum VideoStereoLayout {
  disabled,
  sideBySide,
  topBottom,
}

enum VideoStereoEye {
  left,
  right,
}

enum MpvStereoOutput {
  mono,
  sideBySide,
  topBottom,
  redCyanAnaglyph,
  redCyanGray,
  redCyanHalfColor,
  redCyanColor,
  greenMagentaGray,
  greenMagentaHalfColor,
  greenMagentaColor,
  greenMagentaDubois,
  yellowBlueGray,
  yellowBlueHalfColor,
  yellowBlueColor,
  yellowBlueDubois,
  redGreenGray,
  rowInterleaved,
  columnInterleaved,
  checkerboard,
}

enum Video360Projection {
  equirectangular,
  cubeMap3x2,
  cubeMap6x1,
  equiAngularCubeMap,
  dualFisheye,
}

enum MpvVideoEffect {
  none,
  grayscale,
  invert,
  sharpen,
  contrastAdaptiveSharpen,
  denoise,
  deblock,
  deband,
  soften,
  autoLevels,
  frameDoubler,
}
