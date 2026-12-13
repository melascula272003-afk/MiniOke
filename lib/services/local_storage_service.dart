import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local/database_provider.dart';
import '../models/song.dart';

/// Represents a locally recorded singing session (0-cost offline persistence).
class LocalSingSession {
  final String songId;
  final String songTitle;
  final String songArtist;
  final int score;
  final double pitchAccuracy;
  final double timingAccuracy;
  final double stabilityBonus;
  final double vibratoBonus;
  final String mode; // 'solo', 'casual', 'competitive'
  final DateTime playedAt;

  const LocalSingSession({
    required this.songId,
    required this.songTitle,
    required this.songArtist,
    required this.score,
    required this.pitchAccuracy,
    required this.timingAccuracy,
    required this.stabilityBonus,
    required this.vibratoBonus,
    required this.mode,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
    'songId': songId,
    'songTitle': songTitle,
    'songArtist': songArtist,
    'score': score,
    'pitchAccuracy': pitchAccuracy,
    'timingAccuracy': timingAccuracy,
    'stabilityBonus': stabilityBonus,
    'vibratoBonus': vibratoBonus,
    'mode': mode,
    'playedAt': playedAt.toIso8601String(),
  };

  factory LocalSingSession.fromJson(Map<String, dynamic> json) {
    return LocalSingSession(
      songId: json['songId'] as String? ?? '',
      songTitle: json['songTitle'] as String? ?? 'Unknown Song',
      songArtist: json['songArtist'] as String? ?? 'Unknown Artist',
      score: (json['score'] as num?)?.toInt() ?? 0,
      pitchAccuracy: (json['pitchAccuracy'] as num?)?.toDouble() ?? 0,
      timingAccuracy: (json['timingAccuracy'] as num?)?.toDouble() ?? 0,
      stabilityBonus: (json['stabilityBonus'] as num?)?.toDouble() ?? 0,
      vibratoBonus: (json['vibratoBonus'] as num?)?.toDouble() ?? 0,
      mode: json['mode'] as String? ?? 'solo',
      playedAt:
          DateTime.tryParse(json['playedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class LocalStorageService {
  static const _favoritesKey = 'minioke_favorite_song_ids';
  static const _historyKey = 'minioke_local_sing_history';
  static const _latencyKey = 'minioke_mic_latency_offset_ms';
  static const _customSongsKey = 'minioke_custom_songs';
  static const _maxHistoryEntries = 50;

  // ============ CUSTOM LOCAL SONGBOOK (C1) ============
  Future<List<Song>> getCustomSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_customSongsKey) ?? const <String>[];
    final songs = <Song>[];
    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) {
          songs.add(Song.fromJson(decoded));
        }
      } catch (_) {
        // Ignore malformed entries
      }
    }
    return songs;
  }

