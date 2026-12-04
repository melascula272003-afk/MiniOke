import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/audio_models.dart';
import '../providers/audio_provider.dart';
import '../widgets/common/pitch_visualizer.dart';

/// Interactive Vocal Warm-Up & Pitch Trainer (C6) — 0-cost offline vocal drill.
class VocalWarmupPage extends ConsumerStatefulWidget {
  const VocalWarmupPage({super.key});

  @override
  ConsumerState<VocalWarmupPage> createState() => _VocalWarmupPageState();
}

class _VocalWarmupPageState extends ConsumerState<VocalWarmupPage> {
  static const List<({String name, int midi})> _cMajorScale = [
    (name: 'C4', midi: 60),
    (name: 'D4', midi: 62),
    (name: 'E4', midi: 64),
    (name: 'F4', midi: 65),
    (name: 'G4', midi: 67),
    (name: 'A4', midi: 69),
    (name: 'B4', midi: 71),
    (name: 'C5', midi: 72),
  ];

  int _noteIndex = 0;
  double _holdProgress = 0.0;
  bool _isActive = false;
  bool _isComplete = false;
  StreamSubscription<PitchFrame>? _sub;

  Future<void> _toggleTrainer() async {
    final engine = ref.read(audioEngineProvider);
    if (_isActive) {
      await _sub?.cancel();
      _sub = null;
      await engine.stopRecording();
      if (mounted) setState(() => _isActive = false);
      return;
    }

    try {
      await engine.initialize();
      await engine.startRecording();
      if (!mounted) return;
      setState(() {
        _isActive = true;
        _isComplete = false;
        _noteIndex = 0;
        _holdProgress = 0.0;
      });
      _sub = engine.pitchStream.listen(_onFrame);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start mic: $e')),
      );
    }
  }

  void _onFrame(PitchFrame frame) {
    if (!mounted || !_isActive || _isComplete) return;
    if (frame.frequencyHz <= 0 || frame.confidence < 0.4) return;

    final targetMidi = _cMajorScale[_noteIndex].midi;
    final diffSemitones = (frame.midiNote - targetMidi).abs();
    if (diffSemitones <= 0.65) {
      setState(() {
        _holdProgress = (_holdProgress + 0.08).clamp(0.0, 1.0);
        if (_holdProgress >= 1.0) {
          if (_noteIndex + 1 < _cMajorScale.length) {
            _noteIndex++;
            _holdProgress = 0.0;
          } else {
            _isComplete = true;
            _isActive = false;
            unawaited(_sub?.cancel());
            unawaited(ref.read(audioEngineProvider).stopRecording());
          }
        }
      });
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    if (_isActive) {
      unawaited(ref.read(audioEngineProvider).stopRecording());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = _cMajorScale[_noteIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      appBar: AppBar(title: const Text('Vocal Warm-Up')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'C Major Pitch Drill',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hold each target note steady in the green zone until the bar fills.',
                style: TextStyle(color: Color(0xFF969BAA)),
              ),
              const SizedBox(height: 24),

              // Scale pills
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < _cMajorScale.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: i < _noteIndex || _isComplete
                            ? const Color(0xFF4CAF50).withValues(alpha: 0.25)
                            : i == _noteIndex
                                ? const Color(0xFF9B7BFF).withValues(alpha: 0.3)
                                : const Color(0xFF141722),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: i == _noteIndex && !_isComplete
                              ? const Color(0xFF9B7BFF)
                              : const Color(0xFF2D3345),
                        ),
                      ),
                      child: Text(
                        _cMajorScale[i].name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 28),

              Center(
                child: Text(
                  _isComplete ? 'Warm-Up Complete!' : 'Sing ${target.name}',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: _isComplete
                        ? const Color(0xFFB8F28B)
                        : Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _isComplete ? 1.0 : _holdProgress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFF141722),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF4CAF50)),
                ),
              ),
              const SizedBox(height: 24),

              PitchVisualizer(targetMidiNote: target.midi),

              const Spacer(),
              FilledButton.icon(
                onPressed: _toggleTrainer,
                icon: Icon(
                  _isActive ? Icons.stop_rounded : Icons.mic_rounded,
                ),
                label: Text(
                  _isActive
                      ? 'Stop Warm-Up'
                      : (_isComplete ? 'Run Drill Again' : 'Start Warm-Up'),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _isActive
                      ? const Color(0xFFF44336)
                      : const Color(0xFF9B7BFF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
