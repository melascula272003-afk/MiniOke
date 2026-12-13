// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Room _$RoomFromJson(Map<String, dynamic> json) => _Room(
  id: json['id'] as String,
  code: json['code'] as String,
  type: const RoomTypeConverter().fromJson(json['type'] as String),
  hostId: json['host_id'] as String,
  songId: json['song_id'] as String,
  maxPlayers: (json['max_players'] as num?)?.toInt() ?? 2,
  state: const RoomStateConverter().fromJson(json['state'] as String),
  settings: const RoomSettingsConverter().fromJson(
    json['settings'] as Map<String, dynamic>,
  ),
  createdAt: DateTime.parse(json['created_at'] as String),
  startedAt: json['started_at'] == null
      ? null
      : DateTime.parse(json['started_at'] as String),
  endedAt: json['ended_at'] == null
      ? null
      : DateTime.parse(json['ended_at'] as String),
);

Map<String, dynamic> _$RoomToJson(_Room instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'type': const RoomTypeConverter().toJson(instance.type),
  'host_id': instance.hostId,
  'song_id': instance.songId,
  'max_players': instance.maxPlayers,
  'state': const RoomStateConverter().toJson(instance.state),
  'settings': const RoomSettingsConverter().toJson(instance.settings),
  'created_at': instance.createdAt.toIso8601String(),
  'started_at': instance.startedAt?.toIso8601String(),
  'ended_at': instance.endedAt?.toIso8601String(),
};

_RoomParticipant _$RoomParticipantFromJson(Map<String, dynamic> json) =>
    _RoomParticipant(
      roomId: json['room_id'] as String,
      userId: json['user_id'] as String,
      slot: (json['slot'] as num).toInt(),
      joinedAt: DateTime.parse(json['joined_at'] as String),
      isReady: json['is_ready'] as bool? ?? false,
      connectionQuality: json['connection_quality'] as String?,
    );

Map<String, dynamic> _$RoomParticipantToJson(_RoomParticipant instance) =>
    <String, dynamic>{
      'room_id': instance.roomId,
      'user_id': instance.userId,
      'slot': instance.slot,
      'joined_at': instance.joinedAt.toIso8601String(),
      'is_ready': instance.isReady,
      'connection_quality': instance.connectionQuality,
    };
