import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      playedAt: DateTime.tryParse(json['playedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class LocalStorageService {
  static const _favoritesKey = 'minioke_favorite_song_ids';
  static const _historyKey = 'minioke_local_sing_history';
  static const _latencyKey = 'minioke_mic_latency_offset_ms';
  static const _maxHistoryEntries = 50;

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
    final encoded =
        updated.map((item) => jsonEncode(item.toJson())).toList(growable: false);
    await prefs.setStringList(_historyKey, encoded);
  }
}

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    return ref.read(localStorageServiceProvider).getFavorites();
  }

  Future<void> toggle(String songId) async {
    final updated =
        await ref.read(localStorageServiceProvider).toggleFavorite(songId);
    state = AsyncData(updated);
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

class LocalSingHistoryNotifier extends AsyncNotifier<List<LocalSingSession>> {
  @override
  Future<List<LocalSingSession>> build() async {
    return ref.read(localStorageServiceProvider).getSingHistory();
  }

  Future<void> record(LocalSingSession session) async {
    await ref.read(localStorageServiceProvider).addSingSession(session);
    state = AsyncData(
      await ref.read(localStorageServiceProvider).getSingHistory(),
    );
  }
}

final localSingHistoryProvider =
    AsyncNotifierProvider<LocalSingHistoryNotifier, List<LocalSingSession>>(
  LocalSingHistoryNotifier.new,
);

class LatencyOffsetNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    return ref.read(localStorageServiceProvider).getLatencyOffsetMs();
  }

  Future<void> setOffset(int offsetMs) async {
    final saved =
        await ref.read(localStorageServiceProvider).setLatencyOffsetMs(offsetMs);
    state = AsyncData(saved);
  }
}

final latencyOffsetProvider = AsyncNotifierProvider<LatencyOffsetNotifier, int>(
  LatencyOffsetNotifier.new,
);
