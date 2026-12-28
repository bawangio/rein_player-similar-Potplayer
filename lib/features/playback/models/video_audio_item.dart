import 'package:path/path.dart' as path;

class VideoOrAudioItem {
  VideoOrAudioItem(
    this.name,
    this.location, {
    this.size = 0,
    this.playbackLocation,
    this.sourceDevice,
    this.audioCaptureDevice,
    this.isDvbTimeshift = false,
    this.isV4l2Timeshift = false,
  }) : extension = path.extension(location);

  final String name;
  final String location;
  final String extension;
  final String? playbackLocation;
  final String? sourceDevice;
  final String? audioCaptureDevice;
  final bool isDvbTimeshift;
  final bool isV4l2Timeshift;
  int size;
}
