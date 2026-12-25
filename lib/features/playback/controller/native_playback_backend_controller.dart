import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';

class NativePlaybackBackendController extends GetxController {
  static NativePlaybackBackendController get to => Get.find();

  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');
  static const Duration _statePollInterval = Duration(milliseconds: 200);

  final isPlaying = false.obs;
  final completed = false.obs;
  final position = Rx<Duration?>(null);
  final duration = Rx<Duration?>(null);
  final textureId = RxnInt();
  final lastError = ''.obs;
  final transitionCount = 0.obs;
  final RxList<SubtitleTrack> availableSubtitleTracks = <SubtitleTrack>[].obs;
  final Rxn<SubtitleTrack> currentSubtitleTrack = Rxn<SubtitleTrack>();
  final subtitleDelaySeconds = 0.0.obs;

  PlaybackBackendKind? _backend;
  bool hasOpenedMedia = false;
  Future<int>? _initialization;
  Timer? _stateTimer;

  Future<int> _ensureInitialized() {
    if (!Platform.isLinux) {
      throw UnsupportedError(
        'The GStreamer and VLC playback backends are available on Linux only.',
      );
    }
    return _initialization ??= _initialize();
  }

  Future<int> _initialize() async {
    try {
      final id = await _channel.invokeMethod<int>('initialize');
      if (id == null || id < 0) {
        throw StateError('The native playback texture was not registered.');
      }
      textureId.value = id;
      _stateTimer ??= Timer.periodic(
        _statePollInterval,
        (_) => unawaited(_refreshState()),
      );
      return id;
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> setBackend(PlaybackBackendKind backend) async {
    try {
      if (backend == PlaybackBackendKind.mpv) {
        if (Platform.isLinux && _initialization != null) {
          await _channel.invokeMethod<void>(
            'setBackend',
            {'backend': backend.name},
          );
        }
        _backend = backend;
        hasOpenedMedia = false;
        return;
      }
      await _ensureInitialized();
      await _channel.invokeMethod<void>(
        'setBackend',
        {'backend': backend.name},
      );
      _backend = backend;
      hasOpenedMedia = false;
      lastError.value = '';
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<void> open(String location, {String? sourceDevice}) async {
    try {
      await _ensureInitialized();
      await _channel.invokeMethod<void>('open', {
        'location': location,
        if (sourceDevice != null) 'sourceDevice': sourceDevice,
      });
      hasOpenedMedia = true;
      completed.value = false;
      lastError.value = '';
      await _refreshState();
    } catch (error) {
      hasOpenedMedia = false;
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<bool> setNextMedia(String? location) async {
    if (_backend != PlaybackBackendKind.gstreamer || !hasOpenedMedia) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('setNextMedia', {
      'location': location ?? '',
    });
    return result ?? false;
  }

  Future<bool> skipChapter({required bool forward}) async {
    if (_backend == null || _backend == PlaybackBackendKind.mpv) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('skipChapter', {
      'direction': forward ? 'next' : 'previous',
    });
    return result ?? false;
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    final trackId =
        track.id == SubtitleTrack.no().id ? -1 : int.tryParse(track.id);
    if (trackId == null) {
      throw ArgumentError.value(track.id, 'track.id', 'Invalid subtitle ID.');
    }
    await _invokePlayerCommand(
      'setSubtitleTrack',
      {'trackId': trackId},
    );
  }

  Future<void> setSubtitleDelay(double seconds) async {
    if (!seconds.isFinite || seconds.abs() > 3600) {
      throw RangeError.range(seconds, -3600, 3600, 'seconds');
    }
    await _invokePlayerCommand(
      'setSubtitleDelay',
      {'delaySeconds': seconds},
    );
    subtitleDelaySeconds.value = seconds;
  }

  Future<void> setDvbChannelsFile(String filePath) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('DVB playback is supported on Linux only.');
    }
    await _channel.invokeMethod<void>(
      'setDvbChannelsFile',
      {'path': filePath},
    );
  }

  Future<void> play() async {
    await _invokePlayerCommand('play');
  }

  Future<void> pause() async {
    await _invokePlayerCommand('pause');
  }

  Future<void> stop() async {
    await _invokePlayerCommand('stop');
    hasOpenedMedia = false;
    isPlaying.value = false;
    completed.value = false;
    position.value = Duration.zero;
  }

  Future<void> seek(double seconds) async {
    await _invokePlayerCommand('seek', {'seconds': seconds});
  }

  Future<void> setVolume(double volume) async {
    if (_backend == PlaybackBackendKind.mpv) return;
    if (!hasOpenedMedia) return;
    await _invokePlayerCommand('setVolume', {'volume': volume});
  }

  Future<void> setRate(double rate) async {
    if (_backend == PlaybackBackendKind.mpv) return;
    if (!hasOpenedMedia) return;
    await _invokePlayerCommand('setRate', {'rate': rate});
  }

  Future<void> moveToTrash(String location) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
          'Moving files to Trash is supported on Linux only.');
    }
    try {
      await _channel.invokeMethod<void>('moveToTrash', {'location': location});
      lastError.value = '';
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<void> setVideoProperties({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
  }) async {
    if (_backend == PlaybackBackendKind.mpv || !hasOpenedMedia) return;
    await _invokePlayerCommand('setVideoProperties', {
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'hue': hue,
    });
  }

  Future<void> _invokePlayerCommand(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    if (_backend == PlaybackBackendKind.mpv) return;
    try {
      await _ensureInitialized();
      await _channel.invokeMethod<void>(method, arguments);
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<void> _refreshState() async {
    if (_backend == null || _backend == PlaybackBackendKind.mpv) return;
    try {
      final state = await _channel.invokeMapMethod<String, dynamic>('getState');
      if (state == null) {
        throw StateError('The native playback backend returned no state.');
      }
      isPlaying.value = state['isPlaying'] == true;
      completed.value = state['completed'] == true;
      position.value = _durationFromSeconds(state['position']);
      duration.value = _durationFromSeconds(state['duration']);
      final count = state['transitionCount'];
      if (count is int && count > transitionCount.value) {
        transitionCount.value = count;
      }
      final error = state['error'];
      if (error is String && error.isNotEmpty) {
        lastError.value = error;
      }
      _updateSubtitleTracks(state);
      final subtitleDelay = state['subtitleDelaySeconds'];
      if (subtitleDelay is num && subtitleDelay.isFinite) {
        subtitleDelaySeconds.value = subtitleDelay.toDouble();
      }
    } catch (error, stackTrace) {
      lastError.value = 'Could not read native playback state: $error';
      debugPrintStack(
        label: 'Native playback state polling failed',
        stackTrace: stackTrace,
      );
    }
  }

  void _updateSubtitleTracks(Map<String, dynamic> state) {
    final rawTracks = state['subtitleTracks'];
    if (rawTracks is! List) return;
    final tracks = <SubtitleTrack>[];
    for (final entry in rawTracks) {
      if (entry is! Map || entry['id'] is! num) continue;
      final id = (entry['id'] as num).toInt().toString();
      final title = entry['title'];
      tracks.add(SubtitleTrack(
        id,
        title is String && title.isNotEmpty ? title : null,
        null,
      ));
    }

    var tracksChanged = tracks.length != availableSubtitleTracks.length;
    for (var index = 0; !tracksChanged && index < tracks.length; index++) {
      final left = tracks[index];
      final right = availableSubtitleTracks[index];
      tracksChanged = left.id != right.id || left.title != right.title;
    }
    if (tracksChanged) availableSubtitleTracks.assignAll(tracks);

    final rawCurrentTrack = state['subtitleTrack'];
    final currentTrackId = rawCurrentTrack is num
        ? rawCurrentTrack.toInt().toString()
        : null;
    SubtitleTrack? currentTrack;
    if (currentTrackId == null || currentTrackId == '-1') {
      currentTrack = SubtitleTrack.no();
    } else {
      for (final track in tracks) {
        if (track.id == currentTrackId) {
          currentTrack = track;
          break;
        }
      }
    }
    if (currentSubtitleTrack.value?.id != currentTrack?.id) {
      currentSubtitleTrack.value = currentTrack;
    }
  }

  Duration? _durationFromSeconds(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) return null;
    return Duration(milliseconds: (value * 1000).round());
  }

  @override
  void onClose() {
    _stateTimer?.cancel();
    final initialized = _initialization;
    if (initialized != null) {
      unawaited(_disposePlayer(initialized));
    }
    super.onClose();
  }

  Future<void> _disposePlayer(Future<int> initialized) async {
    try {
      await initialized;
      await _channel.invokeMethod<void>('dispose');
    } catch (error, stackTrace) {
      lastError.value = 'Could not dispose native playback: $error';
      debugPrintStack(
        label: 'Native playback disposal failed',
        stackTrace: stackTrace,
      );
    }
  }
}
