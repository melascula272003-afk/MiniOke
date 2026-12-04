import 'package:freezed_annotation/freezed_annotation.dart';
import 'rank.dart';
import 'room.dart';
import 'match.dart';
import 'song.dart';

/// ColorInt JSON Converter — accepts Postgres 8-char hex strings ('FF573F9E')
/// as well as integer ARGB values (0xFF573F9E).
class ColorIntConverter implements JsonConverter<int, Object?> {
  const ColorIntConverter();

  @override
  int fromJson(Object? json) {
    if (json is num) return json.toInt();
    if (json is String) {
      final cleaned = json.trim().replaceFirst('#', '').replaceFirst('0x', '');
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return parsed | 0xFF000000;
    }
    return 0xFF7657D5;
  }

  @override
  Object toJson(int object) =>
      (object | 0xFF000000).toRadixString(16).toUpperCase().padLeft(8, '0');
}

/// Nullable RankTier JSON Converter — defaults null (e.g. brand-new peak_tier)
/// to Croak instead of throwing a cast error.
class NullableRankTierConverter implements JsonConverter<RankTier, String?> {
  const NullableRankTierConverter();

  @override
  RankTier fromJson(String? json) {
    if (json == null || json.isEmpty) return const RankTier.croak();
    return RankTierExt.fromString(json);
  }

  @override
  String toJson(RankTier object) => const RankTierConverter().toJson(object);
}

/// RoomSettings JSON Converter
class RoomSettingsConverter
    implements JsonConverter<RoomSettings, Map<String, dynamic>> {
  const RoomSettingsConverter();

  @override
  RoomSettings fromJson(Map<String, dynamic> json) {
    return RoomSettings(
      bestOf: json['bestOf'] as int? ?? 3,
      allowSpectators: json['allowSpectators'] as bool? ?? true,
      practiceMode: json['practiceMode'] as bool? ?? false,
      extra: Map<String, dynamic>.from(json['extra'] ?? {}),
    );
  }

  @override
  Map<String, dynamic> toJson(RoomSettings object) => {
    'bestOf': object.bestOf,
    'allowSpectators': object.allowSpectators,
    'practiceMode': object.practiceMode,
    'extra': object.extra,
  };
}

/// RankTier JSON Converter
class RankTierConverter implements JsonConverter<RankTier, String> {
  const RankTierConverter();

  @override
  RankTier fromJson(String json) {
    return RankTierExt.fromString(json);
  }

  @override
  String toJson(RankTier object) => object.when(
    croak: () => 'croak',
    hum: () => 'hum',
    chord: () => 'chord',
    melody: () => 'melody',
    crescendo: () => 'crescendo',
    forte: () => 'forte',
    virtuoso: () => 'virtuoso',
    maestro: () => 'maestro',
    encore: () => 'encore',
  );
}

/// RoomType JSON Converter
class RoomTypeConverter implements JsonConverter<RoomType, String> {
  const RoomTypeConverter();

  @override
  RoomType fromJson(String json) {
    return RoomTypeExt.fromString(json);
  }

  @override
  String toJson(RoomType object) =>
      object.when(casual: () => 'casual', competitive: () => 'competitive');
}

/// RoomState JSON Converter
class RoomStateConverter implements JsonConverter<RoomState, String> {
  const RoomStateConverter();

  @override
  RoomState fromJson(String json) {
    return RoomStateExt.fromString(json);
  }

  @override
  String toJson(RoomState object) => object.when(
    waiting: () => 'waiting',
    countdown: () => 'countdown',
    singing: () => 'singing',
    scoring: () => 'scoring',
    ended: () => 'ended',
  );
}

/// MatchFormat JSON Converter
class MatchFormatConverter implements JsonConverter<MatchFormat, String> {
  const MatchFormatConverter();

  @override
  MatchFormat fromJson(String json) {
    return MatchFormatExt.fromString(json);
  }

  @override
  String toJson(MatchFormat object) =>
      object.when(bo1: () => 'bo1', bo3: () => 'bo3', bo5: () => 'bo5');
}

/// SongDifficulty JSON Converter
class SongDifficultyConverter implements JsonConverter<SongDifficulty, String> {
  const SongDifficultyConverter();

  @override
  SongDifficulty fromJson(String json) {
    return SongDifficultyExt.fromString(json);
  }

  @override
  String toJson(SongDifficulty object) => object.when(
    easy: () => 'easy',
    normal: () => 'normal',
    hard: () => 'hard',
    expert: () => 'expert',
  );
}
