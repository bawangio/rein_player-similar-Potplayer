import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

class LinuxV4l2TimeshiftManager {
  LinuxV4l2TimeshiftManager._();

  static const startupTimeout = Duration(seconds: 45);
  static const pollInterval = Duration(milliseconds: 200);

  static String? _playlistUri;

  static Future<String> start({
    required String devicePath,
    String? audioCaptureDevice,
  }) async {
    if (!RegExp(r'^/dev/video\d+$').hasMatch(devicePath)) {
      throw ArgumentError.value(devicePath, 'devicePath', 'Invalid V4L2 path.');
    }
    await stop();
    final controller = NativePlaybackBackendController.to;
    final playlistUri = await controller.startV4l2Timeshift(
      devicePath: devicePath,
      audioCaptureDevice: audioCaptureDevice,
    );
    _playlistUri = playlistUri;
    try {
      await _waitUntilReady(playlistUri, controller);
      return playlistUri;
    } catch (_) {
      await stop();
      rethrow;
    }
  }

  static Future<void> stop() async {
    if (_playlistUri == null) return;
    await NativePlaybackBackendController.to.stopV4l2Timeshift();
    _playlistUri = null;
  }

  static Future<void> _waitUntilReady(
    String playlistUri,
    NativePlaybackBackendController controller,
  ) async {
    final uri = Uri.parse(playlistUri);
    final playlist = File.fromUri(uri);
    final deadline = DateTime.now().add(startupTimeout);
    while (DateTime.now().isBefore(deadline)) {
      final error = await controller.getV4l2TimeshiftError();
      if (error.isNotEmpty) {
        throw StateError('V4L2 timeshift failed: $error');
      }
      if (await _containsReadableSegment(playlist, uri)) return;
      await Future<void>.delayed(pollInterval);
    }
    throw TimeoutException(
      'V4L2 timeshift did not create its first playable segment.',
    );
  }

  static Future<bool> _containsReadableSegment(
    File playlist,
    Uri playlistUri,
  ) async {
    if (!await playlist.exists()) return false;
    final contents = await playlist.readAsString();
    for (final line in const LineSplitter().convert(contents)) {
      final segment = line.trim();
      if (segment.isEmpty || segment.startsWith('#')) continue;
      final segmentUri = Uri.tryParse(segment);
      if (segmentUri == null) continue;
      final resolved = segmentUri.hasScheme
          ? segmentUri
          : playlistUri.resolveUri(segmentUri);
      if (resolved.scheme != 'file') continue;
      final file = File.fromUri(resolved);
      if (await file.exists() && await file.length() > 0) return true;
    }
    return false;
  }
}
