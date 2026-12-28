import 'package:rein_player/core/playback_backend.dart';

class LinuxMediaInputLocations {
  LinuxMediaInputLocations._();

  static const liveScreenCaptureSourceDevice = 'live-screen-capture';

  static bool isOpticalDisc(String location) {
    final scheme = Uri.tryParse(location)?.scheme.toLowerCase();
    return scheme == 'dvd' || scheme == 'bd' || scheme == 'bluray';
  }

  static String videoDevice({
    required PlaybackBackendKind backend,
    required String devicePath,
  }) {
    return switch (backend) {
      PlaybackBackendKind.mpv => 'av://v4l2:$devicePath',
      PlaybackBackendKind.vlc => 'v4l2://$devicePath',
      PlaybackBackendKind.gstreamer => 'v4l2://$devicePath',
    };
  }

  static String opticalDisc({
    required PlaybackBackendKind backend,
    required String devicePath,
    required bool bluRay,
  }) {
    return switch (backend) {
      PlaybackBackendKind.mpv => bluRay ? 'bd://' : 'dvd://',
      PlaybackBackendKind.vlc => _vlcDiscLocation(
          devicePath,
          bluRay: bluRay,
        ),
      PlaybackBackendKind.gstreamer => bluRay
          ? throw UnsupportedError(
              'GStreamer does not provide a Blu-ray source in this app.',
            )
          : 'dvd://',
    };
  }

  static String _vlcDiscLocation(
    String devicePath, {
    required bool bluRay,
  }) {
    final scheme = bluRay ? 'bluray' : 'dvd';
    final path = Uri.encodeComponent(devicePath).replaceAll('%2F', '/');
    return '$scheme://$path';
  }
}
