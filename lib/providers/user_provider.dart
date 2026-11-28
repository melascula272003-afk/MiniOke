import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../models/rank.dart';
import '../models/leaderboard_entry.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

final userProfileProvider = FutureProvider.family<UserProfile, String>((
  ref,
  userId,
) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getUserProfile(userId);
});

final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final service = ref.read(supabaseServiceProvider);
  return await service.getUserProfile(user.id);
});

final userRankProvider = FutureProvider.family<Rank, String>((
  ref,
  userId,
) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getUserRank(userId);
});

final currentUserRankProvider = FutureProvider<Rank?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final service = ref.read(supabaseServiceProvider);
  return await service.getUserRank(user.id);
});

final currentSeasonProvider = FutureProvider<Season>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getCurrentSeason();
});

final leaderboardProvider =
    FutureProvider.family<List<LeaderboardEntry>, LeaderboardQuery>((
      ref,
      query,
    ) async {
      final service = ref.read(supabaseServiceProvider);
      return await service.getLeaderboard(
        seasonId: query.seasonId,
        scope: query.scope,
        scopeValue: query.scopeValue,
        limit: query.limit,
      );
    });

class LeaderboardQuery {
  final String seasonId;
  final String scope; // 'global', 'region', 'friends'
  final String? scopeValue;
  final int limit;

  const LeaderboardQuery({
    required this.seasonId,
    required this.scope,
    this.scopeValue,
    this.limit = 100,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeaderboardQuery &&
          runtimeType == other.runtimeType &&
          seasonId == other.seasonId &&
          scope == other.scope &&
          scopeValue == other.scopeValue &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(seasonId, scope, scopeValue, limit);
}

class UserProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return null;
    final service = ref.read(supabaseServiceProvider);
    return await service.getUserProfile(user.id);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(currentUserProvider);
      if (user == null) return null;
      final service = ref.read(supabaseServiceProvider);
      return await service.getUserProfile(user.id);
    });
  }

  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    String? bio,
    String? region,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final service = ref.read(supabaseServiceProvider);
    await service.updateUserProfile(user.id, {
      'display_name': ?displayName,
      'avatar_url': ?avatarUrl,
      'bio': ?bio,
      'region': ?region,
    });
    await refresh();
  }
}

final userProfileNotifierProvider =
    AsyncNotifierProvider<UserProfileNotifier, UserProfile?>(
      UserProfileNotifier.new,
    );
