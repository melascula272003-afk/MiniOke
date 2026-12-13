// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rank.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Rank _$RankFromJson(Map<String, dynamic> json) => _Rank(
  userId: json['user_id'] as String,
  tier: const RankTierConverter().fromJson(json['tier'] as String),
  division: (json['division'] as num?)?.toInt() ?? 3,
  mmr: (json['mmr'] as num?)?.toInt() ?? 1000,
  peakMmr: (json['peak_mmr'] as num?)?.toInt() ?? 1000,
  peakTier: json['peak_tier'] == null
      ? const RankTier.croak()
      : const NullableRankTierConverter().fromJson(
          json['peak_tier'] as String?,
        ),
  seasonId: json['season_id'] as String,
  placementRemaining: (json['placement_remaining'] as num?)?.toInt() ?? 5,
  wins: (json['wins'] as num?)?.toInt() ?? 0,
  losses: (json['losses'] as num?)?.toInt() ?? 0,
  streak: (json['streak'] as num?)?.toInt() ?? 0,
  lastMatchAt: json['last_match_at'] == null
      ? null
      : DateTime.parse(json['last_match_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$RankToJson(_Rank instance) => <String, dynamic>{
  'user_id': instance.userId,
  'tier': const RankTierConverter().toJson(instance.tier),
  'division': instance.division,
  'mmr': instance.mmr,
  'peak_mmr': instance.peakMmr,
  'peak_tier': const NullableRankTierConverter().toJson(instance.peakTier),
  'season_id': instance.seasonId,
  'placement_remaining': instance.placementRemaining,
  'wins': instance.wins,
  'losses': instance.losses,
  'streak': instance.streak,
  'last_match_at': instance.lastMatchAt?.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

_Season _$SeasonFromJson(Map<String, dynamic> json) => _Season(
  id: json['id'] as String,
  name: json['name'] as String,
  number: (json['number'] as num).toInt(),
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  isActive: json['is_active'] as bool,
  rewards: json['rewards'] as Map<String, dynamic>,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$SeasonToJson(_Season instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'number': instance.number,
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt.toIso8601String(),
  'is_active': instance.isActive,
  'rewards': instance.rewards,
  'created_at': instance.createdAt.toIso8601String(),
};
