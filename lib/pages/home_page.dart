import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/song_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/common/genre_chip.dart';
import '../widgets/common/loading_shimmer.dart';
import '../models/song.dart';
import 'auth_page.dart';
import 'song_preview_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tabIndex = 0;
  final _searchController = TextEditingController();
  String _activeGenre = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateChangesProvider);
    final isAuthenticated =
        authState.hasValue && authState.value?.session != null;
    final configurationError = ref.watch(configurationErrorProvider);
    final isOffline = ref.watch(supabaseClientProvider) == null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            // Top Bar
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
              sliver: SliverToBoxAdapter(
                child: _TopBar(
                  isAuthenticated: isAuthenticated,
                  onProfileTap: () => _navigateToProfile(),
                ),
              ),
            ),

            // Configuration Error / Status Banner
            if (!isAuthenticated && _tabIndex != 3)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                sliver: SliverToBoxAdapter(
                  child: _StatusBanner(
                    message:
                        configurationError ??
                        (isOffline
                            ? 'Offline catalog mode. Connect Supabase for accounts and cloud features.'
                            : 'Sign in to access competitive mode, rankings, and cloud sync'),
                    icon: Icons.cloud_off_rounded,
                    color: const Color(0xFF969BAA),
                    onTap: () => _navigateToAuth(),
                  ),
                ),
              ),

            // Section Header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
              sliver: SliverToBoxAdapter(
                child: Text(
                  _tabIndex == 0
                      ? 'Find your\nnext high note.'
                      : _tabIndex == 1
                      ? 'Find your\nsound.'
                      : _tabIndex == 2
                      ? 'Your rank,\nyour journey.'
                      : 'Your voice,\nyour profile.',
                  style: const TextStyle(
                    fontSize: 36,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.3,
                  ),
                ),
              ),
            ),

            // Search Field
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              sliver: SliverToBoxAdapter(
                child: _SearchField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),

            // Genre Filter Chips
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              sliver: SliverToBoxAdapter(
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final genre in const [
                        'All',
                        'OPM',
                        'Pop',
                        'R&B',
                        'Indie',
                        'Rock',
                        'Ballad',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GenreChip(
                            label: genre,
                            selected: _activeGenre == genre,
                            onTap: () => setState(() => _activeGenre = genre),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Content based on tab
            if (_tabIndex == 0)
              _buildDiscoverTab()
            else if (_tabIndex == 1)
              _buildSearchTab()
            else if (_tabIndex == 2)
              _buildRankTab()
            else
              _buildProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _tabIndex = index;
            if (index != 1) _searchController.clear();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard_rounded),
            label: 'Rank',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverTab() {
    final filter = ref.watch(songSearchNotifierProvider);
    final songsAsync = ref.watch(
      songsProvider(
        filter.copyWith(
          genre: _activeGenre == 'All' ? null : _activeGenre,
          search: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
        ),
      ),
    );

    return songsAsync.when(
      loading: () => _buildSongListShimmer(),
      error: (error, _) => _LoadError(
        error: error.toString(),
        onRetry: () => ref.invalidate(songsProvider),
      ),
      data: (songs) {
        final featuredSongs = songs.where((s) => s.isFeatured).toList();
        final regularSongs = songs.where((s) => !s.isFeatured).toList();

        if (songs.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 36, 22, 60),
            sliver: SliverToBoxAdapter(
              child: _EmptyState(
                message: _searchController.text.isNotEmpty
                    ? 'No songs match your search. Try another title or artist.'
                    : 'No songs in this genre yet. Try another filter.',
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 32),
          sliver: SliverList.separated(
            itemCount: (featuredSongs.isNotEmpty ? 1 : 0) + regularSongs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (featuredSongs.isNotEmpty && index == 0) {
                return _FeaturedCard(
                  song: featuredSongs.first,
                  onTap: () => _openSongPreview(featuredSongs.first),
                );
              }
              final songIndex = featuredSongs.isNotEmpty ? index - 1 : index;
              final song = regularSongs[songIndex];
              return _SongTile(song: song, onTap: () => _openSongPreview(song));
            },
          ),
        );
      },
    );
  }

  Widget _buildSearchTab() {
    // Similar to discover but with more search-focused UI
    return _buildDiscoverTab();
  }

  Widget _buildRankTab() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 32),
      sliver: SliverToBoxAdapter(
        child: Column(
          children: [
            _RankSummaryCard(),
            const SizedBox(height: 24),
            _SeasonInfoCard(),
            const SizedBox(height: 24),
            _QuickStatsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 56,
                color: Color(0xFF9B7BFF),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your profile starts here',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sign in to sync your profile and access online play.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF969BAA)),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _navigateToAuth,
                icon: const Icon(Icons.login_rounded),
                label: const Text('Sign in or create account'),
              ),
            ],
          ),
        ),
      );
    }

    final profile = ref.watch(currentUserProfileProvider);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
      sliver: SliverToBoxAdapter(
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: const Color(0xFF9B7BFF).withValues(alpha: 0.2),
              child: const Icon(
                Icons.person_rounded,
                size: 36,
                color: Color(0xFF9B7BFF),
              ),
            ),
            const SizedBox(height: 12),
            profile.when(
              loading: () => const CircularProgressIndicator(),
              error: (error, _) => Text(
                'Profile unavailable: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF969BAA)),
              ),
              data: (value) => Column(
                children: [
                  Text(
                    value?.displayName ??
                        value?.username ??
                        user.email ??
                        'MiniOke singer',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (user.email != null)
                    Text(
                      user.email!,
                      style: const TextStyle(color: Color(0xFF969BAA)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  await ref.read(authServiceProvider)?.signOut();
                } catch (error) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not sign out: $error')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSongListShimmer() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 32),
      sliver: SliverList.separated(
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, _) => LoadingShimmer.songTile(),
      ),
    );
  }

  void _openSongPreview(Song song) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => SongPreviewPage(song: song)));
  }

  void _navigateToProfile() {
    setState(() => _tabIndex = 3);
  }

  void _navigateToAuth() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AuthPage()));
  }
}

