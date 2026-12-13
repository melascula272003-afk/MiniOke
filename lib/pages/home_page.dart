import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../providers/song_provider.dart';
import '../providers/user_provider.dart';
import '../services/local_storage_service.dart';
import '../widgets/common/genre_chip.dart';
import '../widgets/common/loading_shimmer.dart';
import '../youtube_karaoke.dart';
import 'auth_page.dart';
import 'casual_page.dart';
import 'competitive_page.dart';
import 'rank_page.dart';
import 'song_preview_page.dart';
import 'vocal_warmup_page.dart';

const String _youtubeApiKey = String.fromEnvironment('YOUTUBE_API_KEY');

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tabIndex = 0;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _activeGenre = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isAuthenticated = user != null;
    final configurationError = ref.watch(configurationErrorProvider);
    final isOffline = ref.watch(supabaseClientProvider) == null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (_tabIndex) {
          0 => _buildDiscoverBody(
            isAuthenticated: isAuthenticated,
            isOffline: isOffline,
            configurationError: configurationError,
          ),
          1 => const YoutubeKaraokePage(apiKey: _youtubeApiKey),
          2 => const RankPage(),
          _ => _buildProfileBody(),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _tabIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_video_outlined),
            selectedIcon: Icon(Icons.music_video_rounded),
            label: 'Karaoke',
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

  Widget _buildDiscoverBody({
    required bool isAuthenticated,
    required bool isOffline,
    required String? configurationError,
  }) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        // Top Bar
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
          sliver: SliverToBoxAdapter(
            child: _TopBar(
              onSearchTap: () => _searchFocusNode.requestFocus(),
              onProfileTap: _navigateToProfile,
            ),
          ),
        ),

        // Status Banner
        if (!isAuthenticated)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            sliver: SliverToBoxAdapter(
              child: _StatusBanner(
                message:
                    configurationError ??
                    (isOffline
                        ? 'Offline mode active — sing solo, track scores, and save favorites free. Connect Supabase anytime for online multiplayer.'
                        : 'Sign in to access competitive mode, rankings, and cloud sync.'),
                icon: isOffline
                    ? Icons.offline_bolt_rounded
                    : Icons.cloud_off_rounded,
                color: isOffline
                    ? const Color(0xFFB8F28B)
                    : const Color(0xFF969BAA),
                onTap: _navigateToAuth,
              ),
            ),
          ),

        // Section Header + Add Custom Song (C1)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Text(
                    'Find your\nnext high note.',
                    style: TextStyle(
                      fontSize: 34,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _showAddCustomSongSheet,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Song'),
                ),
              ],
            ),
          ),
        ),

        // Play Mode Quick Launchers (Casual & Competitive)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: _ModeCard(
                    icon: Icons.mic_rounded,
                    title: 'Casual Rooms',
                    subtitle: 'Practice & party',
                    color: const Color(0xFF4CAF50),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CasualPage()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ModeCard(
                    icon: Icons.sports_esports_rounded,
                    title: 'Competitive',
                    subtitle: 'Ranked 1v1 MMR',
                    color: const Color(0xFFFFD700),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CompetitivePage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Vocal Warm-Up Quick Launcher (C6)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
          sliver: SliverToBoxAdapter(
            child: _ModeCard(
              icon: Icons.tune_rounded,
              title: 'Vocal Warm-Up & Pitch Trainer',
              subtitle: '2-min interactive C-major scale drill (Free)',
              color: const Color(0xFF9B7BFF),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VocalWarmupPage()),
              ),
            ),
          ),
        ),

        // Search Field
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
          sliver: SliverToBoxAdapter(
            child: _SearchField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: (_) => setState(() {}),
              onClear: () {
                _searchController.clear();
                setState(() {});
              },
            ),
          ),
        ),

        // Genre Filter Chips (including Favorites!)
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
                    'Favorites',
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

        // Song Catalog
        _buildDiscoverSongSliver(),
      ],
    );
  }

  Widget _buildDiscoverSongSliver() {
    final favorites = ref.watch(favoritesProvider).asData?.value ?? const {};
    final isFavoritesFilter = _activeGenre == 'Favorites';
    final queryGenre = (_activeGenre == 'All' || isFavoritesFilter)
        ? null
        : _activeGenre;
    final querySearch = _searchController.text.trim().isEmpty
        ? null
        : _searchController.text.trim();

    final songsAsync = ref.watch(
      songsProvider(SongFilter(genre: queryGenre, search: querySearch)),
    );

    return songsAsync.when(
      loading: _buildSongListShimmer,
      error: (error, _) => _LoadError(
        error: error.toString(),
        onRetry: () => ref.invalidate(songsProvider),
      ),
      data: (rawSongs) {
        final customSongs =
            ref.watch(customSongsProvider).asData?.value ?? const <Song>[];
        final filteredCustom = customSongs.where((s) {
          if (queryGenre != null &&
              s.genre.toLowerCase() != queryGenre.toLowerCase()) {
            return false;
          }
          if (querySearch != null && querySearch.isNotEmpty) {
            final q = querySearch.toLowerCase();
            if (!s.title.toLowerCase().contains(q) &&
                !s.artist.toLowerCase().contains(q)) {
              return false;
            }
          }
          return true;
        });
        final combined = <Song>[...filteredCustom, ...rawSongs];
        final songs = isFavoritesFilter
            ? combined.where((s) => favorites.contains(s.id)).toList()
            : combined;

        if (songs.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 36, 22, 60),
            sliver: SliverToBoxAdapter(
              child: _EmptyState(
                message: isFavoritesFilter
                    ? 'No favorite songs yet. Tap the heart icon on any song to save it.'
                    : _searchController.text.isNotEmpty
                    ? 'No songs match your search. Try another title or artist.'
                    : 'No songs in this genre yet. Try another filter.',
              ),
            ),
          );
        }

        final featuredSongs = songs.where((s) => s.isFeatured).toList();
        final spotlight = featuredSongs.isNotEmpty ? featuredSongs.first : null;
        final listSongs = spotlight != null
            ? songs.where((s) => s.id != spotlight.id).toList()
            : songs;

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
          sliver: SliverList.separated(
            itemCount: (spotlight != null ? 1 : 0) + listSongs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (spotlight != null && index == 0) {
                return _FeaturedCard(
                  song: spotlight,
                  onTap: () => _openSongPreview(spotlight),
                );
              }
              final songIndex = spotlight != null ? index - 1 : index;
              final song = listSongs[songIndex];
              return _SongTile(
                song: song,
                isFavorite: favorites.contains(song.id),
                onTap: () => _openSongPreview(song),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProfileBody() {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(currentUserProfileProvider);
    final favorites = ref.watch(favoritesProvider).asData?.value ?? const {};
    final localHistory =
        ref.watch(localSingHistoryProvider).asData?.value ?? const [];

    final avgScore = localHistory.isEmpty
        ? 0
        : (localHistory.map((s) => s.score).reduce((a, b) => a + b) /
                  localHistory.length)
              .round();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Your voice,\nyour profile.',
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 24),

                // Account Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141722),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF2D3345)),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(
                          0xFF9B7BFF,
                        ).withValues(alpha: 0.2),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 36,
                          color: Color(0xFF9B7BFF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (user == null) ...[
                        const Text(
                          'Local Singer (Offline)',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Sign in anytime to sync your profile and play ranked online.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF969BAA)),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _navigateToAuth,
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Sign in or create account'),
                        ),
                      ] else ...[
                        profileAsync.when(
                          loading: () => const CircularProgressIndicator(),
                          error: (_, _) => Text(
                            user.email ?? 'MiniOke Singer',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          data: (value) => Column(
                            children: [
                              Text(
                                value?.displayName ??
                                    value?.username ??
                                    user.email ??
                                    'MiniOke Singer',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (user.email != null)
                                Text(
                                  user.email!,
                                  style: const TextStyle(
                                    color: Color(0xFF969BAA),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => _showEditProfileSheet(
                                profileAsync.asData?.value,
                              ),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                              label: const Text('Edit Profile'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(authServiceProvider)
                                      ?.signOut();
                                } catch (error) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not sign out: $error',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Sign out'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Mic Latency Calibration Card (0-cost local setting)
                _LatencyCalibrationCard(),

                const SizedBox(height: 16),

                // Local Data Export / Import Backup Card (C3)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141722),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF2D3345)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LOCAL DATA BACKUP',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF969BAA),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _exportLocalBackup,
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Export JSON'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _importLocalBackup,
                              icon: const Icon(Icons.restore_rounded, size: 16),
                              label: const Text('Import JSON'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Local Performance Stats (works 100% offline at $0)
                Container(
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
                        'YOUR SINGING STATS',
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
                          Expanded(
                            child: _ProfileStat(
                              'Sessions',
                              '${localHistory.length}',
                            ),
                          ),
                          Expanded(
                            child: _ProfileStat(
                              'Avg Score',
                              localHistory.isEmpty ? '—' : '$avgScore',
                            ),
                          ),
                          Expanded(
                            child: _ProfileStat(
                              'Favorites',
                              '${favorites.length}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (localHistory.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'RECENT PERFORMANCES',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF969BAA),
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final session in localHistory.take(10))
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141722),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF2D3345)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF9B7BFF,
                              ).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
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
                              color: Color(0xFF4CAF50),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _showLegalDialog(
                        'Privacy Policy',
                        'MiniOke processes microphone audio locally on your device for real-time vocal pitch detection. Offline favorites, score history, and latency settings stay on your device. Optional online accounts sync only profile, rank, and match telemetry to your configured Supabase project.',
                      ),
                      child: const Text(
                        'Privacy Policy',
                        style: TextStyle(
                          color: Color(0xFF969BAA),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Text('·', style: TextStyle(color: Color(0xFF969BAA))),
                    TextButton(
                      onPressed: () => _showLegalDialog(
                        'Terms of Service',
                        'MiniOke is provided as-is for personal karaoke practice and friendly competition. Embedded YouTube videos are served by YouTube and governed by YouTube Terms of Service. Competitive matches enforce automated fair-play validation.',
                      ),
                      child: const Text(
                        'Terms of Service',
                        style: TextStyle(
                          color: Color(0xFF969BAA),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Text('·', style: TextStyle(color: Color(0xFF969BAA))),
                    TextButton(
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: 'MiniOke',
                        applicationVersion: '2.0.0',
                        applicationLegalese:
                            'Song attributions are shown here as licensed '
                            'tracks are added to the catalog.',
                      ),
                      child: const Text(
                        'Licenses',
                        style: TextStyle(
                          color: Color(0xFF969BAA),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showLegalDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF141722),
        title: Text(title),
        content: Text(
          body,
          style: const TextStyle(color: Color(0xFF969BAA), height: 1.5),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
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

  Future<void> _showAddCustomSongSheet() async {
    final urlController = TextEditingController();
    final titleController = TextEditingController();
    final artistController = TextEditingController();
    String genre = 'OPM';

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            20,
            22,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Custom Song (Free Local Songbook)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'YouTube URL / Video ID (optional)',
                  hintText: 'https://youtu.be/...',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Song Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: artistController,
                decoration: const InputDecoration(labelText: 'Artist'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: genre,
                dropdownColor: const Color(0xFF141722),
                decoration: const InputDecoration(labelText: 'Genre'),
                items: const ['OPM', 'Pop', 'R&B', 'Indie', 'Rock', 'Ballad']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => genre = v);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                child: const Text('Save to My Songbook'),
              ),
            ],
          ),
        ),
      ),
    );

    if (added == true && mounted) {
      var title = titleController.text.trim();
      var artist = artistController.text.trim();
      final rawUrl = urlController.text.trim();
      final ytId = extractYoutubeVideoId(rawUrl);

      if (ytId != null && (title.isEmpty || artist.isEmpty)) {
        final meta = await fetchYoutubeVideoOembed(ytId);
        if (title.isEmpty) title = meta.title;
        if (artist.isEmpty) artist = meta.channelTitle;
      }

      if (title.isNotEmpty && mounted) {
        final song = Song(
          id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          artist: artist.isEmpty ? 'Custom Singer' : artist,
          genre: genre,
          language: genre == 'OPM' ? 'Filipino' : 'English',
          durationSeconds: 210,
          coverColor: 0xFF7657D5,
          coverUrl: ytId != null
              ? 'https://www.youtube.com/watch?v=$ytId'
              : (rawUrl.isEmpty ? null : rawUrl),
          isFeatured: false,
          bpm: 100,
          difficulty: const SongDifficulty.normal(),
        );
        await ref.read(customSongsProvider.notifier).addSong(song);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Added "${song.title}" to your songbook!')),
          );
        }
      }
    }

    urlController.dispose();
    titleController.dispose();
    artistController.dispose();
  }

  Future<void> _exportLocalBackup() async {
    final json = await ref.read(localStorageServiceProvider).exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup JSON copied to clipboard!')),
    );
  }

  Future<void> _importLocalBackup() async {
    final controller = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF141722),
        title: const Text('Import Local Backup'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Paste exported MiniOke backup JSON...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (submitted == null || submitted.isEmpty || !mounted) return;
    try {
      await ref.read(localStorageServiceProvider).importBackupJson(submitted);
      ref.invalidate(favoritesProvider);
      ref.invalidate(localSingHistoryProvider);
      ref.invalidate(latencyOffsetProvider);
      ref.invalidate(customSongsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully!')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not restore backup: $error')),
        );
      }
    }
  }

  void _navigateToAuth() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AuthPage()));
  }

  Future<void> _showEditProfileSheet(dynamic profile) async {
    final displayNameController = TextEditingController(
      text: (profile?.displayName as String?) ?? '',
    );
    final bioController = TextEditingController(
      text: (profile?.bio as String?) ?? '',
    );
    final regionController = TextEditingController(
      text: (profile?.region as String?) ?? 'PH',
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: displayNameController,
              decoration: const InputDecoration(labelText: 'Display Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bioController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Bio'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: regionController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Region Code (e.g. PH, US, JP)',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, true),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      try {
        await ref
            .read(userProfileNotifierProvider.notifier)
            .updateProfile(
              displayName: displayNameController.text.trim(),
              bio: bioController.text.trim(),
              region: regionController.text.trim().toUpperCase(),
            );
        ref.invalidate(currentUserProfileProvider);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Profile updated!')));
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not update profile: $error')),
          );
        }
      }
    }

    displayNameController.dispose();
    bioController.dispose();
    regionController.dispose();
  }
}

