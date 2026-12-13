import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../data/sample_songs.dart';
import '../models/audio_models.dart';
import '../models/room.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/auth_provider.dart';
import '../services/local_storage_service.dart';
import '../services/lrc_parser.dart';
import '../services/midi_parser.dart';
import '../services/reference_note_generator.dart';
import '../services/score_engine.dart';
import '../services/supabase_service.dart';
import '../widgets/common/lyrics_renderer.dart';
import '../widgets/common/pitch_visualizer.dart';
import 'results_page.dart';

class SingingPage extends ConsumerStatefulWidget {
  final Room? room;
  final Song song;
  final String? backingAudioUrl;

  const SingingPage({
    this.room,
    required this.song,
    this.backingAudioUrl,
    super.key,
  });

  @override
  ConsumerState<SingingPage> createState() => _SingingPageState();
}

class _SingingPageState extends ConsumerState<SingingPage>
    with TickerProviderStateMixin {
  YoutubePlayerController? _ytController;
  AudioPlayer? _audioPlayer;
  Timer? _countdownTimer;
  Timer? _songTimer;
  StreamSubscription<PitchFrame>? _pitchErrorSubscription;
  final Stopwatch _stopwatch = Stopwatch();

  int _countdown = 3;
  double _elapsedSeconds = 0.0;
  int _keyTransposeSemitones = 0; // C2: -6 to +6 semitones
  int _lyricsOffsetMs = 0;
  double _lyricsFontSize = 20;
  double _playbackSpeed = 1.0;
  bool _isCountdown = true;
  bool _isMicActive = false;
  bool _hasSubmittedScore = false;
  // C7: Live Room Score Race HUD (Supabase Realtime Broadcast)
  RealtimeChannel? _raceChannel;
  Timer? _raceBroadcastTimer;
  int _liveMyScore = 0;
  int _liveOpponentScore = 0;
  late AnimationController _pulseController;
  late List<MidiNote> _referenceNotes;
  late List<LyricLine> _syncedLyrics;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    final duration = widget.song.durationSeconds > 0
        ? widget.song.durationSeconds.toDouble()
        : 180.0;
    _referenceNotes = ReferenceNoteGenerator.generateForSong(
      song: widget.song,
      duration: duration,
    );

    final lrcRaw = sampleSongLrcLyrics[widget.song.id];
    if (lrcRaw != null && lrcRaw.trim().isNotEmpty) {
      _syncedLyrics = LrcParser.parse(lrcRaw);
    } else {
      final plainLines =
          sampleSongLyrics[widget.song.id] ??
          [
            '${widget.song.title} — ${widget.song.artist}',
            'Sing along to the melody and follow the pitch guide',
            'Keep your pitch steady in the green target zone',
            'Tap Finish anytime to view your performance score',
          ];
      _syncedLyrics = LrcParser.fromPlainLines(
        plainLines,
        totalDuration: duration,
      );
    }

    _initMediaPlayers();
    _initLiveScoreRaceChannel();
    unawaited(_loadMidiReferenceIfAvailable());
    _startCountdown();
  }

  void _initLiveScoreRaceChannel() {
    final room = widget.room;
    final client = ref.read(supabaseClientProvider);
    final currentUser = ref.read(currentUserProvider);
    if (room == null ||
        !room.isCompetitive ||
        client == null ||
        currentUser == null) {
      return;
    }

    final channel = client.channel('room-race:${room.id}');
    channel
        .onBroadcast(
          event: 'live_score',
          callback: (payload) {
            final senderId = payload['user_id'] as String?;
            final score = (payload['score'] as num?)?.toInt();
            if (senderId != null &&
                senderId != currentUser.id &&
                score != null &&
                mounted) {
              setState(() => _liveOpponentScore = score.clamp(0, 100));
            }
          },
        )
        .subscribe();
    _raceChannel = channel;

    _raceBroadcastTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted || _isCountdown || _hasSubmittedScore) return;
      final frames = ref.read(audioEngineProvider).getRecordedPitchFrames();
      if (frames.length < 5) return;
      final recent = frames.length > 60
          ? frames.sublist(frames.length - 60)
          : frames;
      final rolling = ScoreEngine.calculateScore(
        pitchFrames: recent,
        timingFrames: _detectOnsets(recent),
        referenceNotes: _transposedReferenceNotes(),
        songDuration: _elapsedSeconds > 1 ? _elapsedSeconds : 1,
      ).totalScore;
      if (mounted) setState(() => _liveMyScore = rolling);
      unawaited(
        channel.sendBroadcastMessage(
          event: 'live_score',
          payload: {'user_id': currentUser.id, 'score': rolling},
        ),
      );
    });
  }

  Future<void> _loadMidiReferenceIfAvailable() async {
    if (!widget.song.hasMidiRef) return;
    final supabaseService = ref.read(supabaseServiceProvider);
    if (!supabaseService.isConfigured) return;
    try {
      final url = supabaseService.getMidiPublicUrl(widget.song.midiRefPath!);
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        final parsed = MidiParser.parse(response.bodyBytes);
        if (parsed.isNotEmpty && mounted) {
          setState(() => _referenceNotes = parsed);
        }
      }
    } catch (_) {
      // Keep generated fallback reference notes
    }
  }

  void _initMediaPlayers() {
    final coverOrUrl = widget.song.coverUrl ?? '';
    final videoId = _extractVideoId(coverOrUrl);
    if (videoId != null) {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        params: const YoutubePlayerParams(
          showControls: false,
          showFullscreenButton: false,
          playsInline: true,
          enableCaption: false,
        ),
      );
      return;
    }

    final audioUrl =
        widget.backingAudioUrl ??
        (_isDirectAudioUrl(coverOrUrl) ? coverOrUrl : null);
    if (audioUrl != null && audioUrl.isNotEmpty) {
      _audioPlayer = AudioPlayer();
      unawaited(_audioPlayer!.setUrl(audioUrl).catchError((_) => null));
    }
  }

  bool _isDirectAudioUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.ogg') ||
        lower.endsWith('.wav');
  }

  String? _extractVideoId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          _countdownTimer?.cancel();
          _isCountdown = false;
          _startSong();
        }
      });
    });
  }

  Future<void> _startSong() async {
    try {
      if (widget.song.durationSeconds <= 0) {
        throw StateError('This song does not have a valid duration.');
      }

      final audioEngine = ref.read(audioEngineProvider);
      await audioEngine.initialize();

      // Start microphone capture; if denied or unavailable, allow practice mode
      try {
        await audioEngine.startRecording();
        if (!mounted) {
          await audioEngine.stopRecording();
          return;
        }
        setState(() => _isMicActive = true);

        // Listen only for stream errors (PitchVisualizer consumes frames directly
        // via pitchStreamProvider, avoiding 50fps full-page rebuilds).
        _pitchErrorSubscription = audioEngine.pitchStream.listen(
          null,
          onError: (Object error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Microphone pitch detection notice: $error'),
                ),
              );
            }
          },
        );
      } catch (micError) {
        if (mounted) {
          setState(() => _isMicActive = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Mic unavailable ($micError). Continuing in lyric practice mode.',
              ),
            ),
          );
        }
      }

      await _ytController?.playVideo();
      if (_audioPlayer != null) {
        unawaited(_audioPlayer!.play().catchError((_) {}));
      }
      _stopwatch
        ..reset()
        ..start();

      // Update UI progress smoothly at 10Hz using real wall-clock Stopwatch
      _songTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted) return;
        final elapsed = _stopwatch.elapsedMilliseconds / 1000.0;
        if (elapsed >= widget.song.durationSeconds) {
          _songTimer?.cancel();
          _stopwatch.stop();
          setState(
            () => _elapsedSeconds = widget.song.durationSeconds.toDouble(),
          );
          _finishSong();
        } else {
          setState(() => _elapsedSeconds = elapsed);
        }
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start singing: $error')),
      );
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _finishSong() async {
    if (_hasSubmittedScore) return;
    _hasSubmittedScore = true;

    _countdownTimer?.cancel();
    _songTimer?.cancel();
    _stopwatch.stop();

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Calculating your performance score...'),
        duration: Duration(seconds: 15),
      ),
    );

    try {
      final audioEngine = ref.read(audioEngineProvider);
      if (audioEngine.isRecording) {
        await audioEngine.stopRecording();
      }
      if (_audioPlayer != null) {
        await _audioPlayer!.stop();
      }
      final rawPitchFrames = audioEngine.getRecordedPitchFrames();
      await _pitchErrorSubscription?.cancel();
      if (!mounted) return;

      // Apply user's saved mic latency offset (in seconds)
      final latencyOffsetSec =
          (ref.read(latencyOffsetProvider).asData?.value ?? 0) / 1000.0;
      final pitchFrames = latencyOffsetSec == 0.0
          ? rawPitchFrames
          : rawPitchFrames
                .map(
                  (f) => PitchFrame(
                    timestamp: (f.timestamp + latencyOffsetSec).clamp(
                      0.0,
                      double.infinity,
                    ),
                    frequencyHz: f.frequencyHz,
                    confidence: f.confidence,
                    rms: f.rms,
                  ),
                )
                .toList(growable: false);

      final duration = _elapsedSeconds > 1.0
          ? _elapsedSeconds
          : widget.song.durationSeconds.toDouble();
      final timingFrames = _detectOnsets(pitchFrames);
      final activeNotes = _transposedReferenceNotes();
      final localResult = ScoreEngine.calculateScore(
        pitchFrames: pitchFrames,
        timingFrames: timingFrames,
        referenceNotes: activeNotes,
        songDuration: duration,
      );

      var finalScore = localResult.totalScore;
      var breakdown = ScoreBreakdown(
        pitchAccuracy: localResult.pitchAccuracy,
        timingAccuracy: localResult.timingAccuracy,
        stability: (localResult.stabilityBonus * 10).clamp(0, 100),
        vibrato: (localResult.vibratoBonus * 20).clamp(0, 100),
        total: localResult.totalScore,
      );

      final room = widget.room;
      final supabaseService = ref.read(supabaseServiceProvider);
      final currentUser = ref.read(currentUserProvider);
      String? resolvedMatchId;

      if (room != null && supabaseService.isConfigured && currentUser != null) {
        if (room.isCompetitive) {
          try {
            final match = await supabaseService.getMatchByRoomId(room.id);
            resolvedMatchId = match?.id;
            if (resolvedMatchId != null) {
              final validation = await supabaseService.validateScore(
                matchId: resolvedMatchId,
                pitchFrames: pitchFrames,
                songId: widget.song.id,
                difficulty:
                    room.settings.extra['difficulty'] as String? ?? 'normal',
                song: widget.song,
                isCasual: false,
              );
              finalScore = validation.score;
              breakdown = validation.breakdown;
            }
          } on ScoreValidationException catch (e) {
            if (!mounted) return;
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text('Score validation notice: ${e.message}'),
                backgroundColor: Colors.redAccent,
              ),
            );
          } catch (_) {
            // Gracefully fall back to local score if Edge Function is not deployed
          }
        } else {
          // Casual online room: persist to casual_scores
          try {
            await supabaseService.submitCasualScore(
              roomId: room.id,
              userId: currentUser.id,
              songId: widget.song.id,
              pitchAccuracy: breakdown.pitchAccuracy,
              timingAccuracy: breakdown.timingAccuracy,
              totalScore: finalScore,
            );
          } catch (_) {
            // Non-blocking: local score still shown
          }
        }
      }

      // Always record session locally (0-cost offline history)
      await ref
          .read(localSingHistoryProvider.notifier)
          .record(
            LocalSingSession(
              songId: widget.song.id,
              songTitle: widget.song.title,
              songArtist: widget.song.artist,
              score: finalScore,
              pitchAccuracy: breakdown.pitchAccuracy,
              timingAccuracy: breakdown.timingAccuracy,
              stabilityBonus: breakdown.stability,
              vibratoBonus: breakdown.vibrato,
              mode: room == null
                  ? 'solo'
                  : room.isCompetitive
                  ? 'competitive'
                  : 'casual',
              playedAt: DateTime.now(),
            ),
          );

      if (!mounted) return;
      messenger.hideCurrentSnackBar();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultsPage(
            room: room,
            song: widget.song,
            matchId: resolvedMatchId,
            isWinner: room == null || !room.isCompetitive,
            myScore: finalScore,
            opponentScore: 0,
            breakdown: breakdown,
            scoreAvailable: true,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('Could not finish singing session: $error')),
      );
      Navigator.of(context).maybePop();
    }
  }

  /// Onset detection from RMS energy peaks (timestamps already in seconds).
  List<TimingFrame> _detectOnsets(List<PitchFrame> frames) {
    final onsets = <TimingFrame>[];
    if (frames.length < 5) return onsets;

    final rmsValues = frames.map((f) => f.rms).toList();
    final avgRms = rmsValues.reduce((a, b) => a + b) / rmsValues.length;
    final threshold = avgRms * 1.4;
    if (threshold <= 0) return onsets;

    for (var i = 1; i < frames.length - 1; i++) {
      if (rmsValues[i] > threshold &&
          rmsValues[i] > rmsValues[i - 1] &&
          rmsValues[i] > rmsValues[i + 1]) {
        onsets.add(
          TimingFrame(
            timestamp: frames[i].timestamp,
            confidence: (rmsValues[i] / threshold).clamp(0.0, 1.0),
          ),
        );
      }
    }

    return onsets;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _songTimer?.cancel();
    _raceBroadcastTimer?.cancel();
    if (_raceChannel != null) {
      final client = ref.read(supabaseClientProvider);
      if (client != null) {
        unawaited(client.removeChannel(_raceChannel!));
      }
    }
    _stopwatch.stop();
    _pitchErrorSubscription?.cancel();
    final engine = ref.read(audioEngineProvider);
    if (engine.isRecording) {
      unawaited(engine.stopRecording());
    }
    _pulseController.dispose();
    _ytController?.close();
    unawaited(_audioPlayer?.dispose());
    super.dispose();
  }

  List<MidiNote> _transposedReferenceNotes() {
    if (_keyTransposeSemitones == 0) return _referenceNotes;
    return _referenceNotes
        .map(
          (n) => MidiNote(
            midiNote: (n.midiNote + _keyTransposeSemitones).clamp(36, 96),
            startTime: n.startTime,
            endTime: n.endTime,
            velocity: n.velocity,
          ),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final totalDuration = widget.song.durationSeconds > 0
        ? widget.song.durationSeconds.toDouble()
        : 180.0;
    final progress = (_elapsedSeconds / totalDuration).clamp(0.0, 1.0);
    final rawTarget = ReferenceNoteGenerator.findTargetNote(
      _referenceNotes,
      _elapsedSeconds,
    );
    final targetMidi = rawTarget != null
        ? (rawTarget.midiNote + _keyTransposeSemitones).clamp(36, 96)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background: YouTube video or song cover gradient
          if (_ytController != null)
            Positioned.fill(
              child: YoutubePlayer(
                controller: _ytController!,
                aspectRatio: 16 / 9,
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.song.coverColorValue,
                    const Color(0xFF0A0C14),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

          // Dark readability overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),

          // Foreground UI
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Exit singing',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              widget.room != null
                                  ? 'Room ${widget.room!.code} · ${widget.song.artist}'
                                  : 'Solo Practice · ${widget.song.artist}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_formatTime(_elapsedSeconds.floor())} / ${widget.song.durationLabel}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                // C7: Live Room Score Race HUD (Competitive 1v1)
                if (widget.room != null && widget.room!.isCompetitive)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141722).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'YOU: $_liveMyScore',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB8F28B),
                              fontSize: 13,
                            ),
                          ),
                          const Text(
                            'LIVE RACE',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFFD700),
                            ),
                          ),
                          Text(
                            'OPP: $_liveOpponentScore',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF9B7BFF),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const Spacer(),

                // Countdown or Progress
                if (_isCountdown)
                  _buildCountdown()
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildProgressBar(progress),
                  ),

                const SizedBox(height: 24),

                // Live Pitch Visualizer with dynamic transposed target note guide
                PitchVisualizer(targetMidiNote: targetMidi),

                const SizedBox(height: 10),

                // Vocal Key Transpose Bar (C2: -6 to +6 semitones)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Lower key (-1 semitone)',
                      onPressed: _keyTransposeSemitones > -6
                          ? () => setState(() => _keyTransposeSemitones--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      color: Colors.white70,
                      iconSize: 22,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141722),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2D3345)),
                      ),
                      child: Text(
                        _keyTransposeSemitones == 0
                            ? 'Key: Original'
                            : 'Key: ${_keyTransposeSemitones > 0 ? '+' : ''}$_keyTransposeSemitones st',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Raise key (+1 semitone)',
                      onPressed: _keyTransposeSemitones < 6
                          ? () => setState(() => _keyTransposeSemitones++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      color: Colors.white70,
                      iconSize: 22,
                    ),
                    IconButton(
                      tooltip: 'Lyrics & playback settings',
                      onPressed: _showPlaybackSettings,
                      icon: const Icon(Icons.tune_rounded),
                      color: Colors.white70,
                      iconSize: 22,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Synced Karaoke Lyrics
                SizedBox(
                  height: 120,
                  child: KaraokeLyricsRenderer(
                    lines: _syncedLyrics,
                    currentTime: _elapsedSeconds + _lyricsOffsetMs / 1000,
                    fontSize: _lyricsFontSize,
                  ),
                ),

                const Spacer(),

                // Bottom Controls
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _MicButton(isActive: !_isCountdown && _isMicActive),
                      if (!_isCountdown) ...[
                        const SizedBox(width: 20),
                        FilledButton.icon(
                          onPressed: _hasSubmittedScore ? null : _finishSong,
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Finish & Score'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF9B7BFF),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyPlaybackSpeed(double speed) async {
    try {
      await _audioPlayer?.setSpeed(speed);
    } catch (_) {
      // Unsupported on some web browsers; keep the UI value.
    }
    try {
      await _ytController?.setPlaybackRate(speed);
    } catch (_) {
      // YouTube embeds may ignore rate changes; ignore.
    }
  }

  Future<void> _showPlaybackSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Lyrics & playback',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setSheetState(() {
                          _lyricsOffsetMs = 0;
                          _lyricsFontSize = 20;
                          _playbackSpeed = 1.0;
                        });
                        setState(() {});
                        unawaited(_applyPlaybackSpeed(1.0));
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                _settingsSlider(
                  label: 'Lyric offset',
                  valueLabel:
                      '${_lyricsOffsetMs > 0 ? '+' : ''}$_lyricsOffsetMs ms',
                  value: _lyricsOffsetMs.toDouble(),
                  min: -1000,
                  max: 1000,
                  divisions: 40,
                  onChanged: (value) {
                    setSheetState(() => _lyricsOffsetMs = value.round());
                    setState(() {});
                  },
                ),
                _settingsSlider(
                  label: 'Lyric font size',
                  valueLabel: _lyricsFontSize.round().toString(),
                  value: _lyricsFontSize,
                  min: 14,
                  max: 32,
                  divisions: 18,
                  onChanged: (value) {
                    setSheetState(() => _lyricsFontSize = value);
                    setState(() {});
                  },
                ),
                _settingsSlider(
                  label: 'Tempo',
                  valueLabel: '${_playbackSpeed.toStringAsFixed(2)}x',
                  value: _playbackSpeed,
                  min: 0.7,
                  max: 1.3,
                  divisions: 12,
                  onChanged: (value) {
                    setSheetState(() => _playbackSpeed = value);
                    setState(() {});
                    unawaited(_applyPlaybackSpeed(value));
                  },
                ),
                const Text(
                  'Key shift moves the pitch guide. Tempo is applied to the backing track where the platform supports it.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _settingsSlider({
    required String label,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
            ),
            Text(
              valueLabel,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Widget _buildCountdown() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + _pulseController.value * 0.2,
          child: Text(
            _countdown.toString(),
            style: const TextStyle(
              fontSize: 120,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 30,
                  color: Color(0xFF9B7BFF),
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(double progress) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: const Color(0xFF141722),
          valueColor: const AlwaysStoppedAnimation(Color(0xFF9B7BFF)),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 8),
        Text(
          '${(progress * 100).toInt()}%',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  final bool isActive;

  const _MicButton({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isActive
            ? const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              )
            : const LinearGradient(
                colors: [Color(0xFF424242), Color(0xFF212121)],
              ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ]
            : [],
      ),
      child: Icon(
        isActive ? Icons.mic_rounded : Icons.mic_off_rounded,
        size: 30,
        color: isActive ? Colors.white : Colors.white38,
      ),
    );
  }
}
