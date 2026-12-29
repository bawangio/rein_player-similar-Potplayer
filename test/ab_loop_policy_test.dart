import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/ab_loop_policy.dart';
import 'package:rein_player/features/playback/models/ab_loop_segment.dart';

void main() {
  final segment = ABLoopSegment(
    sequenceIndex: 0,
    startTimeMs: 1000,
    durationMs: 1000,
    loopCount: 1,
  );

  test('moves both points while preserving duration', () {
    final moved = adjustABLoopSegmentPoints(
      segment: segment,
      startDeltaMs: 100,
      endDeltaMs: 100,
    );

    expect(moved?.startTimeMs, 1100);
    expect(moved?.endTimeMs, 2100);
    expect(moved?.durationMs, segment.durationMs);
  });

  test('rejects point moves that create an invalid interval', () {
    expect(
      adjustABLoopSegmentPoints(
        segment: segment,
        startDeltaMs: 1000,
        endDeltaMs: 0,
      ),
      isNull,
    );
  });

  test('clamps both points to a known media duration', () {
    final moved = adjustABLoopSegmentPoints(
      segment: segment,
      startDeltaMs: 100,
      endDeltaMs: 9000,
      mediaDurationMs: 2500,
    );

    expect(moved?.startTimeMs, 1100);
    expect(moved?.endTimeMs, 2500);
  });
}
