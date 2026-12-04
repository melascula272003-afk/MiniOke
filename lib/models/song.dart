import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import 'json_converters.dart';

part 'song.freezed.dart';
part 'song.g.dart';

@freezed
sealed class Song with _$Song {
  const factory Song({
    required String id,
    required String title,
    required String artist,
    required String genre,
    required String language,
    required int durationSeconds,
    @ColorIntConverter() required int coverColor,
    String? coverUrl,
    required bool isFeatured,
    int? bpm,
    @SongDifficultyConverter() SongDifficulty? difficulty,
    String? midiRefPath,
  }) = _Song;

  factory Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);
}

extension SongExt on Song {
  Color get coverColorValue => Color(coverColor | 0xFF000000);

  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get difficultyLabel => difficulty?.label ?? '—';
  int get difficultyValue =>
      difficulty?.when(
        easy: () => 1,
        normal: () => 2,
        hard: () => 3,
        expert: () => 4,
      ) ??
      0;

  bool get hasMidiRef => midiRefPath != null && midiRefPath!.isNotEmpty;
}

@freezed
sealed class SongDifficulty with _$SongDifficulty {
  const factory SongDifficulty.easy() = _Easy;
  const factory SongDifficulty.normal() = _Normal;
  const factory SongDifficulty.hard() = _Hard;
  const factory SongDifficulty.expert() = _Expert;
}

extension SongDifficultyExt on SongDifficulty {
  String get label => when(
    easy: () => 'Easy',
    normal: () => 'Normal',
    hard: () => 'Hard',
    expert: () => 'Expert',
  );

  Color get color => when(
    easy: () => const Color(0xFF4CAF50),
    normal: () => const Color(0xFF2196F3),
    hard: () => const Color(0xFFFF9800),
    expert: () => const Color(0xFFF44336),
  );

  static SongDifficulty fromString(String value) {
    return switch (value.toLowerCase()) {
      'easy' => SongDifficulty.easy(),
      'normal' => SongDifficulty.normal(),
      'hard' => SongDifficulty.hard(),
      'expert' => SongDifficulty.expert(),
      _ => SongDifficulty.normal(),
    };
  }
}
