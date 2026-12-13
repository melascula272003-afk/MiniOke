import 'dart:math';
import '../models/audio_models.dart';

/// Score Engine - Core scoring logic for karaoke
/// Handles pitch accuracy, timing accuracy, stability, and vibrato bonuses

class ScoreEngine {
  static const double _pitchWeight = 0.55;
  static const double _timingWeight = 0.30;
  static const double _stabilityWeight = 0.10;
  static const double _vibratoWeight = 0.05;

  static const double _minConfidence = 0.3;

  /// Calculate final score from pitch and timing frames
  static ScoreResult calculateScore({
    required List<PitchFrame> pitchFrames,
    required List<TimingFrame> timingFrames,
    required List<MidiNote> referenceNotes,
    required double songDuration,
  }) {
    // Pre-compute reference note frequencies for faster lookup
    final refNoteFreqs = _precomputeRefFrequencies(referenceNotes);

    // 1. Pitch Accuracy (0-100)
    final pitchAccuracy = _calculatePitchAccuracy(
      pitchFrames,
      referenceNotes,
      refNoteFreqs,
    );

    // 2. Timing Accuracy (0-100)
    final timingAccuracy = _calculateTimingAccuracy(
      timingFrames,
      referenceNotes,
    );

    // 3. Stability Bonus (0-10)
    final stabilityBonus = _calculateStabilityBonus(pitchFrames);

    // 4. Vibrato Bonus (0-5)
    final vibratoBonus = _calculateVibratoBonus(pitchFrames, referenceNotes);

    // Weighted total
    final totalScore =
        (_pitchWeight * pitchAccuracy +
                _timingWeight * timingAccuracy +
                _stabilityWeight * stabilityBonus * 10 +
                _vibratoWeight * vibratoBonus * 20)
            .clamp(0, 100)
            .round();

    return ScoreResult(
      pitchAccuracy: pitchAccuracy,
      timingAccuracy: timingAccuracy,
      stabilityBonus: stabilityBonus,
      vibratoBonus: vibratoBonus,
      totalScore: totalScore,
      pitchData: pitchFrames.map((f) => f.toJson()).toList(),
      timingData: timingFrames.map((f) => f.toJson()).toList(),
    );
  }

  /// Pre-compute reference note frequencies for O(1) lookup
  static Map<int, double> _precomputeRefFrequencies(List<MidiNote> refNotes) {
    final map = <int, double>{};
    for (final note in refNotes) {
      map[note.midiNote] = note.frequencyHz;
    }
    return map;
  }

  /// Pitch Accuracy: Compare detected pitch to reference MIDI notes
  /// Uses binary search for O(log n) reference note lookup
  static double _calculatePitchAccuracy(
    List<PitchFrame> frames,
    List<MidiNote> refNotes,
    Map<int, double> refNoteFreqs,
  ) {
    if (frames.isEmpty || refNotes.isEmpty) return 0;

    var totalDeviation = 0.0;
    var validFrames = 0;

    // Binary search helper for reference note lookup
    // Assumes refNotes are sorted by startTime
    int refIndex = 0;
    for (final frame in frames) {
      if (frame.confidence < _minConfidence) continue;
      if (frame.frequencyHz <= 0) continue;

      // Advance refIndex to find the correct reference note
      // Since frames are in chronological order, we can maintain an index
      while (refIndex < refNotes.length - 1 &&
          frame.timestamp >= refNotes[refIndex + 1].startTime) {
        refIndex++;
      }

      final refNote = refNotes[refIndex];
      if (frame.timestamp < refNote.startTime ||
          frame.timestamp >= refNote.endTime) {
        continue;
      }

      // Use pre-computed frequency
      final targetFreq = refNoteFreqs[refNote.midiNote] ?? refNote.frequencyHz;
      if (targetFreq <= 0) continue;

      // Calculate cents deviation directly using frequency ratio
      final centsDiff = 1200 * log(frame.frequencyHz / targetFreq) / ln2;

      // Convert to 0-100 score (50 cents = 0, 0 cents = 100)
      final frameScore = max(0.0, 100 - centsDiff.abs() * 2);
      totalDeviation += frameScore;
      validFrames++;
    }

    return validFrames > 0 ? totalDeviation / validFrames : 0;
  }

