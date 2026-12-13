import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_sync_service.dart';
import '../../providers/bootstrap_provider.dart';
import '../../services/local_storage_service.dart';
import '../../services/observability.dart';

/// Runs the one-time SharedPreferences import and an initial catalog sync
/// without blocking the first frame. Failures are logged, never fatal: the app
/// must keep working with no backend and no local database.
class LocalDataBootstrap extends ConsumerStatefulWidget {
  const LocalDataBootstrap({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LocalDataBootstrap> createState() => _LocalDataBootstrapState();
}

class _LocalDataBootstrapState extends ConsumerState<LocalDataBootstrap> {
  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      final imported = await ref.read(legacyDataMigratorProvider).run();
      if (!imported.skipped) {
        AppLog.info('Legacy local data imported', {
          'favorites': imported.favorites,
          'custom_songs': imported.customSongs,
          'history': imported.history,
        });
        ref.invalidate(favoritesProvider);
        ref.invalidate(localSingHistoryProvider);
        ref.invalidate(latencyOffsetProvider);
      }
      final version = await ref.read(catalogSyncServiceProvider).sync();
      if (version != null) {
        AppLog.info('Catalog synced', {'version': version});
      }
    } catch (error) {
      AppLog.warning('Local data bootstrap failed', {'error': '$error'});
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
