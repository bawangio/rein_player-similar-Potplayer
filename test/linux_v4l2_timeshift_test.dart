import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/utils/helpers/linux_v4l2_timeshift.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('rein_player/native_playback');
  late Directory directory;
  late List<MethodCall> calls;
  var recorderError = '';

  setUp(() async {
    calls = [];
    recorderError = '';
    directory = await Directory.systemTemp.createTemp('rein-player-timeshift');
    final segment = File('${directory.path}/segment.ts');
    await segment.writeAsBytes([1]);
    await File('${directory.path}/playlist.m3u8')
        .writeAsString('#EXTM3U\nsegment.ts\n');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => 17,
        'startV4l2Timeshift' =>
          Uri.file('${directory.path}/playlist.m3u8').toString(),
        'getV4l2TimeshiftError' => recorderError,
        _ => true,
      };
    });
    Get.put(NativePlaybackBackendController());
  });

  tearDown(() async {
    await LinuxV4l2TimeshiftManager.stop();
    if (Get.isRegistered<NativePlaybackBackendController>()) {
      await Get.delete<NativePlaybackBackendController>();
    }
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await directory.delete(recursive: true);
  });

  test(
    'waits for a playable HLS segment and releases the recorder on stop',
    () async {
      final playlist = await LinuxV4l2TimeshiftManager.start(
        devicePath: '/dev/video2',
      );
      expect(playlist, Uri.file('${directory.path}/playlist.m3u8').toString());
      await LinuxV4l2TimeshiftManager.stop();
      expect(
        calls.map((call) => call.method),
        containsAll([
          'initialize',
          'startV4l2Timeshift',
          'getV4l2TimeshiftError',
          'stopV4l2Timeshift',
        ]),
      );
    },
    skip: !Platform.isLinux,
  );

  test(
    'reports recorder errors and stops the temporary capture',
    () async {
      recorderError = 'V4L2 source disconnected';
      await expectLater(
        LinuxV4l2TimeshiftManager.start(devicePath: '/dev/video2'),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains(recorderError),
          ),
        ),
      );
      expect(
        calls.map((call) => call.method),
        contains('stopV4l2Timeshift'),
      );
    },
    skip: !Platform.isLinux,
  );
}
