import 'package:freezed_annotation/freezed_annotation.dart';
import 'json_converters.dart';

part 'room.freezed.dart';
part 'room.g.dart';

@freezed
sealed class RoomType with _$RoomType {
  const factory RoomType.casual() = _Casual;
  const factory RoomType.competitive() = _Competitive;
}

extension RoomTypeExt on RoomType {
  String get label =>
      when(casual: () => 'Casual', competitive: () => 'Competitive');

  String get value =>
      when(casual: () => 'casual', competitive: () => 'competitive');

  String get description => when(
    casual: () => 'Practice and sing for fun',
    competitive: () => 'Ranked matches affect your rank',
  );

  static RoomType fromString(String value) {
    return switch (value.toLowerCase()) {
      'casual' => RoomType.casual(),
      'competitive' => RoomType.competitive(),
      _ => RoomType.casual(),
    };
  }
}

@freezed
sealed class RoomState with _$RoomState {
  const factory RoomState.waiting() = _Waiting;
  const factory RoomState.countdown() = _Countdown;
  const factory RoomState.singing() = _Singing;
  const factory RoomState.scoring() = _Scoring;
  const factory RoomState.ended() = _Ended;
}

extension RoomStateExt on RoomState {
  String get label => when(
    waiting: () => 'Waiting for players',
    countdown: () => 'Starting soon...',
    singing: () => 'In progress',
    scoring: () => 'Calculating scores',
    ended: () => 'Finished',
  );

  String get value => when(
    waiting: () => 'waiting',
    countdown: () => 'countdown',
    singing: () => 'singing',
    scoring: () => 'scoring',
    ended: () => 'ended',
  );

  bool get isActive => when(
    waiting: () => false,
    countdown: () => true,
    singing: () => true,
    scoring: () => true,
    ended: () => false,
  );

  bool get canJoin => when(
    waiting: () => true,
    countdown: () => false,
    singing: () => false,
    scoring: () => false,
    ended: () => false,
  );

  static RoomState fromString(String value) {
    return switch (value.toLowerCase()) {
      'waiting' => RoomState.waiting(),
      'countdown' => RoomState.countdown(),
      'singing' => RoomState.singing(),
      'scoring' => RoomState.scoring(),
      'ended' => RoomState.ended(),
      _ => RoomState.waiting(),
    };
  }
}

@freezed
sealed class RoomSettings with _$RoomSettings {
  const factory RoomSettings({
    @Default(3) int bestOf,
    @Default(true) bool allowSpectators,
    @Default(false) bool practiceMode,
    @Default({}) Map<String, dynamic> extra,
  }) = _RoomSettings;
}

@freezed
sealed class Room with _$Room {
  const factory Room({
    required String id,
    required String code,
    @RoomTypeConverter() required RoomType type,
    required String hostId,
    required String songId,
    @Default(2) int maxPlayers,
    @RoomStateConverter() required RoomState state,
    @RoomSettingsConverter() required RoomSettings settings,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _Room;

  factory Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);
}

extension RoomExt on Room {
  bool get isCompetitive => type == RoomType.competitive();
  bool get isCasual => type == RoomType.casual();
  bool get isJoinable => state.canJoin;
  int get roundsToWin => (settings.bestOf / 2).floor() + 1;
}

@freezed
sealed class RoomParticipant with _$RoomParticipant {
  const factory RoomParticipant({
    required String roomId,
    required String userId,
    required int slot,
    required DateTime joinedAt,
    @Default(false) bool isReady,
    String? connectionQuality,
  }) = _RoomParticipant;

  factory RoomParticipant.fromJson(Map<String, dynamic> json) =>
      _$RoomParticipantFromJson(json);
}

extension RoomParticipantExt on RoomParticipant {
  bool get isHost => slot == 0;
}
