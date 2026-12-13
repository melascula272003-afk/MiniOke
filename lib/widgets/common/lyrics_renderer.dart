import 'package:flutter/material.dart';

class LyricsRenderer extends StatefulWidget {
  final List<String> lyrics;
  final double currentTime;

  const LyricsRenderer({
    required this.lyrics,
    required this.currentTime,
    super.key,
  });

  @override
  State<LyricsRenderer> createState() => _LyricsRendererState();
}

class _LyricsRendererState extends State<LyricsRenderer> {
  late final ScrollController _scrollController;
  int _lastCurrentLineIndex = -1;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant LyricsRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentLineIndex = _calculateCurrentLineIndex(widget.currentTime);
    if (currentLineIndex != _lastCurrentLineIndex) {
      _lastCurrentLineIndex = currentLineIndex;
      _scrollToCurrentLine(currentLineIndex);
    }
  }

  int _calculateCurrentLineIndex(double currentTime) {
    if (widget.lyrics.isEmpty) return 0;
    return (currentTime / 5).floor().clamp(0, widget.lyrics.length - 1);
  }

  void _scrollToCurrentLine(int lineIndex) {
    if (!_scrollController.hasClients) return;
    final targetOffset = (lineIndex - 1) * 40.0;
    if (targetOffset > 0) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLineIndex = _calculateCurrentLineIndex(widget.currentTime);

    return RepaintBoundary(
      child: ListView.builder(
        controller: _scrollController,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.lyrics.length,
        itemBuilder: (context, index) {
          final isCurrent = index == currentLineIndex;
          final isNext = index == currentLineIndex + 1;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
            child: Text(
              widget.lyrics[index],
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
      ),
    );
  }
}

class KaraokeLyricsRenderer extends StatefulWidget {
  final List<LyricLine> lines;
  final double currentTime;
  final double fontSize;
  final bool enableWordHighlight;

  const KaraokeLyricsRenderer({
    required this.lines,
    required this.currentTime,
    this.fontSize = 20,
    this.enableWordHighlight = true,
    super.key,
  });

  @override
  State<KaraokeLyricsRenderer> createState() => _KaraokeLyricsRendererState();
}

class _KaraokeLyricsRendererState extends State<KaraokeLyricsRenderer> {
  late final ScrollController _scrollController;
  int _lastActiveIndex = -1;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant KaraokeLyricsRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final activeIndex = _findActiveIndex();
    if (activeIndex != _lastActiveIndex && activeIndex >= 0) {
      _lastActiveIndex = activeIndex;
      if (_scrollController.hasClients) {
        final target = ((activeIndex - 1) * 44.0).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    }
  }

  int _findActiveIndex() {
    for (var i = 0; i < widget.lines.length; i++) {
      if (widget.currentTime >= widget.lines[i].startTime &&
          widget.currentTime < widget.lines[i].endTime) {
        return i;
      }
    }
    return -1;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ListView.builder(
        controller: _scrollController,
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
              fontSize: widget.fontSize,
              words: widget.enableWordHighlight ? line.words : const [],
              currentTime: widget.currentTime,
            ),
          );
        },
      ),
    );
  }

  double _calculateLineProgress(LyricLine line) {
    if (widget.currentTime < line.startTime) return 0.0;
    if (widget.currentTime >= line.endTime) return 1.0;
    final duration = line.endTime - line.startTime;
    if (duration <= 0) return 1.0;
    return (widget.currentTime - line.startTime) / duration;
  }
}

class LyricLine {
  final String text;
  final double startTime;
  final double endTime;

  /// Optional word-level timings (enhanced LRC `<mm:ss.xx>` tags).
  final List<LyricWord> words;

  const LyricLine({
    required this.text,
    required this.startTime,
    required this.endTime,
    this.words = const [],
  });

  bool get hasWordTiming => words.isNotEmpty;

  /// Index of the word being sung at [time], or -1.
  int wordIndexAt(double time) {
    for (var i = 0; i < words.length; i++) {
      if (time >= words[i].startTime && time < words[i].endTime) return i;
    }
    return -1;
  }
}

class LyricWord {
  final String text;
  final double startTime;
  final double endTime;

  const LyricWord({
    required this.text,
    required this.startTime,
    required this.endTime,
  });
}

class _KaraokeLine extends StatelessWidget {
  final String text;
  final double progress;
  final bool isActive;
  final double fontSize;
  final List<LyricWord> words;
  final double currentTime;

  const _KaraokeLine({
    required this.text,
    required this.progress,
    required this.isActive,
    required this.fontSize,
    required this.words,
    required this.currentTime,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        children: [
          // Background text
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color: Colors.white.withValues(alpha: isActive ? 0.3 : 0.15),
              height: 1.3,
            ),
          ),
          // Word-level highlight when timings exist, otherwise a progress mask.
          if (isActive && words.isNotEmpty)
            _buildWordHighlight()
          else if (isActive)
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [const Color(0xFF9B7BFF), const Color(0xFFB8F28B)],
                stops: [0.0, progress],
              ).createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWordHighlight() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(fontSize: fontSize, height: 1.3),
        children: [
          for (final word in words)
            TextSpan(
              text: '${word.text} ',
              style: TextStyle(
                color: currentTime >= word.endTime
                    ? const Color(0xFF9B7BFF)
                    : currentTime >= word.startTime
                    ? const Color(0xFFB8F28B)
                    : Colors.white.withValues(alpha: 0.45),
                fontWeight: currentTime >= word.startTime
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}
