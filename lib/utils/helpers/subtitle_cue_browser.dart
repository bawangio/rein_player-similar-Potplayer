import 'subtitle_document.dart';

int activeSubtitleCueIndex(
  List<SubtitleCue> cues,
  int positionMilliseconds,
) {
  var activeIndex = -1;
  for (var index = 0; index < cues.length; index++) {
    final cue = cues[index];
    if (positionMilliseconds < cue.startMilliseconds ||
        positionMilliseconds >= cue.endMilliseconds) {
      continue;
    }
    if (activeIndex < 0 ||
        cue.startMilliseconds >= cues[activeIndex].startMilliseconds) {
      activeIndex = index;
    }
  }
  return activeIndex;
}

String formatSubtitleCueTimestamp(int milliseconds) {
  final value = milliseconds < 0 ? 0 : milliseconds;
  final hours = value ~/ 3600000;
  final minutes = (value ~/ 60000) % 60;
  final seconds = (value ~/ 1000) % 60;
  final fraction = value % 1000;
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(hours)}:${twoDigits(minutes)}:'
      '${twoDigits(seconds)},${fraction.toString().padLeft(3, '0')}';
}
