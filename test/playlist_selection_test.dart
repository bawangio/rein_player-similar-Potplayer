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

  test('removing unselected entries keeps selected items and their files',
      () async {
    final controller = AlbumContentController.to;
    final selected = item('selected-for-keep.mkv');
    final unselected = item('unselected-for-removal.mkv');
    await File(selected.location).writeAsBytes([1]);
    await File(unselected.location).writeAsBytes([1]);
    controller.currentContent.addAll([unselected, selected]);
    controller.selectedLocations.add(selected.location);
    controller.selectedIndex.value = 1;
    controller.lastNavigationIndex.value = 0;

    expect(controller.removeUnselectedFromCurrentList(), 1);
    expect(controller.currentContent, [selected]);
    expect(controller.selectedLocations, {selected.location});
    expect(controller.selectedIndex.value, 0);
    expect(controller.lastNavigationIndex.value, -1);
    expect(await File(selected.location).exists(), isTrue);
    expect(await File(unselected.location).exists(), isTrue);
  });

  test('removing unselected entries is a no-op without a current selection',
      () {
    final controller = AlbumContentController.to;
    final first = item('first.mkv');
    final second = item('second.mkv');
    controller.currentContent.addAll([first, second]);

    expect(controller.removeUnselectedFromCurrentList(), 0);
    expect(controller.currentContent, [first, second]);
  });

  test('removing all entries clears only the current listing and selection',
      () async {
    final controller = AlbumContentController.to;
    final first = item('clear-first.mkv');
    final second = item('clear-second.mkv');
    await File(first.location).writeAsBytes([1]);
    await File(second.location).writeAsBytes([1]);
    controller.currentContent.addAll([first, second]);
    controller.selectedLocations.add(first.location);
    controller.selectedIndex.value = 0;
    controller.lastNavigationIndex.value = 1;

    expect(controller.removeAllFromCurrentList(), 2);
    expect(controller.currentContent, isEmpty);
    expect(controller.selectedLocations, isEmpty);
    expect(controller.selectedIndex.value, -1);
    expect(controller.lastNavigationIndex.value, -1);
    expect(await File(first.location).exists(), isTrue);
    expect(await File(second.location).exists(), isTrue);
    expect(controller.removeAllFromCurrentList(), 0);
  });

  test('duplicate removal keeps the first entry without deleting its file',
      () async {
    final controller = AlbumContentController.to;
    final duplicatePath = '${temporaryDirectory.path}/duplicate.mkv';
    await File(duplicatePath).writeAsBytes([1]);
    final firstEntry = PlaylistItem(
      name: 'First label',
      location: duplicatePath,
      isDirectory: false,
    );
    final secondEntry = PlaylistItem(
      name: 'Other item',
      location: '${temporaryDirectory.path}/other.mkv',
      isDirectory: false,
    );
    final duplicateEntry = PlaylistItem(
      name: 'Second label',
      location: duplicatePath,
      isDirectory: false,
    );
    controller.currentContent.addAll(
      [firstEntry, secondEntry, duplicateEntry],
    );

    expect(controller.removeDuplicateEntriesFromCurrentList(), 1);
    expect(controller.currentContent, [firstEntry, secondEntry]);
    expect(await File(duplicatePath).exists(), isTrue);
  });

  test('missing-item cleanup only removes unavailable local paths', () async {
    final controller = AlbumContentController.to;
    final existing = item('existing.mkv');
    final missing = item('missing.mkv');
    final remote = PlaylistItem(
      name: 'Remote stream',
      location: 'https://example.test/stream',
      isDirectory: false,
    );
    await File(existing.location).writeAsBytes([1]);
    controller.currentContent.addAll([existing, missing, remote]);

    expect(await controller.removeMissingLocalItemsFromCurrentList(), 1);
    expect(controller.currentContent, [existing, remote]);
    expect(await File(existing.location).exists(), isTrue);
  });
}
