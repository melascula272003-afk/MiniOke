import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../providers/room_provider.dart';
import '../providers/song_provider.dart';
import '../widgets/common/loading_shimmer.dart';
import '../widgets/common/song_card.dart';
import 'auth_page.dart';
import 'room_lobby_page.dart';

class CasualPage extends ConsumerStatefulWidget {
  const CasualPage({super.key});

  @override
  ConsumerState<CasualPage> createState() => _CasualPageState();
}

class _CasualPageState extends ConsumerState<CasualPage> {
  final _searchController = TextEditingController();
  String _selectedGenre = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return _buildAuthRequired(context);
    }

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
                        colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Casual Sing',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Practice without pressure',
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

          // Search & Filter
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search songs...',
                  hintStyle: const TextStyle(color: Color(0xFF969BAA)),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF969BAA),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF141722),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // Genre Chips
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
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
                      'Hip Hop',
                      'Jazz',
                      'K-Pop',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _GenreChip(
                          label: genre,
                          selected: _selectedGenre == genre,
                          onTap: () => setState(() => _selectedGenre = genre),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Quick Actions
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.add_rounded,
                      label: 'Create Room',
                      subtitle: 'Start a practice session',
                      color: const Color(0xFF4CAF50),
                      onTap: () => _createRoom(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'Join Room',
                      subtitle: 'Enter a room code',
                      color: const Color(0xFF2196F3),
                      onTap: () => _joinRoom(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Available Songs Section
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Songs',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedGenre = 'All';
                        _searchController.clear();
                      });
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
            ),
          ),

          // Song List
          _buildSongList(),
        ],
      ),
    );
  }

  Widget _buildSongList() {
    final filter = ref.watch(songSearchNotifierProvider);
    final songsAsync = ref.watch(
      songsProvider(
        filter.copyWith(
          genre: _selectedGenre == 'All' ? null : _selectedGenre,
          search: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
        ),
      ),
    );

    return songsAsync.when(
      loading: () => SliverPadding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        sliver: SliverList.separated(
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => LoadingShimmer.songTile(),
        ),
      ),
      error: (error, _) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        sliver: SliverToBoxAdapter(
          child: _LoadError(
            error: error.toString(),
            onRetry: () => ref.invalidate(songsProvider),
          ),
        ),
      ),
      data: (songs) {
        if (songs.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 36, 22, 60),
            sliver: SliverToBoxAdapter(
              child: _EmptyState(
                message: _searchController.text.isNotEmpty
                    ? 'No songs match your search.'
                    : 'No songs in this genre yet.',
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          sliver: SliverList.separated(
            itemCount: songs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final song = songs[index];
              return SongCard(
                song: song,
                onTap: () => _createRoomWithSong(song),
              );
            },
          ),
        );
      },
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
              'Sign in to practice',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create an account to access casual rooms, save your progress, and track your improvement.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.6),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AuthPage())),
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

  Future<void> _createRoom() async {
    final songs = await ref.read(songsProvider(const SongFilter()).future);
    if (!mounted) return;
    if (songs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No songs available right now.')),
      );
      return;
    }

    final selected = await showModalBottomSheet<Song>(
      context: context,
      backgroundColor: const Color(0xFF141722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose a Song for Casual Room',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: songs.length,
                itemBuilder: (_, index) {
                  final song = songs[index];
                  return ListTile(
                    leading: const Icon(
                      Icons.music_note_rounded,
                      color: Color(0xFF4CAF50),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${song.artist} · ${song.genre}',
                      style: const TextStyle(color: Color(0xFF969BAA)),
                    ),
                    onTap: () => Navigator.pop(sheetContext, song),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      _createRoomWithSong(selected);
    }
  }

  void _createRoomWithSong(Song song) async {
    final notifier = ref.read(roomNotifierProvider.notifier);
    try {
      final room = await notifier.createCasualRoom(songId: song.id);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to create room: $e')));
      }
    }
  }

  void _joinRoom() {
    showDialog(
      context: context,
      builder: (_) => _JoinRoomDialog(
        onJoin: (code) async {
          final notifier = ref.read(roomNotifierProvider.notifier);
          try {
            final room = await notifier.joinRoom(code);
            if (mounted) {
              Navigator.pop(context); // Close dialog
              if (room != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
                );
              }
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to join room: $e')),
              );
            }
          }
        },
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF969BAA),
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        fontSize: 13,
      ),
      backgroundColor: const Color(0xFF141722),
      selectedColor: const Color(0xFF9B7BFF).withValues(alpha: 0.2),
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? const Color(0xFF9B7BFF) : const Color(0xFF2D3345),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF969BAA),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JoinRoomDialog extends StatefulWidget {
  final Function(String) onJoin;

  const _JoinRoomDialog({required this.onJoin});

  @override
  State<_JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<_JoinRoomDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF141722),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Join Room', style: TextStyle(color: Colors.white)),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Room Code',
            labelStyle: const TextStyle(color: Color(0xFF969BAA)),
            hintText: 'ABC123',
            hintStyle: const TextStyle(color: Color(0xFF6B6F7A)),
            filled: true,
            fillColor: const Color(0xFF0A0C14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2D3345)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF9B7BFF), width: 2),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a room code';
            }
            if (value.trim().length != 6) {
              return 'Room code must be 6 characters';
            }
            return null;
          },
          textCapitalization: TextCapitalization.characters,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Color(0xFF969BAA)),
          ),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              widget.onJoin(_controller.text.trim().toUpperCase());
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF9B7BFF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Join'),
        ),
      ],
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

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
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
              'Could not load songs',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.white,
              ),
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
    );
  }
}
