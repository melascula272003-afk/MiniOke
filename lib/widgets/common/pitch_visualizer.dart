import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../../providers/audio_provider.dart';

class PitchVisualizer extends ConsumerWidget {
  const PitchVisualizer({super.key});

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
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CustomPaint(
        size: const Size(double.infinity, 100),
        painter: _StaticPitchPainter(),
      ),
    );
  }

  Widget _buildLiveVisualizer(PitchFrame frame) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CustomPaint(
        size: const Size(double.infinity, 100),
        painter: _LivePitchPainter(frame: frame),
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

  _LivePitchPainter({required this.frame});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final midiRange = 48.0; // 4 octaves
    const minMidi = 48.0; // C3
    // Background grid
    final gridPaint = Paint()
      ..color = const Color(0xFF141722)
      ..strokeWidth = 1;

    for (var i = 0; i <= 12; i++) {
      final y = centerY + (i - 6) * (size.height / 12);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Center line
    final centerPaint = Paint()
      ..color = const Color(0xFF9B7BFF).withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      centerPaint,
    );

    // Pitch indicator
    if (frame.frequencyHz > 0 && frame.confidence > 0.3) {
      final midiNote = frame.midiNote;
      final normalized = (midiNote - minMidi) / midiRange;
      final clamped = normalized.clamp(0.0, 1.0);
      final y = centerY + (0.5 - clamped) * size.height * 1.2;

      // Current pitch dot
      final dotPaint = Paint()
        ..color = _getConfidenceColor(frame.confidence)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(size.width * 0.5, y), 12, dotPaint);

      // Note label
      final noteName = _midiToNoteName(midiNote.round());
      final textPainter = TextPainter(
        text: TextSpan(
          text: noteName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(size.width * 0.5 - textPainter.width / 2, y - 30),
      );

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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: centsColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      centsPainter.layout();
      centsPainter.paint(
        canvas,
        Offset(size.width * 0.5 - centsPainter.width / 2, y + 18),
      );
    }

    // Target zone indicator
    final targetPaint = Paint()
      ..color = const Color(0xFF4CAF50).withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final targetHeight = size.height * 0.15;
    canvas.drawRect(
      Rect.fromLTWH(0, centerY - targetHeight / 2, size.width, targetHeight),
      targetPaint,
    );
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
