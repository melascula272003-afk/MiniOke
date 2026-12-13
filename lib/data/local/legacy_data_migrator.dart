import '../../models/song.dart';
import '../../services/local_storage_service.dart';
import '../repositories/catalog_repository.dart';

/// One-time, idempotent import of the SharedPreferences-era data
/// (favorites, custom songs, sing history, latency offset) into SQLite.
///
/// The old keys are left untouched so a rollback to the previous app version
/// still works. A marker in `catalog_meta` prevents re-importing.
class LegacyDataMigrator {
  LegacyDataMigrator(this._repository, this._storage);

  static const markerKey = 'legacy_prefs_import_v1';
  static const latencySettingKey = 'mic_latency_offset_ms';

  final CatalogRepository _repository;
  final LocalStorageService _storage;

  Future<LegacyImportResult> run() async {
    if (await _repository.getCatalogMeta(markerKey) == 'done') {
      return const LegacyImportResult(skipped: true);
    }

    final favorites = await _storage.getFavorites();
    for (final songId in favorites) {
      final existing = await _repository.getSong(songId);
      if (existing == null) {
        // Keep the favorite even if the song is no longer in the catalog.
        await _repository.upsertSong(
          Song(
            id: songId,
            title: 'Unknown song',
            artist: 'Unknown artist',
            genre: 'Pop',
            language: 'English',
            durationSeconds: 0,
            coverColor: 0xFF7657D5,
            isFeatured: false,
          ),
          licenseStatus: 'unverified',
        );
      }
      await _repository.addFavorite(songId);
    }

    final customSongs = await _storage.getCustomSongs();
    for (final song in customSongs) {
      await _repository.upsertSong(
        song,
        genre: song.genre,
        licenseStatus: 'unverified',
      );
    }

    final history = await _storage.getSingHistory();
    for (var i = 0; i < history.length; i++) {
      final entry = history[i];
      await _repository.addHistory(
        id: 'legacy-${entry.playedAt.millisecondsSinceEpoch}-$i',
        songId: entry.songId,
        mode: entry.mode,
        score: entry.score,
        pitchAccuracy: entry.pitchAccuracy,
        timingAccuracy: entry.timingAccuracy,
        stabilityBonus: entry.stabilityBonus,
        vibratoBonus: entry.vibratoBonus,
        playedAt: entry.playedAt,
      );
    }

    final latency = await _storage.getLatencyOffsetMs();
    await _repository.setSetting(latencySettingKey, '$latency');

    await _repository.setCatalogMeta(markerKey, 'done');
    return LegacyImportResult(
      favorites: favorites.length,
      customSongs: customSongs.length,
      history: history.length,
      latencyOffsetMs: latency,
    );
  }
}

class LegacyImportResult {
  const LegacyImportResult({
    this.skipped = false,
    this.favorites = 0,
    this.customSongs = 0,
    this.history = 0,
    this.latencyOffsetMs = 0,
  });

  final bool skipped;
  final int favorites;
  final int customSongs;
  final int history;
  final int latencyOffsetMs;
}
