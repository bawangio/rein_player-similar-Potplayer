import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/keyframe_index.dart';

void main() {
  group('parseKeyframeTimestamps', () {
    test('parses, sorts, and deduplicates ffprobe timestamps', () {
      expect(
        parseKeyframeTimestamps('2.500\nN/A\n0.000\n2.500\n1.125\n'),
        [
          Duration.zero,
          const Duration(milliseconds: 1125),
          const Duration(milliseconds: 2500),
        ],
      );
    });

    test('ignores invalid and negative timestamps', () {
      expect(parseKeyframeTimestamps('-1\nnot-a-time\n'), isEmpty);
    });
  });

  group('adjacentKeyframeIndex', () {
    const keyframes = [
      Duration.zero,
      Duration(seconds: 1),
      Duration(seconds: 2),
    ];

    test('returns the strictly adjacent keyframe in either direction', () {
      expect(
        adjacentKeyframeIndex(
          keyframes: keyframes,
          position: const Duration(seconds: 1),
          forward: true,
        ),
        2,
      );
      expect(
        adjacentKeyframeIndex(
          keyframes: keyframes,
          position: const Duration(seconds: 1),
          forward: false,
        ),
        0,
      );
    });

    test('returns null at either end of the index', () {
      expect(
        adjacentKeyframeIndex(
          keyframes: keyframes,
          position: Duration.zero,
          forward: false,
        ),
        isNull,
      );
      expect(
        adjacentKeyframeIndex(
          keyframes: keyframes,
          position: const Duration(seconds: 2),
          forward: true,
        ),
        isNull,
      );
    });
  });

  test('only accepts local media paths', () {
    expect(localMediaPath('/tmp/movie.mkv'), '/tmp/movie.mkv');
    expect(localMediaPath('file:///tmp/movie%20one.mkv'), '/tmp/movie one.mkv');
    expect(localMediaPath('https://example.test/movie.mkv'), isNull);
  });
}
