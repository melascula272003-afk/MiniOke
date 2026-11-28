import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../data/sample_songs.dart';
import '../providers/auth_provider.dart';
import '../models/user_profile.dart';
import '../models/rank.dart';
import '../models/song.dart';
import '../models/room.dart';
import '../models/match.dart';
import '../models/leaderboard_entry.dart';

class SupabaseService {
  final SupabaseClient? _supabaseClient;

  SupabaseService(this._supabaseClient);

  bool get isConfigured => _supabaseClient != null;

  SupabaseClient get _client {
    final client = _supabaseClient;
    if (client == null) {
      throw StateError('Connect Supabase to use this feature.');
    }
    return client;
  }

  // ============ PROFILES ============
  Future<UserProfile> getUserProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserProfile.fromJson(data);
  }

  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    await _client.from('profiles').update(updates).eq('id', userId);
  }

  Future<UserProfile> ensureProfile({
    required String userId,
    required String username,
    String? displayName,
    String? avatarUrl,
    String region = 'PH',
  }) async {
    final existing = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (existing != null) {
      return UserProfile.fromJson(existing);
    }

    await _client.from('profiles').insert({
      'id': userId,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'region': region,
    });

    final created = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserProfile.fromJson(created);
  }

  Future<bool> isUsernameTaken(String username) async {
    final result = await _client
        .from('profiles')
        .select('id')
        .eq('username', username)
        .limit(1);
    return result.isNotEmpty;
  }

  // ============ RANKS ============
  Future<Rank> getUserRank(String userId) async {
    final data = await _client
        .from('ranks')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (data == null) {
      if (_client.auth.currentUser?.id != userId) {
        throw StateError('Rank not found for this user.');
      }
      final rankData = await _client.rpc('get_or_create_user_rank');
      if (rankData is! Map) {
        throw StateError('The rank service returned an invalid response.');
      }
      return Rank.fromJson(Map<String, dynamic>.from(rankData));
    }

    return Rank.fromJson(data);
  }

  Future<Season> getCurrentSeason() async {
    final data = await _client
        .from('seasons')
        .select()
        .eq('is_active', true)
        .order('number', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) {
      throw Exception('No active season found');
    }
    return Season.fromJson(data);
  }

  Future<List<LeaderboardEntry>> getLeaderboard({
    required String seasonId,
    required String scope,
    String? scopeValue,
    int limit = 100,
  }) async {
    final baseQuery = _client
        .from('leaderboards')
        .select('*, profiles!inner(username, avatar_url)')
        .eq('season_id', seasonId)
        .eq('scope', scope);
    final filteredQuery = scopeValue == null
        ? baseQuery
        : baseQuery.eq('scope_value', scopeValue);
    final data = await filteredQuery.order('rank_position').limit(limit);
    return data
        .map(
          (e) => LeaderboardEntry(
            rankPosition: e['rank_position'],
            userId: e['user_id'],
            username: e['profiles']['username'],
            avatarUrl: e['profiles']['avatar_url'],
            mmr: e['mmr'],
            tier: RankTierExt.fromString(e['tier']),
            division: e['division'],
          ),
        )
        .toList();
  }

  // ============ SONGS ============
  Future<List<Song>> getSongs({
    String? genre,
    String? language,
    String? difficulty,
    bool? featured,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    if (_supabaseClient == null) {
      Iterable<Song> songs = sampleSongs;
      if (genre != null) {
        songs = songs.where(
          (song) => song.genre.toLowerCase() == genre.toLowerCase(),
        );
      }
      if (language != null) {
        songs = songs.where(
          (song) => song.language.toLowerCase() == language.toLowerCase(),
        );
      }
      if (difficulty != null) {
        songs = songs.where(
          (song) =>
              song.difficulty?.label.toLowerCase() == difficulty.toLowerCase(),
        );
      }
      if (featured != null) {
        songs = songs.where((song) => song.isFeatured == featured);
      }
      if (search != null && search.isNotEmpty) {
        final term = search.toLowerCase();
        songs = songs.where(
          (song) =>
              song.title.toLowerCase().contains(term) ||
              song.artist.toLowerCase().contains(term),
        );
      }
      return songs.skip(offset).take(limit).toList();
    }

    var query = _client.from('songs').select();

    if (genre != null) query = query.eq('genre', genre);
    if (language != null) query = query.eq('language', language);
    if (difficulty != null) query = query.eq('difficulty', difficulty);
    if (featured != null) query = query.eq('is_featured', featured);
    if (search != null && search.isNotEmpty) {
      query = query.or('title.ilike.%$search%,artist.ilike.%$search%');
    }

    final data = await query.order('title').range(offset, offset + limit - 1);

    return data.map((e) => Song.fromJson(e)).toList();
  }

  Future<Song?> getSong(String id) async {
    if (_supabaseClient == null) {
      for (final song in sampleSongs) {
        if (song.id == id) return song;
      }
      return null;
    }

    final data = await _client
        .from('songs')
        .select()
        .eq('id', id)
        .maybeSingle();
    return data != null ? Song.fromJson(data) : null;
  }

  // ============ ROOMS ============
  Future<Room> createRoom({
    required String hostId,
    required String songId,
    required RoomType type,
    int maxPlayers = 2,
    RoomSettings? settings,
  }) async {
    final data = await _client.rpc(
      'create_room',
      params: {
        'p_host_id': hostId,
        'p_song_id': songId,
        'p_type': type.value,
        'p_max_players': maxPlayers,
        'p_settings': settings != null
            ? {
                'bestOf': settings.bestOf,
                'allowSpectators': settings.allowSpectators,
                'practiceMode': settings.practiceMode,
                'extra': settings.extra,
              }
            : {},
      },
    );

    if (data is! Map) {
      throw StateError('The room service returned an invalid response.');
    }
    return Room.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Room?> getRoom(String id) async {
    final data = await _client
        .from('rooms')
        .select()
        .eq('id', id)
        .maybeSingle();
    return data != null ? Room.fromJson(data) : null;
  }

  Future<Room?> getRoomByCode(String code) async {
    final data = await _client
        .from('rooms')
        .select()
        .eq('code', code)
        .maybeSingle();
    return data != null ? Room.fromJson(data) : null;
  }

  Future<List<Room>> getActiveRooms({RoomType? type, int limit = 20}) async {
    final baseQuery = _client
        .from('rooms')
        .select()
        .filter('state', 'in', '("waiting","countdown")');
    final filteredQuery = type == null
        ? baseQuery
        : baseQuery.eq('type', type.value);

    final data = await filteredQuery
        .order('created_at', ascending: false)
        .limit(limit);
    return data.map((e) => Room.fromJson(e)).toList();
  }

  Future<void> joinRoom(String roomId, int slot) async {
    await _client.rpc(
      'join_room',
      params: {'p_room_id': roomId, 'p_slot': slot},
    );
  }

  Future<void> leaveRoom(String roomId, String userId) async {
    await _client
        .from('room_participants')
        .delete()
        .eq('room_id', roomId)
        .eq('user_id', userId);
  }

  Future<void> setReady(String roomId, bool ready) async {
    await _client.rpc(
      'set_room_ready',
      params: {'p_room_id': roomId, 'p_is_ready': ready},
    );
  }

  Future<void> startRoom(String roomId) async {
    await _client.rpc('start_room', params: {'p_room_id': roomId});
  }

  Future<void> updateRoomState(String roomId, RoomState state) async {
    final updates = {'state': state.value};
    if (state == RoomState.singing()) {
      updates['started_at'] = DateTime.now().toIso8601String();
    } else if (state == RoomState.ended()) {
      updates['ended_at'] = DateTime.now().toIso8601String();
    }
    await _client.from('rooms').update(updates).eq('id', roomId);
  }

  Future<List<RoomParticipant>> getRoomParticipants(String roomId) async {
    final data = await _client
        .from('room_participants')
        .select()
        .eq('room_id', roomId)
        .order('slot');
    return data.map((e) => RoomParticipant.fromJson(e)).toList();
  }

  // ============ MATCHES ============
  Future<Match> createMatch({
    required String roomId,
    required String seasonId,
    required String playerA,
    required String playerB,
    required String songId,
    required MatchFormat format,
  }) async {
    final data = await _client
        .from('matches')
        .insert({
          'room_id': roomId,
          'season_id': seasonId,
          'player_a': playerA,
          'player_b': playerB,
          'song_id': songId,
          'format': format.label.toLowerCase(),
        })
        .select()
        .single();

    return Match.fromJson(data);
  }

  Future<Match?> getMatch(String id) async {
    final data = await _client
        .from('matches')
        .select()
        .eq('id', id)
        .maybeSingle();
    return data != null ? Match.fromJson(data) : null;
  }

  Future<List<Match>> getUserMatches(String userId, {int limit = 20}) async {
    final data = await _client
        .from('matches')
        .select()
        .or('player_a.eq.$userId,player_b.eq.$userId')
        .order('ended_at', ascending: false)
        .limit(limit);
    return data.map((e) => Match.fromJson(e)).toList();
  }

  Future<void> submitScore({
    required String matchId,
    required int round,
    required String userId,
    required double pitchAccuracy,
    required double timingAccuracy,
    required double stabilityBonus,
    required double vibratoBonus,
    required int totalScore,
    Map<String, dynamic>? pitchData,
    Map<String, dynamic>? timingData,
  }) async {
    await _client.from('scores').insert({
      'match_id': matchId,
      'round': round,
      'user_id': userId,
      'pitch_accuracy': pitchAccuracy,
      'timing_accuracy': timingAccuracy,
      'stability_bonus': stabilityBonus,
      'vibrato_bonus': vibratoBonus,
      'total_score': totalScore,
      'pitch_data': pitchData,
      'timing_data': timingData,
    });
  }

  Future<List<Score>> getMatchScores(String matchId) async {
    final data = await _client
        .from('scores')
        .select()
        .eq('match_id', matchId)
        .order('round');
    return data.map((e) => Score.fromJson(e)).toList();
  }

  Future<void> completeMatch({
    required String matchId,
    required String winnerId,
    required int mmrDeltaA,
    required int mmrDeltaB,
    String? replayAUrl,
    String? replayBUrl,
  }) async {
    await _client
        .from('matches')
        .update({
          'winner_id': winnerId,
          'mmr_delta_a': mmrDeltaA,
          'mmr_delta_b': mmrDeltaB,
          'replay_a_url': replayAUrl,
          'replay_b_url': replayBUrl,
          'ended_at': DateTime.now().toIso8601String(),
        })
        .eq('id', matchId);
  }

  // ============ CASUAL SCORES ============
  Future<void> submitCasualScore({
    required String roomId,
    required String userId,
    required String songId,
    double? pitchAccuracy,
    double? timingAccuracy,
    int? totalScore,
    Map<String, dynamic>? pitchData,
  }) async {
    await _client.from('casual_scores').insert({
      'room_id': roomId,
      'user_id': userId,
      'song_id': songId,
      'pitch_accuracy': pitchAccuracy,
      'timing_accuracy': timingAccuracy,
      'total_score': totalScore,
      'pitch_data': pitchData,
    });
  }

  Future<List<CasualScore>> getCasualScores(String roomId) async {
    final data = await _client
        .from('casual_scores')
        .select()
        .eq('room_id', roomId);
    return data.map((e) => CasualScore.fromJson(e)).toList();
  }

  // ============ STORAGE ============
  Future<String> uploadAvatar(String userId, String filePath) async {
    final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final file = File(filePath);
    await _client.storage.from('avatars').upload(fileName, file);
    return _client.storage.from('avatars').getPublicUrl(fileName);
  }

  Future<String> uploadReplay({
    required String seasonId,
    required String matchId,
    required String userId,
    required String filePath,
  }) async {
    final fileName = '$seasonId/$matchId/$userId/replay.json.gz';
    final file = File(filePath);
    await _client.storage.from('match-replays').upload(fileName, file);
    return fileName;
  }

  Future<String> createReplaySignedUrl(
    String path, {
    Duration expiresIn = const Duration(hours: 1),
  }) {
    return _client.storage
        .from('match-replays')
        .createSignedUrl(path, expiresIn.inSeconds);
  }

  String getMidiPublicUrl(String path) {
    return _client.storage.from('midi-refs').getPublicUrl(path);
  }
}

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(ref.watch(supabaseClientProvider));
});
