import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/auth_provider.dart';
import 'catalog_manifest.dart';
import 'local/database_provider.dart';
import 'repositories/catalog_repository.dart';

/// Pulls the versioned catalog manifest from Supabase and applies the delta
/// to the local database. A no-op when the backend is not configured.
class CatalogSyncService {
  CatalogSyncService(this._client, this._repository);

  final SupabaseClient? _client;
  final CatalogRepository _repository;

  Future<int?> sync() async {
    final client = _client;
    if (client == null) return null;

    final since = await _repository.catalogVersion();
    final response = await client.rpc(
      'get_catalog_manifest',
      params: {'p_since': since},
    );
    if (response is! Map) return null;

    final manifest = CatalogManifest.fromJson(
      Map<String, dynamic>.from(response),
    );
    if (!manifest.hasChanges) {
      if (manifest.version != since) {
        await _repository.setCatalogMeta(
          'catalog_version',
          '${manifest.version}',
        );
      }
      return manifest.version;
    }

    await _repository.applyManifest(manifest);
    return manifest.version;
  }
}

final catalogSyncServiceProvider = Provider<CatalogSyncService>((ref) {
  return CatalogSyncService(
    ref.watch(supabaseClientProvider),
    ref.watch(catalogRepositoryProvider),
  );
});
