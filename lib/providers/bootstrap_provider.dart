import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/database_provider.dart';
import '../data/local/legacy_data_migrator.dart';
import '../services/local_storage_service.dart';

/// Imports the SharedPreferences-era data into SQLite exactly once.
final legacyDataMigratorProvider = Provider<LegacyDataMigrator>((ref) {
  return LegacyDataMigrator(
    ref.watch(catalogRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});
