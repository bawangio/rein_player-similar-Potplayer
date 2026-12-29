import 'package:rein_player/features/playback/models/ab_loop_segment.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';

enum SectionRepeatNavigation { current, previous, next }

bool shouldRepeatSection({
  required int loopCount,
  required int completedPlays,
}) =>
    loopCount == 0 || completedPlays < loopCount;

int? nextSectionRepeatIndex({
  required bool repeatNextSection,
  required int currentIndex,
  required int sectionCount,
}) {
  if (!repeatNextSection || currentIndex + 1 >= sectionCount) return null;
  return currentIndex + 1;
}

({Duration start, Duration end})? adjustedSectionRepeatRange({
  required int startMilliseconds,
  required int endMilliseconds,
  required int startShiftMilliseconds,
  required int endShiftMilliseconds,
  int? durationMilliseconds,
}) {
  final maximum = durationMilliseconds != null && durationMilliseconds > 0
      ? durationMilliseconds
      : 0x7fffffffffffffff;
  final start =
      (startMilliseconds + startShiftMilliseconds).clamp(0, maximum).toInt();
  final end =
      (endMilliseconds + endShiftMilliseconds).clamp(0, maximum).toInt();
  if (end <= start) return null;
  return (
    start: Duration(milliseconds: start),
    end: Duration(milliseconds: end),
  );
}

int? subtitleCueIndexForRepeat({
  required List<SubtitleCue> cues,
  required int positionMilliseconds,
  required SectionRepeatNavigation navigation,
}) {
  final currentIndex = cues.indexWhere(
    (cue) =>
        positionMilliseconds >= cue.startMilliseconds &&
        positionMilliseconds < cue.endMilliseconds,
  );
  if (navigation == SectionRepeatNavigation.current) {
    return currentIndex < 0 ? null : currentIndex;
  }

  if (navigation == SectionRepeatNavigation.previous) {
    final beforeCurrent = currentIndex >= 0 ? currentIndex : cues.length;
    for (var index = beforeCurrent - 1; index >= 0; index--) {
      if (cues[index].endMilliseconds <= positionMilliseconds) return index;
    }
    return null;
  }

  final afterCurrent = currentIndex >= 0 ? currentIndex + 1 : 0;
  for (var index = afterCurrent; index < cues.length; index++) {
    if (cues[index].startMilliseconds > positionMilliseconds) return index;
  }
  return null;
}

int? markedSectionIndexForRepeat({
  required List<ABLoopSegment> sections,
  required int positionMilliseconds,
  required SectionRepeatNavigation navigation,
}) {
  final currentIndex = sections.indexWhere(
    (section) =>
        positionMilliseconds >= section.startTimeMs &&
        positionMilliseconds < section.endTimeMs,
  );
  if (navigation == SectionRepeatNavigation.current) {
    return currentIndex < 0 ? null : currentIndex;
  }

  if (navigation == SectionRepeatNavigation.previous) {
    final beforeCurrent = currentIndex >= 0 ? currentIndex : sections.length;
    for (var index = beforeCurrent - 1; index >= 0; index--) {
      if (sections[index].endTimeMs <= positionMilliseconds) return index;
    }
    return null;
  }

  final afterCurrent = currentIndex >= 0 ? currentIndex + 1 : 0;
  for (var index = afterCurrent; index < sections.length; index++) {
    if (sections[index].startTimeMs > positionMilliseconds) return index;
  }
  return null;
}
