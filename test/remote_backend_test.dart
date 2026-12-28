import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playlist/models/album.dart';

void main() {
  group('RemoteBackend.buildRootUri', () {
    test('builds FTP and secure WebDAV roots with configured ports', () {
      final ftp = RemoteBackend.buildRootUri(Album(
        name: 'FTP',
        location: '',
        remoteProtocol: 'ftp',
        remoteHost: 'media.example/videos',
        remotePort: 2121,
      ));
      final webdav = RemoteBackend.buildRootUri(Album(
        name: 'WebDAV',
        location: '',
        remoteProtocol: 'webdav',
        remoteHost: 'dav.example/library',
        remotePort: 8443,
        remoteUseSsl: true,
      ));

      expect(ftp.toString(), 'ftp://media.example:2121/videos/');
      expect(webdav.toString(), 'https://dav.example:8443/library/');
    });

    test('builds S3 and configured rclone remote roots', () {
      final s3 = RemoteBackend.buildRootUri(Album(
        name: 'S3',
        location: '',
        remoteProtocol: 's3',
        remoteBucket: 'media-library',
        remotePath: 'shows/season 1',
        remoteRegion: 'us-west-2',
        remoteUsername: 'access-key',
        remoteKeyringAccount: 's3-test',
      ));
      final rclone = RemoteBackend.buildRootUri(Album(
        name: 'rclone',
        location: '',
        remoteProtocol: 'rclone',
        remoteHost: 'my-cloud',
        remotePath: 'Movies',
      ));

      expect(s3.toString(), 's3://media-library/shows/season%201/');
      expect(rclone.toString(), 'rclone://my-cloud/Movies/');
    });

    test('rejects invalid S3 buckets and traversal in remote prefixes', () {
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'S3',
          location: '',
          remoteProtocol: 's3',
          remoteBucket: 'invalid_bucket',
          remoteRegion: 'us-east-1',
        )),
        throwsFormatException,
      );
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'rclone',
          location: '',
          remoteProtocol: 'rclone',
          remoteHost: 'my-cloud',
          remotePath: '../private',
        )),
        throwsFormatException,
      );
    });

    test('rejects credentials embedded in the host and invalid ports', () {
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'https://user:secret@example.com/',
          remotePort: 443,
        )),
        throwsFormatException,
      );
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'example.com',
          remotePort: 70000,
        )),
        throwsFormatException,
      );
    });
  });

  group('RemoteBackend local HTTP integration', () {
    late HttpServer server;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    });

    tearDown(() async {
      await server.close(force: true);
    });

    Album httpAlbum(String protocol, String path) => Album(
          name: 'Local test remote',
          location: '',
          remoteProtocol: protocol,
          remoteHost: '127.0.0.1:${server.port}$path',
          remotePort: server.port,
        );

    test('HTTP listing keeps media and folders, filtering unrelated links',
        () async {
      server.listen((request) async {
        expect(request.method, 'GET');
        expect(request.uri.path, '/library/');
        request.response
          ..headers.contentType = ContentType.html
          ..write(
            '<a href="movie.mp4">movie</a>'
            '<a href="shows/">shows</a>'
            '<a href="season%201/">season</a>'
            '<a href="notes.txt">notes</a>'
            '<a href="https://elsewhere.invalid/other.mp4">external</a>',
          );
        await request.response.close();
      });

      final album = httpAlbum('http', '/library');
      final root = RemoteBackend.buildRootUri(album);
      final items = await RemoteBackend().listDirectory(root, album);

      expect(
        items.map((item) => item.name),
        ['season 1', 'shows', 'movie.mp4'],
      );
      expect(items.first.isDirectory, isTrue);
      expect(items[1].isDirectory, isTrue);
      expect(items.last.isDirectory, isFalse);
    });

    test('WebDAV listing uses depth one and filters unsupported resources',
        () async {
      server.listen((request) async {
        expect(request.method, 'PROPFIND');
        expect(request.headers.value('depth'), '1');
        await request.drain<void>();
        request.response
          ..statusCode = 207
          ..headers.contentType = ContentType('application', 'xml')
          ..write(
            '<?xml version="1.0"?>'
            '<d:multistatus xmlns:d="DAV:">'
            '<d:response><d:href>/dav/</d:href>'
            '<d:propstat><d:prop><d:resourcetype>'
            '<d:collection/></d:resourcetype></d:prop></d:propstat>'
            '</d:response>'
            '<d:response><d:href>/dav/film.mkv</d:href>'
            '<d:propstat><d:prop><d:resourcetype/>'
            '</d:prop></d:propstat></d:response>'
            '<d:response><d:href>/dav/notes.txt</d:href>'
            '<d:propstat><d:prop><d:resourcetype/>'
            '</d:prop></d:propstat></d:response>'
            '<d:response><d:href>/dav/season%201/</d:href>'
            '<d:propstat><d:prop><d:resourcetype>'
            '<d:collection/></d:resourcetype></d:prop></d:propstat>'
            '</d:response>'
            '<d:response><d:href>http://elsewhere.invalid/other.mp4</d:href>'
            '<d:propstat><d:prop><d:resourcetype/>'
            '</d:prop></d:propstat></d:response>'
            '</d:multistatus>',
          );
        await request.response.close();
      });

      final album = httpAlbum('webdav', '/dav');
      final root = RemoteBackend.buildRootUri(album);
      final items = await RemoteBackend().listDirectory(root, album);

      expect(items.map((item) => item.name), ['season 1', 'film.mkv']);
      expect(items.first.isDirectory, isTrue);
      expect(items.last.location, root.resolve('film.mkv').toString());
    });

    test('HTTP remote media can be downloaded to a local cache file', () async {
      server.listen((request) async {
        expect(request.uri.path, '/library/movie.mp4');
        request.response
          ..headers.contentType = ContentType('video', 'mp4')
          ..add([1, 2, 3, 4]);
        await request.response.close();
      });
      final temporaryDirectory =
          await Directory.systemTemp.createTemp('remote-backend-test-');
      addTearDown(() => temporaryDirectory.delete(recursive: true));

      final album = httpAlbum('http', '/library');
      final root = RemoteBackend.buildRootUri(album);
      final destination = File('${temporaryDirectory.path}/movie.mp4');
      await RemoteBackend().downloadToFile(
        root.resolve('movie.mp4'),
        album,
        destination,
      );

      expect(await destination.readAsBytes(), [1, 2, 3, 4]);
    });
  });
}
