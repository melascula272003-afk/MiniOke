import 'package:freezed_annotation/freezed_annotation.dart';
import 'rank.dart';
import 'json_converters.dart';

part 'leaderboard_entry.freezed.dart';
part 'leaderboard_entry.g.dart';

@freezed
sealed class LeaderboardEntry with _$LeaderboardEntry {
  const factory LeaderboardEntry({
    required int rankPosition,
    required String userId,
    required String username,
    String? avatarUrl,
    required int mmr,
    @RankTierConverter() required RankTier tier,
    required int division,
  }) = _LeaderboardEntry;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardEntryFromJson(json);
}
