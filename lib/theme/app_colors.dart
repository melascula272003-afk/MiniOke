import 'package:flutter/material.dart';
import '../models/rank.dart';

/// Centralized color constants for MiniOke
/// All colors use 0xFF alpha prefix for consistency

class AppColors {
  AppColors._();

  // === Background & Surface ===
  static const Color background = Color(0xFF090B13);
  static const Color surface = Color(0xFF141722);
  static const Color surfaceElevated = Color(0xFF1E2330);
  static const Color surfaceHover = Color(0xFF252A3A);
  static const Color surfacePressed = Color(0xFF2D3345);

  // === Brand Colors ===
  static const Color violet = Color(0xFF9B7BFF);
  static const Color violetLight = Color(0xFFB8A3FF);
  static const Color violetDark = Color(0xFF7A5DD6);
  static const Color violetMuted = Color(0x409B7BFF); // 25% opacity

  static const Color mint = Color(0xFFB8F28B);
  static const Color mintLight = Color(0xFFD4F8B3);
  static const Color mintDark = Color(0xFF94D16A);
  static const Color mintMuted = Color(0x40B8F28B);

  // === Semantic Colors ===
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB85C);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF5C9EFF);

  // === Text Colors ===
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8BDC6);
  static const Color textMuted = Color(0xFF969BAA);
  static const Color textDisabled = Color(0xFF6B6F7A);
  static const Color textOnViolet = Color(0xFF181A20);
  static const Color textOnMint = Color(0xFF182012);

  // === Border & Divider ===
  static const Color border = Color(0xFF2D3345);
  static const Color borderLight = Color(0xFF3A4055);
  static const Color divider = Color(0xFF1E2330);

  // === Rank Tier Colors ===
  static const Map<String, Color> rankColors = {
    'Croak': Color(0xFF6B8E5C),
    'Hum': Color(0xFF5A9BD8),
    'Chord': Color(0xFF7B6FD6),
    'Melody': Color(0xFFE8A838),
    'Crescendo': Color(0xFFE06C75),
    'Forte': Color(0xFFD19A66),
    'Virtuoso': Color(0xFFC678DD),
    'Maestro': Color(0xFFBE5046),
    'Encore': Color(0xFFFFD700),
  };

  static const Map<String, Color> rankColorsDark = {
    'Croak': Color(0xFF4A6B3D),
    'Hum': Color(0xFF3D7AB5),
    'Chord': Color(0xFF5A4FA0),
    'Melody': Color(0xFFB8860B),
    'Crescendo': Color(0xFFB04A50),
    'Forte': Color(0xFF9E7345),
    'Virtuoso': Color(0xFF995BB0),
    'Maestro': Color(0xFF8B3A30),
    'Encore': Color(0xFFB8860B),
  };

  static const Map<String, LinearGradient> rankGradients = {
    'Croak': LinearGradient(
      colors: [Color(0xFF6B8E5C), Color(0xFF4A6B3D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Hum': LinearGradient(
      colors: [Color(0xFF5A9BD8), Color(0xFF3D7AB5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Chord': LinearGradient(
      colors: [Color(0xFF7B6FD6), Color(0xFF5A4FA0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Melody': LinearGradient(
      colors: [Color(0xFFE8A838), Color(0xFFB8860B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Crescendo': LinearGradient(
      colors: [Color(0xFFE06C75), Color(0xFFB04A50)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Forte': LinearGradient(
      colors: [Color(0xFFD19A66), Color(0xFF9E7345)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Virtuoso': LinearGradient(
      colors: [Color(0xFFC678DD), Color(0xFF995BB0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Maestro': LinearGradient(
      colors: [Color(0xFFBE5046), Color(0xFF8B3A30)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    'Encore': LinearGradient(
      colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  };

  // === Difficulty Colors ===
  static const Map<String, Color> difficultyColors = {
    'easy': Color(0xFF4CAF50),
    'normal': Color(0xFF2196F3),
    'hard': Color(0xFFFF9800),
    'expert': Color(0xFFF44336),
  };

  // === Grade Colors ===
  static const Map<String, Color> gradeColors = {
    'S': Color(0xFFFFD700),
    'A': Color(0xFF4CAF50),
    'B': Color(0xFF2196F3),
    'C': Color(0xFFFF9800),
    'D': Color(0xFFFF5722),
    'F': Color(0xFFF44336),
  };

  // === Score Colors ===
  static const Color scorePerfect = Color(0xFFFFD700);
  static const Color scoreGreat = Color(0xFF4CAF50);
  static const Color scoreGood = Color(0xFF2196F3);
  static const Color scoreOkay = Color(0xFFFF9800);
  static const Color scoreMiss = Color(0xFFF44336);
}

extension RankColorExt on String {
  Color get rankColor => AppColors.rankColors[this] ?? AppColors.violet;
  Color get rankColorDark =>
      AppColors.rankColorsDark[this] ?? AppColors.violetDark;
  LinearGradient get rankGradient =>
      AppColors.rankGradients[this] ??
      LinearGradient(
        colors: [AppColors.violet, AppColors.violetDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

/// RankColors helper class for RankTier enum
class RankColors {
  static Color getTierColor(RankTier tier) {
    return tier.when(
      croak: () => const Color(0xFF6B8E5C),
      hum: () => const Color(0xFF5A9BD8),
      chord: () => const Color(0xFF7B6FD6),
      melody: () => const Color(0xFFE8A838),
      crescendo: () => const Color(0xFFE06C75),
      forte: () => const Color(0xFFD19A66),
      virtuoso: () => const Color(0xFFC678DD),
      maestro: () => const Color(0xFFBE5046),
      encore: () => const Color(0xFFFFD700),
    );
  }

  static Color getTierColorDark(RankTier tier) {
    return tier.when(
      croak: () => const Color(0xFF4A6B3D),
      hum: () => const Color(0xFF3D7AB5),
      chord: () => const Color(0xFF5A4FA0),
      melody: () => const Color(0xFFB8860B),
      crescendo: () => const Color(0xFFB04A50),
      forte: () => const Color(0xFF9E7345),
      virtuoso: () => const Color(0xFF995BB0),
      maestro: () => const Color(0xFF8B3A30),
      encore: () => const Color(0xFFB8860B),
    );
  }

  static LinearGradient getTierGradient(RankTier tier) {
    return tier.when(
      croak: () => const LinearGradient(
        colors: [Color(0xFF6B8E5C), Color(0xFF4A6B3D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      hum: () => const LinearGradient(
        colors: [Color(0xFF5A9BD8), Color(0xFF3D7AB5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      chord: () => const LinearGradient(
        colors: [Color(0xFF7B6FD6), Color(0xFF5A4FA0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      melody: () => const LinearGradient(
        colors: [Color(0xFFE8A838), Color(0xFFB8860B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      crescendo: () => const LinearGradient(
        colors: [Color(0xFFE06C75), Color(0xFFB04A50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      forte: () => const LinearGradient(
        colors: [Color(0xFFD19A66), Color(0xFF9E7345)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      virtuoso: () => const LinearGradient(
        colors: [Color(0xFFC678DD), Color(0xFF995BB0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      maestro: () => const LinearGradient(
        colors: [Color(0xFFBE5046), Color(0xFF8B3A30)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      encore: () => const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}
