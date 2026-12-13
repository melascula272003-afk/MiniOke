// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeaderboardEntry _$LeaderboardEntryFromJson(Map<String, dynamic> json) =>
    _LeaderboardEntry(
      rankPosition: (json['rank_position'] as num).toInt(),
      userId: json['user_id'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatar_url'] as String?,
      mmr: (json['mmr'] as num).toInt(),
      tier: const RankTierConverter().fromJson(json['tier'] as String),
      division: (json['division'] as num).toInt(),
    );

Map<String, dynamic> _$LeaderboardEntryToJson(_LeaderboardEntry instance) =>
    <String, dynamic>{
      'rank_position': instance.rankPosition,
      'user_id': instance.userId,
      'username': instance.username,
      'avatar_url': instance.avatarUrl,
      'mmr': instance.mmr,
      'tier': const RankTierConverter().toJson(instance.tier),
      'division': instance.division,
    };
