import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

/// Web SQLite through drift's WASM worker.
///
/// Requires `web/sqlite3.wasm` and `web/drift_worker.js` (see AGENTS.md). If
/// they are missing the app should surface a clear error instead of silently
/// losing offline data.
QueryExecutor openAppDatabaseConnection() {
  return LazyDatabase(() async {
    final result = await WasmDatabase.open(
      databaseName: 'minioke',
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
    );
    return result.resolvedExecutor;
  });
}
