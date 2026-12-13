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
  durationSeconds: (json['duration_seconds'] as num).toInt(),
  coverColor: const ColorIntConverter().fromJson(json['cover_color']),
  coverUrl: json['cover_url'] as String?,
  isFeatured: json['is_featured'] as bool,
  bpm: (json['bpm'] as num?)?.toInt(),
  difficulty: _$JsonConverterFromJson<String, SongDifficulty>(
    json['difficulty'],
    const SongDifficultyConverter().fromJson,
  ),
  midiRefPath: json['midi_ref_path'] as String?,
);

Map<String, dynamic> _$SongToJson(_Song instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'artist': instance.artist,
  'genre': instance.genre,
  'language': instance.language,
  'duration_seconds': instance.durationSeconds,
  'cover_color': const ColorIntConverter().toJson(instance.coverColor),
  'cover_url': instance.coverUrl,
  'is_featured': instance.isFeatured,
  'bpm': instance.bpm,
  'difficulty': _$JsonConverterToJson<String, SongDifficulty>(
    instance.difficulty,
    const SongDifficultyConverter().toJson,
  ),
  'midi_ref_path': instance.midiRefPath,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
