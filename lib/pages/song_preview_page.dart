import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/song.dart';
import '../providers/auth_provider.dart';
import '../providers/room_provider.dart';
import '../services/local_storage_service.dart';
import 'auth_page.dart';
import 'room_lobby_page.dart';
import 'singing_page.dart';

class SongPreviewPage extends ConsumerStatefulWidget {
  final Song song;

  const SongPreviewPage({required this.song, super.key});

  @override
  ConsumerState<SongPreviewPage> createState() => _SongPreviewPageState();
}

class _SongPreviewPageState extends ConsumerState<SongPreviewPage> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.song.coverUrl != null &&
        widget.song.coverUrl!.contains('youtube')) {
      _initYoutubePlayer();
    }
  }

  void _initYoutubePlayer() {
    final videoId = _extractVideoId(widget.song.coverUrl!);
    if (videoId != null) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          playsInline: true,
          enableCaption: false,
        ),
      );
    }
  }

  String? _extractVideoId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final favorites = ref.watch(favoritesProvider).asData?.value ?? const {};
    final isFavorite = favorites.contains(song.id);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: CustomScrollView(
        slivers: [
          // App Bar with Cover
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: song.coverColorValue,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  song.coverUrl != null && song.coverUrl!.isNotEmpty
                      ? Image.network(
                          song.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildFallbackCover(song),
                        )
                      : _buildFallbackCover(song),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                  if (_controller != null)
                    Positioned.fill(
                      child: YoutubePlayer(
                        controller: _controller!,
                        aspectRatio: 16 / 9,
                      ),
                    ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                tooltip: isFavorite
                    ? 'Remove from Favorites'
                    : 'Add to Favorites',
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? const Color(0xFFFF6B81) : Colors.white,
                ),
                onPressed: () => _toggleFavorite(song),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                onPressed: () => _showSongOptions(context, isFavorite),
              ),
            ],
          ),

          // Song Details
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                // Title & Artist
                Text(
                  song.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      song.artist,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF969BAA),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            song.difficulty?.color.withValues(alpha: 0.15) ??
                            const Color(0xFF969BAA).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        song.difficultyLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color:
                              song.difficulty?.color ?? const Color(0xFF969BAA),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (song.bpm != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF9B7BFF,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${song.bpm} BPM',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9B7BFF),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${song.genre}  ·  ${song.language}  ·  ${song.durationLabel}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF969BAA),
                  ),
                ),

                const SizedBox(height: 24),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _startSoloPractice(context),
                    icon: const Icon(Icons.mic_rounded, size: 20),
                    label: const Text('Sing Solo (Free)'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                      child: OutlinedButton.icon(
                        onPressed: () => _openCasualRoom(context),
                        icon: const Icon(Icons.groups_rounded, size: 20),
                        label: const Text('Casual Room'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Color(0xFF2D3345),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openCompetitiveRoom(context),
                        icon: const Icon(
                          Icons.sports_esports_rounded,
                          size: 20,
                        ),
                        label: const Text('Competitive'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF9B7BFF),
                          side: const BorderSide(
                            color: Color(0xFF9B7BFF),
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Song Info Sections
                _buildInfoSection(
                  'About',
                  '${song.title} by ${song.artist} - A ${song.genre.toLowerCase()} song in ${song.language}.',
                ),

                if (song.hasMidiRef) ...[
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    'MIDI Reference',
                    'This song includes a MIDI pitch reference track for live guidance.',
                    icon: Icons.music_note_rounded,
                    actionLabel: 'Practice',
                    onAction: () => _startSoloPractice(context),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackCover(Song song) {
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
      child: const Center(
        child: Icon(Icons.music_note_rounded, size: 80, color: Colors.white70),
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    String content, {
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D3345)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: const Color(0xFF9B7BFF)),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              if (actionLabel != null && onAction != null)
                TextButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF969BAA),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCasualRoom(BuildContext context) async {
    if (ref.read(currentUserProvider) == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AuthPage()));
      return;
    }

    await _createRoom(competitive: false);
  }

  Future<void> _openCompetitiveRoom(BuildContext context) async {
    if (ref.read(currentUserProvider) == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AuthPage()));
      return;
    }

    await _createRoom(competitive: true);
  }

  Future<void> _createRoom({required bool competitive}) async {
    try {
      final notifier = ref.read(roomNotifierProvider.notifier);
      final room = competitive
          ? await notifier.createCompetitiveRoom(songId: widget.song.id)
          : await notifier.createCasualRoom(songId: widget.song.id);
      if (!mounted) return;
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => RoomLobbyPage(room: room)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not create room: $error')));
    }
  }

  void _startSoloPractice(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => SingingPage(song: widget.song)));
  }

  Future<void> _toggleFavorite(Song song) async {
    await ref.read(favoritesProvider.notifier).toggle(song.id);
    if (!mounted) return;
    final isFav =
        ref.read(favoritesProvider).asData?.value.contains(song.id) ?? false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFav
              ? 'Added "${song.title}" to Favorites'
              : 'Removed from Favorites',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareSong() async {
    final text =
        'Sing "${widget.song.title}" by ${widget.song.artist} with me on MiniOke!';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Song invite copied to clipboard!')),
    );
  }

  void _showSongOptions(BuildContext context, bool isFavorite) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? const Color(0xFFFF6B81) : Colors.white,
              ),
              title: Text(
                isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _toggleFavorite(widget.song);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded, color: Colors.white),
              title: const Text(
                'Copy Share Link',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _shareSong();
              },
            ),
          ],
        ),
      ),
    );
  }
}
