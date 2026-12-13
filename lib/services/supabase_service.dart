import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/sample_songs.dart';
import '../providers/auth_provider.dart';
import '../models/audio_models.dart';
import '../models/user_profile.dart';
import '../models/rank.dart';
import '../models/song.dart';
import '../models/room.dart';
import '../models/match.dart';
import '../models/leaderboard_entry.dart';
import '../services/reference_note_generator.dart';

class SupabaseService {
  final SupabaseClient? _supabaseClient;

  // Bounded in-memory cache for songs (max 30 entries, 30s TTL)
  static const int _maxSongsCacheEntries = 30;
  final Map<int, _CacheEntry<List<Song>>> _songsCache = {};

  SupabaseService(this._supabaseClient);

  bool get isConfigured => _supabaseClient != null;

  SupabaseClient get _client {
    final client = _supabaseClient;
    if (client == null) {
      throw StateError('Connect Supabase to use this feature.');
    }
    return client;
  }

  /// Get cached songs or fetch from Supabase
  /// Cache expires after 30 seconds
  Future<List<Song>> _getCachedSongs({
    required String? genre,
    required String? language,
    required String? difficulty,
    required bool? featured,
    required String? search,
    required int limit,
    required int offset,
  }) async {
    // Create a simple cache key from the parameters
    final cacheKey = Object.hash(
      genre,
      language,
      difficulty,
      featured,
      search,
      limit,
      offset,
    );
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check cache
    final cached = _songsCache[cacheKey];
    if (cached != null && now - cached.timestamp < 30000) {
      // 30 seconds
      return cached.data;
    }

    // Push filters directly to PostgREST instead of fetching the entire table
    var query = _client.from('songs').select();
    if (genre != null) {
      query = query.ilike('genre', genre);
    }
    if (language != null) {
      query = query.ilike('language', language);
    }
    if (difficulty != null) {
      query = query.ilike('difficulty', difficulty);
    }
    if (featured != null) {
      query = query.eq('is_featured', featured);
    }
    if (search != null && search.isNotEmpty) {
      final escaped = search.replaceAll(RegExp(r'[%_,()]'), '');
      if (escaped.isNotEmpty) {
        query = query.or('title.ilike.%$escaped%,artist.ilike.%$escaped%');
      }
    }

    final songs = await query.range(offset, offset + limit - 1);
    final result = songs.map((e) => Song.fromJson(e)).toList();

    // Prune expired entries and enforce bounded cache size
    _songsCache.removeWhere((_, entry) => now - entry.timestamp >= 30000);
    if (_songsCache.length >= _maxSongsCacheEntries) {
      _songsCache.remove(_songsCache.keys.first);
    }
    _songsCache[cacheKey] = _CacheEntry(data: result, timestamp: now);

    return result;
  }

  /// Clear the songs cache (call when data might be stale)
  void clearSongsCache() {
    _songsCache.clear();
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

  Future<Map<String, UserProfile>> getUserProfilesByIds(
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) return const {};
    final data = await _client
        .from('profiles')
        .select()
        .inFilter('id', userIds);
    final map = <String, UserProfile>{};
    for (final row in data) {
      final profile = UserProfile.fromJson(row);
      map[profile.id] = profile;
    }
    return map;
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
    if (seasonId.isEmpty) return const [];
    if (scope == 'friends') {
      final rows = await _client.rpc(
        'get_friends_leaderboard',
        params: {'p_season_id': seasonId},
      );
      if (rows is! List) return const [];
      return rows.whereType<Map>().map((e) {
        final map = Map<String, dynamic>.from(e);
        return LeaderboardEntry(
          rankPosition: (map['rank_position'] as num).toInt(),
          userId: map['user_id'] as String,
          username: map['username'] as String? ?? 'Singer',
          avatarUrl: map['avatar_url'] as String?,
          mmr: (map['mmr'] as num).toInt(),
          tier: RankTierExt.fromString(map['tier'] as String? ?? 'Croak'),
          division: (map['division'] as num?)?.toInt() ?? 3,
        );
      }).toList();
    }

    final baseQuery = _client
        .from('leaderboards')
        .select('*, profiles!inner(username, avatar_url)')
        .eq('season_id', seasonId)
        .eq('scope', scope);
    final filteredQuery = scopeValue == null
        ? baseQuery
        : baseQuery.eq('scope_value', scopeValue);
    final data = await filteredQuery.order('rank_position').limit(limit);
    return data.map((e) {
      final profile = e['profiles'] is Map
          ? Map<String, dynamic>.from(e['profiles'] as Map)
          : const <String, dynamic>{};
      return LeaderboardEntry(
        rankPosition: (e['rank_position'] as num).toInt(),
        userId: e['user_id'] as String,
        username: profile['username'] as String? ?? 'Singer',
        avatarUrl: profile['avatar_url'] as String?,
        mmr: (e['mmr'] as num).toInt(),
        tier: RankTierExt.fromString(e['tier'] as String? ?? 'Croak'),
        division: (e['division'] as num?)?.toInt() ?? 3,
      );
    }).toList();
  }

