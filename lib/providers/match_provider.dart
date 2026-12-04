import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/match.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

final matchStreamProvider = StreamProvider.family<Match, String>((
  ref,
  matchId,
) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return const Stream<Match>.empty();
  return client
      .from('matches')
      .stream(primaryKey: ['id'])
      .eq('id', matchId)
      .where((list) => list.isNotEmpty)
      .map((list) => Match.fromJson(list.first));
});

final matchScoresProvider = FutureProvider.family<List<Score>, String>((
  ref,
  matchId,
) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getMatchScores(matchId);
});

final userMatchesProvider = FutureProvider.family<List<Match>, String>((
  ref,
  userId,
) async {
  final service = ref.read(supabaseServiceProvider);
  if (!service.isConfigured) return const [];
  return await service.getUserMatches(userId);
});

class MatchNotifier extends AsyncNotifier<Match?> {
  @override
  Future<Match?> build() async => null;

  Future<Match> createMatch({
    required String roomId,
    required String songId,
    required String playerA,
    required String playerB,
    required MatchFormat format,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) throw Exception('Not authenticated');

    state = const AsyncLoading();
    try {
      final service = ref.read(supabaseServiceProvider);
      final season = await service.getCurrentSeason();
      final match = await service.createMatch(
        roomId: roomId,
        seasonId: season.id,
        playerA: playerA,
        playerB: playerB,
        songId: songId,
        format: format,
      );
      state = AsyncData(match);
      return match;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> submitScore({
    required int round,
    required double pitchAccuracy,
    required double timingAccuracy,
    required double stabilityBonus,
    required double vibratoBonus,
    required int totalScore,
    Map<String, dynamic>? pitchData,
    Map<String, dynamic>? timingData,
  }) async {
    final match = state.value;
    final user = ref.read(currentUserProvider);
    if (match == null || user == null) return;

    final service = ref.read(supabaseServiceProvider);
    await service.submitScore(
      matchId: match.id,
      round: round,
      userId: user.id,
      pitchAccuracy: pitchAccuracy,
      timingAccuracy: timingAccuracy,
      stabilityBonus: stabilityBonus,
      vibratoBonus: vibratoBonus,
      totalScore: totalScore,
      pitchData: pitchData,
      timingData: timingData,
    );
  }

  Future<void> completeMatch({
    required String winnerId,
    required int mmrDeltaA,
    required int mmrDeltaB,
    String? replayAUrl,
    String? replayBUrl,
  }) async {
    final match = state.value;
    if (match == null) return;

    final service = ref.read(supabaseServiceProvider);
    await service.completeMatch(
      matchId: match.id,
      winnerId: winnerId,
      mmrDeltaA: mmrDeltaA,
      mmrDeltaB: mmrDeltaB,
      replayAUrl: replayAUrl,
      replayBUrl: replayBUrl,
    );
    state = const AsyncData(null);
  }
}

final matchNotifierProvider = AsyncNotifierProvider<MatchNotifier, Match?>(
  MatchNotifier.new,
);
