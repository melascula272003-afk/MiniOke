import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/data/catalog_manifest.dart';
import 'package:minioke/data/local/app_database.dart';
import 'package:minioke/data/local/legacy_data_migrator.dart';
import 'package:minioke/data/repositories/catalog_repository.dart';
import 'package:minioke/models/song.dart';
import 'package:minioke/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late CatalogRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = CatalogRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Song song(String id, String title, String artist, {String genre = 'OPM'}) =>
      Song(
        id: id,
        title: title,
        artist: artist,
        genre: genre,
        language: 'English',
        durationSeconds: 200,
        coverColor: 0xFF573F9E,
        isFeatured: false,
        bpm: 100,
        difficulty: SongDifficulty.normal(),
      );

  group('search', () {
    setUp(() async {
      await repo.upsertSong(song('s1', 'Bituin', 'Clara Sol'), genre: 'OPM');
      await repo.upsertSong(
        song('s2', 'Paper Skies', 'June Harbor'),
        genre: 'Pop',
      );
    });

    test('matches title, artist and is case-insensitive', () async {
      expect((await repo.searchSongs('bituin')).single.id, 's1');
      expect((await repo.searchSongs('CLARA')).single.id, 's1');
      expect((await repo.searchSongs('skies')).single.id, 's2');
    });

    test(
      'returns everything for an empty query and nothing for a miss',
      () async {
        expect(await repo.searchSongs('   '), hasLength(2));
        expect(await repo.searchSongs('zzzz'), isEmpty);
      },
    );

    test('strips FTS operators from user input', () async {
      expect(await repo.searchSongs('bituin" OR *'), hasLength(1));
      expect(await repo.searchSongs('NEAR('), isEmpty);
    });

    test('hydrates genre and artist back into the Song model', () async {
      final loaded = await repo.getSong('s1');
      expect(loaded!.artist, 'Clara Sol');
      expect(loaded.genre, 'OPM');
      expect(loaded.durationSeconds, 200);
    });
  });

  group('favorites and playlists', () {
    setUp(() async {
      await repo.upsertSong(song('s1', 'Bituin', 'Clara Sol'));
      await repo.upsertSong(song('s2', 'Paper Skies', 'June Harbor'));
    });

    test('toggle adds and removes, addFavorite is idempotent', () async {
      expect(await repo.toggleFavorite('s1'), {'s1'});
      await repo.addFavorite('s2');
      await repo.addFavorite('s2');
      expect(await repo.favoriteIds(), {'s1', 's2'});
      expect(await repo.toggleFavorite('s1'), {'s2'});
    });

    test('playlist add, reorder and remove', () async {
      final id = await repo.createPlaylist('Road trip');
      await repo.addToPlaylist(id, 's1');
      await repo.addToPlaylist(id, 's2');
      expect((await repo.playlistSongs(id)).map((s) => s.id), ['s1', 's2']);

      await repo.reorderPlaylist(id, ['s2', 's1']);
      expect((await repo.playlistSongs(id)).map((s) => s.id), ['s2', 's1']);

      await repo.removeFromPlaylist(id, 's2');
      expect((await repo.playlistSongs(id)).map((s) => s.id), ['s1']);
      expect(await repo.listPlaylists(), hasLength(1));
    });
  });

  group('manifest sync', () {
    Map<String, dynamic> manifestJson({
      int version = 1,
      bool tombstone = false,
    }) => {
      'version': version,
      'since': 0,
      'artists': [
        {'id': 'a1', 'name': 'Clara Sol'},
      ],
      'genres': [
        {'id': 'g1', 'name': 'OPM', 'slug': 'opm'},
      ],
      'songs': [
        {
          'id': 's1',
          'title': 'Bituin',
          'artist_id': 'a1',
          'duration_seconds': 218,
          'cover_color': 0xFF573F9E,
          'license_status': 'verified',
        },
      ],
      'song_genres': [
        {'song_id': 's1', 'genre_id': 'g1'},
      ],
      'lyrics': [
        {'id': 'l1', 'song_id': 's1', 'content': '[00:01.00]Sa ilalim ng gabi'},
      ],
      'audio_assets': [
        {
          'id': 'aa1',
          'song_id': 's1',
          'kind': 'instrumental',
          'storage_path': 's1/inst.m4a',
          'checksum_sha256': 'abc',
          'size_bytes': 100,
        },
      ],
      'licenses': [
        {
          'id': 'lic1',
          'song_id': 's1',
          'license_type': 'CC BY',
          'license_source': 'Jamendo',
          'rights_holder': 'Clara Sol',
          'status': 'verified',
        },
      ],
      'tombstones': tombstone
          ? [
              {
                'entity': 'songs',
                'entity_id': 's1',
                'catalog_version': version,
              },
            ]
          : <Map<String, dynamic>>[],
    };

    test(
      'applies a delta atomically and advances the stored version',
      () async {
        await repo.applyManifest(CatalogManifest.fromJson(manifestJson()));

        final loaded = await repo.getSong('s1');
        expect(loaded!.title, 'Bituin');
        expect(loaded.genre, 'OPM');
        expect(await repo.catalogVersion(), 1);
        expect(await repo.searchSongs('ilalim'), hasLength(1));
      },
    );

    test('tombstones remove rows and cascade', () async {
      await repo.applyManifest(CatalogManifest.fromJson(manifestJson()));
      await repo.applyManifest(
        CatalogManifest.fromJson(manifestJson(version: 2, tombstone: true)),
      );
      expect(await repo.getSong('s1'), isNull);
      expect(await repo.catalogVersion(), 2);
    });
  });

  group('legacy SharedPreferences migration', () {
    test('imports favorites, custom songs, history and latency once', () async {
      final custom = song('custom-1', 'My Song', 'Me');
      final session = LocalSingSession(
        songId: 'song-001',
        songTitle: 'Bituin',
        songArtist: 'Clara Sol',
        score: 88,
        pitchAccuracy: 80,
        timingAccuracy: 70,
        stabilityBonus: 5,
        vibratoBonus: 2,
        mode: 'solo',
        playedAt: DateTime.utc(2026, 12, 1),
      );
      SharedPreferences.setMockInitialValues({
        'minioke_favorite_song_ids': ['song-001', 'ghost-song'],
        'minioke_custom_songs': [jsonEncode(custom.toJson())],
        'minioke_local_sing_history': [jsonEncode(session.toJson())],
        'minioke_mic_latency_offset_ms': 120,
      });

      final migrator = LegacyDataMigrator(repo, LocalStorageService());
      final result = await migrator.run();

      expect(result.skipped, isFalse);
      expect(result.favorites, 2);
      expect(result.customSongs, 1);
      expect(result.history, 1);
      expect(result.latencyOffsetMs, 120);

      expect(await repo.favoriteIds(), containsAll(['song-001', 'ghost-song']));
      expect((await repo.getSong('ghost-song'))!.title, 'Unknown song');
      expect((await repo.getSong('custom-1'))!.title, 'My Song');
      expect((await repo.history()).single.score, 88);
      expect(await repo.getSetting('mic_latency_offset_ms'), '120');

      final second = await migrator.run();
      expect(second.skipped, isTrue);
      expect(await repo.history(), hasLength(1));
    });
  });
}