  Future<List<Song>> addCustomSong(Song song) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getCustomSongs();
    final updated = [song, ...current.where((s) => s.id != song.id)];
    await prefs.setStringList(
      _customSongsKey,
      updated.map((s) => jsonEncode(s.toJson())).toList(growable: false),
    );
    return updated;
  }

  Future<List<Song>> removeCustomSong(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getCustomSongs();
    final updated = current.where((s) => s.id != songId).toList();
    await prefs.setStringList(
      _customSongsKey,
      updated.map((s) => jsonEncode(s.toJson())).toList(growable: false),
    );
    return updated;
  }

  // ============ JSON BACKUP EXPORT / IMPORT (C3) ============
  Future<String> exportBackupJson() async {
    final favorites = await getFavorites();
    final history = await getSingHistory();
    final customSongs = await getCustomSongs();
    final latency = await getLatencyOffsetMs();
    return jsonEncode({
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'favorites': favorites.toList(),
      'latency_offset_ms': latency,
      'history': history.map((h) => h.toJson()).toList(),
      'custom_songs': customSongs.map((s) => s.toJson()).toList(),
    });
  }

  Future<void> importBackupJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid MiniOke backup JSON.');
    }
    final prefs = await SharedPreferences.getInstance();

    if (decoded['favorites'] is List) {
      final favs = (decoded['favorites'] as List).whereType<String>().toList();
      await prefs.setStringList(_favoritesKey, favs);
    }
    if (decoded['latency_offset_ms'] is num) {
      await setLatencyOffsetMs((decoded['latency_offset_ms'] as num).toInt());
    }
    if (decoded['history'] is List) {
      final items = (decoded['history'] as List)
          .whereType<Map>()
          .map((m) => LocalSingSession.fromJson(Map<String, dynamic>.from(m)))
          .take(_maxHistoryEntries)
          .map((s) => jsonEncode(s.toJson()))
          .toList();
      await prefs.setStringList(_historyKey, items);
    }
    if (decoded['custom_songs'] is List) {
      final songs = (decoded['custom_songs'] as List)
          .whereType<Map>()
          .map((m) => Song.fromJson(Map<String, dynamic>.from(m)))
          .map((s) => jsonEncode(s.toJson()))
          .toList();
      await prefs.setStringList(_customSongsKey, songs);
    }
  }

  Future<int> getLatencyOffsetMs() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_latencyKey) ?? 0).clamp(-250, 250);
  }

  Future<int> setLatencyOffsetMs(int offsetMs) async {
    final clamped = offsetMs.clamp(-250, 250);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_latencyKey, clamped);
    return clamped;
  }

  Future<Set<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favoritesKey) ?? const <String>[];
    return list.toSet();
  }

  Future<Set<String>> toggleFavorite(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList(_favoritesKey) ?? const <String>[])
        .toSet();
    if (current.contains(songId)) {
      current.remove(songId);
    } else {
      current.add(songId);
    }
    await prefs.setStringList(_favoritesKey, current.toList(growable: false));
    return current;
  }

  Future<List<LocalSingSession>> getSingHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_historyKey) ?? const <String>[];
    final sessions = <LocalSingSession>[];
    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) {
          sessions.add(LocalSingSession.fromJson(decoded));
        }
      } catch (_) {
        // Ignore malformed legacy entries
      }
    }
    return sessions;
  }

  Future<void> addSingSession(LocalSingSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getSingHistory();
    final updated = [session, ...current].take(_maxHistoryEntries).toList();
    final encoded = updated
        .map((item) => jsonEncode(item.toJson()))
        .toList(growable: false);
    await prefs.setStringList(_historyKey, encoded);
  }
}

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    return ref.read(catalogRepositoryProvider).favoriteIds();
  }

  Future<void> toggle(String songId) async {
    final updated = await ref
        .read(catalogRepositoryProvider)
        .toggleFavorite(songId);
    state = AsyncData(updated);
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

class LocalSingHistoryNotifier extends AsyncNotifier<List<LocalSingSession>> {
  @override
  Future<List<LocalSingSession>> build() => _load();

  Future<List<LocalSingSession>> _load() async {
    final repository = ref.read(catalogRepositoryProvider);
    final rows = await repository.history(limit: 50);
    final sessions = <LocalSingSession>[];
    for (final row in rows) {
      final song = await repository.getSong(row.songId);
      sessions.add(
        LocalSingSession(
          songId: row.songId,
          songTitle: song?.title ?? 'Unknown Song',
          songArtist: song?.artist ?? 'Unknown Artist',
          score: row.score,
          pitchAccuracy: row.pitchAccuracy,
          timingAccuracy: row.timingAccuracy,
          stabilityBonus: row.stabilityBonus,
          vibratoBonus: row.vibratoBonus,
          mode: row.mode,
          playedAt: row.playedAt,
        ),
      );
    }
    return sessions;
  }

  Future<void> record(LocalSingSession session) async {
    await ref
        .read(catalogRepositoryProvider)
        .addHistory(
          songId: session.songId,
          score: session.score,
          pitchAccuracy: session.pitchAccuracy,
          timingAccuracy: session.timingAccuracy,
          stabilityBonus: session.stabilityBonus,
          vibratoBonus: session.vibratoBonus,
          mode: session.mode,
          playedAt: session.playedAt,
        );
    state = AsyncData(await _load());
  }
}

final localSingHistoryProvider =
    AsyncNotifierProvider<LocalSingHistoryNotifier, List<LocalSingSession>>(
      LocalSingHistoryNotifier.new,
    );

class LatencyOffsetNotifier extends AsyncNotifier<int> {
  static const settingKey = 'mic_latency_offset_ms';

  @override
  Future<int> build() async {
    final raw = await ref
        .read(catalogRepositoryProvider)
        .getSetting(settingKey);
    return (int.tryParse(raw ?? '') ?? 0).clamp(-250, 250);
  }

  Future<void> setOffset(int offsetMs) async {
    final clamped = offsetMs.clamp(-250, 250);
    await ref
        .read(catalogRepositoryProvider)
        .setSetting(settingKey, '$clamped');
    state = AsyncData(clamped);
  }
}

final latencyOffsetProvider = AsyncNotifierProvider<LatencyOffsetNotifier, int>(
  LatencyOffsetNotifier.new,
);

class CustomSongsNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    return ref.read(localStorageServiceProvider).getCustomSongs();
  }

  Future<void> addSong(Song song) async {
    final updated = await ref
        .read(localStorageServiceProvider)
        .addCustomSong(song);
    state = AsyncData(updated);
  }

  Future<void> removeSong(String songId) async {
    final updated = await ref
        .read(localStorageServiceProvider)
        .removeCustomSong(songId);
    state = AsyncData(updated);
  }
}

final customSongsProvider =
    AsyncNotifierProvider<CustomSongsNotifier, List<Song>>(
      CustomSongsNotifier.new,
    );
