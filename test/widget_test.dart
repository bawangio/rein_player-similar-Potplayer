import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/app.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory testDirectory;

  setUpAll(() async {
    testDirectory = await Directory.systemTemp.createTemp(
      'rein-player-widget-test-',
    );
    const pathProviderChannel = MethodChannel(
      'plugins.flutter.io/path_provider',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      pathProviderChannel,
      (call) async => testDirectory.path,
    );
    MediaKit.ensureInitialized();
    await GetStorage.init();
    await VideoPlayer.getInstance.ensureInitialized();
  });

  tearDownAll(() async {
    Get.reset();
    await testDirectory.delete(recursive: true);
  });

  testWidgets('application starts after initializing its playback services',
      (tester) async {
    Get.put(SettingsController());
    await tester.pumpWidget(RpApp());
    await tester.pump();

    expect(find.byType(GetMaterialApp), findsOneWidget);
  });
}
