class SectionRepeatPreferences {
  const SectionRepeatPreferences({
    this.loopCount = 0,
    this.repeatDelayMs = 0,
    this.startShiftMs = 0,
    this.endShiftMs = 0,
    this.delayAtEnd = false,
    this.repeatNextSection = false,
  });

  static const minLoopCount = 0;
  static const maxLoopCount = 1000;
  static const minRepeatDelayMs = 0;
  static const maxRepeatDelayMs = 600000;
  static const minShiftMs = -600000;
  static const maxShiftMs = 600000;

  final int loopCount;
  final int repeatDelayMs;
  final int startShiftMs;
  final int endShiftMs;
  final bool delayAtEnd;
  final bool repeatNextSection;

  factory SectionRepeatPreferences.fromJson(Object? value) {
    if (value is! Map) return const SectionRepeatPreferences();

    return SectionRepeatPreferences(
      loopCount: _boundedInteger(
        value['loopCount'],
        minLoopCount,
        maxLoopCount,
        0,
      ),
      repeatDelayMs: _boundedInteger(
        value['repeatDelayMs'],
        minRepeatDelayMs,
        maxRepeatDelayMs,
        0,
      ),
      startShiftMs: _boundedInteger(
        value['startShiftMs'],
        minShiftMs,
        maxShiftMs,
        0,
      ),
      endShiftMs: _boundedInteger(
        value['endShiftMs'],
        minShiftMs,
        maxShiftMs,
        0,
      ),
      delayAtEnd:
          value['delayAtEnd'] is bool ? value['delayAtEnd'] as bool : false,
      repeatNextSection: value['repeatNextSection'] is bool
          ? value['repeatNextSection'] as bool
          : false,
    );
  }

  Map<String, dynamic> toJson() => {
        'loopCount': loopCount,
        'repeatDelayMs': repeatDelayMs,
        'startShiftMs': startShiftMs,
        'endShiftMs': endShiftMs,
        'delayAtEnd': delayAtEnd,
        'repeatNextSection': repeatNextSection,
      };
}

int _boundedInteger(
  Object? value,
  int min,
  int max,
  int fallback,
) {
  if (value is! num || !value.isFinite || value != value.toInt()) {
    return fallback;
  }
  return value.toInt().clamp(min, max).toInt();
}
