import 'dart:math';

import '../models/audio_models.dart';
import '../models/song.dart';

/// Shared utility for generating reference MIDI notes from song metadata
/// Eliminates duplicate logic between SingingPage and SupabaseService
class ReferenceNoteGenerator {
  ReferenceNoteGenerator._();

  /// Generates reference MIDI notes for a song based on its metadata
  /// In production, this would load from a MIDI file in Supabase Storage
  static List<MidiNote> generateForSong({
    required Song song,
    required double duration,
  }) {
    final notes = <MidiNote>[];
    final estimatedKey = estimateKeyFromSong(song);
    final baseMidi = _keyToMidi(estimatedKey);

    // Generate notes every ~0.5 seconds (typical syllable rate)
    for (double t = 0; t < duration; t += 0.5) {
      // Vary notes around the key for a realistic melody
      final variation = sin(t * 7.3) * 5; // ±5 semitones
      final midiNote = (baseMidi + variation.round())
          .clamp(48, 84)
          .toInt(); // C3 to C6
      notes.add(
        MidiNote(
          midiNote: midiNote,
          startTime: t,
          endTime: (t + 0.4).clamp(0, duration),
          velocity: 100,
        ),
      );
    }

    return notes;
  }

  /// Generates reference MIDI notes from pitch frames (for server-side validation)
  /// Uses the last pitch frame timestamp as duration if no song metadata available
  static List<MidiNote> generateFromPitchFrames({
    required List<PitchFrame> pitchFrames,
    String estimatedKey = 'C',
  }) {
    final duration = pitchFrames.isNotEmpty
        ? pitchFrames.last.timestamp
        : 180.0; // Default 3 minutes
    final notes = <MidiNote>[];
    final baseMidi = _keyToMidi(estimatedKey);

    for (double t = 0; t < duration; t += 0.5) {
      final variation = sin(t * 7.3) * 5;
      final midiNote = (baseMidi + variation.round()).clamp(48, 84).toInt();
      notes.add(
        MidiNote(
          midiNote: midiNote,
          startTime: t,
          endTime: (t + 0.4).clamp(0, duration),
          velocity: 100,
        ),
      );
    }
    return notes;
  }

  /// Estimates musical key from song metadata (genre/BPM heuristics)
  static String estimateKeyFromSong(Song song) {
    if (song.bpm != null && song.bpm! > 140) return 'G'; // Upbeat → G major
    if (song.bpm != null && song.bpm! < 80) return 'Am'; // Slow → A minor
    switch (song.genre.toLowerCase()) {
      case 'pop':
        return 'C';
      case 'rock':
        return 'E';
      case 'r&b':
        return 'Db';
      case 'ballad':
        return 'F';
      case 'edm':
        return 'G';
      case 'hip hop':
        return 'Dm';
      case 'k-pop':
        return 'A';
      case 'j-pop':
        return 'Bb';
      default:
        return 'C';
    }
  }

  /// Maps musical key to MIDI note number (Middle C = 60)
  static int _keyToMidi(String key) {
    const keyMap = {
      'C': 60,
      'C#': 61,
      'Db': 61,
      'D': 62,
      'D#': 63,
      'Eb': 63,
      'E': 64,
      'F': 65,
      'F#': 66,
      'Gb': 66,
      'G': 67,
      'G#': 68,
      'Ab': 68,
      'A': 69,
      'A#': 70,
      'Bb': 70,
      'B': 71,
      'Am': 57,
      'Bm': 59,
      'Cm': 48,
      'Dm': 50,
      'Em': 52,
      'Fm': 53,
      'Gm': 55,
    };
    return keyMap[key] ?? 60;
  }

  /// Finds the target MIDI note at a given timestamp
  static MidiNote? findTargetNote(List<MidiNote> notes, double timestamp) {
    for (final note in notes) {
      if (timestamp >= note.startTime && timestamp < note.endTime) {
        return note;
      }
    }
    return null;
  }
}
