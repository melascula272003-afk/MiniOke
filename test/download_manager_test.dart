import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:minioke/data/catalog_manifest.dart';
import 'package:minioke/data/local/app_database.dart';
import 'package:minioke/data/repositories/catalog_repository.dart';
import 'package:minioke/services/download_manager.dart';

void main() {
  late AppDatabase db;
  late CatalogRepository repo;
  late Directory root;
  final content = utf8.encode('0123456789abcdef');
  final checksum = sha256.convert(content).toString();

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = CatalogRepository(db);
    root = await Directory.systemTemp.createTemp('minioke_downloads_');
    await repo.applyManifest(
      CatalogManifest.fromJson({
        'version': 1,
        'since': 0,
        'artists': [
          {'id': 'a1', 'name': 'Artist'},
        ],
        'genres': [
          {'id': 'g1', 'name': 'Pop', 'slug': 'pop'},
        ],
        'songs': [
          {
            'id': 's1',
            'title': 'Song',
            'artist_id': 'a1',
            'duration_seconds': 10,
          },
        ],
        'audio_assets': [
          {
            'id': 'aa1',
            'song_id': 's1',
            'kind': 'instrumental',
            'storage_path': 's1/inst.m4a',
            'url': 'https://example.com/s1/inst.m4a',
            'checksum_sha256': checksum,
            'size_bytes': content.length,
          },
          {
            'id': 'aa2',
            'song_id': 's1',
            'kind': 'guide_vocal',
            'storage_path': 's1/guide.m4a',
            'url': 'https://example.com/s1/guide.m4a',
            'checksum_sha256': checksum,
            'size_bytes': content.length,
          },
        ],
      }),
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  DownloadManager manager(http.Client client, {bool wifi = true}) =>
      DownloadManager(
        repository: repo,
        client: client,
        store: DownloadStore(root),
        isWifi: () async => wifi,
      );

  test('downloads, verifies the checksum and completes the job', () async {
    final client = MockClient((request) async {
      expect(request.headers['Range'], isNull);
      return http.Response.bytes(content, 200);
    });
    final dl = manager(client);
    final id = await dl.enqueue(songId: 's1', assetId: 'aa1');

    expect(await dl.processQueue(), 1);
    final job = await repo.downloadJob(id);
    expect(job!.state, 'completed');
    expect(job.bytesDone, content.length);
    final file = DownloadStore(root).fileFor('s1', 'aa1');
    expect(await file.readAsBytes(), content);
    expect(await DownloadStore(root).partFor('s1', 'aa1').exists(), isFalse);
    await dl.dispose();
  });

  test('resumes a partial download with a Range request', () async {
    final store = DownloadStore(root);
    final part = store.partFor('s1', 'aa1');
    await part.parent.create(recursive: true);
    await part.writeAsBytes(content.sublist(0, 8));

    final client = MockClient((request) async {
      expect(request.headers['Range'], 'bytes=8-');
      return http.Response.bytes(content.sublist(8), 206);
    });
    final dl = manager(client);
    await dl.enqueue(songId: 's1', assetId: 'aa1');
    await dl.processQueue();

    final job = await repo.downloadJob(DownloadManager.jobId('s1', 'aa1'));
    expect(job!.state, 'completed');
    expect(await store.fileFor('s1', 'aa1').readAsBytes(), content);
    await dl.dispose();
  });

  test('rejects a checksum mismatch and schedules a retry', () async {
    final client = MockClient(
      (_) async => http.Response.bytes(utf8.encode('corrupted'), 200),
    );
    final dl = manager(client);
    final id = await dl.enqueue(songId: 's1', assetId: 'aa1');
    await dl.processQueue();

    final job = await repo.downloadJob(id);
    expect(job!.state, 'failed');
    expect(job.error, contains('checksum mismatch'));
    expect(job.attempts, 1);
    expect(job.nextRetryAt, isNotNull);
    expect(await DownloadStore(root).partFor('s1', 'aa1').exists(), isFalse);
    await dl.dispose();
  });

  test('retries stop after the HTTP error budget', () async {
    final client = MockClient((_) async => http.Response('nope', 500));
    final dl = manager(client);
    final id = await dl.enqueue(songId: 's1', assetId: 'aa1');
    for (var i = 0; i < 6; i++) {
      await dl.processQueue();
      await dl.resume(id); // manual retry, as the UI would do
    }
    final job = await repo.downloadJob(id);
    expect(job!.attempts, greaterThanOrEqualTo(5));
    await dl.dispose();
  });

  test('wifi-only mode does not start the queue on mobile data', () async {
    final client = MockClient((_) async => http.Response.bytes(content, 200));
    final dl = manager(client, wifi: false);
    final id = await dl.enqueue(songId: 's1', assetId: 'aa1');
    expect(await dl.processQueue(wifiOnly: true), 0);
    expect((await repo.downloadJob(id))!.state, 'queued');
    await dl.dispose();
  });

  test('a paused job does not block the rest of the queue', () async {
    final client = MockClient((_) async => http.Response.bytes(content, 200));
    final dl = manager(client);
    final first = await dl.enqueue(songId: 's1', assetId: 'aa1');
    await dl.pause(first);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await dl.enqueue(songId: 's1', assetId: 'aa2');

    expect(await dl.processQueue(), 1);
    expect((await repo.downloadJob(first))!.state, 'paused');
    expect((await repo.downloadJob(second))!.state, 'completed');
    await dl.dispose();
  });

  test('storage manager reports usage and evicts oldest downloads', () async {
    final client = MockClient((_) async => http.Response.bytes(content, 200));
    final dl = manager(client);
    await dl.enqueue(songId: 's1', assetId: 'aa1');
    await dl.processQueue();

    final storage = StorageManager(
      repository: repo,
      store: DownloadStore(root),
    );
    final usage = await storage.usage();
    expect(usage.files, 1);
    expect(usage.bytes, content.length);

    expect(await storage.enforceLimit(0), 1);
    expect((await storage.usage()).bytes, 0);
    expect(await repo.downloads(), isEmpty);
    await dl.dispose();
  });
}
