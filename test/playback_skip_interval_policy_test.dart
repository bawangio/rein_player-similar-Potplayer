import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/playback_skip_interval_policy.dart';
import 'package:rein_player/features/settings/models/playback_skip_interval.dart';

void main() {
  const intervals = [
    PlaybackSkipInterval(startMilliseconds: 1000, endMilliseconds: 2500),
    PlaybackSkipInterval(startMilliseconds: 5000, endMilliseconds: 7000),
  ];

  test('returns the interval containing the playback position', () {
    expect(
      skipIntervalAtPosition(
        intervals: intervals,
        positionMilliseconds: 1200,
      ),
      intervals.first,
    );
  });

  test('uses start-inclusive and end-exclusive boundaries', () {
    expect(
      skipIntervalAtPosition(
        intervals: intervals,
        positionMilliseconds: 1000,
      ),
      intervals.first,
    );
    expect(
      skipIntervalAtPosition(
        intervals: intervals,
        positionMilliseconds: 2500,
      ),
      isNull,
    );
  });

  test('returns null in gaps and outside configured intervals', () {
    expect(
      skipIntervalAtPosition(
        intervals: intervals,
        positionMilliseconds: 4000,
      ),
      isNull,
    );
  });

  test('reverse skips only enabled intervals and lands before their start', () {
    const interval = PlaybackSkipInterval(
      startMilliseconds: 1000,
      endMilliseconds: 2500,
      skipBackward: true,
    );
    expect(
      reverseSkipTargetMilliseconds(
        interval: interval,
        targetMilliseconds: 1200,
      ),
      999,
    );
    expect(
      reverseSkipTargetMilliseconds(
        interval: intervals.first,
        targetMilliseconds: 1200,
      ),
      isNull,
    );
    expect(
      reverseSkipTargetMilliseconds(
        interval: interval,
        targetMilliseconds: 2500,
      ),
      isNull,
    );
  });
}
