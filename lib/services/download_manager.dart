import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../data/local/app_database.dart';
import '../data/repositories/catalog_repository.dart';

class DownloadException implements Exception {
  const DownloadException(this.message);

  final String message;

  @override
  String toString() => 'DownloadException: $message';
}

class DownloadEvent {
  const DownloadEvent({
    required this.jobId,
    required this.songId,
    required this.assetId,
    required this.state,
    this.received = 0,
    this.total = 0,
    this.error,
  });

  final String jobId;
  final String songId;
  final String assetId;
  final String state;
  final int received;
  final int total;
  final String? error;

  double get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
}

/// Owns the on-disk layout of downloaded audio.
class DownloadStore {
  DownloadStore(this.root);

  final Directory root;

  File fileFor(String songId, String assetId, {String extension = 'm4a'}) =>
      File(p.join(root.path, songId, '$assetId.$extension'));

  File partFor(String songId, String assetId, {String extension = 'm4a'}) =>
      File('${fileFor(songId, assetId, extension: extension).path}.part');

  Future<int> usedBytes() async {
    if (!await root.exists()) return 0;
    var total = 0;
    await for (final entity in root.list(recursive: true)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  Future<void> deleteForSong(String songId) async {
    final dir = Directory(p.join(root.path, songId));
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

/// Persistent, resumable download queue backed by the local database.
class DownloadManager {
  DownloadManager({
    required this.repository,
    required this.client,
    required this.store,
    Future<bool> Function()? isWifi,
    this.maxAttempts = 5,
  }) : _isWifi = isWifi ?? _defaultIsWifi;

  final CatalogRepository repository;
  final http.Client client;
  final DownloadStore store;
  final Future<bool> Function() _isWifi;
  final int maxAttempts;

  final StreamController<DownloadEvent> _events =
      StreamController<DownloadEvent>.broadcast();
  final Set<String> _paused = {};
  final Set<String> _cancelled = {};
  bool _processing = false;

  Stream<DownloadEvent> get events => _events.stream;

  static Future<bool> _defaultIsWifi() async {
    final result = await Connectivity().checkConnectivity();
    return result.contains(ConnectivityResult.wifi) ||
        result.contains(ConnectivityResult.ethernet);
  }

  static String jobId(String songId, String assetId) => 'dl-$songId-$assetId';

  Future<String> enqueue({
    required String songId,
    required String assetId,
  }) async {
    final id = jobId(songId, assetId);
    await repository.enqueueDownload(id: id, songId: songId, assetId: assetId);
    _emit(
      DownloadEvent(
        jobId: id,
        songId: songId,
        assetId: assetId,
        state: 'queued',
      ),
    );
    return id;
  }

  Future<void> pause(String id) async {
    _paused.add(id);
    await repository.updateDownload(id, state: 'paused');
  }

  Future<void> resume(String id) async {
    _paused.remove(id);
    _cancelled.remove(id);
    await repository.updateDownload(id, state: 'queued', clearRetryAt: true);
  }

  Future<void> cancel(String id) async {
    _cancelled.add(id);
    final job = await repository.downloadJob(id);
    if (job != null) {
      final part = store.partFor(job.songId, job.assetId);
      if (await part.exists()) await part.delete();
    }
    await repository.updateDownload(id, state: 'failed', error: 'cancelled');
  }

  /// Processes pending jobs until the queue is empty. [wifiOnly] pauses the
  /// run when the connection is not Wi-Fi/Ethernet.
  Future<int> processQueue({bool wifiOnly = false}) async {
    if (_processing) return 0;
    _processing = true;
    var handled = 0;
    try {
      if (wifiOnly && !await _isWifi()) {
        _emit(
          const DownloadEvent(
            jobId: '',
            songId: '',
            assetId: '',
            state: 'paused_no_wifi',
          ),
        );
        return 0;
      }
      while (true) {
        final job = await repository.nextPendingDownload();
        if (job == null) break;
        if (_paused.contains(job.id)) break;
        final asset = await repository.getAudioAsset(job.assetId);
        if (asset == null || asset.url == null || asset.url!.isEmpty) {
          await repository.updateDownload(
            job.id,
            state: 'failed',
            error: 'missing asset url',
          );
          _emit(
            DownloadEvent(
              jobId: job.id,
              songId: job.songId,
              assetId: job.assetId,
              state: 'failed',
              error: 'missing asset url',
            ),
          );
          continue;
        }
        await _download(job, asset);
        handled++;
      }
    } finally {
      _processing = false;
    }
    return handled;
  }

  Future<void> _download(DownloadJobRow job, AudioAssetRow asset) async {
    final file = store.fileFor(job.songId, job.assetId);
    final part = store.partFor(job.songId, job.assetId);
    await part.parent.create(recursive: true);

    var received = await part.exists() ? await part.length() : 0;
    try {
      final request = http.Request('GET', Uri.parse(asset.url!));
      if (received > 0) request.headers['Range'] = 'bytes=$received-';
      final response = await client.send(request);
      if (response.statusCode != 200 && response.statusCode != 206) {
        throw DownloadException('HTTP ${response.statusCode}');
      }
      final append = received > 0 && response.statusCode == 206;
      if (!append) received = 0;
      final total = asset.sizeBytes > 0
          ? asset.sizeBytes
          : received + (response.contentLength ?? 0);

      final sink = part.openWrite(
        mode: append ? FileMode.append : FileMode.write,
      );
      var lastPersist = DateTime.now();
      try {
        await for (final chunk in response.stream) {
          if (_paused.contains(job.id) || _cancelled.contains(job.id)) {
            await sink.flush();
            final cancelled = _cancelled.contains(job.id);
            await repository.updateDownload(
              job.id,
              state: cancelled ? 'failed' : 'paused',
              bytesDone: received,
              bytesTotal: total,
              error: cancelled ? 'cancelled' : null,
            );
            _emit(
              DownloadEvent(
                jobId: job.id,
                songId: job.songId,
                assetId: job.assetId,
                state: cancelled ? 'failed' : 'paused',
                received: received,
                total: total,
              ),
            );
            return;
          }
          sink.add(chunk);
          received += chunk.length;
          if (DateTime.now().difference(lastPersist).inMilliseconds > 500) {
            lastPersist = DateTime.now();
            await repository.updateDownload(
              job.id,
              state: 'running',
              bytesDone: received,
              bytesTotal: total,
            );
            _emit(
              DownloadEvent(
                jobId: job.id,
                songId: job.songId,
                assetId: job.assetId,
                state: 'running',
                received: received,
                total: total,
              ),
            );
          }
        }
        await sink.flush();
      } finally {
        // Always release the file handle, including on a mid-stream error.
        await sink.close();
      }

      final digest = await _sha256(part);
      if (asset.checksumSha256.isNotEmpty && digest != asset.checksumSha256) {
        await part.delete();
        throw const DownloadException('checksum mismatch');
      }
      if (await file.exists()) await file.delete();
      await part.rename(file.path);

      await repository.updateDownload(
        job.id,
        state: 'completed',
        bytesDone: received,
        bytesTotal: total,
        error: '',
        clearRetryAt: true,
      );
      _emit(
        DownloadEvent(
          jobId: job.id,
          songId: job.songId,
          assetId: job.assetId,
          state: 'completed',
          received: received,
          total: total,
        ),
      );
    } catch (error) {
      final attempts = job.attempts + 1;
      final retry = attempts < maxAttempts;
      final backoffSeconds = const [1, 2, 5, 15, 60][attempts.clamp(0, 4)];
      await repository.updateDownload(
        job.id,
        state: 'failed',
        attempts: attempts,
        nextRetryAt: retry
            ? DateTime.now().add(Duration(seconds: backoffSeconds))
            : null,
        clearRetryAt: !retry,
        error: '$error',
      );
      _emit(
        DownloadEvent(
          jobId: job.id,
          songId: job.songId,
          assetId: job.assetId,
          state: 'failed',
          received: received,
          error: '$error',
        ),
      );
    }
  }

  Future<String> _sha256(File file) async =>
      (await sha256.bind(file.openRead()).first).toString();

  void _emit(DownloadEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  Future<void> dispose() async {
    await _events.close();
  }
}

class StorageUsage {
  const StorageUsage({required this.bytes, required this.files});

  final int bytes;
  final int files;

  String get label => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Reports disk usage and evicts least-recently-completed downloads.
class StorageManager {
  StorageManager({required this.repository, required this.store});

  final CatalogRepository repository;
  final DownloadStore store;

  Future<StorageUsage> usage() async {
    if (!await store.root.exists()) {
      return const StorageUsage(bytes: 0, files: 0);
    }
    var bytes = 0;
    var files = 0;
    await for (final entity in store.root.list(recursive: true)) {
      if (entity is File) {
        bytes += await entity.length();
        files++;
      }
    }
    return StorageUsage(bytes: bytes, files: files);
  }

  /// Deletes oldest completed downloads until usage is under [maxBytes].
  /// Returns the number of jobs removed.
  Future<int> enforceLimit(int maxBytes) async {
    var used = (await usage()).bytes;
    if (used <= maxBytes) return 0;

    var removed = 0;
    for (final job in await repository.completedDownloadsOldestFirst()) {
      if (used <= maxBytes) break;
      final file = store.fileFor(job.songId, job.assetId);
      if (await file.exists()) {
        used -= await file.length();
        await file.delete();
      }
      await repository.deleteDownloadJob(job.id);
      removed++;
    }
    return removed;
  }

  Future<void> deleteDownload(DownloadJobRow job) async {
    final file = store.fileFor(job.songId, job.assetId);
    if (await file.exists()) await file.delete();
    await repository.deleteDownloadJob(job.id);
  }
}
