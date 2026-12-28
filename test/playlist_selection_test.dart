import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporaryDirectory;

  setUpAll(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('rein-player-playlist-tests-');
  });

  setUp(() {
    Get.put(AlbumContentController());
  });

  tearDown(() {
    Get.reset();
  });

  tearDownAll(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  PlaylistItem item(String name) => PlaylistItem(
        name: name,
        location: '${temporaryDirectory.path}/$name',
        isDirectory: false,
      );

  test('visible selection can be inverted without selecting hidden items', () {
    final controller = AlbumContentController.to;
    final matching = item('episode.mkv');
    final hidden = item('concert.mp4');
    controller.currentContent.addAll([matching, hidden]);
    controller.playlistSearchQuery.value = 'episode';

    controller.selectAllVisibleItems();
    expect(controller.selectedLocations, {matching.location});

    controller.invertVisibleItemSelection();
    expect(controller.selectedLocations, isEmpty);
    expect(controller.currentContent, [matching, hidden]);
  });

  test('removing selected entries changes only the current listing', () async {
    final controller = AlbumContentController.to;
    final selected = item('selected.mkv');
    final retained = item('retained.mkv');
    await File(selected.location).writeAsBytes([1]);
    controller.currentContent.addAll([selected, retained]);
    controller.selectedLocations.add(selected.location);
    controller.selectedIndex.value = 1;
    controller.lastNavigationIndex.value = 1;

    expect(controller.removeSelectedFromCurrentList(), 1);
    expect(controller.currentContent, [retained]);
    expect(controller.selectedLocations, isEmpty);
    expect(controller.selectedIndex.value, 0);
    expect(controller.lastNavigationIndex.value, 0);
    expect(await File(selected.location).exists(), isTrue);
  });
}
