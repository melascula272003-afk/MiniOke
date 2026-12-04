import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/room.dart';
import '../models/song.dart';
import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../providers/room_provider.dart';
import '../services/supabase_service.dart';
import 'singing_page.dart';

class RoomLobbyPage extends ConsumerStatefulWidget {
  final Room room;

  const RoomLobbyPage({required this.room, super.key});

  @override
  ConsumerState<RoomLobbyPage> createState() => _RoomLobbyPageState();
}

class _RoomLobbyPageState extends ConsumerState<RoomLobbyPage> {
  Song? _song;
  String? _songLoadError;
  List<RoomParticipant> _participants = [];
  Map<String, UserProfile> _profiles = {};
  bool _isHost = false;
  bool _isReady = false;
  bool _hasNavigatedToSinging = false;
  ProviderSubscription<AsyncValue<Room>>? _roomSubscription;
  ProviderSubscription<AsyncValue<List<RoomParticipant>>>?
  _participantsSubscription;

  @override
  void initState() {
    super.initState();
    _loadSong();
    _listenToRoom();
    _listenToParticipants();
    _checkIfHost();
  }

  void _loadSong() async {
    try {
      final service = ref.read(supabaseServiceProvider);
      final song = await service.getSong(widget.room.songId);
      if (!mounted) return;
      setState(() => _song = song);
      final currentRoom = ref
          .read(roomStreamProvider(widget.room.id))
          .asData
          ?.value;
      if (currentRoom != null) _handleRoomUpdate(currentRoom);
    } catch (error) {
      if (mounted) setState(() => _songLoadError = error.toString());
    }
  }

  void _listenToRoom() {
    _roomSubscription = ref.listenManual(roomStreamProvider(widget.room.id), (
      previous,
      next,
    ) {
      next.whenData((room) {
        _handleRoomUpdate(room);
      });
    });
  }

  void _listenToParticipants() {
    _participantsSubscription = ref.listenManual(
      roomParticipantsStreamProvider(widget.room.id),
      (previous, next) {
        next.whenData((participants) {
          if (!mounted) return;
          final currentUserId = ref.read(currentUserProvider)?.id;
          setState(() {
            _participants = participants;
            _isReady = participants.any(
              (participant) =>
                  participant.userId == currentUserId && participant.isReady,
            );
          });
          _loadParticipantProfiles(participants);
        });
      },
    );
  }

  Future<void> _loadParticipantProfiles(
    List<RoomParticipant> participants,
  ) async {
    final missingIds = participants
        .map((p) => p.userId)
        .where((id) => !_profiles.containsKey(id))
        .toList();
    if (missingIds.isEmpty) return;
    try {
      final fetched = await ref
          .read(supabaseServiceProvider)
          .getUserProfilesByIds(missingIds);
      if (mounted && fetched.isNotEmpty) {
        setState(() => _profiles = {..._profiles, ...fetched});
      }
    } catch (_) {
      // Non-critical: falls back to slot labels
    }
  }

