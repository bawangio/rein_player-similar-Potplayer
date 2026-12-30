import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/utils/helpers/subtitle_transcription_service.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class LiveSubtitleTranscriptionController extends GetxController {
  static LiveSubtitleTranscriptionController get to => Get.find();

  static const _lookAhead = Duration(seconds: 1);
  static const _maximumLag = Duration(seconds: 10);

  final _service = const SubtitleTranscriptionService();
  final isActive = false.obs;
  final currentCaption = ''.obs;
  final status = ''.obs;
  final completedSrt = ''.obs;

  final List<TranscribedSubtitleCue> _cues = [];
  StreamSubscription<Duration?>? _positionSubscription;
  StreamSubscription<VideoOrAudioItem?>? _mediaSubscription;
  Timer? _timer;
  Directory? _temporaryDirectory;
  Future<void>? _inFlight;
  String? _sourcePath;
  String _executable = '';
  String _modelPath = '';
  String _language = 'auto';
  int _audioStreamIndex = 0;
  int _nextChunkStartMilliseconds = 0;
  int? _lastPositionMilliseconds;
  int _session = 0;
  int _nextChunkNumber = 0;

  @override
  void onInit() {
    super.onInit();
    _positionSubscription =
        ControlsController.to.videoPosition.listen(_updateCaption);
    _mediaSubscription =
        VideoAndControlController.to.currentVideo.listen(_onMediaChanged);
  }

  Future<void> start({
    required String executable,
    required String modelPath,
    required String language,
    required int audioStreamIndex,
  }) async {
    if (isActive.value) {
      throw StateError('Real-time transcription is already running.');
    }
    if (!Platform.isLinux) {
      throw UnsupportedError(
        'Real-time local transcription is supported on Linux only.',
      );
    }
    if (!VideoAndControlController.to.isVideoPlaying.value) {
      throw StateError('Start media playback before real-time transcription.');
    }
    if (executable.trim().isEmpty) {
      throw const FormatException('Configure the whisper.cpp executable.');
    }
    if (modelPath.trim().isEmpty || !await File(modelPath).exists()) {
      throw const FormatException('Choose an existing whisper.cpp model file.');
    }
    if (audioStreamIndex < 0 ||
        audioStreamIndex >
            SubtitleTranscriptionService.maximumAudioStreamIndex) {
      throw RangeError.range(
        audioStreamIndex,
        0,
        SubtitleTranscriptionService.maximumAudioStreamIndex,
        'audioStreamIndex',
      );
    }
    if (RegExp(r'\.en(?:\.|$)', caseSensitive: false)
            .hasMatch(path.basename(modelPath)) &&
        language != 'auto' &&
        language != 'en') {
      throw const FormatException(
        'English-only Whisper models require English or Auto language.',
      );
    }

    final video = VideoAndControlController.to.currentVideo.value;
    if (video == null) {
      throw StateError('There is no current media to transcribe.');
    }
    final mediaPath = _resolveLocalMediaPath(video);
    if (!await File(mediaPath).exists()) {
      throw StateError('The current local media file is unavailable.');
    }
    final audioStreams = await _service.listAudioStreams(mediaPath: mediaPath);
    if (audioStreams.isEmpty || audioStreamIndex >= audioStreams.length) {
      throw const FormatException(
        'The selected audio stream is unavailable in the current media.',
      );
    }
    final position = ControlsController.to.videoPosition.value;
    if (position == null) {
      throw StateError('Wait for the playback position to become available.');
    }
    final duration = ControlsController.to.videoDuration.value;
    if (duration == null || duration <= Duration.zero) {
      throw StateError('The current media duration is unavailable.');
    }

    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'rein-player-live-transcription-',
    );
    final latestVideo = VideoAndControlController.to.currentVideo.value;
    if (latestVideo == null) {
      await temporaryDirectory.delete(recursive: true);
      throw StateError('Playback changed before transcription could start.');
    }
    String latestPath;
    try {
      latestPath = _resolveLocalMediaPath(latestVideo);
    } on Object {
      await temporaryDirectory.delete(recursive: true);
      rethrow;
    }
    if (latestPath != mediaPath) {
      await temporaryDirectory.delete(recursive: true);
      throw StateError('Playback changed before transcription could start.');
    }

    _session++;
    _sourcePath = mediaPath;
    _executable = executable.trim();
    _modelPath = modelPath.trim();
    _language = language;
    _audioStreamIndex = audioStreamIndex;
    _nextChunkStartMilliseconds = position.inMilliseconds;
    _lastPositionMilliseconds = position.inMilliseconds;
    _cues.clear();
    _nextChunkNumber = 0;
    currentCaption.value = '';
    completedSrt.value = '';
    status.value = LocaleKeys.subtitleTranscriptionRealtimeRunning.tr;
    _temporaryDirectory = temporaryDirectory;
    isActive.value = true;
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_transcribeNextChunk(_session)),
    );
    unawaited(_transcribeNextChunk(_session));
  }

  Future<String> stop() async {
    isActive.value = false;
    _timer?.cancel();
    _timer = null;
    final inFlight = _inFlight;
    if (inFlight != null) await inFlight;
    completedSrt.value = SubtitleTranscriptionService.serializeSrtCues(_cues);
    currentCaption.value = '';
    status.value = '';
    await _cleanupTemporaryDirectory();
    return completedSrt.value;
  }

  Future<void> _transcribeNextChunk(int session) async {
    if (!isActive.value || session != _session || _inFlight != null) return;

    try {
      final video = VideoAndControlController.to.currentVideo.value;
      if (video == null || _resolveLocalMediaPath(video) != _sourcePath) {
        throw StateError('Playback changed; real-time transcription stopped.');
      }
      if (!VideoAndControlController.to.isVideoPlaying.value) return;

      final position = ControlsController.to.videoPosition.value;
      final duration = ControlsController.to.videoDuration.value;
      if (position == null || duration == null) return;
      final positionMilliseconds = position.inMilliseconds;
      final durationMilliseconds = duration.inMilliseconds;
      final lastPositionMilliseconds = _lastPositionMilliseconds;
      if (lastPositionMilliseconds != null &&
          (positionMilliseconds < lastPositionMilliseconds - 1500 ||
              positionMilliseconds > lastPositionMilliseconds + 2500)) {
        _nextChunkStartMilliseconds = positionMilliseconds;
      }
      _lastPositionMilliseconds = positionMilliseconds;

      if (_nextChunkStartMilliseconds >= durationMilliseconds) {
        await _finish();
        return;
      }
      if (positionMilliseconds + _lookAhead.inMilliseconds <
          _nextChunkStartMilliseconds) {
        return;
      }
      if (positionMilliseconds - _nextChunkStartMilliseconds >
          _maximumLag.inMilliseconds) {
        _nextChunkStartMilliseconds =
            math.max(0, positionMilliseconds - _lookAhead.inMilliseconds);
        status.value = LocaleKeys.subtitleTranscriptionRealtimeLagging.tr;
      }

      final startMilliseconds = _nextChunkStartMilliseconds;
      final endMilliseconds = math.min(
        startMilliseconds +
            SubtitleTranscriptionService
                .defaultLiveChunkDuration.inMilliseconds,
        durationMilliseconds,
      );
      if (endMilliseconds <= startMilliseconds) {
        await _finish();
        return;
      }

      final operation = _transcribeChunk(
        session: session,
        startMilliseconds: startMilliseconds,
        endMilliseconds: endMilliseconds,
      );
      _inFlight = operation;
      await operation;
      if (!isActive.value || session != _session) return;
      if (endMilliseconds >= durationMilliseconds) {
        await _finish();
        return;
      }
      _nextChunkStartMilliseconds = endMilliseconds -
          SubtitleTranscriptionService.liveChunkOverlap.inMilliseconds;
      status.value = LocaleKeys.subtitleTranscriptionRealtimeRunning.tr;
    } catch (error) {
      if (session == _session) await _fail(error);
    } finally {
      _inFlight = null;
      if (!isActive.value) await _cleanupTemporaryDirectory();
    }
  }

  Future<void> _transcribeChunk({
    required int session,
    required int startMilliseconds,
    required int endMilliseconds,
  }) async {
    final directory = _temporaryDirectory;
    final sourcePath = _sourcePath;
    if (directory == null || sourcePath == null) {
      throw StateError('The real-time transcription session is not ready.');
    }
    final chunkNumber = _nextChunkNumber++;
    final audioPath = path.join(directory.path, 'chunk-$chunkNumber.wav');
    final outputBase = path.join(directory.path, 'result-$chunkNumber');
    final audioDuration = Duration(
      milliseconds: endMilliseconds - startMilliseconds,
    );
    await _service.extractAudioSegment(
      mediaPath: sourcePath,
      outputPath: audioPath,
      start: Duration(milliseconds: startMilliseconds),
      duration: audioDuration,
      audioStreamIndex: _audioStreamIndex,
    );
    final srt = await _service.runWhisperCpp(
      executable: _executable,
      modelPath: _modelPath,
      audioPath: audioPath,
      outputBase: outputBase,
      language: _language,
    );
    if (session != _session) return;
    final cues = SubtitleTranscriptionService.parseSrtCues(
      srt,
      offset: Duration(milliseconds: startMilliseconds),
    );
    _mergeCues(cues);
    completedSrt.value = SubtitleTranscriptionService.serializeSrtCues(_cues);
    _updateCaption(ControlsController.to.videoPosition.value);
  }

  void _mergeCues(Iterable<TranscribedSubtitleCue> additions) {
    for (final cue in additions) {
      final normalizedText = cue.text.toLowerCase().replaceAll(
            RegExp(r'\s+'),
            ' ',
          );
      final duplicate = _cues.any((existing) {
        final existingText = existing.text.toLowerCase().replaceAll(
              RegExp(r'\s+'),
              ' ',
            );
        return existingText == normalizedText &&
            (existing.startMilliseconds - cue.startMilliseconds).abs() < 1500;
      });
      if (!duplicate) _cues.add(cue);
    }
    _cues.sort(
      (left, right) =>
          left.startMilliseconds.compareTo(right.startMilliseconds),
    );
  }

  void _updateCaption(Duration? position) {
    if (position == null) return;
    final time = position.inMilliseconds;
    final text = _cues
        .where(
          (cue) => cue.startMilliseconds <= time && time < cue.endMilliseconds,
        )
        .map((cue) => cue.text)
        .join('\n');
    if (currentCaption.value != text) currentCaption.value = text;
  }

  void _onMediaChanged(VideoOrAudioItem? video) {
    if (_sourcePath == null) return;
    String? newPath;
    try {
      if (video != null) newPath = _resolveLocalMediaPath(video);
    } on Object {
      newPath = null;
    }
    if (newPath == _sourcePath) return;
    if (isActive.value) {
      _session++;
      unawaited(
        _fail(
          StateError('Playback changed; real-time transcription stopped.'),
        ),
      );
    }
    _cues.clear();
    _sourcePath = null;
    completedSrt.value = '';
    currentCaption.value = '';
  }

  String _resolveLocalMediaPath(VideoOrAudioItem video) {
    if (video.sourceDevice != null) {
      throw UnsupportedError(
        'Real-time transcription requires a local media file.',
      );
    }
    final location = video.playbackLocation ?? video.location;
    final uri = Uri.tryParse(location);
    if (uri != null && uri.scheme == 'file') return uri.toFilePath();
    if (uri != null && uri.hasScheme) {
      throw UnsupportedError(
        'Real-time transcription currently supports local media files only.',
      );
    }
    return path.normalize(path.absolute(location));
  }

  Future<void> _finish() async {
    isActive.value = false;
    _timer?.cancel();
    _timer = null;
    completedSrt.value = SubtitleTranscriptionService.serializeSrtCues(_cues);
    status.value = LocaleKeys.subtitleTranscriptionRealtimeComplete.tr;
    await _cleanupTemporaryDirectory();
  }

  Future<void> _fail(Object error) async {
    isActive.value = false;
    _timer?.cancel();
    _timer = null;
    status.value = error.toString();
    completedSrt.value = SubtitleTranscriptionService.serializeSrtCues(_cues);
    RpSnackbar.error(
      message: LocaleKeys.subtitleTranscriptionFailed.trParams({
        'error': error.toString(),
      }),
    );
    if (_inFlight == null) await _cleanupTemporaryDirectory();
  }

  Future<void> _cleanupTemporaryDirectory() async {
    final directory = _temporaryDirectory;
    _temporaryDirectory = null;
    if (directory == null) return;
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  @override
  void onClose() {
    isActive.value = false;
    _session++;
    _timer?.cancel();
    final positionSubscription = _positionSubscription;
    if (positionSubscription != null) {
      unawaited(positionSubscription.cancel());
    }
    final mediaSubscription = _mediaSubscription;
    if (mediaSubscription != null) unawaited(mediaSubscription.cancel());
    if (_inFlight == null) unawaited(_cleanupTemporaryDirectory());
    super.onClose();
  }
}
