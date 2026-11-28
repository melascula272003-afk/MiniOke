// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Match _$MatchFromJson(Map<String, dynamic> json) => _Match(
  id: json['id'] as String,
  roomId: json['roomId'] as String,
  seasonId: json['seasonId'] as String,
  playerA: json['playerA'] as String,
  playerB: json['playerB'] as String,
  songId: json['songId'] as String,
  format: const MatchFormatConverter().fromJson(json['format'] as String),
  currentRound: (json['currentRound'] as num?)?.toInt() ?? 1,
  winnerId: json['winnerId'] as String?,
  mmrDeltaA: (json['mmrDeltaA'] as num?)?.toInt(),
  mmrDeltaB: (json['mmrDeltaB'] as num?)?.toInt(),
  replayAUrl: json['replayAUrl'] as String?,
  replayBUrl: json['replayBUrl'] as String?,
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  endedAt: json['endedAt'] == null
      ? null
      : DateTime.parse(json['endedAt'] as String),
);

Map<String, dynamic> _$MatchToJson(_Match instance) => <String, dynamic>{
  'id': instance.id,
  'roomId': instance.roomId,
  'seasonId': instance.seasonId,
  'playerA': instance.playerA,
  'playerB': instance.playerB,
  'songId': instance.songId,
  'format': const MatchFormatConverter().toJson(instance.format),
  'currentRound': instance.currentRound,
  'winnerId': instance.winnerId,
  'mmrDeltaA': instance.mmrDeltaA,
  'mmrDeltaB': instance.mmrDeltaB,
  'replayAUrl': instance.replayAUrl,
  'replayBUrl': instance.replayBUrl,
  'startedAt': instance.startedAt?.toIso8601String(),
  'endedAt': instance.endedAt?.toIso8601String(),
};

_Score _$ScoreFromJson(Map<String, dynamic> json) => _Score(
  id: json['id'] as String,
  matchId: json['matchId'] as String,
  round: (json['round'] as num).toInt(),
  userId: json['userId'] as String,
  pitchAccuracy: (json['pitchAccuracy'] as num).toDouble(),
  timingAccuracy: (json['timingAccuracy'] as num).toDouble(),
  stabilityBonus: (json['stabilityBonus'] as num?)?.toDouble() ?? 0,
  vibratoBonus: (json['vibratoBonus'] as num?)?.toDouble() ?? 0,
  totalScore: (json['totalScore'] as num).toInt(),
  pitchData: json['pitchData'] as Map<String, dynamic>?,
  timingData: json['timingData'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ScoreToJson(_Score instance) => <String, dynamic>{
  'id': instance.id,
  'matchId': instance.matchId,
  'round': instance.round,
  'userId': instance.userId,
  'pitchAccuracy': instance.pitchAccuracy,
  'timingAccuracy': instance.timingAccuracy,
  'stabilityBonus': instance.stabilityBonus,
  'vibratoBonus': instance.vibratoBonus,
  'totalScore': instance.totalScore,
  'pitchData': instance.pitchData,
  'timingData': instance.timingData,
  'createdAt': instance.createdAt.toIso8601String(),
};

_CasualScore _$CasualScoreFromJson(Map<String, dynamic> json) => _CasualScore(
  id: json['id'] as String,
  roomId: json['roomId'] as String,
  userId: json['userId'] as String,
  songId: json['songId'] as String,
  pitchAccuracy: (json['pitchAccuracy'] as num?)?.toDouble(),
  timingAccuracy: (json['timingAccuracy'] as num?)?.toDouble(),
  totalScore: (json['totalScore'] as num?)?.toInt(),
  pitchData: json['pitchData'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CasualScoreToJson(_CasualScore instance) =>
    <String, dynamic>{
      'id': instance.id,
      'roomId': instance.roomId,
      'userId': instance.userId,
      'songId': instance.songId,
      'pitchAccuracy': instance.pitchAccuracy,
      'timingAccuracy': instance.timingAccuracy,
      'totalScore': instance.totalScore,
      'pitchData': instance.pitchData,
      'createdAt': instance.createdAt.toIso8601String(),
    };
