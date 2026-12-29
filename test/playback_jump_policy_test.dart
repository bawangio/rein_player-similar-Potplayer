import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/playback_jump_policy.dart';

void main() {
  group('parsePlaybackJumpTime', () {
    test('accepts seconds, MM:SS, and HH:MM:SS', () {
      expect(parsePlaybackJumpTime('90'), const Duration(seconds: 90));
      expect(parsePlaybackJumpTime('02:05'), const Duration(seconds: 125));
      expect(parsePlaybackJumpTime('1:02:05'), const Duration(seconds: 3725));
    });

    test('rejects malformed or out-of-range time components', () {
      expect(parsePlaybackJumpTime(''), isNull);
      expect(parsePlaybackJumpTime('1:60'), isNull);
      expect(parsePlaybackJumpTime('1:2:60'), isNull);
      expect(parsePlaybackJumpTime('1:2:3:4'), isNull);
      expect(parsePlaybackJumpTime('-1'), isNull);
    });
  });

  test('clamps relative jumps to media boundaries when duration is known', () {
    expect(
      resolvePlaybackJumpTarget(
        position: const Duration(seconds: 3),
        offset: const Duration(seconds: -5),
        duration: const Duration(seconds: 20),
      ),
      Duration.zero,
    );
    expect(
      resolvePlaybackJumpTarget(
        position: const Duration(seconds: 18),
        offset: const Duration(seconds: 5),
        duration: const Duration(seconds: 20),
      ),
      const Duration(seconds: 20),
    );
  });

  test('calculates middle and before-end positions safely', () {
    expect(
      playbackMiddlePosition(const Duration(seconds: 101)),
      const Duration(seconds: 50, milliseconds: 500),
    );
    expect(
      playbackPositionBeforeEnd(
        const Duration(seconds: 20),
        const Duration(seconds: 30),
      ),
      Duration.zero,
    );
  });
}
