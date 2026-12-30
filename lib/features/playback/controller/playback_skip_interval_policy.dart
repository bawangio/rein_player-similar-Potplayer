import 'package:rein_player/features/settings/models/playback_skip_interval.dart';

PlaybackSkipInterval? skipIntervalAtPosition({
  required List<PlaybackSkipInterval> intervals,
  required int positionMilliseconds,
}) {
  for (final interval in intervals) {
    if (positionMilliseconds >= interval.startMilliseconds &&
        positionMilliseconds < interval.endMilliseconds) {
      return interval;
    }
  }
  return null;
}

int? reverseSkipTargetMilliseconds({
  required PlaybackSkipInterval interval,
  required int targetMilliseconds,
}) {
  if (!interval.skipBackward ||
      targetMilliseconds < interval.startMilliseconds ||
      targetMilliseconds >= interval.endMilliseconds) {
    return null;
  }
  return interval.startMilliseconds > 0 ? interval.startMilliseconds - 1 : 0;
}
