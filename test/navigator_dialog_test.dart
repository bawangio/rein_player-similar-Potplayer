import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/player_frame/helpers/linux_mounted_locations.dart';
import 'package:rein_player/features/player_frame/helpers/linux_user_directories.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/utils/localization/app_translations.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('rein-navigator-test-');
    await Directory('${directory.path}/sample-folder').create();
    await File('${directory.path}/sample-video.mp4').writeAsBytes([]);
    await File('${directory.path}/notes.txt').writeAsString('not media');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  testWidgets('lists media and folders, filters unsupported files', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          backgroundColor: 0xFF123456,
          sidebarColor: 0xFF654321,
          textColor: 0xFFABCDEF,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Penjelajah File'), findsNWidgets(2));
    expect(find.text('Cari file dan folder'), findsOneWidget);
    expect(find.text('sample-folder'), findsOneWidget);
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('notes.txt'), findsNothing);
    expect(
      tester
          .widget<Container>(find.byKey(const ValueKey('navigator-sidebar')))
          .color,
      const Color(0xFF654321),
    );
    expect(
      tester.widget<Text>(find.text('sample-video.mp4')).style?.color,
      const Color(0xFFABCDEF),
    );

    await tester.enterText(find.byType(TextField).last, 'sample-video');
    await tester.pump();
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('sample-folder'), findsNothing);
  });

  testWidgets('hides file search when disabled', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          showSearch: false,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Cari file dan folder'), findsNothing);
    expect(find.text('sample-video.mp4'), findsOneWidget);
  });

  testWidgets('opens the Pictures quick location', (tester) async {
    final picturesDirectory = Directory('${directory.path}/Pictures');
    await picturesDirectory.create();
    await File('${picturesDirectory.path}/picture-video.mp4').writeAsBytes([]);
    final documentsDirectory = Directory('${directory.path}/Dokumente');
    await documentsDirectory.create();
    await File('${documentsDirectory.path}/document-video.mp4')
      .writeAsBytes([]);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          userDirectoryLoader: (homeDirectory) async => {
            ...LinuxUserDirectories.defaults(homeDirectory),
            LinuxUserDirectories.pictures: picturesDirectory.path,
            LinuxUserDirectories.documents: documentsDirectory.path,
          },
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gambar'));
    await tester.pumpAndSettle();

    expect(find.text('picture-video.mp4'), findsOneWidget);
    await tester.tap(find.text('Dokumen'));
    await tester.pumpAndSettle();
    expect(find.text('document-video.mp4'), findsOneWidget);
  });

  testWidgets('hides the Pictures quick location when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          showPictures: false,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gambar'), findsNothing);
  });

  testWidgets('hides the Documents quick location when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          showDocuments: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dokumen'), findsNothing);
  });

  testWidgets('details view shows file type and size', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          detailsView: true,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('MP4 | 0 B'), findsOneWidget);
    expect(find.textContaining('Folder | '), findsOneWidget);
  });

  testWidgets('image previews are opt-in and limited to local image files', (
    tester,
  ) async {
    await File('${directory.path}/cover.png').writeAsBytes([]);

    Widget buildNavigator({required bool imagePreviewOnHover}) =>
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('id'),
          fallbackLocale: const Locale('en', 'US'),
          home: NavigatorDialog(
            initialDirectory: directory.path,
            imagePreviewOnHover: imagePreviewOnHover,
            directoryLoader: (path) async =>
                Directory(path).listSync(followLinks: false),
          ),
        );

    await tester.pumpWidget(buildNavigator(imagePreviewOnHover: true));
    await tester.pumpAndSettle();

    expect(find.text('cover.png'), findsOneWidget);
    final tooltip = tester.widget<Tooltip>(
      find.ancestor(
        of: find.text('cover.png'),
        matching: find.byType(Tooltip),
      ),
    );
    expect(tooltip.richMessage, isA<TextSpan>());

    await tester.pumpWidget(buildNavigator(imagePreviewOnHover: false));
    await tester.pumpAndSettle();
    expect(find.text('cover.png'), findsNothing);
  });

  testWidgets('hides optional Navigator sections when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('id'),
        fallbackLocale: const Locale('en', 'US'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          showAlbumSection: false,
          showUrlSection: false,
          showMenuSection: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Penjelajah Album'), findsNothing);
    expect(find.text('Penjelajah URL'), findsNothing);
    expect(find.text('Penjelajah Menu'), findsNothing);
    expect(find.text('Penjelajah File'), findsNWidgets(2));
  });

  testWidgets('mounted location visibility follows its setting', (
    tester,
  ) async {
    Widget buildNavigator({required bool showMountedLocations}) =>
        GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('id'),
          fallbackLocale: const Locale('en', 'US'),
          home: NavigatorDialog(
            initialDirectory: directory.path,
            homeDirectory: directory.path,
            showMountedLocations: showMountedLocations,
            mountedLocationsLoader: () async => [
              const LinuxMountedLocation('/mnt/test-share'),
            ],
          ),
        );

    await tester.pumpWidget(buildNavigator(showMountedLocations: true));
    await tester.pumpAndSettle();
    expect(find.text('test-share'), findsOneWidget);
    expect(find.byIcon(Icons.storage), findsOneWidget);

    await tester.pumpWidget(buildNavigator(showMountedLocations: false));
    await tester.pumpAndSettle();

    expect(find.text('test-share'), findsNothing);
    expect(find.byIcon(Icons.storage), findsNothing);
  });
}
