import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/services/supabase_service.dart';

void main() {
  final service = SupabaseService(null);

  test('offline catalog is searchable and filterable', () async {
    final songs = await service.getSongs(genre: 'OPM', search: 'dahan');

    expect(songs, hasLength(1));
    expect(songs.single.id, 'song-003');
  });

  test('offline catalog supports song details and pagination', () async {
    final songs = await service.getSongs(offset: 1, limit: 2);

    expect(songs.map((song) => song.id), ['song-002', 'song-003']);
    expect((await service.getSong('song-001'))?.title, 'Bituin');
    expect(await service.getSong('missing-song'), isNull);
  });
}