  /// Timing Accuracy: Compare detected onsets to reference note onsets
  /// Uses two-pointer approach for O(n + m) complexity
  static double _calculateTimingAccuracy(
    List<TimingFrame> frames,
    List<MidiNote> refNotes,
  ) {
    if (frames.isEmpty || refNotes.isEmpty) return 0;

    var totalScore = 0.0;
    var matchedNotes = 0;

    // Both frames and refNotes are sorted by timestamp
    // Use two-pointer approach
    int frameIndex = 0;
    for (final refNote in refNotes) {
      // Find closest frame using forward search
      TimingFrame? closestFrame;
      var minDiff = double.infinity;

      // Start from current frameIndex since frames are chronological
      for (int i = frameIndex; i < frames.length; i++) {
        final frame = frames[i];
        final diff = (frame.timestamp - refNote.startTime).abs();
        if (diff < minDiff) {
          minDiff = diff;
          closestFrame = frame;
          frameIndex = i; // Next refNote will start search from here
        } else if (frame.timestamp > refNote.startTime + minDiff) {
          // Past the closest point, can stop searching
          break;
        }
      }

      if (closestFrame != null) {
        // Score based on timing difference (50ms = 0, 0ms = 100)
        final frameScore = max(0, 100 - minDiff * 2000);
        totalScore += frameScore;
        matchedNotes++;
      }
    }

    return matchedNotes > 0 ? totalScore / matchedNotes : 0;
  }

  /// Stability Bonus: Reward consistent pitch (low variance)
  /// Computes in single pass without intermediate lists
  static double _calculateStabilityBonus(List<PitchFrame> frames) {
    var sum = 0.0;
    var count = 0;

    // First pass: compute mean
    for (final frame in frames) {
      if (frame.confidence < _minConfidence) continue;
      if (frame.frequencyHz <= 0) continue;

      final midiNote = 69 + 12 * log(frame.frequencyHz / 440) / ln2;
      sum += midiNote;
      count++;
    }

    if (count < 10) return 0;

    final mean = sum / count;

    // Second pass: compute variance
    var varianceSum = 0.0;
    for (final frame in frames) {
      if (frame.confidence < _minConfidence) continue;
      if (frame.frequencyHz <= 0) continue;

      final midiNote = 69 + 12 * log(frame.frequencyHz / 440) / ln2;
      final diff = midiNote - mean;
      varianceSum += diff * diff;
    }

    final variance = varianceSum / count;
    final stdDev = sqrt(variance);

    // Lower stdDev = higher bonus (max 10 for stdDev < 0.2 semitones)
    return max(0, 10 - stdDev * 50);
  }

  /// Vibrato Bonus: Detect and reward controlled vibrato
  /// Optimized to avoid repeated property access
  static double _calculateVibratoBonus(
    List<PitchFrame> frames,
    List<MidiNote> refNotes,
  ) {
    // Pre-filter valid frames with midiNote
    final validFrames = <_ValidFrame>[];
    for (final frame in frames) {
      if (frame.confidence >= _minConfidence && frame.frequencyHz > 0) {
        validFrames.add(
          _ValidFrame(
            timestamp: frame.timestamp,
            midiNote: 69 + 12 * log(frame.frequencyHz / 440) / ln2,
          ),
        );
      }
    }

    if (validFrames.length < 20) return 0;

    // Simple vibrato detection: periodic pitch oscillation
    var vibratoCount = 0;
    var sustainedCount = 0;

    for (var i = 2; i < validFrames.length - 2; i++) {
      final prev = validFrames[i - 2].midiNote;
      final curr = validFrames[i].midiNote;
      final next = validFrames[i + 2].midiNote;

      // Check for oscillation pattern
      if ((prev > curr && next > curr) || (prev < curr && next < curr)) {
        final amplitude = max((curr - prev).abs(), (next - curr).abs());
        if (amplitude > 0.1 && amplitude < 1.5) {
          // 10-150 cents
          vibratoCount++;
        }
      }
      sustainedCount++;
    }

    if (sustainedCount == 0) return 0;
    final vibratoRate = vibratoCount / sustainedCount;

    // Optimal vibrato rate ~5-7 Hz (every 3-4 frames at 50fps)
    // Bonus max 5 for rate 0.15-0.25
    if (vibratoRate > 0.1 && vibratoRate < 0.3) {
      return min(5, vibratoRate * 25);
    }

    return 0;
  }
}

/// Lightweight frame for vibrato calculation
class _ValidFrame {
  final double timestamp;
  final double midiNote;

  const _ValidFrame({required this.timestamp, required this.midiNote});
}

class ScoreResult {
  final double pitchAccuracy;
  final double timingAccuracy;
  final double stabilityBonus;
  final double vibratoBonus;
  final int totalScore;
  final List<Map<String, dynamic>> pitchData;
  final List<Map<String, dynamic>> timingData;

  const ScoreResult({
    required this.pitchAccuracy,
    required this.timingAccuracy,
    required this.stabilityBonus,
    required this.vibratoBonus,
    required this.totalScore,
    required this.pitchData,
    required this.timingData,
  });
}
