// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rank.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Rank _$RankFromJson(Map<String, dynamic> json) => _Rank(
  userId: json['userId'] as String,
  tier: const RankTierConverter().fromJson(json['tier'] as String),
  division: (json['division'] as num).toInt(),
  mmr: (json['mmr'] as num).toInt(),
  peakMmr: (json['peakMmr'] as num).toInt(),
  peakTier: const RankTierConverter().fromJson(json['peakTier'] as String),
  seasonId: json['seasonId'] as String,
  placementRemaining: (json['placementRemaining'] as num).toInt(),
  wins: (json['wins'] as num).toInt(),
  losses: (json['losses'] as num).toInt(),
  streak: (json['streak'] as num).toInt(),
  lastMatchAt: json['lastMatchAt'] == null
      ? null
      : DateTime.parse(json['lastMatchAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$RankToJson(_Rank instance) => <String, dynamic>{
  'userId': instance.userId,
  'tier': const RankTierConverter().toJson(instance.tier),
  'division': instance.division,
  'mmr': instance.mmr,
  'peakMmr': instance.peakMmr,
  'peakTier': const RankTierConverter().toJson(instance.peakTier),
  'seasonId': instance.seasonId,
  'placementRemaining': instance.placementRemaining,
  'wins': instance.wins,
  'losses': instance.losses,
  'streak': instance.streak,
  'lastMatchAt': instance.lastMatchAt?.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

_Season _$SeasonFromJson(Map<String, dynamic> json) => _Season(
  id: json['id'] as String,
  name: json['name'] as String,
  number: (json['number'] as num).toInt(),
  startsAt: DateTime.parse(json['startsAt'] as String),
  endsAt: DateTime.parse(json['endsAt'] as String),
  isActive: json['isActive'] as bool,
  rewards: json['rewards'] as Map<String, dynamic>,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$SeasonToJson(_Season instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'number': instance.number,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'isActive': instance.isActive,
  'rewards': instance.rewards,
  'createdAt': instance.createdAt.toIso8601String(),
};