// ============================================
// UI Components (extracted from original main.dart)
// ============================================

class _TopBar extends StatelessWidget {
  const _TopBar({required this.isAuthenticated, required this.onProfileTap});

  final bool isAuthenticated;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF9B7BFF).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.graphic_eq_rounded,
            color: Color(0xFF9B7BFF),
            size: 23,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'MiniOke',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        if (isAuthenticated)
          IconButton(
            tooltip: 'Search songs',
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
        const SizedBox(width: 5),
        CircleAvatar(
          radius: 19,
          backgroundColor: const Color(0xFF141722),
          child: IconButton(
            icon: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white70,
            ),
            onPressed: onProfileTap,
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search songs or artists',
        hintStyle: const TextStyle(color: Color(0xFF969BAA)),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF969BAA)),
        filled: true,
        fillColor: const Color(0xFF141722),
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.song, required this.onTap});

  final Song song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 208,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [song.coverColorValue, const Color(0xFF28223F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -24,
                top: -50,
                child: Icon(
                  Icons.graphic_eq_rounded,
                  size: 210,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _LabelPill(label: 'TODAY\'S SPOTLIGHT'),
                        const Spacer(),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${song.artist}  ·  ${song.genre}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 13),
                    FilledButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.mic_rounded, size: 18),
                      label: const Text('Preview song'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB8F28B),
                        foregroundColor: const Color(0xFF182012),
                        visualDensity: VisualDensity.compact,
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

class _LabelPill extends StatelessWidget {
  const _LabelPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  const _SongTile({required this.song, required this.onTap});

  final Song song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF141722),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _CoverArt(song: song, size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${song.artist}  ·  ${song.durationLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF969BAA),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({required this.song, required this.size});

  final Song song;
  final double size;

  @override
  Widget build(BuildContext context) {
    final imageUrl = song.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        width: size,
        height: size,
        child: imageUrl == null || imageUrl.isEmpty
            ? _fallback()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            song.coverColorValue,
            song.coverColorValue.withValues(alpha: 0.55),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.music_note_rounded,
        size: size * 0.46,
        color: Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.music_off_rounded, size: 34, color: Color(0xFF969BAA)),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF969BAA), height: 1.4),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String message;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF141722),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 42,
                color: Color(0xFF969BAA),
              ),
              const SizedBox(height: 14),
              const Text(
                'Could not load song catalog',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: const TextStyle(
                  color: Color(0xFF969BAA),
                  fontSize: 12,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9B7BFF), Color(0xFF7A5DD6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'CURRENT RANK',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B8E5C), Color(0xFF4A6B3D)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    'CRK',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Croak III',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1,000 MMR • 0/5 Placement',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeasonInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
          const Text(
            'SEASON 1: GENESIS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF969BAA),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _SeasonStat('Time Left', '45 days')),
              Expanded(child: _SeasonStat('Your Rank', '#1,234')),
              Expanded(child: _SeasonStat('Peak', 'Hum I')),
            ],
          ),
        ],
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

class _QuickStatsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
          const Text(
            'THIS SEASON',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: Color(0xFF969BAA),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatItem('Matches', '12', '7W / 5L')),
              Expanded(child: _StatItem('Win Rate', '58%', '▲ 12%')),
              Expanded(child: _StatItem('Avg Score', '87', '▲ 3')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem(this.label, this.value, this.detail);

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF969BAA)),
        ),
        const SizedBox(height: 2),
        Text(
          detail,
          style: TextStyle(
            fontSize: 10,
            color: detail.startsWith('▲')
                ? const Color(0xFF4CAF50)
                : const Color(0xFFF44336),
          ),
        ),
      ],
    );
  }
}
