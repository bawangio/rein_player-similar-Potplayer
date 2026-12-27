import 'package:path/path.dart' as path;
import 'package:rein_player/features/playback/models/video_audio_item.dart';

VideoOrAudioItem? resolveReopenItem({
  required VideoOrAudioItem? currentItem,
  required VideoOrAudioItem? lastItem,
}) {
  return currentItem ?? lastItem;
}

String? persistableLocalMediaPath(String location) {
  if (!path.isAbsolute(location)) return null;
  final uri = Uri.tryParse(location);
  if (uri?.hasScheme ?? false) return null;
  return location;
}
