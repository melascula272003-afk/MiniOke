import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/match.dart';
import '../models/rank.dart';
import '../providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../providers/user_provider.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common/leaderboard_tile.dart';
import '../widgets/common/loading_shimmer.dart';
import '../widgets/common/rank_badge.dart';
import '../widgets/common/mmr_progress_bar.dart';
import '../widgets/common/tier_card.dart';
import 'auth_page.dart';

class RankPage extends ConsumerStatefulWidget {
  const RankPage({super.key});

  @override
  ConsumerState<RankPage> createState() => _RankPageState();
}

class _RankPageState extends ConsumerState<RankPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _leaderboardScope = 'global';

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
    final user = ref.watch(currentUserProvider);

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
              Expanded(
                child: _SeasonStat(
                  'Win Rate',
                  rank != null && (rank.wins + rank.losses) > 0
                      ? '${((rank.wins / (rank.wins + rank.losses)) * 100).round()}%'
                      : '—',
                ),
              ),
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
    final seasonAsync = ref.watch(currentSeasonProvider);
    final seasonId = seasonAsync.asData?.value.id;
    if (seasonId == null || seasonId.isEmpty) {
      return seasonAsync.when(
        loading: () => ListView.builder(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          itemCount: 6,
          itemBuilder: (_, _) => LoadingShimmer.leaderboardTile(),
        ),
        error: (_, _) => const Center(
          child: Text(
            'No active season found.',
            style: TextStyle(color: Color(0xFF969BAA)),
          ),
        ),
        data: (_) => const SizedBox.shrink(),
      );
    }

    final profile = ref.watch(currentUserProfileProvider).asData?.value;
    final scopeValue = _leaderboardScope == 'region'
        ? (profile?.region ?? 'PH')
        : null;

    final query = LeaderboardQuery(
      seasonId: seasonId,
      scope: _leaderboardScope,
      scopeValue: scopeValue,
      limit: 100,
    );

    final leaderboardAsync = ref.watch(leaderboardProvider(query));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
          child: Row(
            children: [
              for (final scope in const [
                ('global', 'Global'),
                ('region', 'Region'),
                ('friends', 'Friends'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(scope.$2),
                    selected: _leaderboardScope == scope.$1,
                    onSelected: (_) =>
                        setState(() => _leaderboardScope = scope.$1),
                    selectedColor:
                        const Color(0xFF9B7BFF).withValues(alpha: 0.25),
                    backgroundColor: const Color(0xFF141722),
                    labelStyle: TextStyle(
                      color: _leaderboardScope == scope.$1
                          ? Colors.white
                          : const Color(0xFF969BAA),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              const Spacer(),
              if (_leaderboardScope == 'friends')
                TextButton.icon(
                  onPressed: () => _showAddFriendDialog(query),
                  icon: const Icon(Icons.person_add_rounded, size: 16),
                  label: const Text('Add'),
                ),
            ],
          ),
        ),
        Expanded(
          child: leaderboardAsync.when(
            loading: () => ListView.builder(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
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
                  const Text(
                    'Failed to load leaderboard',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(leaderboardProvider(query)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (entries) {
              if (entries.isEmpty) {
                return const Center(
                  child: Text(
                    'No leaderboard entries in this scope yet.',
                    style: TextStyle(color: Color(0xFF969BAA)),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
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
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showAddFriendDialog(LeaderboardQuery query) async {
    final controller = TextEditingController();
    final username = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF141722),
        title: const Text('Add Friend'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Singer username'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Add Friend'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (username == null || username.isEmpty || !mounted) return;
    try {
      await ref.read(supabaseServiceProvider).addFriendByUsername(username);
      ref.invalidate(leaderboardProvider(query));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $username to your friends!')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add friend: $error')),
      );
    }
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
    final user = ref.watch(currentUserProvider);
    final localHistory =
        ref.watch(localSingHistoryProvider).asData?.value ?? const [];
    final onlineMatchesAsync = user != null
        ? ref.watch(userMatchesProvider(user.id))
        : const AsyncData<List<Match>>([]);

    return onlineMatchesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _buildLocalHistoryList(localHistory),
      data: (matches) {
        if (matches.isEmpty && localHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 48,
                  color: Color(0xFF969BAA),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No sessions yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sing a song to record your score history',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          children: [
            if (matches.isNotEmpty) ...[
              const Text(
                'RANKED MATCHES',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF969BAA),
                ),
              ),
              const SizedBox(height: 10),
              for (final match in matches)
                _MatchHistoryTile(match: match, currentUserId: user?.id ?? ''),
              const SizedBox(height: 20),
            ],
            if (localHistory.isNotEmpty) ...[
              const Text(
                'RECENT SESSIONS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF969BAA),
                ),
              ),
              const SizedBox(height: 10),
              for (final session in localHistory)
                _LocalSessionTile(session: session),
            ],
          ],
        );
      },
    );
  }

  Widget _buildLocalHistoryList(List<LocalSingSession> sessions) {
    if (sessions.isEmpty) {
      return const Center(
        child: Text(
          'Your singing history will appear here',
          style: TextStyle(color: Color(0xFF969BAA)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
      itemCount: sessions.length,
      itemBuilder: (_, index) => _LocalSessionTile(session: sessions[index]),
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
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                );
              },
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

class _MatchHistoryTile extends StatelessWidget {
  const _MatchHistoryTile({
    required this.match,
    required this.currentUserId,
  });

  final Match match;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final isWin = match.winnerId == currentUserId;
    final isDraw = match.isDraw;
    final delta = match.playerA == currentUserId
        ? match.mmrDeltaA
        : match.mmrDeltaB;
    final statusColor = isDraw
        ? const Color(0xFF969BAA)
        : isWin
            ? const Color(0xFF4CAF50)
            : const Color(0xFFF44336);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                isDraw ? 'D' : (isWin ? 'W' : 'L'),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${match.format.label.toUpperCase()} Ranked Match',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  match.endedAt != null
                      ? 'Ended ${match.endedAt!.toLocal().toString().substring(0, 16)}'
                      : 'In progress',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF969BAA),
                  ),
                ),
              ],
            ),
          ),
          if (delta != null)
            Text(
              '${delta >= 0 ? '+' : ''}$delta MMR',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: delta >= 0
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336),
              ),
            ),
        ],
      ),
    );
  }
}

class _LocalSessionTile extends StatelessWidget {
  const _LocalSessionTile({required this.session});

  final LocalSingSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF9B7BFF).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${session.score}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF9B7BFF),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.songTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${session.songArtist} · ${session.mode.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF969BAA),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${session.pitchAccuracy.round()}% pitch',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4CAF50),
            ),
          ),
        ],
      ),
    );
  }
}
