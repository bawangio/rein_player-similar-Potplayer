Duration? parsePlaybackJumpTime(String input) {
  final value = input.trim();
  if (value.isEmpty) return null;

  final parts = value.split(':');
  if (parts.length > 3 || parts.any((part) => part.isEmpty)) return null;
  final values = parts.map(int.tryParse).toList();
  if (values.any(
    (part) => part == null || part < 0 || part > 315360000,
  )) {
    return null;
  }

  late final int seconds;
  if (values.length == 1) {
    seconds = values[0]!;
  } else if (values.length == 2) {
    final minutes = values[0]!;
    final remainder = values[1]!;
    if (remainder > 59) return null;
    seconds = minutes * 60 + remainder;
  } else {
    final hours = values[0]!;
    final minutes = values[1]!;
    final remainder = values[2]!;
    if (minutes > 59 || remainder > 59) return null;
    seconds = hours * 3600 + minutes * 60 + remainder;
  }

  if (seconds > 315360000) return null;
  return Duration(seconds: seconds);
}

Duration resolvePlaybackJumpTarget({
  required Duration position,
  required Duration offset,
  Duration? duration,
}) {
  final requested = position + offset;
  if (requested.isNegative) return Duration.zero;
  if (duration != null && requested > duration) return duration;
  return requested;
}

Duration playbackMiddlePosition(Duration duration) =>
    Duration(milliseconds: duration.inMilliseconds ~/ 2);

Duration playbackPositionBeforeEnd(Duration duration, Duration offset) {
  final target = duration - offset;
  return target.isNegative ? Duration.zero : target;
}
