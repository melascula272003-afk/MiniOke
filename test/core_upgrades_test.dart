import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/models/audio_models.dart';
import 'package:minioke/models/rank.dart';
import 'package:minioke/models/room.dart';
import 'package:minioke/models/song.dart';
import 'package:minioke/models/user_profile.dart';
import 'package:minioke/providers/song_provider.dart';
import 'package:minioke/services/dart_yin_pitch_detector.dart';
import 'package:minioke/services/lrc_parser.dart';
import 'package:minioke/services/midi_parser.dart';
import 'package:minioke/services/score_engine.dart';
import 'package:minioke/youtube_karaoke.dart';

void main() {
  group('SongFilter.copyWith', () {
    test('clears nullable fields when explicitly passed null', () {
      const initial = SongFilter(
        genre: 'OPM',
        language: 'Filipino',
        difficulty: 'normal',
        featured: true,
        search: 'bituin',
      );

      final cleared = initial.copyWith(
        genre: null,
        language: null,
        difficulty: null,
        featured: null,
        search: null,
      );

      expect(cleared.genre, isNull);
      expect(cleared.language, isNull);
      expect(cleared.difficulty, isNull);
      expect(cleared.featured, isNull);
      expect(cleared.search, isNull);
    });

    test('preserves fields when omitted', () {
      const initial = SongFilter(genre: 'Pop', search: 'hello');
      final next = initial.copyWith(offset: 10);

      expect(next.genre, 'Pop');
      expect(next.search, 'hello');
      expect(next.offset, 10);
    });
  });

  group('DartYinPitchDetector', () {
    test('accurately detects a 440 Hz (A4) sine wave', () {
      const sampleRate = 16000;
      const bufferSize = 1024;
      final detector = DartYinPitchDetector(
        sampleRate: sampleRate,
        bufferSize: bufferSize,
      );

      final samples = Float64List(bufferSize);
      for (var i = 0; i < bufferSize; i++) {
        samples[i] = 0.5 * sin(2 * pi * 440.0 * i / sampleRate);
      }

      final frame = detector.process(samples, 1.5);
      expect(frame, isNotNull);
      expect(frame!.timestamp, 1.5);
      expect(frame.frequencyHz, closeTo(440.0, 3.0));
      expect(frame.confidence, greaterThan(0.8));
    });

    test('returns 0 Hz on silence without NaN', () {
      final detector = DartYinPitchDetector(
        sampleRate: 16000,
        bufferSize: 1024,
      );
      final silence = Float64List(1024);
      final frame = detector.process(silence, 0.5);

      expect(frame, isNotNull);
      expect(frame!.frequencyHz, 0);
      expect(frame.confidence, 0);
      expect(frame.rms, 0);
    });
  });

  group('ScoreEngine', () {
    test(
      'scores accurately when pitch frames and reference notes use seconds',
      () {
        final refNotes = [
          const MidiNote(
            midiNote: 69,
            startTime: 0.0,
            endTime: 1.0,
          ), // A4 = 440Hz
          const MidiNote(midiNote: 69, startTime: 1.0, endTime: 2.0),
        ];
        final pitchFrames = List<PitchFrame>.generate(
          20,
          (i) => PitchFrame(
            timestamp: i * 0.1,
            frequencyHz: 440.0,
            confidence: 0.95,
            rms: 0.2,
          ),
        );
        final timingFrames = const [
          TimingFrame(timestamp: 0.0, confidence: 0.9),
          TimingFrame(timestamp: 1.0, confidence: 0.9),
        ];

        final result = ScoreEngine.calculateScore(
          pitchFrames: pitchFrames,
          timingFrames: timingFrames,
          referenceNotes: refNotes,
          songDuration: 2.0,
        );

        expect(result.pitchAccuracy, greaterThan(95));
        expect(result.timingAccuracy, greaterThan(95));
        expect(result.totalScore, greaterThanOrEqualTo(90));
      },
    );
  });

  group('YouTube zero-cost helpers', () {
    test('extracts video ID from URLs and bare IDs', () {
      expect(
        extractYoutubeVideoId('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
      expect(
        extractYoutubeVideoId('https://youtu.be/dQw4w9WgXcQ?t=42'),
        'dQw4w9WgXcQ',
      );
      expect(extractYoutubeVideoId('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
      expect(extractYoutubeVideoId('not a video id'), isNull);
    });

    test('decodes HTML entities in YouTube titles', () {
      expect(
        decodeHtmlEntities(
          'Eraserheads &amp; Friends &#39;Live&#39; &quot;OPM&quot;',
        ),
        'Eraserheads & Friends \'Live\' "OPM"',
      );
    });
  });

  group('MidiParser', () {
    test('parses a standard SMF Type 0 MIDI file with tempo and note events', () {
      // Minimal valid SMF Type 0: 480 ticks/quarter, 120 BPM (500000 us/quarter),
      // Note On A4 (69, vel 100) at tick 0, Note Off A4 at tick 480 (0.5s).
      final bytes = Uint8List.fromList([
        // MThd header (length 6, format 0, 1 track, 480 tpq = 0x01E0)
        0x4D, 0x54, 0x68, 0x64,
        0x00, 0x00, 0x00, 0x06,
        0x00, 0x00, 0x00, 0x01, 0x01, 0xE0,
        // MTrk header (track length = 19 bytes)
        0x4D, 0x54, 0x72, 0x6B,
        0x00, 0x00, 0x00, 0x13,
        // Delta 0: Tempo meta event 500000 us (0x07A120) -> 7 bytes
        0x00, 0xFF, 0x51, 0x03, 0x07, 0xA1, 0x20,
        // Delta 0: Note On ch0, note 69 (0x45), vel 100 (0x64) -> 4 bytes
        0x00, 0x90, 0x45, 0x64,
        // Delta 480 (VLQ: 0x83 0x60): Note Off ch0, note 69, vel 0 -> 5 bytes
        0x83, 0x60, 0x80, 0x45, 0x00,
        // Delta 0: End of Track -> 3 bytes
        0x00, 0xFF, 0x2F, 0x00,
      ]);

      final notes = MidiParser.parse(bytes);
      expect(notes.length, 1);
      expect(notes.first.midiNote, 69);
      expect(notes.first.startTime, closeTo(0.0, 0.001));
      expect(notes.first.endTime, closeTo(0.5, 0.001));
      expect(notes.first.velocity, 100);
    });
  });

  group('LrcParser', () {
    test('parses timestamped LRC lines into LyricLine intervals', () {
      const lrc = '''
[00:00.00]First line
[00:05.50]Second line
[00:12.00]Final line
''';
      final lines = LrcParser.parse(lrc);
      expect(lines.length, 3);
      expect(lines[0].text, 'First line');
      expect(lines[0].startTime, closeTo(0.0, 0.01));
      expect(lines[0].endTime, closeTo(5.5, 0.01));
      expect(lines[1].startTime, closeTo(5.5, 0.01));
      expect(lines[1].endTime, closeTo(12.0, 0.01));
      expect(lines[2].text, 'Final line');
      expect(lines[2].endTime, greaterThan(12.0));
    });
  });

  group('Supabase snake_case JSON deserialization (A1)', () {
    test(
      'Song.fromJson parses Postgres snake_case row with hex cover_color',
      () {
        final song = Song.fromJson({
          'id': 'song-001',
          'title': 'Bituin',
          'artist': 'Clara Sol',
          'genre': 'OPM',
          'language': 'Filipino',
          'duration_seconds': 218,
          'cover_color': 'FF573F9E',
          'cover_url': null,
          'is_featured': true,
          'bpm': 92,
          'difficulty': 'normal',
          'midi_ref_path': 'tracks/bituin.mid',
        });
        expect(song.durationSeconds, 218);
        expect(song.coverColor, 0xFF573F9E);
        expect(song.isFeatured, isTrue);
        expect(song.midiRefPath, 'tracks/bituin.mid');
      },
    );

    test(
      'Rank.fromJson handles Postgres snake_case row with null peak fields',
      () {
        final rank = Rank.fromJson({
          'user_id': 'u-1',
          'tier': 'Croak',
          'division': 3,
          'mmr': 1000,
          'peak_mmr': null,
          'peak_tier': null,
          'season_id': 's-1',
          'placement_remaining': 5,
          'wins': 0,
          'losses': 0,
          'streak': 0,
          'last_match_at': null,
          'updated_at': '2026-12-04T00:00:00Z',
        });
        expect(rank.userId, 'u-1');
        expect(rank.peakMmr, 1000);
        expect(rank.peakTier, const RankTier.croak());
      },
    );

    test(
      'Room.fromJson and UserProfile.fromJson parse snake_case Postgres rows',
      () {
        final room = Room.fromJson({
          'id': 'r-1',
          'code': 'ABC123',
          'type': 'casual',
          'host_id': 'u-1',
          'song_id': 'song-001',
          'max_players': 2,
          'state': 'waiting',
          'settings': {'bestOf': 3},
          'created_at': '2026-12-04T00:00:00Z',
        });
        expect(room.hostId, 'u-1');
        expect(room.songId, 'song-001');

        final profile = UserProfile.fromJson({
          'id': 'u-1',
          'username': 'singer1',
          'display_name': 'Singer One',
          'avatar_url': null,
          'region': 'PH',
          'bio': 'OPM fan',
          'created_at': '2026-12-04T00:00:00Z',
          'updated_at': '2026-12-04T00:00:00Z',
        });
        expect(profile.displayName, 'Singer One');
      },
    );
  });
}
