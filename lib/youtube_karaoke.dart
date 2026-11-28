import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

const _surface = Color(0xFF141722);
const _muted = Color(0xFF969BAA);
const _violet = Color(0xFF9B7BFF);

class YoutubeVideo {
  const YoutubeVideo({
    required this.id,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
  });

  final String id;
  final String title;
  final String channelTitle;
  final String thumbnailUrl;

  factory YoutubeVideo.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final snippet = json['snippet'];
    if (id is! Map<String, dynamic> ||
        id['videoId'] is! String ||
        snippet is! Map<String, dynamic> ||
        snippet['title'] is! String ||
        snippet['channelTitle'] is! String) {
      throw const FormatException('Invalid YouTube search result.');
    }

    final thumbnails = snippet['thumbnails'];
    final thumbnail = thumbnails is Map<String, dynamic>
        ? thumbnails['medium'] ?? thumbnails['default']
        : null;
    final thumbnailUrl = thumbnail is Map<String, dynamic>
        ? thumbnail['url']
        : null;

    return YoutubeVideo(
      id: id['videoId'] as String,
      title: snippet['title'] as String,
      channelTitle: snippet['channelTitle'] as String,
      thumbnailUrl: thumbnailUrl is String ? thumbnailUrl : '',
    );
  }
}

class YoutubeKaraokeService {
  YoutubeKaraokeService({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  Future<List<YoutubeVideo>> search(String query) async {
    if (apiKey.trim().isEmpty) {
      throw StateError('Configure YOUTUBE_API_KEY before searching YouTube.');
    }

    final trimmedQuery = query.trim();
    final searchTerms = trimmedQuery.isEmpty
        ? 'OPM Filipino Tagalog karaoke'
        : '$trimmedQuery karaoke OPM Filipino Tagalog';
    final uri = Uri.https('www.googleapis.com', '/youtube/v3/search', {
      'part': 'snippet',
      'type': 'video',
      'videoEmbeddable': 'true',
      'videoSyndicated': 'true',
      'regionCode': 'PH',
      'relevanceLanguage': 'fil',
      'safeSearch': 'strict',
      'maxResults': '15',
      'q': searchTerms,
      'key': apiKey,
    });

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Unexpected response from YouTube.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = payload['error'];
      final message = error is Map<String, dynamic> ? error['message'] : null;
      final errors = error is Map<String, dynamic> ? error['errors'] : null;
      final firstError = errors is List && errors.isNotEmpty
          ? errors.first
          : null;
      final legacyReason = firstError is Map<String, dynamic>
          ? firstError['reason']
          : null;
      final details = error is Map<String, dynamic> ? error['details'] : null;
      final detail = details is List
          ? details.whereType<Map<String, dynamic>>().firstWhere(
              (item) => item['reason'] is String,
              orElse: () => const <String, dynamic>{},
            )
          : null;
      final reason = detail?['reason'] is String
          ? detail!['reason'] as String
          : legacyReason is String
          ? legacyReason
          : null;
      throw YoutubeApiException(
        _describeYouTubeApiError(
          statusCode: response.statusCode,
          reason: reason is String ? reason : null,
          message: message is String ? message : null,
        ),
      );
    }

    final items = payload['items'];
    if (items is! List) {
      throw const FormatException('YouTube returned an invalid result list.');
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(YoutubeVideo.fromJson)
        .toList(growable: false);
  }

  void close() => _client.close();
}

String _describeYouTubeApiError({
  required int statusCode,
  required String? reason,
  required String? message,
}) {
  final normalizedReason = reason?.toLowerCase().replaceAll(
    RegExp('[^a-z]'),
    '',
  );
  if (normalizedReason == 'accessnotconfigured' ||
      normalizedReason == 'apikeyserviceblocked' ||
      normalizedReason == 'servicedisabled') {
    return 'YouTube Data API v3 is disabled or blocked for this API key. '
        'In Google Cloud Console, enable YouTube Data API v3 in the same '
        'project as the key. Under APIs & Services > Credentials, check that '
        'the key allows YouTube Data API v3.';
  }
  if (normalizedReason == 'quotaexceeded' ||
      normalizedReason == 'dailylimitexceeded') {
    return 'The YouTube Data API quota for this project has been used up. '
        'Check APIs & Services > YouTube Data API v3 > Quotas in Google Cloud.';
  }
  if (statusCode == 403) {
    return 'Google blocked this YouTube API request. Confirm YouTube Data API '
            'v3 is enabled in the key’s project and allowed by the key’s API '
            'restrictions. If the key has application restrictions, make sure '
            'they match this app. ${message ?? ''}'
        .trim();
  }
  return 'YouTube search failed ($statusCode)'
      '${message == null ? '.' : ': $message'}';
}

class YoutubeApiException implements Exception {
  const YoutubeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YoutubeKaraokePage extends StatefulWidget {
  const YoutubeKaraokePage({
    required this.apiKey,
    this.initialQuery = '',
    super.key,
  });

  final String apiKey;
  final String initialQuery;

  @override
  State<YoutubeKaraokePage> createState() => _YoutubeKaraokePageState();
}

class YoutubeKaraokeScreen extends StatelessWidget {
  const YoutubeKaraokeScreen({
    required this.apiKey,
    this.initialQuery = '',
    super.key,
  });

  final String apiKey;
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filipino karaoke')),
      body: SafeArea(
        bottom: false,
        child: YoutubeKaraokePage(apiKey: apiKey, initialQuery: initialQuery),
      ),
    );
  }
}

class _YoutubeKaraokePageState extends State<YoutubeKaraokePage> {
  late final YoutubeKaraokeService _service;
  final _searchController = TextEditingController();
  Future<List<YoutubeVideo>>? _searchFuture;

