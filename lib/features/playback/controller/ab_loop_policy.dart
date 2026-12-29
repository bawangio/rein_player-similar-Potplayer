import 'package:rein_player/features/playback/models/ab_loop_segment.dart';

ABLoopSegment? adjustABLoopSegmentPoints({
  required ABLoopSegment segment,
  required int startDeltaMs,
  required int endDeltaMs,
  int? mediaDurationMs,
}) {
  final start =
      (segment.startTimeMs + startDeltaMs).clamp(0, 0x7fffffff).toInt();
  var end = (segment.endTimeMs + endDeltaMs).clamp(0, 0x7fffffff).toInt();
  if (mediaDurationMs != null) {
    end = end.clamp(0, mediaDurationMs);
  }
  if (end - start < 100) return null;

  return segment.copyWith(
    startTimeMs: start,
    durationMs: end - start,
  );
}
