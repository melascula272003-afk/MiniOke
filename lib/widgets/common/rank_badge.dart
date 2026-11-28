import 'package:flutter/material.dart';
import '../../models/rank.dart';
import '../../theme/app_colors.dart';

class RankBadge extends StatelessWidget {
  final RankTier tier;
  final int? division;
  final double size;
  final bool showDivision;

  const RankBadge({
    required this.tier,
    this.division,
    this.size = 48,
    this.showDivision = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tierColor = RankColors.getTierColor(tier);
    final tierGradient = RankColors.getTierGradient(tier);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: tierGradient,
        borderRadius: BorderRadius.circular(size * 0.25),
        boxShadow: [
          BoxShadow(
            color: tierColor.withValues(alpha: 0.4),
            blurRadius: size * 0.15,
            spreadRadius: size * 0.02,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tier.shortName,
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: size * 0.01,
              ),
            ),
            if (showDivision && division != null && tier.hasDivisions) ...[
              const SizedBox(height: 2),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size * 0.08,
                  vertical: size * 0.02,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(size * 0.1),
                ),
                child: Text(
                  'DIV $division',
                  style: TextStyle(
                    fontSize: size * 0.11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SmallRankBadge extends StatelessWidget {
  final RankTier tier;
  final int? division;
  final double size;

  const SmallRankBadge({
    required this.tier,
    this.division,
    this.size = 28,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: RankColors.getTierGradient(tier),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Text(
          tier.shortName,
          style: TextStyle(
            fontSize: size * 0.3,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class RankTierIcon extends StatelessWidget {
  final RankTier tier;
  final double size;

  const RankTierIcon({required this.tier, this.size = 24, super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      _getTierIcon(tier),
      size: size,
      color: RankColors.getTierColor(tier),
    );
  }

  IconData _getTierIcon(RankTier tier) {
    return tier.when(
      croak: () => Icons.music_note_rounded,
      hum: () => Icons.graphic_eq_rounded,
      chord: () => Icons.audiotrack_rounded,
      melody: () => Icons.music_video_rounded,
      crescendo: () => Icons.waves_rounded,
      forte: () => Icons.volume_up_rounded,
      virtuoso: () => Icons.star_rounded,
      maestro: () => Icons.diamond_rounded,
      encore: () => Icons.emoji_events_rounded,
    );
  }
}