  void _handleRoomUpdate(Room room) {
    if (!mounted) return;
    final currentUserId = ref.read(currentUserProvider)?.id;
    final updatedIsHost = currentUserId != null && room.hostId == currentUserId;
    if (updatedIsHost != _isHost) {
      setState(() => _isHost = updatedIsHost);
    }
    final shouldStart =
        room.state == RoomState.singing() || room.state == RoomState.countdown();
    if (!shouldStart || _song == null || _hasNavigatedToSinging) {
      return;
    }

    _hasNavigatedToSinging = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SingingPage(room: room, song: _song!),
      ),
    );
  }

  void _checkIfHost() {
    final user = ref.read(currentUserProvider);
    _isHost = user != null && widget.room.hostId == user.id;
  }

  @override
  void dispose() {
    _roomSubscription?.close();
    _participantsSubscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => _leaveRoom(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.type.label,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            final invite =
                                'Join my MiniOke room! Code: ${room.code} (minioke://room/${room.code})';
                            await Clipboard.setData(
                              ClipboardData(text: invite),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Room ${room.code} invite link copied!',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Room ${room.code}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF969BAA),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: Color(0xFF9B7BFF),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isHost)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF9B7BFF).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'HOST',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF9B7BFF),
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Song Info
            if (_song != null)
              _buildSongCard(_song!)
            else if (_songLoadError != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Could not load this room’s song: $_songLoadError',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),

            // Participants
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Participants (${_participants.length}/${room.maxPlayers})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (!_isHost)
                          FilledButton(
                            onPressed: _toggleReady,
                            style: FilledButton.styleFrom(
                              backgroundColor: _isReady
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFF9B7BFF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(_isReady ? 'Ready' : 'Not Ready'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.separated(
                        itemCount: room.maxPlayers,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index < _participants.length) {
                            final participant = _participants[index];
                            final profile = _profiles[participant.userId];
                            return _ParticipantSlot(
                              participant: participant,
                              displayName:
                                  profile?.displayName ?? profile?.username,
                              isHost: participant.slot == 0,
                              isCurrentUser:
                                  participant.userId ==
                                  ref.read(currentUserProvider)?.id,
                            );
                          }
                          return _EmptySlot(slot: index);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Start Button (Host only)
            if (_isHost) _buildStartButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSongCard(Song song) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [song.coverColorValue, const Color(0xFF141722)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: song.coverUrl != null && song.coverUrl!.isNotEmpty
                ? Image.network(
                    song.coverUrl!,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          song.coverColorValue,
                          song.coverColorValue.withValues(alpha: 0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.music_note_rounded,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  song.artist,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF969BAA),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            song.difficulty?.color.withValues(alpha: 0.15) ??
                            const Color(0xFF969BAA).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        song.difficultyLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color:
                              song.difficulty?.color ?? const Color(0xFF969BAA),
                        ),
                      ),
                    ),
                    if (song.bpm != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${song.bpm} BPM',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF969BAA),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    final minPlayers = widget.room.isCasual ? 1 : 2;
    final hasEnoughPlayers = _participants.length >= minPlayers;
    final allReady =
        hasEnoughPlayers &&
        _participants.every((p) => p.isReady || p.slot == 0);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton(
          onPressed: allReady ? _startRoom : null,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF9B7BFF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            disabledBackgroundColor: const Color(
              0xFF9B7BFF,
            ).withValues(alpha: 0.3),
          ),
          child: Text(
            !hasEnoughPlayers
                ? 'Waiting for opponent...'
                : allReady
                    ? (widget.room.isCasual ? 'Start Singing' : 'Start Match')
                    : 'Waiting for players to ready up',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  void _toggleReady() async {
    try {
      final notifier = ref.read(roomNotifierProvider.notifier);
      await notifier.setReady(!_isReady);
      if (mounted) setState(() => _isReady = !_isReady);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update ready status: $error')),
        );
      }
    }
  }

  void _startRoom() async {
    try {
      final notifier = ref.read(roomNotifierProvider.notifier);
      await notifier.startRoom();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not start room: $error')));
      }
    }
  }

  void _leaveRoom() async {
    try {
      final notifier = ref.read(roomNotifierProvider.notifier);
      await notifier.leaveRoom();
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not leave room: $error')));
      }
    }
  }
}

class _ParticipantSlot extends StatelessWidget {
  const _ParticipantSlot({
    required this.participant,
    required this.isHost,
    required this.isCurrentUser,
    this.displayName,
  });

  final RoomParticipant participant;
  final bool isHost;
  final bool isCurrentUser;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrentUser
              ? const Color(0xFF9B7BFF)
              : const Color(0xFF2D3345),
          width: isCurrentUser ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF9B7BFF).withValues(alpha: 0.2),
            child: Text(
              isCurrentUser ? 'You' : 'P${participant.slot + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF9B7BFF),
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
                      isCurrentUser
                          ? (displayName != null ? '$displayName (You)' : 'You')
                          : (displayName ?? 'Player ${participant.slot + 1}'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    if (isHost) ...[
                      const SizedBox(width: 8),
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
                          'HOST',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9B7BFF),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  participant.isReady ? 'Ready ✓' : 'Waiting...',
                  style: TextStyle(
                    fontSize: 12,
                    color: participant.isReady
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF969BAA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.slot});

  final int slot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF2D3345),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFF2D3345),
            child: Text(
              'P${slot + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF6B6F7A),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Waiting for player...',
              style: TextStyle(color: Color(0xFF6B6F7A)),
            ),
          ),
        ],
      ),
    );
  }
}
