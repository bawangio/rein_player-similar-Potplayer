import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_policy.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackSectionRepeatController extends GetxController {
  static PlaybackSectionRepeatController get to => Get.find();

  final RxBool isRepeating = false.obs;
  final RxString repeatLabel = ''.obs;
  List<SubtitleCue> _subtitleCues = const [];
  String? _subtitleMediaLocation;
  Duration? _repeatStart;
  Duration? _repeatEnd;
  String? _repeatMediaLocation;
  bool _isSeeking = false;
  bool _awaitingLoopReset = false;
  Worker? _positionWorker;
  Worker? _mediaWorker;

  @override
  void onInit() {
    super.onInit();
    _positionWorker = ever<Duration?>(
      ControlsController.to.videoPosition,
      _onPositionChanged,
    );
    _mediaWorker = ever(
      VideoAndControlController.to.currentVideo,
      (media) {
        final location = media?.location;
        if (_repeatMediaLocation != null && location != _repeatMediaLocation) {
          stopRepeat();
        }
        if (_subtitleMediaLocation != null &&
            location != _subtitleMediaLocation) {
          _subtitleCues = const [];
          _subtitleMediaLocation = null;
        }
      },
    );
  }

  void setSubtitleCues(List<SubtitleCue> cues, {required String source}) {
    final mediaLocation =
        VideoAndControlController.to.currentVideo.value?.location;
    if (mediaLocation == null) {
      RpSnackbar.warning(message: LocaleKeys.noVideoPlaying.tr);
      return;
    }
    final sortedCues = cues
        .where(
          (cue) =>
              cue.startMilliseconds >= 0 &&
              cue.endMilliseconds > cue.startMilliseconds,
        )
        .toList()
      ..sort((a, b) => a.startMilliseconds.compareTo(b.startMilliseconds));
    _subtitleCues = List.unmodifiable(sortedCues);
    _subtitleMediaLocation = mediaLocation;
    if (_subtitleCues.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.subtitleRepeatNoCues.tr);
      return;
    }
    RpSnackbar.info(
      message: LocaleKeys.subtitleRepeatLoaded.trParams({
        'count': _subtitleCues.length.toString(),
        'source': path.basename(source),
      }),
    );
  }

  Future<void> loadSubtitleFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      );
      final selectedFile =
          result == null || result.files.isEmpty ? null : result.files.first;
      final path = selectedFile?.path;
      if (path == null) return;
      final contents = await File(path).readAsString();
      final format = SubtitleDocumentFormatFromPath.fromPath(path);
      final document = SubtitleDocument.parse(contents, format: format);
      setSubtitleCues(document.cues, source: path);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleRepeatLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> repeatSubtitleSection(
    SectionRepeatNavigation navigation,
  ) async {
    if (_subtitleCues.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.subtitleRepeatLoadFirst.tr);
      return;
    }
    final position = ControlsController.to.videoPosition.value;
    if (position == null) {
      RpSnackbar.warning(message: LocaleKeys.keyframePositionUnavailable.tr);
      return;
    }
    final index = subtitleCueIndexForRepeat(
      cues: _subtitleCues,
      positionMilliseconds: position.inMilliseconds,
      navigation: navigation,
    );
    if (index == null) {
      RpSnackbar.info(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    final cue = _subtitleCues[index];
    await _startRepeat(
      Duration(milliseconds: cue.startMilliseconds),
      Duration(milliseconds: cue.endMilliseconds),
      LocaleKeys.subtitleRepeatSectionLabel.trParams({
        'index': (index + 1).toString(),
      }),
    );
  }

  Future<void> repeatMarkedSection(
    SectionRepeatNavigation navigation,
  ) async {
    final sections = ABLoopController.to.segments.toList()
      ..sort((a, b) => a.startTimeMs.compareTo(b.startTimeMs));
    if (sections.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.markedSectionRepeatNone.tr);
      return;
    }
    final position = ControlsController.to.videoPosition.value;
    if (position == null) {
      RpSnackbar.warning(message: LocaleKeys.keyframePositionUnavailable.tr);
      return;
    }
    final index = markedSectionIndexForRepeat(
      sections: sections,
      positionMilliseconds: position.inMilliseconds,
      navigation: navigation,
    );
    if (index == null) {
      RpSnackbar.info(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    final section = sections[index];
    await _startRepeat(
      section.startTime,
      section.endTime,
      section.title?.isNotEmpty == true
          ? section.title!
          : LocaleKeys.markedSectionRepeatLabel.trParams({
              'index': (index + 1).toString(),
            }),
    );
  }

  Future<void> _startRepeat(
    Duration start,
    Duration end,
    String label,
  ) async {
    if (end <= start) {
      RpSnackbar.warning(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    if (ABLoopController.to.isABLoopActive.value) {
      ABLoopController.to.stopABLoopPlayback();
    }
    _repeatStart = start;
    _repeatEnd = end;
    _repeatMediaLocation =
        VideoAndControlController.to.currentVideo.value?.location;
    repeatLabel.value = label;
    isRepeating.value = true;
    _awaitingLoopReset = false;
    RpSnackbar.info(message: label);
    try {
      await ControlsController.to.seekTo(start);
    } catch (error) {
      stopRepeat();
      RpSnackbar.error(
        message: LocaleKeys.playbackSectionRepeatFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  void stopRepeat() {
    isRepeating.value = false;
    repeatLabel.value = '';
    _repeatStart = null;
    _repeatEnd = null;
    _repeatMediaLocation = null;
    _isSeeking = false;
    _awaitingLoopReset = false;
  }

  void _onPositionChanged(Duration? position) {
    final end = _repeatEnd;
    if (!isRepeating.value || position == null || end == null) {
      return;
    }
    if (_awaitingLoopReset) {
      if (position < end) _awaitingLoopReset = false;
      return;
    }
    if (_isSeeking || position < end) return;
    final start = _repeatStart;
    if (start == null) return;
    _isSeeking = true;
    _awaitingLoopReset = true;
    unawaited(_seekToRepeatStart(start));
  }

  Future<void> _seekToRepeatStart(Duration start) async {
    try {
      await ControlsController.to.seekTo(start);
    } catch (error) {
      stopRepeat();
      RpSnackbar.error(
        message: LocaleKeys.playbackSectionRepeatFailed.trParams({
          'error': error.toString(),
        }),
      );
    } finally {
      _isSeeking = false;
      final end = _repeatEnd;
      final position = ControlsController.to.videoPosition.value;
      if (end != null && position != null && position < end) {
        _awaitingLoopReset = false;
      }
    }
  }

  @override
  void onClose() {
    _positionWorker?.dispose();
    _mediaWorker?.dispose();
    super.onClose();
  }
}
