import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/local_storage_service.dart';
import '../repositories/catalog_repository.dart';
import 'app_database.dart';
import 'database_connection.dart';
import 'legacy_data_migrator.dart';

/// Single local database instance for the app lifetime.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openAppDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(appDatabaseProvider));
});

final legacyDataMigratorProvider = Provider<LegacyDataMigrator>((ref) {
  return LegacyDataMigrator(
    ref.watch(catalogRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});
