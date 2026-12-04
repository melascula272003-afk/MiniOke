// Shared audio models used across the app
// Eliminates duplicate PitchFrame definitions between audio_provider and score_engine

import 'dart:math';

/// Represents a single pitch detection frame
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

  /// Converts frequency to MIDI note number (60 = Middle C)
  double get midiNote {
    if (frequencyHz <= 0) return 0;
    const double a4Freq = 440.0;
    const double a4Midi = 69.0;
    return a4Midi + 12 * log(frequencyHz / a4Freq) / ln2;
  }

  int get midiNoteRounded => midiNote.round();

  /// Calculates cents deviation from nearest semitone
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

  /// Creates a PitchFrame from JSON (e.g., from native platform channel)
  factory PitchFrame.fromJson(Map<String, dynamic> json) {
    return PitchFrame(
      timestamp: (json['timestamp'] as num).toDouble(),
      frequencyHz: (json['frequency'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
      rms: (json['rms'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PitchFrame &&
          runtimeType == other.runtimeType &&
          timestamp == other.timestamp &&
          frequencyHz == other.frequencyHz &&
          confidence == other.confidence &&
          rms == other.rms;

  @override
  int get hashCode => Object.hash(timestamp, frequencyHz, confidence, rms);

  @override
  String toString() =>
      'PitchFrame(timestamp: $timestamp, frequencyHz: $frequencyHz, '
      'confidence: $confidence, rms: $rms)';
}

/// Represents a timing/onset detection frame
class TimingFrame {
  final double timestamp;
  final double confidence;

  const TimingFrame({required this.timestamp, required this.confidence});

  Map<String, dynamic> toJson() => {'t': timestamp, 'conf': confidence};

  factory TimingFrame.fromJson(Map<String, dynamic> json) {
    return TimingFrame(
      timestamp: (json['timestamp'] as num).toDouble(),
      confidence: (json['confidence'] as num).toDouble(),
    );
  }
}

/// Represents a MIDI reference note for scoring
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

  /// Frequency in Hz for this MIDI note
  double get frequencyHz => (440 * pow(2, (midiNote - 69) / 12)).toDouble();

  Map<String, dynamic> toJson() => {
        'midi': midiNote,
        'start': startTime,
        'end': endTime,
        'vel': velocity,
      };

  factory MidiNote.fromJson(Map<String, dynamic> json) {
    return MidiNote(
      midiNote: (json['midi'] as num).toInt(),
      startTime: (json['start'] as num).toDouble(),
      endTime: (json['end'] as num).toDouble(),
      velocity: (json['vel'] as num?)?.toInt() ?? 100,
    );
  }
}

const double ln2 = 0.6931471805599453;