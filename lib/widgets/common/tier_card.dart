import 'package:flutter/material.dart';
import '../../models/rank.dart';
import '../../theme/app_colors.dart';
import 'rank_badge.dart';

class TierCard extends StatelessWidget {
  final RankTier tier;
  final VoidCallback? onTap;

  const TierCard({required this.tier, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final tierColor = RankColors.getTierColor(tier);
    final tierGradient = RankColors.getTierGradient(tier);
    final hasDivisions = tier.hasDivisions;

    return Material(
      color: const Color(0xFF141722),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tierColor.withValues(alpha: 0.3)),
            gradient: LinearGradient(
              colors: [
                tierColor.withValues(alpha: 0.08),
                const Color(0xFF141722),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tier header
              Row(
                children: [
                  RankBadge(tier: tier, size: 48),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tier.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          tier.tagline,
                          style: TextStyle(
                            fontSize: 12,
                            color: tierColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: tierGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      tier.shortName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // MMR Range
              Row(
                children: [
                  Expanded(
                    child: _MmrRangeItem(
                      label: 'Floor',
                      value: tier.mmrFloor,
                      color: tierColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: tierColor.withValues(alpha: 0.2),
                  ),
                  Expanded(
                    child: _MmrRangeItem(
                      label: 'Ceiling',
                      value: tier.mmrCeiling,
                      color: tierColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Divisions info
              if (hasDivisions)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Divisions',
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF969BAA),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(3, (index) {
                        final division = 3 - index;
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0C14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: tierColor.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'DIV $division',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: tierColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '~${266} MMR',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF969BAA),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0C14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: tierColor.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        size: 20,
                        color: tierColor,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Top 500 players',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MmrRangeItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MmrRangeItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF969BAA)),
        ),
        const SizedBox(height: 4),
        Text(
          _formatMmr(value),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatMmr(int mmr) {
    if (mmr >= 10000) return '10,000+';
    return mmr.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }
}

class CompactTierCard extends StatelessWidget {
  final RankTier tier;
  final int? currentDivision;
  final double progress; // 0.0 to 1.0

  const CompactTierCard({
    required this.tier,
    this.currentDivision,
    this.progress = 0.0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final tierColor = RankColors.getTierColor(tier);
    final hasDivisions = tier.hasDivisions;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tierColor.withValues(alpha: 0.3)),
        gradient: LinearGradient(
          colors: [tierColor.withValues(alpha: 0.08), const Color(0xFF141722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          SmallRankBadge(tier: tier, division: currentDivision, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (hasDivisions && currentDivision != null)
                  Text(
                    'Division $currentDivision',
                    style: TextStyle(
                      fontSize: 11,
                      color: tierColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFF2D3345),
                    valueColor: AlwaysStoppedAnimation(tierColor),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${tier.mmrFloor}–${tier.mmrCeiling}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF969BAA)),
          ),
        ],
      ),
    );
  }
}
