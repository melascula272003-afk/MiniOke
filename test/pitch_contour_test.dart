import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/models/audio_models.dart';
import 'package:minioke/services/pitch_contour.dart';

void main() {
  PitchPoint point(double t, double midi) => PitchPoint(time: t, midi: midi);

  PitchFrame frame(double t, double midi, {double confidence = 0.9}) =>
      PitchFrame(
        timestamp: t,
        frequencyHz: midi <= 0 ? 0 : 440 * pow(2, (midi - 69) / 12).toDouble(),
        confidence: confidence,
        rms: 0.2,
      );

  group('PitchContour', () {
    test('interpolates between points', () {
      final contour = PitchContour([point(0, 60), point(0.3, 72)]);
      expect(contour.midiAt(0.15), closeTo(66, 0.001));
      expect(contour.midiAt(0), 60);
      expect(contour.midiAt(0.3), 72);
    });

    test('returns null outside the contour or across a long gap', () {
      final contour = PitchContour([point(0, 60), point(5, 62)]);
      expect(contour.midiAt(-1), isNull);
      expect(contour.midiAt(6), isNull);
      expect(contour.midiAt(2.5), isNull); // 5s gap > 350ms
    });

    test('JSON round-trips', () {
      final contour = PitchContour([point(1.5, 64), point(0.5, 62)]);
      final restored = PitchContour.fromJson(contour.toJson());
      expect(restored.points.map((p) => p.time), [0.5, 1.5]);
      expect(restored.points.map((p) => p.midi), [62, 64]);
      expect(PitchContour.fromJson({'points': 'nope'}).isEmpty, isTrue);
    });

    test('can be built from MIDI notes', () {
      final contour = PitchContour.fromMidiNotes(const [
        MidiNote(midiNote: 60, startTime: 0, endTime: 1),
        MidiNote(midiNote: 62, startTime: 1, endTime: 2),
      ]);
      expect(contour.midiAt(0.5), closeTo(60, 0.001));
      expect(contour.midiAt(1.5), closeTo(62, 0.001));
    });
  });

  PitchContour flat(double midi, {double duration = 2}) =>
      PitchContour([for (var t = 0.0; t <= duration; t += 0.2) point(t, midi)]);

  group('ContourScorer', () {
    test('scores on-pitch frames highly', () {
      final contour = flat(60);
      final frames = List.generate(20, (i) => frame(i * 0.1, 60));
      final score = ContourScorer.score(frames: frames, contour: contour);
      expect(score.pitchAccuracy, greaterThan(95));
      expect(score.coverage, 1);
      expect(score.meanCentsError, lessThan(1));
    });

    test('penalises off-pitch frames', () {
      final contour = flat(60);
      final frames = List.generate(20, (i) => frame(i * 0.1, 61));
      final score = ContourScorer.score(frames: frames, contour: contour);
      expect(score.pitchAccuracy, lessThan(10));
      expect(score.meanCentsError, closeTo(100, 1));
    });

    test('ignores silence and low-confidence frames', () {
      final contour = flat(60);
      final frames = [
        frame(0.1, 60),
        frame(0.2, 0, confidence: 0),
        frame(0.3, 60, confidence: 0.1),
      ];
      final score = ContourScorer.score(frames: frames, contour: contour);
      expect(score.scoredFrames, 1);
      expect(score.coverage, closeTo(1 / 3, 0.001));
    });

    test('empty inputs score zero', () {
      expect(
        ContourScorer.score(
          frames: const [],
          contour: PitchContour([point(0, 60)]),
        ).pitchAccuracy,
        0,
      );
      expect(
        ContourScorer.score(
          frames: [frame(0, 60)],
          contour: PitchContour(const []),
        ).pitchAccuracy,
        0,
      );
    });
  });
}
