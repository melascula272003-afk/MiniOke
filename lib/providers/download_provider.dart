import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/local/database_provider.dart';
import '../services/download_manager.dart';
import '../utils/http_client_factory.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = AppHttpClient.create();
  ref.onDispose(client.close);
  return client;
});

final downloadStoreProvider = FutureProvider<DownloadStore>((ref) async {
  final support = await getApplicationSupportDirectory();
  return DownloadStore(Directory(p.join(support.path, 'downloads')));
});

final downloadManagerProvider = FutureProvider<DownloadManager>((ref) async {
  final store = await ref.watch(downloadStoreProvider.future);
  final manager = DownloadManager(
    repository: ref.watch(catalogRepositoryProvider),
    client: ref.watch(httpClientProvider),
    store: store,
  );
  ref.onDispose(manager.dispose);
  return manager;
});

final storageManagerProvider = FutureProvider<StorageManager>((ref) async {
  return StorageManager(
    repository: ref.watch(catalogRepositoryProvider),
    store: await ref.watch(downloadStoreProvider.future),
  );
});
