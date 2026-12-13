import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/services/lrc_parser.dart';

void main() {
  group('LrcParser', () {
    test('parses standard timestamps', () {
      final lines = LrcParser.parse('[00:00.00]One\n[00:05.50]Two\n');
      expect(lines, hasLength(2));
      expect(lines[0].startTime, 0);
      expect(lines[0].endTime, 5.5);
      expect(lines[1].text, 'Two');
    });

    test('applies the embedded [offset:] tag and a caller offset', () {
      final lines = LrcParser.parse('[offset:+500]\n[00:10.00]Hello\n');
      expect(lines.single.startTime, closeTo(10.5, 0.001));

      final shifted = LrcParser.parse('[00:10.00]Hello\n', offsetMs: -250);
      expect(shifted.single.startTime, closeTo(9.75, 0.001));
    });

    test('ignores metadata tags', () {
      final lines = LrcParser.parse(
        '[ti:Song]\n[ar:Artist]\n[length:03:20]\n[00:01.00]Line\n',
      );
      expect(lines.single.text, 'Line');
      expect(lines.single.startTime, 1);
    });

    test('parses enhanced word timings and strips tags from the text', () {
      final lines = LrcParser.parse(
        '[00:10.00]<00:10.00>Hello <00:10.50>big <00:11.00>world\n',
      );
      final line = lines.single;
      expect(line.text, 'Hello big world');
      expect(line.hasWordTiming, isTrue);
      expect(line.words.map((w) => w.text), ['Hello', 'big', 'world']);
      expect(line.words[0].startTime, closeTo(10.0, 0.001));
      expect(line.words[0].endTime, closeTo(10.5, 0.001));
      expect(line.words[2].startTime, closeTo(11.0, 0.001));
      expect(line.words[2].endTime, closeTo(line.endTime, 0.001));
    });

    test('supports multiple timestamps on one line', () {
      final lines = LrcParser.parse('[00:01.00][00:03.00]Chorus\n');
      expect(lines.map((l) => l.startTime), [1.0, 3.0]);
      expect(lines.every((l) => l.text == 'Chorus'), isTrue);
    });

    test('returns empty for invalid or empty input', () {
      expect(LrcParser.parse(''), isEmpty);
      expect(LrcParser.parse('[ti:Only metadata]'), isEmpty);
      expect(LrcParser.parse('[00:01.00]   '), isEmpty);
    });

    test('fromPlainLines spaces evenly and applies offset', () {
      final lines = LrcParser.fromPlainLines(
        ['a', 'b'],
        totalDuration: 10,
        offsetMs: 500,
      );
      expect(lines[0].startTime, closeTo(0.5, 0.001));
      expect(lines[1].startTime, closeTo(5.5, 0.001));
    });

    test('indexAt finds the active line with <50ms boundary error', () {
      final lines = LrcParser.parse(
        List.generate(
          100,
          (i) =>
              '[${(i ~/ 60).toString().padLeft(2, '0')}:'
              '${(i % 60).toString().padLeft(2, '0')}.00]Line $i\n',
        ).join(),
      );
      for (var i = 0; i < lines.length; i++) {
        final center = (lines[i].startTime + lines[i].endTime) / 2;
        expect(LrcParser.indexAt(lines, center), i);
        // Up to 40 ms after the boundary still resolves to the same line.
        expect(LrcParser.indexAt(lines, lines[i].startTime + 0.04), i);
      }
      expect(LrcParser.indexAt(lines, -1), -1);
    });

    test('wordIndexAt resolves the current word', () {
      final line = LrcParser.parse(
        '[00:00.00]<00:00.00>a <00:01.00>b\n[00:05.00]next\n',
      ).first;
      expect(line.wordIndexAt(0.5), 0);
      expect(line.wordIndexAt(1.5), 1);
      expect(line.wordIndexAt(4.9), 1); // last word lasts until the line ends
      expect(line.wordIndexAt(5.1), -1);
    });
  });
}
