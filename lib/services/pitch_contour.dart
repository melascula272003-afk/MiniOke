import 'dart:math' as math;

import '../models/audio_models.dart';

/// A single point of a reference vocal contour (seconds, MIDI note, confidence).
class PitchPoint {
  const PitchPoint({
    required this.time,
    required this.midi,
    this.confidence = 1.0,
  });

  final double time;
  final double midi;
  final double confidence;

  List<double> toJson() => [time, midi, confidence];

  factory PitchPoint.fromJson(List<dynamic> json) => PitchPoint(
    time: (json[0] as num).toDouble(),
    midi: (json[1] as num).toDouble(),
    confidence: json.length > 2 ? (json[2] as num).toDouble() : 1.0,
  );
}

/// Precomputed vocal melody of a song, produced by the content pipeline
/// (librosa pYIN on the isolated vocal stem) and shipped with the track.
///
/// Compared to the old heuristic generator, this is the actual melody the
/// singer is supposed to follow.
class PitchContour {
  PitchContour(List<PitchPoint> points)
    : points = List.unmodifiable(
        [...points]..sort((a, b) => a.time.compareTo(b.time)),
      );

  static const int formatVersion = 1;
  static const double _maxGapSeconds = 0.35;

  final List<PitchPoint> points;

  bool get isEmpty => points.isEmpty;

  double? get duration => points.isEmpty ? null : points.last.time;

  /// Linear interpolation between points; null in gaps/silence.
  double? midiAt(double time) {
    if (points.isEmpty) return null;
    if (time < points.first.time - _maxGapSeconds) return null;
    if (time > points.last.time + _maxGapSeconds) return null;

    var low = 0;
    var high = points.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (points[mid].time < time) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    final next = low;
    if (next >= points.length) {
      return time - points.last.time <= _maxGapSeconds
          ? points.last.midi
          : null;
    }
    if (next == 0) {
      return points.first.time - time <= _maxGapSeconds
          ? points.first.midi
          : null;
    }
    final a = points[next - 1];
    final b = points[next];
    final gap = b.time - a.time;
    if (gap > _maxGapSeconds) return null;
    if (gap <= 0) return b.midi;
    final t = ((time - a.time) / gap).clamp(0.0, 1.0);
    return a.midi + (b.midi - a.midi) * t;
  }

  /// Builds a contour from MIDI notes (fallback when no contour is shipped).
  /// Long notes are sampled every 250 ms so held notes stay inside the
  /// interpolation window.
  factory PitchContour.fromMidiNotes(List<MidiNote> notes) {
    final points = <PitchPoint>[];
    for (final note in notes) {
      final duration = note.endTime - note.startTime;
      final steps = duration <= 0 ? 1 : (duration / 0.25).ceil();
      for (var i = 0; i <= steps; i++) {
        points.add(
          PitchPoint(
            time: note.startTime + duration * i / steps,
            midi: note.midiNote.toDouble(),
          ),
        );
      }
    }
    return PitchContour(points);
  }

  factory PitchContour.fromJson(Map<String, dynamic> json) {
    final raw = json['points'];
    if (raw is! List) return PitchContour(const []);
    return PitchContour(
      raw.whereType<List>().map(PitchPoint.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'version': formatVersion,
    'points': points.map((p) => p.toJson()).toList(),
  };
}

class ContourScore {
  const ContourScore({
    required this.pitchAccuracy,
    required this.coverage,
    required this.meanCentsError,
    required this.scoredFrames,
  });

  final double pitchAccuracy; // 0-100
  final double coverage; // 0-1
  final double meanCentsError;
  final int scoredFrames;
}

/// Compares detected pitch frames against a reference contour.
class ContourScorer {
  ContourScorer._();

  static ContourScore score({
    required List<PitchFrame> frames,
    required PitchContour contour,
    double minConfidence = 0.3,
  }) {
    if (frames.isEmpty || contour.isEmpty) {
      return const ContourScore(
        pitchAccuracy: 0,
        coverage: 0,
        meanCentsError: 0,
        scoredFrames: 0,
      );
    }

    var total = 0.0;
    var centsSum = 0.0;
    var scored = 0;
    for (final frame in frames) {
      if (frame.confidence < minConfidence || frame.frequencyHz <= 0) continue;
      final target = contour.midiAt(frame.timestamp);
      if (target == null) continue;
      final cents = 1200 * (frame.midiNote - target) / 12;
      // 50 cents off = 0, perfect = 100.
      total += math.max(0.0, 100 - cents.abs() * 2);
      centsSum += cents.abs();
      scored++;
    }

    return ContourScore(
      pitchAccuracy: scored == 0 ? 0 : total / scored,
      coverage: scored / frames.length,
      meanCentsError: scored == 0 ? 0 : centsSum / scored,
      scoredFrames: scored,
    );
  }
}
