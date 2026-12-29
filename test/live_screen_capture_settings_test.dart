import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  test('live capture settings default safely and round-trip through storage',
      () {
    final defaults = Settings();
    expect(
      defaults.liveScreenCaptureFrameRate,
      Settings.defaultLiveScreenCaptureFrameRate,
    );
    expect(defaults.liveScreenCaptureSmoothingEnabled, isFalse);
    expect(defaults.liveScreenCaptureIncludeCursor, isTrue);
    expect(defaults.liveScreenCaptureSplitEnabled, isFalse);
    expect(
      Settings.fromJson({}).liveScreenCaptureIncludeCursor,
      isTrue,
    );

    final saved = Settings.fromJson({
      ...defaults.toJson(),
      RpKeysConstants.liveScreenCaptureFrameRateKey: 60,
      RpKeysConstants.liveScreenCaptureSmoothingEnabledKey: true,
      RpKeysConstants.liveScreenCaptureIncludeCursorKey: false,
      RpKeysConstants.liveScreenCaptureSplitEnabledKey: true,
    });
    final restored = Settings.fromJson(saved.toJson());

    expect(restored.liveScreenCaptureFrameRate, 60);
    expect(restored.liveScreenCaptureSmoothingEnabled, isTrue);
    expect(restored.liveScreenCaptureIncludeCursor, isFalse);
    expect(restored.liveScreenCaptureSplitEnabled, isTrue);
  });

  test('restored live capture frame rate remains within supported bounds', () {
    final defaults = Settings();

    final restored = Settings.fromJson({
      ...defaults.toJson(),
      RpKeysConstants.liveScreenCaptureFrameRateKey: 120,
    });

    expect(
      restored.liveScreenCaptureFrameRate,
      Settings.defaultLiveScreenCaptureFrameRate,
    );
  });
}
