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
}
