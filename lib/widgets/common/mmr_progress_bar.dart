import 'package:flutter/material.dart';
import '../../models/rank.dart';
import '../../theme/app_colors.dart';

class MmrProgressBar extends StatelessWidget {
  final Rank rank;
  final double height;
  final bool showLabels;

  const MmrProgressBar({
    required this.rank,
    this.height = 8,
    this.showLabels = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tier = rank.tier;
    final tierColor = RankColors.getTierColor(tier);
    final progressToNextTier = rank.progressToNextTier;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabels) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress to ${tier.nextTier?.name ?? "Max"}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF969BAA)),
              ),
              Text(
                '${(progressToNextTier * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tierColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        Stack(
          children: [
            // Background track
            Container(
              height: height,
              decoration: BoxDecoration(
                color: const Color(0xFF2D3345),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
            // Division segments (if applicable)
            if (tier.hasDivisions)
              Row(
                children: List.generate(3, (index) {
                  final segmentProgress = ((index + 1) / 3.0);
                  final isCompleted = progressToNextTier >= segmentProgress;
                  final isCurrent =
                      progressToNextTier > (index / 3.0) &&
                      progressToNextTier < segmentProgress;

                  return Expanded(
                    child: Container(
                      height: height,
                      margin: EdgeInsets.only(right: index < 2 ? 2 : 0),
                      decoration: BoxDecoration(
                        color: isCompleted || isCurrent
                            ? tierColor.withValues(alpha: isCurrent ? 0.5 : 1.0)
                            : const Color(0xFF2D3345),
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                    ),
                  );
                }),
              )
            else
              // Single progress bar for top tier
              FractionallySizedBox(
                widthFactor: progressToNextTier.clamp(0.0, 1.0),
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [tierColor, tierColor.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(height / 2),
                    boxShadow: [
                      BoxShadow(
                        color: tierColor.withValues(alpha: 0.5),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            // Animated progress fill
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              height: height,
              width:
                  MediaQuery.of(context).size.width *
                  progressToNextTier.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tierColor, tierColor.withValues(alpha: 0.7)],
                ),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ],
        ),
        if (showLabels && tier.hasDivisions) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Division ${4 - rank.division}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF969BAA)),
              ),
              Text(
                '${rank.mmrToNextDivision} MMR to Division ${3 - rank.division}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: tierColor,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class TierProgressIndicator extends StatelessWidget {
  final RankTier currentTier;
  final double progress; // 0.0 to 1.0
  final double height;

  const TierProgressIndicator({
    required this.currentTier,
    required this.progress,
    this.height = 6,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tierColor = RankColors.getTierColor(currentTier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              currentTier.name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tierColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFF2D3345),
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tierColor, tierColor.withValues(alpha: 0.7)],
                ),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
