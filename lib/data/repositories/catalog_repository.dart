import 'package:drift/drift.dart';

import '../../models/song.dart';
import '../catalog_manifest.dart';
import '../local/app_database.dart';

/// Local-first data access. UI code talks to this repository, never to drift
/// tables directly, so the storage engine can be swapped or mocked.
class CatalogRepository {
  CatalogRepository(this._db);

  final AppDatabase _db;

  // -------------------------------------------------------------------------
  // Songs & search
  // -------------------------------------------------------------------------

  Future<void> upsertSong(
    Song song, {
    String? genre,
    String licenseStatus = 'unverified',
  }) async {
    await _db.transaction(() async {
      final artistId = _slugId('artist', song.artist);
      await _db
          .into(_db.artists)
          .insertOnConflictUpdate(
            ArtistsCompanion.insert(id: artistId, name: song.artist),
          );
      await _db
          .into(_db.songs)
          .insertOnConflictUpdate(
            SongsCompanion.insert(
              id: song.id,
              title: song.title,
              artistId: artistId,
              language: Value(song.language),
              bpm: Value(song.bpm),
              durationMs: Value(song.durationSeconds * 1000),
              difficulty: Value(song.difficulty?.label.toLowerCase()),
              coverUrl: Value(song.coverUrl),
              coverColor: Value(song.coverColor),
              isFeatured: Value(song.isFeatured),
              licenseStatus: Value(licenseStatus),
              updatedAt: Value(DateTime.now()),
            ),
          );
      if (genre != null && genre.isNotEmpty) {
        final genreId = _slugId('genre', genre);
        await _db
            .into(_db.genres)
            .insertOnConflictUpdate(
              GenresCompanion.insert(
                id: genreId,
                name: genre,
                slug: genre.toLowerCase().replaceAll(
                  RegExp(r'[^a-z0-9]+'),
                  '-',
                ),
              ),
            );
        await _db
            .into(_db.songGenres)
            .insertOnConflictUpdate(
              SongGenresCompanion.insert(songId: song.id, genreId: genreId),
            );
      }
      await _indexSong(song.id);
    });
  }

