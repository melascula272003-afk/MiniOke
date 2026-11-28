// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeaderboardEntry _$LeaderboardEntryFromJson(Map<String, dynamic> json) =>
    _LeaderboardEntry(
      rankPosition: (json['rankPosition'] as num).toInt(),
      userId: json['userId'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      mmr: (json['mmr'] as num).toInt(),
      tier: const RankTierConverter().fromJson(json['tier'] as String),
      division: (json['division'] as num).toInt(),
    );

Map<String, dynamic> _$LeaderboardEntryToJson(_LeaderboardEntry instance) =>
    <String, dynamic>{
      'rankPosition': instance.rankPosition,
      'userId': instance.userId,
      'username': instance.username,
      'avatarUrl': instance.avatarUrl,
      'mmr': instance.mmr,
      'tier': const RankTierConverter().toJson(instance.tier),
      'division': instance.division,
    };
