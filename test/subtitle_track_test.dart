import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';

void main() {
  test('subtitle track labels include title and language', () {
    const track = SubtitleTrack('1', 'English', 'en');

    expect(SubtitleController.subtitleTrackDisplayName(track), 'English - en');
  });
}