  Future<Song?> getSong(String id) async {
    final rows = await _songRows(ids: [id]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Song>> listSongs({int limit = 50, int offset = 0}) =>
      _songRows(limit: limit, offset: offset);

  Future<int> songCount() async {
    final count = _db.songs.id.count();
    final row = await (_db.selectOnly(
      _db.songs,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  /// Full-text search with a LIKE fallback when the SQLite build has no FTS5.
  Future<List<Song>> searchSongs(
    String query, {
    int limit = 50,
    int offset = 0,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return listSongs(limit: limit, offset: offset);

    if (_db.ftsAvailable) {
      final ftsQuery = _toFtsQuery(trimmed);
      if (ftsQuery.isNotEmpty) {
        try {
          final matches = await _db
              .customSelect(
                'SELECT song_id FROM song_search '
                'WHERE song_search MATCH ? ORDER BY bm25(song_search) '
                'LIMIT ? OFFSET ?',
                variables: [
                  Variable<String>(ftsQuery),
                  Variable<int>(limit),
                  Variable<int>(offset),
                ],
                readsFrom: {_db.songs},
              )
              .get();
          return await _songRows(
            ids: matches.map((r) => r.read<String>('song_id')).toList(),
          );
        } catch (_) {
          // Fall through to LIKE on malformed FTS input.
        }
      }
    }

    final pattern = '%${trimmed.replaceAll(RegExp(r'[%_]'), '')}%';
    final matching =
        await (_db.select(_db.songs).join([
                innerJoin(
                  _db.artists,
                  _db.artists.id.equalsExp(_db.songs.artistId),
                ),
              ])
              ..where(
                _db.songs.title.like(pattern) | _db.artists.name.like(pattern),
              )
              ..limit(limit, offset: offset))
            .get();
    return _hydrate(matching);
  }

  Future<void> rebuildSearchIndex() async {
    if (!_db.ftsAvailable) return;
    await _db.customStatement('DELETE FROM song_search');
    await _db.customStatement('''
      INSERT INTO song_search (song_id, title, artist, lyrics)
      SELECT s.id, s.title, a.name,
             coalesce((SELECT group_concat(l.content, ' ') FROM lyrics l
                       WHERE l.song_id = s.id), '')
      FROM songs s JOIN artists a ON a.id = s.artist_id
    ''');
  }

  Future<void> _indexSong(String songId) async {
    if (!_db.ftsAvailable) return;
    await _db.customStatement('DELETE FROM song_search WHERE song_id = ?', [
      songId,
    ]);
    await _db.customStatement(
      '''
      INSERT INTO song_search (song_id, title, artist, lyrics)
      SELECT s.id, s.title, a.name,
             coalesce((SELECT group_concat(l.content, ' ') FROM lyrics l
                       WHERE l.song_id = s.id), '')
      FROM songs s JOIN artists a ON a.id = s.artist_id
      WHERE s.id = ?
    ''',
      [songId],
    );
  }

  static String _toFtsQuery(String input) {
    final tokens = input
        .split(RegExp(r'\s+'))
        .map((t) => t.replaceAll(RegExp(r'[^A-Za-z0-9\u00C0-\uFFFF]'), ''))
        .where((t) => t.isNotEmpty)
        .map((t) => '"$t"*')
        .toList();
    // OR so multi-word queries match any token; bm25 still ranks best matches.
    return tokens.join(' OR ');
  }

  Future<List<Song>> _songRows({
    List<String>? ids,
    int? limit,
    int offset = 0,
  }) async {
    if (ids != null && ids.isEmpty) return const [];
    final query = _db.select(_db.songs).join([
      innerJoin(_db.artists, _db.artists.id.equalsExp(_db.songs.artistId)),
    ]);
    if (ids != null) query.where(_db.songs.id.isIn(ids));
    if (limit != null) query.limit(limit, offset: offset);
    final rows = await query.get();
    final songs = await _hydrate(rows);
    if (ids == null) return songs;
    final byId = {for (final s in songs) s.id: s};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  Future<List<Song>> _hydrate(List<TypedResult> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.readTable(_db.songs).id).toList();
    final genreRows = await (_db.select(_db.songGenres).join([
      innerJoin(_db.genres, _db.genres.id.equalsExp(_db.songGenres.genreId)),
    ])..where(_db.songGenres.songId.isIn(ids))).get();
    final genreBySong = <String, String>{};
    for (final row in genreRows) {
      genreBySong.putIfAbsent(
        row.readTable(_db.songGenres).songId,
        () => row.readTable(_db.genres).name,
      );
    }
    return rows.map((row) {
      final song = row.readTable(_db.songs);
      final artist = row.readTable(_db.artists);
      return Song(
        id: song.id,
        title: song.title,
        artist: artist.name,
        genre: genreBySong[song.id] ?? 'Pop',
        language: song.language,
        durationSeconds: song.durationMs ~/ 1000,
        coverColor: song.coverColor ?? 0xFF7657D5,
        coverUrl: song.coverUrl,
        isFeatured: song.isFeatured,
        bpm: song.bpm,
        difficulty: SongDifficultyExt.fromString(song.difficulty ?? 'normal'),
      );
    }).toList();
  }

  // -------------------------------------------------------------------------
  // Favorites
  // -------------------------------------------------------------------------

  Future<Set<String>> favoriteIds() async {
    final rows = await _db.select(_db.favorites).get();
    return rows.map((r) => r.songId).toSet();
  }

  Stream<Set<String>> watchFavoriteIds() => _db
      .select(_db.favorites)
      .watch()
      .map((rows) => rows.map((r) => r.songId).toSet());

  /// Idempotent favorite insert (used by the legacy prefs importer and sync).
  Future<void> addFavorite(String songId, {DateTime? createdAt}) async {
    await _db
        .into(_db.favorites)
        .insert(
          FavoritesCompanion.insert(
            songId: songId,
            createdAt: Value(createdAt ?? DateTime.now()),
            updatedAt: Value(createdAt ?? DateTime.now()),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<Set<String>> toggleFavorite(String songId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.favorites,
      )..where((t) => t.songId.equals(songId))).getSingleOrNull();
      if (existing != null) {
        await (_db.delete(
          _db.favorites,
        )..where((t) => t.songId.equals(songId))).go();
        await _queue(entity: 'favorite', entityId: songId, op: 'delete');
      } else {
        await _db
            .into(_db.favorites)
            .insert(FavoritesCompanion.insert(songId: songId));
        await _queue(entity: 'favorite', entityId: songId, op: 'upsert');
      }
      return favoriteIds();
    });
  }

  // -------------------------------------------------------------------------
  // Playlists
  // -------------------------------------------------------------------------

  Future<String> createPlaylist(String name) async {
    final id = 'pl-${DateTime.now().microsecondsSinceEpoch}';
    await _db
        .into(_db.playlists)
        .insert(PlaylistsCompanion.insert(id: id, name: name));
    await _queue(entity: 'playlist', entityId: id, op: 'upsert');
    return id;
  }

  Future<List<PlaylistRow>> listPlaylists() => _db.select(_db.playlists).get();

  Future<void> addToPlaylist(String playlistId, String songId) async {
    await _db.transaction(() async {
      final maxPos = await _db
          .customSelect(
            'SELECT coalesce(max(position), -1) AS p FROM playlist_items '
            'WHERE playlist_id = ?',
            variables: [Variable<String>(playlistId)],
          )
          .getSingle()
          .then((row) => row.read<int>('p'));
      await _db
          .into(_db.playlistItems)
          .insertOnConflictUpdate(
            PlaylistItemsCompanion.insert(
              playlistId: playlistId,
              songId: songId,
              position: maxPos + 1,
            ),
          );
      await _queue(
        entity: 'playlist_item',
        entityId: '$playlistId:$songId',
        op: 'upsert',
      );
    });
  }

  Future<void> removeFromPlaylist(String playlistId, String songId) async {
    await (_db.delete(_db.playlistItems)..where(
          (t) => t.playlistId.equals(playlistId) & t.songId.equals(songId),
        ))
        .go();
    await _queue(
      entity: 'playlist_item',
      entityId: '$playlistId:$songId',
      op: 'delete',
    );
  }

  Future<void> reorderPlaylist(String playlistId, List<String> songIds) async {
    await _db.transaction(() async {
      for (var i = 0; i < songIds.length; i++) {
        await (_db.update(_db.playlistItems)..where(
              (t) =>
                  t.playlistId.equals(playlistId) & t.songId.equals(songIds[i]),
            ))
            .write(PlaylistItemsCompanion(position: Value(i)));
      }
      await _queue(entity: 'playlist', entityId: playlistId, op: 'reorder');
    });
  }

  Future<List<Song>> playlistSongs(String playlistId) async {
    final items =
        await (_db.select(_db.playlistItems)
              ..where((t) => t.playlistId.equals(playlistId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return _songRows(ids: items.map((i) => i.songId).toList());
  }

  // -------------------------------------------------------------------------
  // History, recordings, downloads
  // -------------------------------------------------------------------------

  Future<void> addHistory({
    required String songId,
    String? id,
    String mode = 'solo',
    int score = 0,
    double pitchAccuracy = 0,
    double timingAccuracy = 0,
    double stabilityBonus = 0,
    double vibratoBonus = 0,
    int durationMs = 0,
    DateTime? playedAt,
  }) async {
    final entryId = id ?? 'hist-${DateTime.now().microsecondsSinceEpoch}';
    await _db
        .into(_db.history)
        .insert(
          HistoryCompanion.insert(
            id: entryId,
            songId: songId,
            mode: Value(mode),
            score: Value(score),
            pitchAccuracy: Value(pitchAccuracy),
            timingAccuracy: Value(timingAccuracy),
            stabilityBonus: Value(stabilityBonus),
            vibratoBonus: Value(vibratoBonus),
            durationMs: Value(durationMs),
            playedAt: Value(playedAt ?? DateTime.now()),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<List<SingHistoryRow>> history({int limit = 50}) =>
      (_db.select(_db.history)
            ..orderBy([(t) => OrderingTerm.desc(t.playedAt)])
            ..limit(limit))
          .get();

  Future<void> addRecording({
    required String id,
    required String songId,
    required String filePath,
    String mimeType = 'audio/mp4',
    int durationMs = 0,
  }) async {
    await _db
        .into(_db.recordings)
        .insert(
          RecordingsCompanion.insert(
            id: id,
            songId: songId,
            filePath: filePath,
            mimeType: Value(mimeType),
            durationMs: Value(durationMs),
          ),
        );
  }

  Future<List<RecordingRow>> recordings() => _db.select(_db.recordings).get();

  Future<void> enqueueDownload({
    required String id,
    required String songId,
    required String assetId,
  }) async {
    await _db
        .into(_db.downloadJobs)
        .insertOnConflictUpdate(
          DownloadJobsCompanion.insert(
            id: id,
            songId: songId,
            assetId: assetId,
          ),
        );
  }

  Future<void> updateDownload(
    String id, {
    String? state,
    int? bytesTotal,
    int? bytesDone,
    int? attempts,
    DateTime? nextRetryAt,
    bool clearRetryAt = false,
    String? error,
  }) async {
    await (_db.update(_db.downloadJobs)..where((t) => t.id.equals(id))).write(
      DownloadJobsCompanion(
        state: state == null ? const Value.absent() : Value(state),
        bytesTotal: bytesTotal == null
            ? const Value.absent()
            : Value(bytesTotal),
        bytesDone: bytesDone == null ? const Value.absent() : Value(bytesDone),
        attempts: attempts == null ? const Value.absent() : Value(attempts),
        nextRetryAt: clearRetryAt
            ? const Value(null)
            : nextRetryAt == null
            ? const Value.absent()
            : Value(nextRetryAt),
        error: error == null ? const Value.absent() : Value(error),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<DownloadJobRow>> downloads() =>
      _db.select(_db.downloadJobs).get();

  Future<DownloadJobRow?> downloadJob(String id) => (_db.select(
    _db.downloadJobs,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<DownloadJobRow?> nextPendingDownload({DateTime? now}) {
    final current = now ?? DateTime.now();
    return (_db.select(_db.downloadJobs)
          ..where(
            (t) =>
                t.state.isIn(['queued', 'running', 'paused']) |
                (t.state.equals('failed') &
                    t.nextRetryAt.isNotNull() &
                    t.nextRetryAt.isSmallerOrEqualValue(current)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> deleteDownloadJob(String id) =>
      (_db.delete(_db.downloadJobs)..where((t) => t.id.equals(id))).go();

  Future<AudioAssetRow?> getAudioAsset(String id) => (_db.select(
    _db.audioAssets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<DownloadJobRow>> completedDownloadsOldestFirst() =>
      (_db.select(_db.downloadJobs)
            ..where((t) => t.state.equals('completed'))
            ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)]))
          .get();

  // -------------------------------------------------------------------------
  // Settings & catalog metadata
  // -------------------------------------------------------------------------

  Future<String?> getSetting(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<String?> getCatalogMeta(String key) async {
    final row = await (_db.select(
      _db.catalogMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setCatalogMeta(String key, String value) => _db
      .into(_db.catalogMeta)
      .insertOnConflictUpdate(
        CatalogMetaCompanion.insert(key: key, value: value),
      );

  Future<int> catalogVersion() async =>
      int.tryParse(await getCatalogMeta('catalog_version') ?? '') ?? 0;

  // -------------------------------------------------------------------------
  // Manifest sync
  // -------------------------------------------------------------------------

  /// Applies a manifest delta atomically and advances the stored version.
  Future<void> applyManifest(CatalogManifest manifest) async {
    await _db.transaction(() async {
      for (final artist in manifest.artists) {
        await _db
            .into(_db.artists)
            .insertOnConflictUpdate(
              ArtistsCompanion.insert(
                id: artist['id'] as String,
                name: artist['name'] as String? ?? 'Unknown',
                sortName: Value(artist['sort_name'] as String?),
              ),
            );
      }
      for (final genre in manifest.genres) {
        await _db
            .into(_db.genres)
            .insertOnConflictUpdate(
              GenresCompanion.insert(
                id: genre['id'] as String,
                name: genre['name'] as String? ?? 'Unknown',
                slug: genre['slug'] as String? ?? genre['id'] as String,
              ),
            );
      }
      for (final song in manifest.songs) {
        await _db
            .into(_db.songs)
            .insertOnConflictUpdate(
              SongsCompanion(
                id: Value(song['id'] as String),
                title: Value(song['title'] as String? ?? 'Unknown'),
                artistId: Value(song['artist_id'] as String),
                album: Value(song['album'] as String?),
                language: Value(song['language'] as String? ?? 'English'),
                bpm: Value((song['bpm'] as num?)?.toInt()),
                musicalKey: Value(song['musical_key'] as String?),
                durationMs: Value(
                  (song['duration_seconds'] as num? ?? 0).toInt() * 1000,
                ),
                difficulty: Value(song['difficulty'] as String?),
                coverUrl: Value(song['cover_url'] as String?),
                coverColor: Value((song['cover_color'] as num?)?.toInt()),
                isFeatured: Value(song['is_featured'] as bool? ?? false),
                source: Value(song['source'] as String?),
                sourceTrackId: Value(song['source_track_id'] as String?),
                licenseStatus: Value(
                  song['license_status'] as String? ?? 'unverified',
                ),
                updatedAt: Value(DateTime.now()),
              ),
            );
      }
      for (final link in manifest.songGenres) {
        await _db
            .into(_db.songGenres)
            .insertOnConflictUpdate(
              SongGenresCompanion.insert(
                songId: link['song_id'] as String,
                genreId: link['genre_id'] as String,
              ),
            );
      }
      for (final lyric in manifest.lyrics) {
        await _db
            .into(_db.lyrics)
            .insertOnConflictUpdate(
              LyricsCompanion.insert(
                id: lyric['id'] as String,
                songId: lyric['song_id'] as String,
                content: lyric['content'] as String? ?? '',
                format: Value(lyric['format'] as String? ?? 'lrc'),
                language: Value(lyric['language'] as String?),
                offsetMs: Value((lyric['offset_ms'] as num? ?? 0).toInt()),
                licenseId: Value(lyric['license_id'] as String?),
                attribution: Value(lyric['attribution'] as String?),
                hasWordTiming: Value(
                  lyric['has_word_timing'] as bool? ?? false,
                ),
              ),
            );
      }
      for (final asset in manifest.audioAssets) {
        await _db
            .into(_db.audioAssets)
            .insertOnConflictUpdate(
              AudioAssetsCompanion.insert(
                id: asset['id'] as String,
                songId: asset['song_id'] as String,
                kind: asset['kind'] as String? ?? 'instrumental',
                storagePath: asset['storage_path'] as String? ?? '',
                checksumSha256: asset['checksum_sha256'] as String? ?? '',
                url: Value(asset['url'] as String?),
                mimeType: asset['mime_type'] as String? ?? 'audio/mp4',
                bitrate: Value((asset['bitrate'] as num?)?.toInt()),
                sizeBytes: Value((asset['size_bytes'] as num? ?? 0).toInt()),
                durationMs: Value((asset['duration_ms'] as num? ?? 0).toInt()),
                sampleRate: Value((asset['sample_rate'] as num?)?.toInt()),
                channels: Value((asset['channels'] as num?)?.toInt()),
                isDownloadable: Value(
                  asset['is_downloadable'] as bool? ?? true,
                ),
              ),
            );
      }
      for (final license in manifest.licenses) {
        await _db
            .into(_db.licenses)
            .insertOnConflictUpdate(
              LicensesCompanion.insert(
                id: license['id'] as String,
                songId: license['song_id'] as String,
                licenseType: license['license_type'] as String? ?? 'unknown',
                licenseSource:
                    license['license_source'] as String? ?? 'unknown',
                rightsHolder: license['rights_holder'] as String? ?? 'unknown',
                proofUrl: Value(license['proof_url'] as String?),
                licenseIdExternal: Value(
                  license['license_id_external'] as String?,
                ),
                attributionText: Value(license['attribution_text'] as String?),
                allowsCommercial: Value(
                  license['allows_commercial'] as bool? ?? false,
                ),
                allowsDerivatives: Value(
                  license['allows_derivatives'] as bool? ?? false,
                ),
                status: Value(license['status'] as String? ?? 'unverified'),
              ),
            );
      }
      for (final tombstone in manifest.tombstones) {
        switch (tombstone.entity) {
          case 'songs':
            await (_db.delete(
              _db.songs,
            )..where((t) => t.id.equals(tombstone.entityId))).go();
          case 'lyrics':
            await (_db.delete(
              _db.lyrics,
            )..where((t) => t.id.equals(tombstone.entityId))).go();
          case 'audio_assets':
            await (_db.delete(
              _db.audioAssets,
            )..where((t) => t.id.equals(tombstone.entityId))).go();
          case 'licenses':
            await (_db.delete(
              _db.licenses,
            )..where((t) => t.id.equals(tombstone.entityId))).go();
        }
      }
      await setCatalogMeta('catalog_version', '${manifest.version}');
    });
    await rebuildSearchIndex();
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  Future<void> _queue({
    required String entity,
    required String entityId,
    required String op,
  }) async {
    await _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: entity,
            entityId: entityId,
            op: op,
            payload: '{}',
          ),
        );
  }

  static String _slugId(String prefix, String value) =>
      '$prefix-${value.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}';
}
