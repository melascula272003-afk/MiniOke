import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/data/local/app_database.dart';
import 'package:minioke/data/local/database_provider.dart';
import 'package:minioke/models/song.dart';
import 'package:minioke/services/local_storage_service.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Song song(String id) => Song(
    id: id,
    title: 'Bituin',
    artist: 'Clara Sol',
    genre: 'OPM',
    language: 'Filipino',
    durationSeconds: 218,
    coverColor: 0xFF573F9E,
    isFeatured: false,
  );

  test('favorites provider reads and writes through the repository', () async {
    await container.read(catalogRepositoryProvider).upsertSong(song('song-1'));
    expect(await container.read(favoritesProvider.future), isEmpty);

    await container.read(favoritesProvider.notifier).toggle('song-1');

    expect(container.read(favoritesProvider).value, {'song-1'});
    expect(await container.read(catalogRepositoryProvider).favoriteIds(), {
      'song-1',
    });
  });

  test('history provider records and reloads sessions from SQLite', () async {
    await container.read(catalogRepositoryProvider).upsertSong(song('song-1'));
    await container.read(localSingHistoryProvider.future);

    await container
        .read(localSingHistoryProvider.notifier)
        .record(
          LocalSingSession(
            songId: 'song-1',
            songTitle: 'Bituin',
            songArtist: 'Clara Sol',
            score: 91,
            pitchAccuracy: 88,
            timingAccuracy: 84,
            stabilityBonus: 4,
            vibratoBonus: 2,
            mode: 'solo',
            playedAt: DateTime.utc(2026, 12, 14),
          ),
        );

    final sessions = container.read(localSingHistoryProvider).value!;
    expect(sessions, hasLength(1));
    expect(sessions.single.songTitle, 'Bituin');
    expect(sessions.single.songArtist, 'Clara Sol');
    expect(sessions.single.score, 91);
    expect(sessions.single.stabilityBonus, 4);
    expect(sessions.single.vibratoBonus, 2);
  });

  test('latency provider persists the clamped offset', () async {
    expect(await container.read(latencyOffsetProvider.future), 0);

    await container.read(latencyOffsetProvider.notifier).setOffset(999);

    expect(container.read(latencyOffsetProvider).value, 250);
    expect(
      await container
          .read(catalogRepositoryProvider)
          .getSetting('mic_latency_offset_ms'),
      '250',
    );
  });
}
