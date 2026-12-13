import '../widgets/common/lyrics_renderer.dart';

/// Pure-Dart LRC (`[mm:ss.xx]`) lyrics parser with plain-text timed fallback.
class LrcParser {
  LrcParser._();

  static final RegExp _tagRegex = RegExp(
    r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]',
  );

  /// Parses standard `.lrc` text into chronologically sorted [LyricLine]s.
  static List<LyricLine> parse(
    String lrcContent, {
    double defaultLineDuration = 4.5,
  }) {
    final entries = <({double time, String text})>[];

    for (final rawLine in lrcContent.split(RegExp(r'\r?\n'))) {
      final matches = _tagRegex.allMatches(rawLine).toList();
      if (matches.isEmpty) continue;

      final text = rawLine.replaceAll(_tagRegex, '').trim();
      if (text.isEmpty) continue;

      for (final match in matches) {
        final minutes = int.tryParse(match.group(1) ?? '0') ?? 0;
        final seconds = int.tryParse(match.group(2) ?? '0') ?? 0;
        final fracRaw = match.group(3) ?? '0';
        final fracSeconds = fracRaw.length == 3
            ? (int.tryParse(fracRaw) ?? 0) / 1000.0
            : fracRaw.length == 2
            ? (int.tryParse(fracRaw) ?? 0) / 100.0
            : (int.tryParse(fracRaw) ?? 0) / 10.0;
        entries.add((time: minutes * 60.0 + seconds + fracSeconds, text: text));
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
      lines.add(
        LyricLine(
          text: entries[i].text,
          startTime: start,
          endTime: end > start ? end : start + defaultLineDuration,
        ),
      );
    }
    return lines;
  }

  /// Generates evenly spaced [LyricLine]s from plain lyric strings.
  static List<LyricLine> fromPlainLines(
    List<String> plainLines, {
    required double totalDuration,
  }) {
    if (plainLines.isEmpty) return const [];
    final safeDuration = totalDuration > 0
        ? totalDuration
        : plainLines.length * 5.0;
    final perLine = (safeDuration / plainLines.length).clamp(2.5, 10.0);
    return List<LyricLine>.generate(plainLines.length, (i) {
      final start = i * perLine;
      return LyricLine(
        text: plainLines[i],
        startTime: start,
        endTime: start + perLine,
      );
    });
  }
}
