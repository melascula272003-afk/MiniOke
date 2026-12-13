import 'package:drift/drift.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Catalog tables
// ---------------------------------------------------------------------------

@DataClassName('ArtistRow')
class Artists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get sortName => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GenreRow')
class Genres extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get slug => text().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SongRow')
class Songs extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artistId =>
      text().references(Artists, #id, onDelete: KeyAction.cascade)();
  TextColumn get album => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('English'))();
  IntColumn get bpm => integer().nullable()();
  TextColumn get musicalKey => text().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  TextColumn get difficulty => text().nullable()();
  TextColumn get coverUrl => text().nullable()();
  IntColumn get coverColor => integer().nullable()();
  BoolColumn get isFeatured => boolean().withDefault(const Constant(false))();
  TextColumn get source => text().nullable()();
  TextColumn get sourceTrackId => text().nullable()();
  TextColumn get licenseStatus =>
      text().withDefault(const Constant('unverified'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SongGenreRow')
class SongGenres extends Table {
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();
  TextColumn get genreId =>
      text().references(Genres, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {songId, genreId};
}

@DataClassName('LyricRow')
class Lyrics extends Table {
  TextColumn get id => text()();
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();
  TextColumn get format => text().withDefault(const Constant('lrc'))();
  TextColumn get language => text().nullable()();
  TextColumn get content => text()();
  IntColumn get offsetMs => integer().withDefault(const Constant(0))();
  TextColumn get licenseId => text().nullable()();
  TextColumn get attribution => text().nullable()();
  BoolColumn get hasWordTiming =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AudioAssetRow')
class AudioAssets extends Table {
  TextColumn get id => text()();
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();

  /// instrumental | guide_vocal | preview | full
  TextColumn get kind => text()();
  TextColumn get storagePath => text()();
  TextColumn get url => text().nullable()();
  TextColumn get mimeType => text()();
  IntColumn get bitrate => integer().nullable()();
  TextColumn get checksumSha256 => text()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get sampleRate => integer().nullable()();
  IntColumn get channels => integer().nullable()();
  BoolColumn get isDownloadable =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LicenseRow')
class Licenses extends Table {
  TextColumn get id => text()();
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();
  TextColumn get licenseType => text()();
  TextColumn get licenseSource => text()();
  TextColumn get rightsHolder => text()();
  TextColumn get proofUrl => text().nullable()();
  TextColumn get licenseIdExternal => text().nullable()();
  TextColumn get attributionText => text().nullable()();
  BoolColumn get allowsCommercial =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get allowsDerivatives =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get verifiedAt => dateTime().nullable()();

  /// unverified | verified | rejected
  TextColumn get status => text().withDefault(const Constant('unverified'))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// User data tables
// ---------------------------------------------------------------------------

@DataClassName('FavoriteRow')
class Favorites extends Table {
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {songId};
}

@DataClassName('PlaylistRow')
class Playlists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get coverUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get serverId => text().nullable()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlaylistItemRow')
class PlaylistItems extends Table {
  TextColumn get playlistId =>
      text().references(Playlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get songId =>
      text().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {playlistId, songId};
}

@DataClassName('SingHistoryRow')
class History extends Table {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get mode => text().withDefault(const Constant('solo'))();
  IntColumn get score => integer().withDefault(const Constant(0))();
  RealColumn get pitchAccuracy => real().withDefault(const Constant(0))();
  RealColumn get timingAccuracy => real().withDefault(const Constant(0))();
  RealColumn get stabilityBonus => real().withDefault(const Constant(0))();
  RealColumn get vibratoBonus => real().withDefault(const Constant(0))();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecordingRow')
class Recordings extends Table {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get filePath => text()();
  TextColumn get mimeType => text().withDefault(const Constant('audio/mp4'))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get serverId => text().nullable()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DownloadJobRow')
class DownloadJobs extends Table {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get assetId => text()();

  /// queued | running | paused | completed | failed
  TextColumn get state => text().withDefault(const Constant('queued'))();
  IntColumn get bytesTotal => integer().withDefault(const Constant(0))();
  IntColumn get bytesDone => integer().withDefault(const Constant(0))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Infrastructure tables
// ---------------------------------------------------------------------------

@DataClassName('CatalogMetaRow')
class CatalogMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Artists,
    Genres,
    Songs,
    SongGenres,
    Lyrics,
    AudioAssets,
    Licenses,
    Favorites,
    Playlists,
    PlaylistItems,
    History,
    Recordings,
    DownloadJobs,
    CatalogMeta,
    SyncOutbox,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _ensureSearchIndex();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _ensureSearchIndex();
    },
  );

  /// FTS5 index over title/artist/lyrics. Contentless (managed by the
  /// repository) so it can index the joined artist name. If the SQLite build
  /// has no FTS5 the repository falls back to LIKE search.
  Future<void> _ensureSearchIndex() async {
    try {
      await customStatement('''
        CREATE VIRTUAL TABLE IF NOT EXISTS song_search USING fts5(
          song_id UNINDEXED,
          title,
          artist,
          lyrics,
          tokenize = 'unicode61 remove_diacritics 2'
        )
      ''');
      ftsAvailable = true;
    } catch (_) {
      ftsAvailable = false;
    }
  }

  /// Set during [migration]; false when the SQLite build lacks FTS5.
  bool ftsAvailable = false;

  @override
  Future<void> close() async {
    await super.close();
  }
}