class _LatencyCalibrationCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offsetMs = ref.watch(latencyOffsetProvider).asData?.value ?? 0;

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
              const Text(
                'MIC LATENCY CALIBRATION',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF969BAA),
                ),
              ),
              Text(
                '${offsetMs >= 0 ? '+' : ''}$offsetMs ms',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF9B7BFF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Adjust if Bluetooth earbuds or speakers cause timing delay.',
            style: TextStyle(fontSize: 12, color: Color(0xFF969BAA)),
          ),
          Slider(
            value: offsetMs.toDouble(),
            min: -250,
            max: 250,
            divisions: 50,
            activeColor: const Color(0xFF9B7BFF),
            onChanged: (value) {
              ref.read(latencyOffsetProvider.notifier).setOffset(value.round());
            },
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onSearchTap, required this.onProfileTap});

  final VoidCallback onSearchTap;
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
        IconButton(
          tooltip: 'Search songs',
          onPressed: onSearchTap,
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF141722),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF969BAA),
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

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search songs or artists',
        hintStyle: const TextStyle(color: Color(0xFF969BAA)),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF969BAA)),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, color: Color(0xFF969BAA)),
                onPressed: onClear,
              )
            : null,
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
                    const Row(
                      children: [
                        _LabelPill(label: "TODAY'S SPOTLIGHT"),
                        Spacer(),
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
                      label: const Text('Sing or preview'),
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
  const _SongTile({
    required this.song,
    required this.isFavorite,
    required this.onTap,
  });

  final Song song;
  final bool isFavorite;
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
              if (isFavorite)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 18,
                    color: Color(0xFFFF6B81),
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF969BAA)),
        ),
      ],
    );
  }
}
