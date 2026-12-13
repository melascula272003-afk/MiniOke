// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Match _$MatchFromJson(Map<String, dynamic> json) => _Match(
  id: json['id'] as String,
  roomId: json['room_id'] as String,
  seasonId: json['season_id'] as String,
  playerA: json['player_a'] as String,
  playerB: json['player_b'] as String,
  songId: json['song_id'] as String,
  format: const MatchFormatConverter().fromJson(json['format'] as String),
  currentRound: (json['current_round'] as num?)?.toInt() ?? 1,
  winnerId: json['winner_id'] as String?,
  mmrDeltaA: (json['mmr_delta_a'] as num?)?.toInt(),
  mmrDeltaB: (json['mmr_delta_b'] as num?)?.toInt(),
  replayAUrl: json['replay_a_url'] as String?,
  replayBUrl: json['replay_b_url'] as String?,
  startedAt: json['started_at'] == null
      ? null
      : DateTime.parse(json['started_at'] as String),
  endedAt: json['ended_at'] == null
      ? null
      : DateTime.parse(json['ended_at'] as String),
);

Map<String, dynamic> _$MatchToJson(_Match instance) => <String, dynamic>{
  'id': instance.id,
  'room_id': instance.roomId,
  'season_id': instance.seasonId,
  'player_a': instance.playerA,
  'player_b': instance.playerB,
  'song_id': instance.songId,
  'format': const MatchFormatConverter().toJson(instance.format),
  'current_round': instance.currentRound,
  'winner_id': instance.winnerId,
  'mmr_delta_a': instance.mmrDeltaA,
  'mmr_delta_b': instance.mmrDeltaB,
  'replay_a_url': instance.replayAUrl,
  'replay_b_url': instance.replayBUrl,
  'started_at': instance.startedAt?.toIso8601String(),
  'ended_at': instance.endedAt?.toIso8601String(),
};

_Score _$ScoreFromJson(Map<String, dynamic> json) => _Score(
  id: json['id'] as String,
  matchId: json['match_id'] as String,
  round: (json['round'] as num).toInt(),
  userId: json['user_id'] as String,
  pitchAccuracy: (json['pitch_accuracy'] as num).toDouble(),
  timingAccuracy: (json['timing_accuracy'] as num).toDouble(),
  stabilityBonus: (json['stability_bonus'] as num?)?.toDouble() ?? 0,
  vibratoBonus: (json['vibrato_bonus'] as num?)?.toDouble() ?? 0,
  totalScore: (json['total_score'] as num).toInt(),
  pitchData: json['pitch_data'] as Map<String, dynamic>?,
  timingData: json['timing_data'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ScoreToJson(_Score instance) => <String, dynamic>{
  'id': instance.id,
  'match_id': instance.matchId,
  'round': instance.round,
  'user_id': instance.userId,
  'pitch_accuracy': instance.pitchAccuracy,
  'timing_accuracy': instance.timingAccuracy,
  'stability_bonus': instance.stabilityBonus,
  'vibrato_bonus': instance.vibratoBonus,
  'total_score': instance.totalScore,
  'pitch_data': instance.pitchData,
  'timing_data': instance.timingData,
  'created_at': instance.createdAt.toIso8601String(),
};

_CasualScore _$CasualScoreFromJson(Map<String, dynamic> json) => _CasualScore(
  id: json['id'] as String,
  roomId: json['room_id'] as String,
  userId: json['user_id'] as String,
  songId: json['song_id'] as String,
  pitchAccuracy: (json['pitch_accuracy'] as num?)?.toDouble(),
  timingAccuracy: (json['timing_accuracy'] as num?)?.toDouble(),
  totalScore: (json['total_score'] as num?)?.toInt(),
  pitchData: json['pitch_data'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$CasualScoreToJson(_CasualScore instance) =>
    <String, dynamic>{
      'id': instance.id,
      'room_id': instance.roomId,
      'user_id': instance.userId,
      'song_id': instance.songId,
      'pitch_accuracy': instance.pitchAccuracy,
      'timing_accuracy': instance.timingAccuracy,
      'total_score': instance.totalScore,
      'pitch_data': instance.pitchData,
      'created_at': instance.createdAt.toIso8601String(),
    };