  @override
  void initState() {
    super.initState();
    _service = YoutubeKaraokeService(apiKey: widget.apiKey);
    _searchController.text = widget.initialQuery;
    if (widget.initialQuery.trim().isNotEmpty && widget.apiKey.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _search();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _service.close();
    super.dispose();
  }

  void _search() {
    if (widget.apiKey.trim().isEmpty) return;
    setState(() {
      _searchFuture = _service.search(_searchController.text);
    });
  }

  Future<void> _openYouTubeSearch() async {
    final query = _searchController.text.trim().isEmpty
        ? 'OPM Filipino Tagalog'
        : '${_searchController.text.trim()} karaoke OPM Filipino Tagalog';
    final uri = Uri.https('www.youtube.com', '/results', {
      'search_query': query,
    });
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open YouTube in your browser.'),
        ),
      );
    }
  }

  Future<void> _openCloudConsole(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open Google Cloud Console in your browser.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OPM karaoke,\non YouTube.',
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Search Filipino and OPM karaoke videos, then sing along in the official YouTube player.',
                  style: TextStyle(color: _muted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        maxLength: 100,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Song title or artist',
                          hintStyle: const TextStyle(color: _muted),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: _muted,
                          ),
                          filled: true,
                          fillColor: _surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: widget.apiKey.trim().isEmpty ? null : _search,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(54, 54),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                      ),
                      child: const Icon(Icons.search_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (widget.apiKey.trim().isEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _NoticeCard(
                        icon: Icons.key_rounded,
                        message:
                            'Add a YouTube Data API key to enable in-app results. You can still search directly on YouTube below.',
                        color: Color(0xFFFFB85C),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _openYouTubeSearch,
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Search directly on YouTube'),
                      ),
                    ],
                  )
                else
                  const _NoticeCard(
                    icon: Icons.info_outline_rounded,
                    message:
                        'Results are tuned for the Philippines, Filipino language, and OPM karaoke. Check each uploader and video for availability and rights.',
                    color: _violet,
                  ),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
        if (_searchFuture == null)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _SearchPrompt(),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
            sliver: SliverToBoxAdapter(
              child: FutureBuilder<List<YoutubeVideo>>(
                future: _searchFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(36),
                      child: Center(
                        child: CircularProgressIndicator(color: _violet),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _SearchError(
                      message: snapshot.error.toString(),
                      onRetry: _search,
                      onOpenYouTube: _openYouTubeSearch,
                      onOpenApiSettings: () => _openCloudConsole(
                        Uri.https(
                          'console.cloud.google.com',
                          '/apis/library/youtube.googleapis.com',
                        ),
                      ),
                      onOpenKeySettings: () => _openCloudConsole(
                        Uri.https(
                          'console.cloud.google.com',
                          '/apis/credentials',
                        ),
                      ),
                    );
                  }
                  final videos = snapshot.data!;
                  if (videos.isEmpty) {
                    return const _SearchPrompt(
                      message:
                          'No embeddable OPM karaoke videos found. Try a different song title or artist.',
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${videos.length} karaoke video${videos.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final video in videos) ...[
                        _VideoTile(
                          video: video,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  YoutubeKaraokePlayerPage(video: video),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video, required this.onTap});

  final YoutubeVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 108,
                  height: 70,
                  child: video.thumbnailUrl.isEmpty
                      ? const _ThumbnailFallback()
                      : Image.network(
                          video.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _ThumbnailFallback(),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      video.channelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.play_circle_fill_rounded, color: _violet),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThumbnailFallback extends StatelessWidget {
  const _ThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF252837),
      child: Center(child: Icon(Icons.music_note_rounded, color: _muted)),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt({
    this.message =
        'Search a Filipino song or OPM artist to find karaoke videos.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.music_video_rounded, size: 42, color: _violet),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchError extends StatelessWidget {
  const _SearchError({
    required this.message,
    required this.onRetry,
    required this.onOpenYouTube,
    required this.onOpenApiSettings,
    required this.onOpenKeySettings,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onOpenYouTube;
  final VoidCallback onOpenApiSettings;
  final VoidCallback onOpenKeySettings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _NoticeCard(
          icon: Icons.error_outline_rounded,
          message: message,
          color: const Color(0xFFFF7777),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try search again'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onOpenYouTube,
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Search directly on YouTube'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onOpenApiSettings,
          icon: const Icon(Icons.settings_rounded),
          label: const Text('Open YouTube API settings'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onOpenKeySettings,
          icon: const Icon(Icons.key_rounded),
          label: const Text('Check API key restrictions'),
        ),
      ],
    );
  }
}

class YoutubeKaraokePlayerPage extends StatefulWidget {
  const YoutubeKaraokePlayerPage({required this.video, super.key});

  final YoutubeVideo video;

  @override
  State<YoutubeKaraokePlayerPage> createState() =>
      _YoutubeKaraokePlayerPageState();
}

class _YoutubeKaraokePlayerPageState extends State<YoutubeKaraokePlayerPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.id,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sing along')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final aspectRatio = constraints.maxWidth < 356
                  ? constraints.maxWidth / 200
                  : 16 / 9;
              return YoutubePlayer(
                controller: _controller,
                aspectRatio: aspectRatio,
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            widget.video.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            widget.video.channelTitle,
            style: const TextStyle(color: _muted),
          ),
          const SizedBox(height: 18),
          const _NoticeCard(
            icon: Icons.ondemand_video_rounded,
            message:
                'Video playback is provided by YouTube. Availability, ads, and captions are controlled by YouTube and the video uploader.',
            color: _violet,
          ),
        ],
      ),
    );
  }
}
