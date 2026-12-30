class PlaybackSkipInterval {
  const PlaybackSkipInterval({
    required this.startMilliseconds,
    required this.endMilliseconds,
  });

  static const maxTimeMilliseconds = 24 * 60 * 60 * 1000;
  static const maxIntervals = 256;

  final int startMilliseconds;
  final int endMilliseconds;

  factory PlaybackSkipInterval.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Skip interval must be an object.');
    }
    final start = value['startMilliseconds'];
    final end = value['endMilliseconds'];
    if (start is! int ||
        end is! int ||
        start < 0 ||
        end <= start ||
        end > maxTimeMilliseconds) {
      throw const FormatException('Skip interval has invalid time bounds.');
    }
    return PlaybackSkipInterval(
      startMilliseconds: start,
      endMilliseconds: end,
    );
  }

  Map<String, int> toJson() => {
        'startMilliseconds': startMilliseconds,
        'endMilliseconds': endMilliseconds,
      };
}
