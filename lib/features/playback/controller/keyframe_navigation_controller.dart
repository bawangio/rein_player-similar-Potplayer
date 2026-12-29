import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/keyframe_index.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class KeyframeNavigationController extends GetxController {
  static KeyframeNavigationController get to => Get.find();

  final KeyframeIndexLoader _loader = const KeyframeIndexLoader();
  String? _indexedLocation;
  List<Duration> _keyframes = const [];
  Future<List<Duration>>? _loading;
  String? _loadingLocation;

  Future<List<Duration>> loadCurrentKeyframes() async {
    final location = VideoAndControlController.to.currentVideo.value?.location;
    if (location == null) {
      throw StateError('No media is currently open.');
    }
    if (_indexedLocation == location) return _keyframes;
    if (_loading != null && _loadingLocation == location) return _loading!;

    final load = _loader.load(location);
    _loading = load;
    _loadingLocation = location;
    try {
      final keyframes = await load;
      if (VideoAndControlController.to.currentVideo.value?.location !=
          location) {
        throw StateError('The current media changed during keyframe indexing.');
      }
      _indexedLocation = location;
      _keyframes = List.unmodifiable(keyframes);
      return _keyframes;
    } finally {
      if (identical(_loading, load)) {
        _loading = null;
        _loadingLocation = null;
      }
    }
  }

  Future<void> jumpToAdjacentKeyframe({required bool forward}) async {
    try {
      final keyframes = await loadCurrentKeyframes();
      final position = ControlsController.to.videoPosition.value;
      if (position == null) {
        RpSnackbar.warning(message: LocaleKeys.keyframePositionUnavailable.tr);
        return;
      }
      final index = adjacentKeyframeIndex(
        keyframes: keyframes,
        position: position,
        forward: forward,
      );
      if (index == null) {
        RpSnackbar.info(message: LocaleKeys.keyframeBoundaryReached.tr);
        return;
      }
      await ControlsController.to.seekTo(keyframes[index]);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.keyframeIndexFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }
}
