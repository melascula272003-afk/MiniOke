import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/models/song.dart';
import 'package:minioke/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Characterization tests for [LocalStorageService] - these lock in the
/// current on-disk behaviour before the Phase 2 database migration.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorageService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = LocalStorageService();
  });

  Song song(String id) => Song(
    id: id,
    title: 'Title $id',
    artist: 'Artist $id',
    genre: 'OPM',
    language: 'Filipino',
    durationSeconds: 200,
    coverColor: 0xFF573F9E,
    isFeatured: false,
    bpm: 100,
    difficulty: SongDifficulty.normal(),
  );

  LocalSingSession session(String id, {int score = 80}) => LocalSingSession(
    songId: id,
    songTitle: 'Title $id',
    songArtist: 'Artist $id',
    score: score,
    pitchAccuracy: 75,
    timingAccuracy: 70,
    stabilityBonus: 5,
    vibratoBonus: 3,
    mode: 'solo',
    playedAt: DateTime.utc(2026, 12, 13, 12),
  );

  group('favorites', () {
    test('toggle adds then removes and persists across instances', () async {
      expect(await service.getFavorites(), isEmpty);

      var favorites = await service.toggleFavorite('song-001');
      expect(favorites, {'song-001'});

      favorites = await service.toggleFavorite('song-002');
      expect(favorites, {'song-001', 'song-002'});

      favorites = await service.toggleFavorite('song-001');
      expect(favorites, {'song-002'});

      expect(await LocalStorageService().getFavorites(), {'song-002'});
    });
  });

  group('sing history', () {
    test('stores newest first', () async {
      await service.addSingSession(session('a', score: 10));
      await service.addSingSession(session('b', score: 20));

      final history = await service.getSingHistory();
      expect(history.map((h) => h.songId), ['b', 'a']);
      expect(history.first.score, 20);
    });

    test('caps history at 50 entries', () async {
      for (var i = 0; i < 55; i++) {
        await service.addSingSession(session('song-$i', score: i));
      }

      final history = await service.getSingHistory();
      expect(history, hasLength(50));
      expect(history.first.songId, 'song-54');
      expect(history.last.songId, 'song-5');
    });

    test('ignores malformed entries instead of throwing', () async {
      SharedPreferences.setMockInitialValues({
        'minioke_local_sing_history': ['not json', '{"songId":"ok"}'],
      });

      final history = await LocalStorageService().getSingHistory();
      expect(history, hasLength(1));
      expect(history.single.songId, 'ok');
    });
  });

  group('custom songbook', () {
    test('adds, replaces by id and removes', () async {
      await service.addCustomSong(song('custom-1'));
      await service.addCustomSong(song('custom-2'));
      var songs = await service.getCustomSongs();
      expect(songs.map((s) => s.id), ['custom-2', 'custom-1']);

      await service.addCustomSong(song('custom-1'));
      songs = await service.getCustomSongs();
      expect(songs.map((s) => s.id), ['custom-1', 'custom-2']);
      expect(songs, hasLength(2));

      songs = await service.removeCustomSong('custom-2');
      expect(songs.map((s) => s.id), ['custom-1']);
    });
  });

  group('latency offset', () {
    test('clamps to -250..250 ms and persists', () async {
      expect(await service.getLatencyOffsetMs(), 0);
      expect(await service.setLatencyOffsetMs(999), 250);
      expect(await service.setLatencyOffsetMs(-999), -250);
      expect(await LocalStorageService().getLatencyOffsetMs(), -250);
    });
  });

  group('backup export/import', () {
    test('round-trips favorites, latency, history and custom songs', () async {
      await service.toggleFavorite('song-003');
      await service.setLatencyOffsetMs(120);
      await service.addSingSession(session('song-003'));
      await service.addCustomSong(song('custom-9'));

      final backup = await service.exportBackupJson();
      expect(backup, contains('"version":1'));

      SharedPreferences.setMockInitialValues({});
      final fresh = LocalStorageService();
      await fresh.importBackupJson(backup);

      expect(await fresh.getFavorites(), {'song-003'});
      expect(await fresh.getLatencyOffsetMs(), 120);
      expect((await fresh.getSingHistory()).single.songId, 'song-003');
      expect((await fresh.getCustomSongs()).single.id, 'custom-9');
    });

    test('rejects non-object JSON', () async {
      await expectLater(
        service.importBackupJson('[]'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
