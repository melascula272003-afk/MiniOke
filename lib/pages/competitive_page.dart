import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../providers/room_provider.dart';
import '../providers/song_provider.dart';
import '../services/supabase_service.dart';
import '../widgets/common/loading_shimmer.dart';
import 'auth_page.dart';
import 'room_lobby_page.dart';

class CompetitivePage extends ConsumerStatefulWidget {
  const CompetitivePage({super.key});

  @override
  ConsumerState<CompetitivePage> createState() => _CompetitivePageState();
}

class _CompetitivePageState extends ConsumerState<CompetitivePage> {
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
                        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.sports_esports_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Competitive',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Ranked matches affect your MMR',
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
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _quickMatch,
                      icon: const Icon(Icons.flash_on_rounded),
                      label: const Text('Quick Ranked Matchmaking'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF9B7BFF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.add_rounded,
                          label: 'Create Match',
                          subtitle: 'Start a ranked 1v1',
                          color: const Color(0xFFFFD700),
                          onTap: () => _createRoom(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.qr_code_scanner_rounded,
                          label: 'Join Match',
                          subtitle: 'Enter a room code',
                          color: const Color(0xFF2196F3),
                          onTap: () => _joinRoom(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Active Competitive Rooms
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Matches',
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
                      ref.invalidate(competitiveRoomsProvider);
                    },
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            ),
          ),

          // Room List
          _buildRoomList(),
        ],
      ),
    );
  }

  Widget _buildRoomList() {
    final roomsAsync = ref.watch(competitiveRoomsProvider);

    return roomsAsync.when(
      loading: () => SliverPadding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        sliver: SliverList.separated(
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => LoadingShimmer.songTile(),
        ),
      ),
      error: (error, _) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        sliver: SliverToBoxAdapter(
          child: _LoadError(
            error: error.toString(),
            onRetry: () => ref.invalidate(competitiveRoomsProvider),
          ),
        ),
      ),
      data: (rooms) {
        final query = _searchController.text.trim().toUpperCase();
        final joinableRooms = rooms.where((r) {
          if (!r.isJoinable) return false;
          if (query.isNotEmpty && !r.code.toUpperCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        if (joinableRooms.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 36, 22, 60),
            sliver: SliverToBoxAdapter(
              child: _EmptyState(
                message: 'No open competitive matches. Create one!',
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          sliver: SliverList.separated(
            itemCount: joinableRooms.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final room = joinableRooms[index];
              return _CompetitiveRoomTile(
                room: room,
                onTap: () => _joinRoomWithCode(room.code),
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
              'Sign in to compete',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create an account to access competitive mode, earn MMR, and climb the ranks.',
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

  Future<void> _quickMatch() async {
    try {
      final service = ref.read(supabaseServiceProvider);
      final result = await service.requestMatchmaking();
      if (!mounted) return;
      final roomId = result['room_id'] as String?;
      if (roomId != null) {
        final room = await service.getRoom(roomId);
        if (!mounted) return;
        if (room != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
          );
          return;
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['success'] == true
                ? 'Match found! Joining lobby...'
                : 'Added to matchmaking queue. Waiting for opponent...',
          ),
        ),
      );
      ref.invalidate(competitiveRoomsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Matchmaking unavailable: $e')),
      );
    }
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
                'Choose a Song for Ranked 1v1',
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
                      Icons.sports_esports_rounded,
                      color: Color(0xFFFFD700),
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

    if (selected == null || !mounted) return;
    try {
      final room = await ref
          .read(roomNotifierProvider.notifier)
          .createCompetitiveRoom(songId: selected.id);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create match: $e')),
      );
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
              Navigator.pop(context);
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

  void _joinRoomWithCode(String code) async {
    final notifier = ref.read(roomNotifierProvider.notifier);
    try {
      final room = await notifier.joinRoom(code);
      if (mounted) {
        if (room != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to join room: $e')));
      }
    }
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
      selectedColor: const Color(0xFFFFD700).withValues(alpha: 0.2),
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? const Color(0xFFFFD700) : const Color(0xFF2D3345),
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

class _CompetitiveRoomTile extends StatelessWidget {
  const _CompetitiveRoomTile({required this.room, required this.onTap});

  final Room room;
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
            border: Border.all(color: const Color(0xFF2D3345)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'BO${room.settings.bestOf}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Room ${room.code}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFFFD700,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'RANKED',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFFD700),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${room.state.label}  •  ${room.settings.bestOf} rounds  •  1/${room.maxPlayers}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF969BAA),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF6B6F7A),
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
      title: const Text('Join Match', style: TextStyle(color: Colors.white)),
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
        const Icon(
          Icons.sports_esports_rounded,
          size: 34,
          color: Color(0xFF969BAA),
        ),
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
              'Could not load matches',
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
