import 'package:flutter/material.dart';

class LyricsRenderer extends StatelessWidget {
  final List<String> lyrics;
  final double currentTime;

  const LyricsRenderer({
    required this.lyrics,
    required this.currentTime,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Simple implementation - shows current and next lines
    final currentLineIndex = (currentTime / 5).floor().clamp(
      0,
      lyrics.length - 1,
    );

    return ListView.builder(
      controller: ScrollController(
        initialScrollOffset: (currentLineIndex - 1) * 40.0,
      ),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: lyrics.length,
      itemBuilder: (context, index) {
        final isCurrent = index == currentLineIndex;
        final isNext = index == currentLineIndex + 1;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Text(
            lyrics[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isCurrent ? 22 : 16,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
              color: isCurrent
                  ? Colors.white
                  : isNext
                  ? Colors.white.withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.3),
              height: 1.3,
            ),
          ),
        );
      },
    );
  }
}

class KaraokeLyricsRenderer extends StatefulWidget {
  final List<LyricLine> lines;
  final double currentTime;

  const KaraokeLyricsRenderer({
    required this.lines,
    required this.currentTime,
    super.key,
  });

  @override
  State<KaraokeLyricsRenderer> createState() => _KaraokeLyricsRendererState();
}

class _KaraokeLyricsRendererState extends State<KaraokeLyricsRenderer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.lines.length,
      itemBuilder: (context, index) {
        final line = widget.lines[index];
        final progress = _calculateLineProgress(line);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
          child: _KaraokeLine(
            text: line.text,
            progress: progress.clamp(0.0, 1.0),
            isActive: progress > 0 && progress < 1,
          ),
        );
      },
    );
  }

  double _calculateLineProgress(LyricLine line) {
    if (widget.currentTime < line.startTime) return 0.0;
    if (widget.currentTime > line.endTime) return 1.0;
    return (widget.currentTime - line.startTime) /
        (line.endTime - line.startTime);
  }
}

class LyricLine {
  final String text;
  final double startTime;
  final double endTime;

  const LyricLine({
    required this.text,
    required this.startTime,
    required this.endTime,
  });
}

class _KaraokeLine extends StatelessWidget {
  final String text;
  final double progress;
  final bool isActive;

  const _KaraokeLine({
    required this.text,
    required this.progress,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background text
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            color: Colors.white.withValues(alpha: isActive ? 0.3 : 0.15),
            height: 1.3,
          ),
        ),
        // Progress text
        if (isActive)
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [const Color(0xFF9B7BFF), const Color(0xFFB8F28B)],
              stops: [0.0, progress],
            ).createShader(bounds),
            blendMode: BlendMode.srcIn,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
      ],
    );
  }
}
