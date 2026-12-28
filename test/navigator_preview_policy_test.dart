import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/helpers/navigator_preview_policy.dart';

void main() {
  test('redacts remote URI credentials, query, and fragment', () {
    expect(
      redactNavigatorPreviewUri(
        'https://user:secret@example.test/media?token=private#section',
      ),
      'https://example.test/media',
    );
  });

  test('leaves local paths intact', () {
    expect(
      redactNavigatorPreviewUri('/mnt/media/video.mp4'),
      '/mnt/media/video.mp4',
    );
  });

  test('does not add empty query or fragment markers', () {
    expect(
      redactNavigatorPreviewUri('https://example.test/media'),
      'https://example.test/media',
    );
  });
}