  Future<void> addFriendByUsername(String username) async {
    await _client.rpc(
      'add_friend_by_username',
      params: {'p_username': username.trim()},
    );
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

    // Use cached version for Supabase
    return _getCachedSongs(
      genre: genre,
      language: language,
      difficulty: difficulty,
      featured: featured,
      search: search,
      limit: limit,
      offset: offset,
    );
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
    try {
      await _client.rpc('leave_room', params: {'p_room_id': roomId});
    } catch (_) {
      // Fallback if the leave_room RPC migration has not been pushed yet
      await _client
          .from('room_participants')
          .delete()
          .eq('room_id', roomId)
          .eq('user_id', userId);
    }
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

  Future<Match?> getMatchByRoomId(String roomId) async {
    final data = await _client
        .from('matches')
        .select()
        .eq('room_id', roomId)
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

  /// Call the validate-score Edge Function for server-side anti-cheat validation
  /// Returns the validated score breakdown or throws on validation failure
  Future<ScoreValidationResult> validateScore({
    required String matchId,
    required List<PitchFrame> pitchFrames,
    required String songId,
    required String difficulty,
    Song? song,
    bool isCasual = false,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw StateError('No active session. Please sign in.');
    }

    // Use the song's estimated key when available so client & server match
    final estimatedKey = song != null
        ? ReferenceNoteGenerator.estimateKeyFromSong(song)
        : 'C';
    final referenceNotes = ReferenceNoteGenerator.generateFromPitchFrames(
      pitchFrames: pitchFrames,
      estimatedKey: estimatedKey,
    );
    final framesWithTarget = pitchFrames.map((frame) {
      final targetNote = ReferenceNoteGenerator.findTargetNote(
        referenceNotes,
        frame.timestamp,
      );
      final targetFreq = targetNote?.frequencyHz ?? 0.0;
      return {
        'timestamp': frame.timestamp,
        'frequency': frame.frequencyHz,
        'confidence': frame.confidence,
        'target_frequency': targetFreq,
      };
    }).toList();

    final response = await _client.functions.invoke(
      'validate-score',
      body: {
        'match_id': matchId,
        'pitch_frames': framesWithTarget,
        'song_id': songId,
        'difficulty': difficulty,
        'is_casual': isCasual,
      },
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );

    // Handle FunctionResponse - check for error in response data
    // supabase_flutter 2.x returns data directly; errors are thrown as exceptions
    // or returned in data with error field
    final data = response.data;
    if (data == null || data['valid'] != true) {
      final error = data?['error']?.toString() ?? 'Unknown validation error';
      final flags = data?['flags'] is List
          ? List<String>.from(data['flags'] as List)
          : <String>[];
      throw ScoreValidationException(error, flags: flags);
    }

    return ScoreValidationResult(
      score: (data['score'] as num).toInt(),
      breakdown: ScoreBreakdown(
        pitchAccuracy: (data['breakdown']['pitch_accuracy'] as num).toDouble(),
        timingAccuracy: (data['breakdown']['timing_accuracy'] as num)
            .toDouble(),
        stability: (data['breakdown']['stability'] as num).toDouble(),
        vibrato: (data['breakdown']['vibrato'] as num).toDouble(),
        total: (data['breakdown']['total'] as num).toInt(),
      ),
      flags: data['flags'] is List
          ? List<String>.from(data['flags'] as List)
          : <String>[],
    );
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

  // ============ MATCHMAKING ============
  Future<Map<String, dynamic>> requestMatchmaking({
    String format = 'bo3',
    int maxMmrDiff = 200,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw StateError('No active session. Please sign in.');
    }
    final response = await _client.functions.invoke(
      'matchmaking',
      body: {'format': format, 'max_mmr_diff': maxMmrDiff},
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    throw StateError('Unexpected matchmaking response.');
  }

  // ============ STORAGE ============
  Future<String> uploadAvatarBytes(String userId, Uint8List bytes) async {
    final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage.from('avatars').uploadBinary(fileName, bytes);
    return _client.storage.from('avatars').getPublicUrl(fileName);
  }

  Future<String> uploadReplayBytes({
    required String seasonId,
    required String matchId,
    required String userId,
    required Uint8List bytes,
  }) async {
    final fileName = '$seasonId/$matchId/$userId/replay.json.gz';
    await _client.storage.from('match-replays').uploadBinary(fileName, bytes);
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

class _CacheEntry<T> {
  final T data;
  final int timestamp;

  const _CacheEntry({required this.data, required this.timestamp});
}

// Score validation result models
class ScoreValidationResult {
  final int score;
  final ScoreBreakdown breakdown;
  final List<String> flags;

  const ScoreValidationResult({
    required this.score,
    required this.breakdown,
    required this.flags,
  });
}

class ScoreBreakdown {
  final double pitchAccuracy;
  final double timingAccuracy;
  final double stability;
  final double vibrato;
  final int total;

  const ScoreBreakdown({
    required this.pitchAccuracy,
    required this.timingAccuracy,
    required this.stability,
    required this.vibrato,
    required this.total,
  });
}

class ScoreValidationException implements Exception {
  final String message;
  final List<String> flags;

  const ScoreValidationException(this.message, {this.flags = const []});

  @override
  String toString() => 'ScoreValidationException: $message (flags: $flags)';
}

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(ref.watch(supabaseClientProvider));
});
