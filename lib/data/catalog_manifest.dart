/// Versioned catalog manifest shared by the server and the local database.
///
/// Contract (also implemented by `get_catalog_manifest` in Supabase):
/// `GET /catalog/manifest?since=<version>` returns
/// `{ version, since, artists[], genres[], songs[], song_genres[],
///    lyrics[], audio_assets[], licenses[], tombstones[] }`.
class CatalogManifest {
  const CatalogManifest({
    required this.version,
    required this.since,
    this.artists = const [],
    this.genres = const [],
    this.songs = const [],
    this.songGenres = const [],
    this.lyrics = const [],
    this.audioAssets = const [],
    this.licenses = const [],
    this.tombstones = const [],
  });

  final int version;
  final int since;
  final List<Map<String, dynamic>> artists;
  final List<Map<String, dynamic>> genres;
  final List<Map<String, dynamic>> songs;
  final List<Map<String, dynamic>> songGenres;
  final List<Map<String, dynamic>> lyrics;
  final List<Map<String, dynamic>> audioAssets;
  final List<Map<String, dynamic>> licenses;
  final List<CatalogTombstone> tombstones;

  factory CatalogManifest.fromJson(Map<String, dynamic> json) {
    int asInt(Object? value) => value is num ? value.toInt() : 0;
    List<Map<String, dynamic>> rows(Object? value) => value is List
        ? value.whereType<Map>().map(Map<String, dynamic>.from).toList()
        : const [];

    return CatalogManifest(
      version: asInt(json['version']),
      since: asInt(json['since']),
      artists: rows(json['artists']),
      genres: rows(json['genres']),
      songs: rows(json['songs']),
      songGenres: rows(json['song_genres']),
      lyrics: rows(json['lyrics']),
      audioAssets: rows(json['audio_assets']),
      licenses: rows(json['licenses']),
      tombstones: rows(
        json['tombstones'],
      ).map(CatalogTombstone.fromJson).toList(),
    );
  }

  bool get hasChanges =>
      version > since &&
      (artists.isNotEmpty ||
          genres.isNotEmpty ||
          songs.isNotEmpty ||
          songGenres.isNotEmpty ||
          lyrics.isNotEmpty ||
          audioAssets.isNotEmpty ||
          licenses.isNotEmpty ||
          tombstones.isNotEmpty);

  int get rowCount =>
      artists.length +
      genres.length +
      songs.length +
      songGenres.length +
      lyrics.length +
      audioAssets.length +
      licenses.length +
      tombstones.length;
}

class CatalogTombstone {
  const CatalogTombstone({
    required this.entity,
    required this.entityId,
    required this.catalogVersion,
  });

  final String entity;
  final String entityId;
  final int catalogVersion;

  factory CatalogTombstone.fromJson(Map<String, dynamic> json) =>
      CatalogTombstone(
        entity: json['entity'] as String? ?? '',
        entityId: json['entity_id'] as String? ?? '',
        catalogVersion: (json['catalog_version'] as num?)?.toInt() ?? 0,
      );
}
