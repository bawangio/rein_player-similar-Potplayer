import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';

class AudioOutputChoice {
  const AudioOutputChoice({
    required this.id,
    required this.name,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final bool isAvailable;
}

class AudioOutputController extends GetxController {
  static AudioOutputController get to => Get.find();

  final devices = <AudioOutputChoice>[].obs;
  final selectedDeviceId = ''.obs;
  final isLoading = false.obs;
  final error = ''.obs;

  PlaybackBackendKind get _backend =>
      SettingsController.to.settings.playbackBackend;

  Future<void> refreshDevices() async {
    isLoading.value = true;
    error.value = '';
    final backend = _backend;
    final savedDeviceId = _savedDeviceId(backend);
    selectedDeviceId.value =
        backend == PlaybackBackendKind.mpv && savedDeviceId.isEmpty
            ? 'auto'
            : savedDeviceId;

    try {
      final availableDevices = switch (backend) {
        PlaybackBackendKind.mpv => VideoAndControlController
            .to.videoPlayerController.player.state.audioDevices
            .map(
              (device) => AudioOutputChoice(
                id: device.name,
                name: device.description.isEmpty
                    ? device.name
                    : device.description,
              ),
            )
            .toList(),
        PlaybackBackendKind.gstreamer ||
        PlaybackBackendKind.vlc =>
          (await NativePlaybackBackendController.to
                  .listAudioOutputDevices(backend))
              .map(
                (device) => AudioOutputChoice(id: device.id, name: device.name),
              )
              .toList(),
      };

      final defaultId = backend == PlaybackBackendKind.mpv ? 'auto' : '';
      devices.assignAll([
        AudioOutputChoice(
          id: defaultId,
          name: '',
        ),
        ...availableDevices.where((device) => device.id != defaultId),
      ]);
      if (!devices.any((device) => device.id == selectedDeviceId.value)) {
        devices.add(
          AudioOutputChoice(
            id: selectedDeviceId.value,
            name: selectedDeviceId.value,
            isAvailable: false,
          ),
        );
      }
    } on PlatformException catch (exception) {
      error.value = exception.message ?? exception.code;
      _setDefaultDevice(backend);
    } on StateError catch (exception) {
      error.value = exception.message;
      _setDefaultDevice(backend);
    } on FormatException catch (exception) {
      error.value = exception.message;
      _setDefaultDevice(backend);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectDevice(String deviceId) async {
    final backend = _backend;
    AudioOutputChoice? selectedDevice;
    for (final device in devices) {
      if (device.id == deviceId) {
        selectedDevice = device;
        break;
      }
    }
    if (selectedDevice == null || !selectedDevice.isAvailable) {
      throw ArgumentError.value(
          deviceId, 'deviceId', 'Select a listed device.');
    }

    if (backend == PlaybackBackendKind.mpv) {
      final player = VideoAndControlController.to.videoPlayerController.player;
      AudioDevice? device;
      for (final available in player.state.audioDevices) {
        if (available.name == deviceId) {
          device = available;
          break;
        }
      }
      if (device == null && deviceId != 'auto') {
        throw StateError(
            'The selected mpv audio output is no longer available.');
      }
      await player.setAudioDevice(device ?? AudioDevice.auto());
    } else {
      await NativePlaybackBackendController.to.setAudioOutputDevice(
        backend: backend,
        deviceId: deviceId,
      );
    }

    await SettingsController.to.updateAudioOutputDevice(backend, deviceId);
    selectedDeviceId.value = deviceId;
  }

  String _savedDeviceId(PlaybackBackendKind backend) {
    final settings = SettingsController.to.settings;
    return switch (backend) {
      PlaybackBackendKind.mpv => settings.mpvAudioOutputDevice,
      PlaybackBackendKind.gstreamer => settings.gstreamerAudioOutputDevice,
      PlaybackBackendKind.vlc => settings.vlcAudioOutputDevice,
    };
  }

  void _setDefaultDevice(PlaybackBackendKind backend) {
    final defaultId = backend == PlaybackBackendKind.mpv ? 'auto' : '';
    devices.assignAll([
      AudioOutputChoice(
        id: defaultId,
        name: '',
      ),
      if (selectedDeviceId.value != defaultId)
        AudioOutputChoice(
          id: selectedDeviceId.value,
          name: selectedDeviceId.value,
          isAvailable: false,
        ),
    ]);
  }
}
