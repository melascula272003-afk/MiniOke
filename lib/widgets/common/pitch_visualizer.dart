import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../../models/audio_models.dart';
import '../../providers/audio_provider.dart';

class PitchVisualizer extends ConsumerWidget {
  final int? targetMidiNote;

  const PitchVisualizer({this.targetMidiNote, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pitchStream = ref.watch(pitchStreamProvider);

    return pitchStream.when(
      loading: () => _buildStaticVisualizer(),
      error: (_, _) => _buildStaticVisualizer(),
      data: (pitchFrame) => _buildLiveVisualizer(pitchFrame),
    );
  }

  Widget _buildStaticVisualizer() {
    return RepaintBoundary(
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CustomPaint(
          size: const Size(double.infinity, 100),
          painter: _StaticPitchPainter(),
        ),
      ),
    );
  }

  Widget _buildLiveVisualizer(PitchFrame frame) {
    return RepaintBoundary(
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CustomPaint(
          size: const Size(double.infinity, 100),
          painter: _LivePitchPainter(
            frame: frame,
            targetMidiNote: targetMidiNote,
          ),
        ),
      ),
    );
  }
}

class _StaticPitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2D3345)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final centerY = size.height / 2;
    final path = Path();
    path.moveTo(0, centerY);

    for (var x = 0.0; x <= size.width; x += 2) {
      final y = centerY + math.sin(x * 0.02) * 20 * math.sin(x * 0.01);
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);

    // Center line
    final centerPaint = Paint()
      ..color = const Color(0xFF9B7BFF).withValues(alpha: 0.3)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      centerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LivePitchPainter extends CustomPainter {
  final PitchFrame frame;
  final int? targetMidiNote;
  static const double _midiRange = 36.0; // 3 octaves (C3 to C6)
  static const double _minMidi = 48.0; // C3

  _LivePitchPainter({required this.frame, this.targetMidiNote});

  double _midiToY(double midi, Size size) {
    final normalized = ((midi - _minMidi) / _midiRange).clamp(0.0, 1.0);
    return size.height * (0.9 - normalized * 0.8);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    // Background grid
    final gridPaint = Paint()
      ..color = const Color(0xFF141722)
      ..strokeWidth = 1;

    final gridSpacing = size.height / 12;
    for (var i = 0; i <= 12; i++) {
      final y = centerY + (i - 6) * gridSpacing;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Target zone indicator (dynamic if targetMidiNote is supplied)
    final targetY = targetMidiNote != null
        ? _midiToY(targetMidiNote!.toDouble(), size)
        : centerY;
    final targetPaint = Paint()
      ..color = const Color(0xFF4CAF50).withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final targetHeight = size.height * 0.16;
    canvas.drawRect(
      Rect.fromLTWH(0, targetY - targetHeight / 2, size.width, targetHeight),
      targetPaint,
    );

    final centerPaint = Paint()
      ..color = const Color(0xFF9B7BFF).withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, targetY),
      Offset(size.width, targetY),
      centerPaint,
    );

    // Pitch indicator
    if (frame.frequencyHz > 0 && frame.confidence > 0.3) {
      final midiNote = frame.midiNote;
      final y = _midiToY(midiNote, size);

      // Current pitch dot
      final dotPaint = Paint()
        ..color = _getConfidenceColor(frame.confidence)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(size.width * 0.5, y), 10, dotPaint);

      // Note label
      final noteName = _midiToNoteName(midiNote.round());
      final textPainter = TextPainter(
        text: TextSpan(
          text: noteName,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(size.width * 0.5 - textPainter.width / 2, y - 28),
      );
      textPainter.dispose();

      // Cents deviation
      final cents = frame.centsDeviation.round();
      final centsColor = cents.abs() < 25
          ? const Color(0xFF4CAF50)
          : cents.abs() < 50
          ? const Color(0xFFFF9800)
          : const Color(0xFFF44336);

      final centsPainter = TextPainter(
        text: TextSpan(
          text: '${cents > 0 ? '+' : ''}$cents¢',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: centsColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      centsPainter.layout();
      centsPainter.paint(
        canvas,
        Offset(size.width * 0.5 - centsPainter.width / 2, y + 14),
      );
      centsPainter.dispose();
    }
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.8) return const Color(0xFF4CAF50);
    if (confidence > 0.5) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }

  String _midiToNoteName(int midi) {
    const notes = [
      'C',
      'C#',
      'D',
      'D#',
      'E',
      'F',
      'F#',
      'G',
      'G#',
      'A',
      'A#',
      'B',
    ];
    final octave = (midi ~/ 12) - 1;
    final note = notes[midi % 12];
    return '$note$octave';
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    if (oldDelegate is! _LivePitchPainter) return true;
    // Only repaint if frequency, confidence, or cents deviation changed significantly
    const frequencyThreshold = 1.0; // Hz
    const confidenceThreshold = 0.05;
    const centsThreshold = 5.0;
    return oldDelegate.targetMidiNote != targetMidiNote ||
        (oldDelegate.frame.frequencyHz - frame.frequencyHz).abs() >
            frequencyThreshold ||
        (oldDelegate.frame.confidence - frame.confidence).abs() >
            confidenceThreshold ||
        (oldDelegate.frame.centsDeviation - frame.centsDeviation).abs() >
            centsThreshold;
  }
}
