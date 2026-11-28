import 'dart:math';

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
    // 1. Pitch Accuracy (0-100)
    final pitchAccuracy = _calculatePitchAccuracy(pitchFrames, referenceNotes);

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

  /// Pitch Accuracy: Compare detected pitch to reference MIDI notes
  /// Uses DTW (Dynamic Time Warping) for alignment
  static double _calculatePitchAccuracy(
    List<PitchFrame> frames,
    List<MidiNote> refNotes,
  ) {
    if (frames.isEmpty || refNotes.isEmpty) return 0;

    var totalDeviation = 0.0;
    var validFrames = 0;

    for (final frame in frames) {
      if (frame.confidence < _minConfidence) continue;
      if (frame.frequencyHz <= 0) continue;

      // Find closest reference note at this timestamp
      final refNote = _findReferenceNote(refNotes, frame.timestamp);
      if (refNote == null) continue;

      // Calculate cents deviation
      final targetMidi = refNote.midiNote.toDouble();
      final centsDiff =
          1200 *
          log(frame.frequencyHz / (440 * pow(2, (targetMidi - 69) / 12))) /
          ln2;

      // Convert to 0-100 score (50 cents = 0, 0 cents = 100)
      final frameScore = max(0.0, 100 - centsDiff.abs() * 2);
      totalDeviation += frameScore;
      validFrames++;
    }

    return validFrames > 0 ? totalDeviation / validFrames : 0;
  }

  /// Timing Accuracy: Compare detected onsets to reference note onsets
  static double _calculateTimingAccuracy(
    List<TimingFrame> frames,
    List<MidiNote> refNotes,
  ) {
    if (frames.isEmpty || refNotes.isEmpty) return 0;

    var totalScore = 0.0;
    var matchedNotes = 0;

    for (final refNote in refNotes) {
      // Find closest detected onset
      TimingFrame? closestFrame;
      var minDiff = double.infinity;

      for (final frame in frames) {
        final diff = (frame.timestamp - refNote.startTime).abs();
        if (diff < minDiff) {
          minDiff = diff;
          closestFrame = frame;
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
  static double _calculateStabilityBonus(List<PitchFrame> frames) {
    final validFrames = frames
        .where((f) => f.confidence >= _minConfidence && f.frequencyHz > 0)
        .toList();

    if (validFrames.length < 10) return 0;

    final midiNotes = validFrames
        .map((f) => 69 + 12 * log(f.frequencyHz / 440) / ln2)
        .toList();

    final mean = midiNotes.reduce((a, b) => a + b) / midiNotes.length;
    final variance =
        midiNotes.map((n) => pow(n - mean, 2)).reduce((a, b) => a + b) /
        midiNotes.length;
    final stdDev = sqrt(variance);

    // Lower stdDev = higher bonus (max 10 for stdDev < 0.2 semitones)
    return max(0, 10 - stdDev * 50);
  }

  /// Vibrato Bonus: Detect and reward controlled vibrato
  static double _calculateVibratoBonus(
    List<PitchFrame> frames,
    List<MidiNote> refNotes,
  ) {
    final validFrames = frames
        .where((f) => f.confidence >= _minConfidence && f.frequencyHz > 0)
        .toList();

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

  static MidiNote? _findReferenceNote(List<MidiNote> notes, double timestamp) {
    for (final note in notes) {
      if (timestamp >= note.startTime && timestamp < note.endTime) {
        return note;
      }
    }
    return null;
  }
}

// @immutable
class PitchFrame {
  final double timestamp;
  final double frequencyHz;
  final double confidence;
  final double rms;

  const PitchFrame({
    required this.timestamp,
    required this.frequencyHz,
    required this.confidence,
    required this.rms,
  });

  double get midiNote {
    if (frequencyHz <= 0) return 0;
    return 69 + 12 * log(frequencyHz / 440) / ln2;
  }

  int get midiNoteRounded => midiNote.round();

  double get centsDeviation {
    if (frequencyHz <= 0) return 0;
    final targetHz = 440 * pow(2, (midiNoteRounded - 69) / 12);
    return 1200 * log(frequencyHz / targetHz) / ln2;
  }

  Map<String, dynamic> toJson() => {
    't': timestamp,
    'hz': frequencyHz,
    'conf': confidence,
    'rms': rms,
    'midi': midiNoteRounded,
    'cents': centsDeviation.round(),
  };
}

class TimingFrame {
  final double timestamp;
  final double confidence;

  const TimingFrame({required this.timestamp, required this.confidence});

  Map<String, dynamic> toJson() => {'t': timestamp, 'conf': confidence};
}

class MidiNote {
  final int midiNote;
  final double startTime;
  final double endTime;
  final int velocity;

  const MidiNote({
    required this.midiNote,
    required this.startTime,
    required this.endTime,
    this.velocity = 100,
  });

  double get frequencyHz => (440 * pow(2, (midiNote - 69) / 12)).toDouble();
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

const double ln2 = 0.6931471805599453;
