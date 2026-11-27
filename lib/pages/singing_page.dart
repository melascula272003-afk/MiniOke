import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/room.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart' hide PitchFrame;
import '../providers/match_provider.dart';
import '../services/score_engine.dart';
import '../widgets/common/pitch_visualizer.dart';
import '../widgets/common/lyrics_renderer.dart';
import 'results_page.dart';

class SingingPage extends ConsumerStatefulWidget {
  final Room room;
  final Song song;

  const SingingPage({required this.room, required this.song, super.key});

  @override
  ConsumerState<SingingPage> createState() => _SingingPageState();
}

class _SingingPageState extends ConsumerState<SingingPage> with TickerProviderStateMixin {
  YoutubePlayerController? _ytController;
  Timer? _countdownTimer;
  Timer? _songTimer;
  int _countdown = 3;
  double _songProgress = 0.0;
  bool _isCountdown = true;
  bool _hasSubmittedScore = false;
  late AnimationController _pulseController;
  final List<PitchFrame> _pitchFrames = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _initYoutubePlayer();
    _startCountdown();
  }

  void _initYoutubePlayer() {
    final videoId = _extractVideoId(widget.song.coverUrl ?? '');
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
    }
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

  void _startSong() async {
    final audioEngine = ref.read(audioEngineProvider);
    await audioEngine.initialize();
    await audioEngine.startRecording();

    // Listen to pitch stream
    final pitchStream = ref.read(pitchStreamProvider);
    pitchStream.whenData((audioFrame) {
      if (mounted && !_isCountdown) {
        setState(() {
          _pitchFrames.add(PitchFrame(
            timestamp: audioFrame.timestamp,
            frequencyHz: audioFrame.frequencyHz,
            confidence: audioFrame.confidence,
            rms: audioFrame.rms,
          ));
        });
      }
    });

    _songTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) return;
      setState(() {
        _songProgress += 0.05 / widget.song.durationSeconds;
        if (_songProgress >= 1.0) {
          _songTimer?.cancel();
          _finishSong();
        }
      });
    });
  }

  void _finishSong() async {
    final audioEngine = ref.read(audioEngineProvider);
    await audioEngine.stopRecording();

    // Calculate score using ScoreEngine
    if (!_hasSubmittedScore) {
      _hasSubmittedScore = true;

      // Generate reference MIDI notes for this song
      final referenceNotes = _generateReferenceNotes();

      // Filter and convert pitch frames to seconds
      final scoreFrames = _pitchFrames
          .where((f) => f.confidence >= 0.3 && f.frequencyHz > 0)
          .map((f) => PitchFrame(
                timestamp: f.timestamp / 1000.0, // Convert to seconds
                frequencyHz: f.frequencyHz,
                confidence: f.confidence,
                rms: f.rms,
              ))
          .toList();

      // Generate timing frames from onset detection (simplified)
      final timingFrames = _detectOnsets(_pitchFrames);

      // Calculate score
      final scoreResult = ScoreEngine.calculateScore(
        pitchFrames: scoreFrames,
        timingFrames: timingFrames,
        referenceNotes: referenceNotes,
        songDuration: widget.song.durationSeconds.toDouble(),
      );

      final notifier = ref.read(matchNotifierProvider.notifier);
      await notifier.submitScore(
        round: 1,
        pitchAccuracy: scoreResult.pitchAccuracy,
        timingAccuracy: scoreResult.timingAccuracy,
        stabilityBonus: scoreResult.stabilityBonus,
        vibratoBonus: scoreResult.vibratoBonus,
        totalScore: scoreResult.totalScore,
      );

      // Navigate to results with real score
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultsPage(
              room: widget.room,
              song: widget.song,
              isWinner: true, // TODO: Determine from actual scores
              myScore: scoreResult.totalScore,
              opponentScore: 0, // Will be updated when opponent finishes
            ),
          ),
        );
      }
    }
  }

  /// Generate reference MIDI notes based on song metadata
  /// In production, this would load from a MIDI file or pre-generated reference
  List<MidiNote> _generateReferenceNotes() {
    final notes = <MidiNote>[];
    final duration = widget.song.durationSeconds.toDouble();

    // For now, generate a simple chromatic scale based on song's estimated key
    // In production, load actual MIDI reference from Supabase Storage
    final estimatedKey = widget.song.key ?? 'C';
    final baseMidi = _keyToMidi(estimatedKey);

    // Generate notes every ~0.5 seconds (typical syllable rate)
    for (double t = 0; t < duration; t += 0.5) {
      // Vary notes around the key for a realistic melody
      final variation = (t * 7.3).sin() * 5; // ±5 semitones
      final midiNote = (baseMidi + variation.round()).clamp(48, 84).toInt(); // C3 to C6
      notes.add(MidiNote(
        midiNote: midiNote,
        startTime: t,
        endTime: (t + 0.4).clamp(0, duration),
        velocity: 100,
      ));
    }

    return notes;
  }

  int _keyToMidi(String key) {
    // Simple mapping: C=60, C#=61, D=62, etc. (Middle C = 60)
    const keyMap = {
      'C': 60, 'C#': 61, 'Db': 61, 'D': 62, 'D#': 63, 'Eb': 63,
      'E': 64, 'F': 65, 'F#': 66, 'Gb': 66, 'G': 67, 'G#': 68,
      'Ab': 68, 'A': 69, 'A#': 70, 'Bb': 70, 'B': 71,
    };
    return keyMap[key] ?? 60;
  }

  /// Simple onset detection from RMS energy
  List<TimingFrame> _detectOnsets(List<PitchFrame> frames) {
    final onsets = <TimingFrame>[];
    if (frames.length < 10) return onsets;

    // Calculate RMS energy
    final rmsValues = frames.map((f) => f.rms).toList();
    final avgRms = rmsValues.reduce((a, b) => a + b) / rmsValues.length;
    final threshold = avgRms * 1.5;

    for (int i = 1; i < frames.length - 1; i++) {
      if (rmsValues[i] > threshold && rmsValues[i] > rmsValues[i - 1] && rmsValues[i] > rmsValues[i + 1]) {
        onsets.add(TimingFrame(
          timestamp: frames[i].timestamp / 1000.0,
          confidence: (rmsValues[i] / threshold).clamp(0.0, 1.0),
        ));
      }
    }

    return onsets;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _songTimer?.cancel();
    _pulseController.dispose();
    _ytController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // YouTube Video Background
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
                  colors: [widget.song.coverColorValue, const Color(0xFF0A0C14)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

          // Dark Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.3),
                  Colors.black.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.room.code,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${widget.song.durationLabel}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Countdown or Progress
                if (_isCountdown)
                  _buildCountdown()
                else
                  _buildProgressBar(),

                const SizedBox(height: 24),

                // Pitch Visualizer (connected to real pitch stream)
                const PitchVisualizer(),

                const SizedBox(height: 24),

                // Lyrics
                SizedBox(
                  height: 120,
                  child: LyricsRenderer(
                    lyrics: _getMockLyrics(),
                    currentTime: _songProgress * widget.song.durationSeconds,
                  ),
                ),

                const Spacer(),

                // Bottom Controls
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _MicButton(isActive: !_isCountdown),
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
                Shadow(blurRadius: 30, color: Color(0xFF9B7BFF), offset: Offset(0, 0)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: _songProgress,
          backgroundColor: const Color(0xFF141722),
          valueColor: const AlwaysStoppedAnimation(Color(0xFF9B7BFF)),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 8),
        Text(
          '${(_songProgress * 100).toInt()}%',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  List<String> _getMockLyrics() {
    return [
      'Verse 1: Walking down the street',
      'Feeling the rhythm in my feet',
      'Chorus: Sing it loud, sing it proud',
      'Let the music take you higher',
      'Verse 2: Every note a memory',
      'Harmony in perfect symmetry',
    ];
  }
}

class _MicButton extends StatelessWidget {
  final bool isActive;

  const _MicButton({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 80,
      height: 80,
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
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ]
            : [],
      ),
      child: Icon(
        Icons.mic_rounded,
        size: 32,
        color: isActive ? Colors.white : Colors.white38,
      ),
    );
  }
}