import '../widgets/common/lyrics_renderer.dart';

/// Pure-Dart LRC parser with enhanced-LRC word timings, metadata tags,
/// `[offset:]` support and a caller-supplied sync offset.
class LrcParser {
  LrcParser._();

  static final RegExp _tagRegex = RegExp(
    r'\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]',
  );
  static final RegExp _wordRegex = RegExp(
    r'<(\d{1,3}):(\d{2})(?:\.(\d{1,3}))?>',
  );
  static final RegExp _metaRegex = RegExp(
    r'^\[(ti|ar|al|by|offset|length|re|ve|tool):(.*)\]$',
    caseSensitive: false,
  );

  /// Parses standard or enhanced `.lrc` text into chronological [LyricLine]s.
  ///
  /// [offsetMs] is added to every timestamp (positive = lyrics later). The
  /// file's own `[offset:]` tag is added on top. Word timings use the
  /// enhanced-LRC `<mm:ss.xx>` syntax.
  static List<LyricLine> parse(
    String lrcContent, {
    double defaultLineDuration = 4.5,
    int offsetMs = 0,
  }) {
    final entries =
        <
          ({double time, String text, List<({double time, String text})> words})
        >[];
    var embeddedOffsetMs = 0;

    for (final rawLine in lrcContent.split(RegExp(r'\r?\n'))) {
      final trimmed = rawLine.trim();
      final meta = _metaRegex.firstMatch(trimmed);
      if (meta != null) {
        if (meta.group(1)!.toLowerCase() == 'offset') {
          embeddedOffsetMs =
              int.tryParse(meta.group(2)!.trim().replaceFirst('+', '')) ?? 0;
        }
        continue;
      }

      final matches = _tagRegex.allMatches(rawLine).toList();
      if (matches.isEmpty) continue;

      final text = rawLine
          .replaceAll(_tagRegex, '')
          .replaceAll(_wordRegex, '')
          .trim();
      if (text.isEmpty) continue;

      final words = _parseWordTags(rawLine, embeddedOffsetMs + offsetMs);
      for (final match in matches) {
        entries.add((
          time: _matchSeconds(match) + (embeddedOffsetMs + offsetMs) / 1000.0,
          text: text,
          words: words,
        ));
      }
    }

    if (entries.isEmpty) return const [];
    entries.sort((a, b) => a.time.compareTo(b.time));

    final lines = <LyricLine>[];
    for (var i = 0; i < entries.length; i++) {
      final start = entries[i].time;
      final end = (i + 1 < entries.length)
          ? entries[i + 1].time
          : start + defaultLineDuration;
      final lineEnd = end > start ? end : start + defaultLineDuration;
      lines.add(
        LyricLine(
          text: entries[i].text,
          startTime: start,
          endTime: lineEnd,
          words: _clampWords(entries[i].words, start, lineEnd),
        ),
      );
    }
    return lines;
  }

  /// Generates evenly spaced [LyricLine]s from plain lyric strings.
  static List<LyricLine> fromPlainLines(
    List<String> plainLines, {
    required double totalDuration,
    int offsetMs = 0,
  }) {
    if (plainLines.isEmpty) return const [];
    final safeDuration = totalDuration > 0
        ? totalDuration
        : plainLines.length * 5.0;
    final perLine = (safeDuration / plainLines.length).clamp(2.5, 10.0);
    final shift = offsetMs / 1000.0;
    return List<LyricLine>.generate(plainLines.length, (i) {
      final start = i * perLine + shift;
      return LyricLine(
        text: plainLines[i],
        startTime: start,
        endTime: start + perLine,
      );
    });
  }

  /// Binary search for the active line index at [time] (-1 before the first).
  static int indexAt(List<LyricLine> lines, double time) {
    if (lines.isEmpty) return -1;
    var low = 0;
    var high = lines.length - 1;
    var result = -1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (lines[mid].startTime <= time) {
        result = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    if (result >= 0 && time >= lines[result].endTime) {
      // Between lines: still return the last started line for stable display.
      return result;
    }
    return result;
  }

  static double _matchSeconds(RegExpMatch match) {
    final minutes = int.tryParse(match.group(1) ?? '0') ?? 0;
    final seconds = int.tryParse(match.group(2) ?? '0') ?? 0;
    final fracRaw = match.group(3) ?? '0';
    final fraction = fracRaw.length == 3
        ? (int.tryParse(fracRaw) ?? 0) / 1000.0
        : fracRaw.length == 2
        ? (int.tryParse(fracRaw) ?? 0) / 100.0
        : (int.tryParse(fracRaw) ?? 0) / 10.0;
    return minutes * 60.0 + seconds + fraction;
  }

  static List<({double time, String text})> _parseWordTags(
    String rawLine,
    int offsetMs,
  ) {
    final matches = _wordRegex.allMatches(rawLine).toList();
    final words = <({double time, String text})>[];
    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      final textStart = match.end;
      final textEnd = i + 1 < matches.length
          ? matches[i + 1].start
          : rawLine.length;
      final text = rawLine
          .substring(textStart, textEnd)
          .replaceAll(_tagRegex, '')
          .trim();
      if (text.isEmpty) continue;
      words.add((time: _matchSeconds(match) + offsetMs / 1000.0, text: text));
    }
    return words;
  }

  static List<LyricWord> _clampWords(
    List<({double time, String text})> words,
    double lineStart,
    double lineEnd,
  ) {
    if (words.isEmpty) return const [];
    final result = <LyricWord>[];
    for (var i = 0; i < words.length; i++) {
      final start = words[i].time.clamp(lineStart, lineEnd);
      final end = i + 1 < words.length
          ? words[i + 1].time.clamp(start, lineEnd)
          : lineEnd;
      if (end > start) {
        result.add(
          LyricWord(text: words[i].text, startTime: start, endTime: end),
        );
      }
    }
    return result;
  }
}
