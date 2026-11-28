import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/rank.dart';
import '../../models/leaderboard_entry.dart';
import '../../theme/app_colors.dart';
import 'rank_badge.dart';
import 'loading_shimmer.dart';

class LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final bool isCurrentUser;

  const LeaderboardTile({
    required this.entry,
    required this.rank,
    this.isCurrentUser = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tierColor = RankColors.getTierColor(entry.tier);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? const Color(0xFF9B7BFF).withValues(alpha: 0.1)
            : const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrentUser
              ? const Color(0xFF9B7BFF)
              : const Color(0xFF2D3345),
          width: isCurrentUser ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Rank number
          SizedBox(
            width: 44,
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _getRankColor(rank),
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(width: 12),

          // Rank badge
          SmallRankBadge(tier: entry.tier, division: entry.division, size: 32),

          const SizedBox(width: 12),

          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: tierColor.withValues(alpha: 0.2),
            backgroundImage: entry.avatarUrl != null
                ? NetworkImage(entry.avatarUrl!)
                : null,
            onBackgroundImageError: (_, _) {},
            child: entry.avatarUrl == null
                ? Text(
                    _getInitials(entry.username),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: tierColor,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 12),

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.username,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isCurrentUser
                              ? const Color(0xFF9B7BFF)
                              : Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrentUser)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF9B7BFF,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9B7BFF),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.tier.name} ${entry.tier.hasDivisions ? "Division ${4 - entry.division}" : ""}',
                  style: TextStyle(
                    fontSize: 11,
                    color: tierColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // MMR
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.mmr} MMR',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                _getRankChange(rank),
                style: const TextStyle(fontSize: 10, color: Color(0xFF969BAA)),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (rank * 30).ms).slideX(begin: 0.2);
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return const Color(0xFF969BAA);
    }
  }

  String _getInitials(String username) {
    final parts = username.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username.substring(0, 2).toUpperCase();
  }

  String _getRankChange(int rank) {
    // Mock rank change - would come from actual data
    if (rank <= 3) return 'Top $rank';
    return 'Rank $rank';
  }
}

class LeaderboardShimmer extends StatelessWidget {
  const LeaderboardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 44),
          const SizedBox(width: 12),
          LoadingShimmer.rankBadge(),
          const SizedBox(width: 12),
          LoadingShimmer.circular(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingShimmer.textLine(width: 120, height: 16),
                const SizedBox(height: 4),
                LoadingShimmer.textLine(width: 80, height: 12),
              ],
            ),
          ),
          LoadingShimmer.textLine(width: 60, height: 16),
        ],
      ),
    );
  }
}
