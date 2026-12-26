import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/subtitle_file_auto_reloader.dart';
import 'package:rein_player/utils/helpers/subtitle_search_paths.dart';

void main() {
  test('reloads when a watched subtitle file changes', () async {
    final directory =
        await Directory.systemTemp.createTemp('rein-subtitle-watch-');
    addTearDown(() => directory.delete(recursive: true));
    final subtitle = File('${directory.path}/movie.srt');
    await subtitle.writeAsString('old subtitle');
    final changed = Completer<void>();
    final reloader = SubtitleFileAutoReloader(
      onFileChanged: () async {
        if (!changed.isCompleted) changed.complete();
      },
      onError: (error) {
        if (!changed.isCompleted) changed.completeError(error);
      },
      debounceDuration: const Duration(milliseconds: 20),
    );
    addTearDown(reloader.dispose);

    await reloader.watch([subtitle.path]);
    await subtitle.writeAsString('updated subtitle');
    await changed.future.timeout(const Duration(seconds: 3));
  });

  test('encodes subtitle search paths with UTF-8 byte lengths', () {
    final encoded = encodeMpvSubtitleSearchPaths([
      '/tmp/subtitles/é',
      '/tmp/subtitles/é',
      '',
    ]);

    expect(encoded, '%17%/tmp/subtitles/é');
  });

  test('preserves existing mpv subtitle paths when adding custom folders', () {
    expect(
      mergeMpvSubtitleSearchPaths('sub:subtitles', ['/media/subs']),
      'sub:subtitles:${encodeMpvSubtitleSearchPaths(['/media/subs'])}',
    );
    expect(mergeMpvSubtitleSearchPaths('sub:subtitles', []), 'sub:subtitles');
  });
}
