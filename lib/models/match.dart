import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import 'rank.dart';
import 'json_converters.dart';

part 'match.freezed.dart';
part 'match.g.dart';

@freezed
sealed class MatchFormat with _$MatchFormat {
  const factory MatchFormat.bo1() = _Bo1;
  const factory MatchFormat.bo3() = _Bo3;
  const factory MatchFormat.bo5() = _Bo5;
}

extension MatchFormatExt on MatchFormat {
  int get maxRounds => when(bo1: () => 1, bo3: () => 3, bo5: () => 5);

  int get roundsToWin => (maxRounds / 2).floor() + 1;

  String get label =>
      when(bo1: () => 'bo1', bo3: () => 'bo3', bo5: () => 'bo5');

  static MatchFormat fromString(String value) {
    return switch (value.toLowerCase()) {
      'bo1' => MatchFormat.bo1(),
      'bo3' => MatchFormat.bo3(),
      'bo5' => MatchFormat.bo5(),
      _ => MatchFormat.bo3(),
    };
  }
}

@freezed
sealed class Match with _$Match {
  const factory Match({
    required String id,
    required String roomId,
    required String seasonId,
    required String playerA,
    required String playerB,
    required String songId,
    @MatchFormatConverter() required MatchFormat format,
    @Default(1) int currentRound,
    String? winnerId,
    int? mmrDeltaA,
    int? mmrDeltaB,
    String? replayAUrl,
    String? replayBUrl,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _Match;

  factory Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);
}

extension MatchExt on Match {
  bool get isFinished => endedAt != null;
  bool get isPlayerAWinner => winnerId == playerA;
  bool get isPlayerBWinner => winnerId == playerB;
  bool get isDraw => winnerId == null && isFinished;
}

@freezed
sealed class Score with _$Score {
  const factory Score({
    required String id,
    required String matchId,
    required int round,
    required String userId,
    required double pitchAccuracy,
    required double timingAccuracy,
    @Default(0) double stabilityBonus,
    @Default(0) double vibratoBonus,
    required int totalScore,
    Map<String, dynamic>? pitchData,
    Map<String, dynamic>? timingData,
    required DateTime createdAt,
  }) = _Score;

  factory Score.fromJson(Map<String, dynamic> json) => _$ScoreFromJson(json);
}

extension ScoreExt on Score {
  bool get isRoundWin => false; // Determined in match context

  double get weightedScore =>
      (pitchAccuracy * 0.55) +
      (timingAccuracy * 0.30) +
      (stabilityBonus * 0.10) +
      (vibratoBonus * 0.05);

  String get grade {
    if (totalScore >= 95) return 'S';
    if (totalScore >= 90) return 'A';
    if (totalScore >= 80) return 'B';
    if (totalScore >= 70) return 'C';
    if (totalScore >= 60) return 'D';
    return 'F';
  }

  Color get gradeColor => switch (grade) {
    'S' => const Color(0xFFFFD700),
    'A' => const Color(0xFF4CAF50),
    'B' => const Color(0xFF2196F3),
    'C' => const Color(0xFFFF9800),
    'D' => const Color(0xFFFF5722),
    _ => const Color(0xFFF44336),
  };
}

@freezed
sealed class CasualScore with _$CasualScore {
  const factory CasualScore({
    required String id,
    required String roomId,
    required String userId,
    required String songId,
    double? pitchAccuracy,
    double? timingAccuracy,
    int? totalScore,
    Map<String, dynamic>? pitchData,
    required DateTime createdAt,
  }) = _CasualScore;

  factory CasualScore.fromJson(Map<String, dynamic> json) =>
      _$CasualScoreFromJson(json);
}

@freezed
sealed class MatchResult with _$MatchResult {
  const factory MatchResult({
    required Match match,
    required List<Score> scores,
    required String winnerId,
    required Map<String, int> mmrChanges,
    required Map<String, RankTier> newTiers,
    required Map<String, int> newDivisions,
  }) = _MatchResult;
}
