import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/section_repeat_preferences.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  test('section repeat settings default to unlimited with no adjustments', () {
    final settings = Settings.fromJson({});

    expect(settings.subtitleSectionRepeatPreferences.toJson(), {
      'loopCount': 0,
      'repeatDelayMs': 0,
      'startShiftMs': 0,
      'endShiftMs': 0,
      'delayAtEnd': false,
      'repeatNextSection': false,
    });
    expect(
      settings.markedSectionRepeatPreferences.toJson(),
      settings.subtitleSectionRepeatPreferences.toJson(),
    );
  });

  test('subtitle and marked section repeat settings persist independently', () {
    final settings = Settings(
      subtitleSectionRepeatPreferences: const SectionRepeatPreferences(
        loopCount: 3,
        repeatDelayMs: 750,
        startShiftMs: -120,
        endShiftMs: 240,
        delayAtEnd: true,
        repeatNextSection: true,
      ),
      markedSectionRepeatPreferences: const SectionRepeatPreferences(
        loopCount: 5,
        repeatDelayMs: 1000,
      ),
    );

    final restored = Settings.fromJson(settings.toJson());
    expect(
      restored.subtitleSectionRepeatPreferences.toJson(),
      const SectionRepeatPreferences(
        loopCount: 3,
        repeatDelayMs: 750,
        startShiftMs: -120,
        endShiftMs: 240,
        delayAtEnd: true,
        repeatNextSection: true,
      ).toJson(),
    );
    expect(
      restored.markedSectionRepeatPreferences.toJson(),
      const SectionRepeatPreferences(loopCount: 5, repeatDelayMs: 1000)
          .toJson(),
    );
  });

  test('malformed and out-of-range values are made safe', () {
    final restored = Settings.fromJson({
      RpKeysConstants.subtitleSectionRepeatPreferencesKey: {
        'loopCount': -5,
        'repeatDelayMs': 999999,
        'startShiftMs': -999999,
        'endShiftMs': 'invalid',
        'delayAtEnd': 'yes',
        'repeatNextSection': true,
      },
    });

    expect(
      restored.subtitleSectionRepeatPreferences.toJson(),
      const SectionRepeatPreferences(
        loopCount: 0,
        repeatDelayMs: SectionRepeatPreferences.maxRepeatDelayMs,
        startShiftMs: SectionRepeatPreferences.minShiftMs,
        repeatNextSection: true,
      ).toJson(),
    );
  });
}
