// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Room _$RoomFromJson(Map<String, dynamic> json) => _Room(
  id: json['id'] as String,
  code: json['code'] as String,
  type: const RoomTypeConverter().fromJson(json['type'] as String),
  hostId: json['hostId'] as String,
  songId: json['songId'] as String,
  maxPlayers: (json['maxPlayers'] as num?)?.toInt() ?? 2,
  state: const RoomStateConverter().fromJson(json['state'] as String),
  settings: const RoomSettingsConverter().fromJson(
    json['settings'] as Map<String, dynamic>,
  ),
  createdAt: DateTime.parse(json['createdAt'] as String),
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  endedAt: json['endedAt'] == null
      ? null
      : DateTime.parse(json['endedAt'] as String),
);

Map<String, dynamic> _$RoomToJson(_Room instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'type': const RoomTypeConverter().toJson(instance.type),
  'hostId': instance.hostId,
  'songId': instance.songId,
  'maxPlayers': instance.maxPlayers,
  'state': const RoomStateConverter().toJson(instance.state),
  'settings': const RoomSettingsConverter().toJson(instance.settings),
  'createdAt': instance.createdAt.toIso8601String(),
  'startedAt': instance.startedAt?.toIso8601String(),
  'endedAt': instance.endedAt?.toIso8601String(),
};

_RoomParticipant _$RoomParticipantFromJson(Map<String, dynamic> json) =>
    _RoomParticipant(
      roomId: json['roomId'] as String,
      userId: json['userId'] as String,
      slot: (json['slot'] as num).toInt(),
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      isReady: json['isReady'] as bool? ?? false,
      connectionQuality: json['connectionQuality'] as String?,
    );

Map<String, dynamic> _$RoomParticipantToJson(_RoomParticipant instance) =>
    <String, dynamic>{
      'roomId': instance.roomId,
      'userId': instance.userId,
      'slot': instance.slot,
      'joinedAt': instance.joinedAt.toIso8601String(),
      'isReady': instance.isReady,
      'connectionQuality': instance.connectionQuality,
    };
