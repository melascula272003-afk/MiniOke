import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/rank.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/common/leaderboard_tile.dart';
import '../widgets/common/loading_shimmer.dart';
import '../widgets/common/rank_badge.dart';
import '../widgets/common/mmr_progress_bar.dart';
import '../widgets/common/tier_card.dart';

class RankPage extends ConsumerStatefulWidget {
  const RankPage({super.key});

  @override
  ConsumerState<RankPage> createState() => _RankPageState();
}

class _RankPageState extends ConsumerState<RankPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateChangesProvider);
    final user = authState.asData?.value.session?.user;

    if (user == null) {
      return _buildAuthRequired(context);
    }

    final currentUserRank = ref.watch(currentUserRankProvider);
    final currentSeason = ref.watch(currentSeasonProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9B7BFF), Color(0xFF7A5DD6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.leaderboard_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rank',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Your competitive journey',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Current Rank Summary
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: currentUserRank.when(
                loading: () => LoadingShimmer.rankBadge(),
                error: (_, _) => const SizedBox(),
                data: (rank) {
                  if (rank == null) return const SizedBox();
                  return _buildRankSummary(rank, currentSeason.asData?.value);
                },
              ),
            ),
          ),

          // Season Info
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: currentSeason.when(
                loading: () => const SizedBox(),
                error: (_, _) => const SizedBox(),
                data: (season) {
                  final rank = currentUserRank.asData?.value;
                  return _buildSeasonInfo(season, rank);
                },
              ),
            ),
          ),

          // MMR Progress
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            sliver: SliverToBoxAdapter(
              child: currentUserRank.when(
                loading: () => const SizedBox(),
                error: (_, _) => const SizedBox(),
                data: (rank) {
                  if (rank == null) return const SizedBox();
                  return MmrProgressBar(rank: rank);
                },
              ),
            ),
          ),

          // Tab Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: const Color(0xFF9B7BFF),
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF969BAA),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(text: 'Leaderboard'),
                  Tab(text: 'Tier List'),
                  Tab(text: 'History'),
                ],
              ),
            ),
          ),

          // Tab Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLeaderboardTab(),
                _buildTierListTab(),
                _buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankSummary(Rank rank, Season? season) {
    final tier = rank.tier;
    final tierColor = RankColors.getTierColor(tier);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            tierColor.withValues(alpha: 0.2),
            tierColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tierColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RankBadge(tier: tier, size: 72),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tier.name,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (tier.hasDivisions)
                    Text(
                      'Division ${4 - rank.division}',
                      style: TextStyle(
                        fontSize: 14,
                        color: tierColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '${rank.mmr} MMR ${rank.isPlacement ? '(${rank.placementRemaining} placement matches left)' : ''}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF969BAA),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _buildSeasonInfo(Season season, Rank? rank) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SEASON ${season.number}: ${season.name.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF969BAA),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: season.isCurrent
                      ? const Color(0xFF4CAF50).withValues(alpha: 0.15)
                      : const Color(0xFF969BAA).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  season.isCurrent
                      ? 'ACTIVE'
                      : season.isUpcoming
                      ? 'UPCOMING'
                      : 'ENDED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: season.isCurrent
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF969BAA),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SeasonStat('Time Left', season.timeRemainingLabel),
              ),
              Expanded(child: _SeasonStat('Your Rank', '#1,234')),
              Expanded(
                child: _SeasonStat('Peak', rank?.peakTier.shortName ?? '—'),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2);
  }

  Widget _buildLeaderboardTab() {
    final query = LeaderboardQuery(
      seasonId: ref.watch(currentSeasonProvider).asData?.value.id ?? '',
      scope: 'global',
      limit: 100,
    );

    final leaderboardAsync = ref.watch(leaderboardProvider(query));

    return leaderboardAsync.when(
      loading: () => ListView.builder(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        itemCount: 6,
        itemBuilder: (_, _) => LoadingShimmer.leaderboardTile(),
      ),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Color(0xFF969BAA),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load leaderboard',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(leaderboardProvider(query)),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (entries) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final isCurrentUser =
              entry.userId == ref.read(currentUserProvider)?.id;
          return LeaderboardTile(
            entry: entry,
            rank: index + 1,
            isCurrentUser: isCurrentUser,
          );
        },
      ),
    );
  }

  Widget _buildTierListTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
      children: RankTierExt.values.reversed.map((tier) {
        return TierCard(
          tier: tier,
        ).animate().fadeIn(delay: (tier.order * 50).ms).slideX(begin: 0.2);
      }).toList(),
    );
  }

  Widget _buildHistoryTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_rounded, size: 48, color: Color(0xFF969BAA)),
          const SizedBox(height: 16),
          const Text(
            'Match History',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your match history will appear here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthRequired(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF141722),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.lock_outline_rounded,
                size: 36,
                color: Color(0xFF969BAA),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sign in to view rank',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create an account to track your MMR, climb the leaderboards, and earn seasonal rewards.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.6),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Sign Up / Sign In'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF9B7BFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeasonStat extends StatelessWidget {
  const _SeasonStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF969BAA)),
        ),
      ],
    );
  }
}
