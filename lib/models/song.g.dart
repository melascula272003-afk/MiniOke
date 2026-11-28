// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Song _$SongFromJson(Map<String, dynamic> json) => _Song(
  id: json['id'] as String,
  title: json['title'] as String,
  artist: json['artist'] as String,
  genre: json['genre'] as String,
  language: json['language'] as String,
  durationSeconds: (json['durationSeconds'] as num).toInt(),
  coverColor: (json['coverColor'] as num).toInt(),
  coverUrl: json['coverUrl'] as String?,
  isFeatured: json['isFeatured'] as bool,
  bpm: (json['bpm'] as num?)?.toInt(),
  difficulty: _$JsonConverterFromJson<String, SongDifficulty>(
    json['difficulty'],
    const SongDifficultyConverter().fromJson,
  ),
  midiRefPath: json['midiRefPath'] as String?,
);

Map<String, dynamic> _$SongToJson(_Song instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'artist': instance.artist,
  'genre': instance.genre,
  'language': instance.language,
  'durationSeconds': instance.durationSeconds,
  'coverColor': instance.coverColor,
  'coverUrl': instance.coverUrl,
  'isFeatured': instance.isFeatured,
  'bpm': instance.bpm,
  'difficulty': _$JsonConverterToJson<String, SongDifficulty>(
    instance.difficulty,
    const SongDifficultyConverter().toJson,
  ),
  'midiRefPath': instance.midiRefPath,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
