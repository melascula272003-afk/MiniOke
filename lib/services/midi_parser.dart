import 'dart:typed_data';
import '../models/audio_models.dart';

/// Lightweight, 0-cost pure-Dart Standard MIDI File (SMF Type 0 & Type 1) parser.
/// Extracts vocal melody [MidiNote] events with accurate tempo-mapped timestamps in seconds.
class MidiParser {
  MidiParser._();

  /// Parses raw `.mid` bytes into a chronologically sorted list of [MidiNote]s.
  static List<MidiNote> parse(Uint8List bytes) {
    if (bytes.length < 14) {
      throw const FormatException('MIDI file too short.');
    }

    final data = ByteData.sublistView(bytes);
    // Validate header chunk 'MThd'
    if (bytes[0] != 0x4D ||
        bytes[1] != 0x54 ||
        bytes[2] != 0x68 ||
        bytes[3] != 0x64) {
      throw const FormatException('Invalid MIDI header (expected MThd).');
    }

    final headerLength = data.getUint32(4, Endian.big);
    final numTracks = data.getUint16(10, Endian.big);
    final division = data.getUint16(12, Endian.big);
    if ((division & 0x8000) != 0) {
      throw const FormatException('SMPTE timecode division is not supported.');
    }
    final ticksPerQuarter = division > 0 ? division : 480;

    // Collect tempo changes (tick -> microsecondsPerQuarter) and raw note events
    final tempoEvents = <_TempoEvent>[const _TempoEvent(0, 500000)]; // 120 BPM
    final rawNotes = <_RawNote>[];

    var offset = 8 + headerLength;
    for (
      var trackIndex = 0;
      trackIndex < numTracks && offset + 8 <= bytes.length;
      trackIndex++
    ) {
      // Validate track header 'MTrk'
      if (bytes[offset] != 0x4D ||
          bytes[offset + 1] != 0x54 ||
          bytes[offset + 2] != 0x72 ||
          bytes[offset + 3] != 0x6B) {
        break;
      }
      final trackLength = data.getUint32(offset + 4, Endian.big);
      offset += 8;
      final trackEnd = (offset + trackLength).clamp(0, bytes.length);

      var tick = 0;
      var runningStatus = 0;
      // Active notes: (channel << 8 | note) -> (startTick, velocity)
      final activeNotes = <int, _ActiveNote>{};

      while (offset < trackEnd) {
        final vlq = _readVlq(bytes, offset, trackEnd);
        tick += vlq.value;
        offset = vlq.nextOffset;
        if (offset >= trackEnd) break;

        var status = bytes[offset];
        if ((status & 0x80) != 0) {
          offset++;
          if (status < 0xF0) {
            runningStatus = status;
          }
        } else {
          status = runningStatus;
        }

        if (status == 0xFF) {
          // Meta event
          if (offset >= trackEnd) break;
          final metaType = bytes[offset++];
          final lenVlq = _readVlq(bytes, offset, trackEnd);
          offset = lenVlq.nextOffset;
          if (metaType == 0x51 && lenVlq.value == 3 && offset + 3 <= trackEnd) {
            final usPerQuarter =
                (bytes[offset] << 16) |
                (bytes[offset + 1] << 8) |
                bytes[offset + 2];
            if (usPerQuarter > 0) {
              tempoEvents.add(_TempoEvent(tick, usPerQuarter));
            }
          }
          offset += lenVlq.value;
        } else if (status == 0xF0 || status == 0xF7) {
          // SysEx event
          final lenVlq = _readVlq(bytes, offset, trackEnd);
          offset = lenVlq.nextOffset + lenVlq.value;
        } else {
          final eventType = status & 0xF0;
          final channel = status & 0x0F;
          if (eventType == 0x80 || eventType == 0x90) {
            if (offset + 2 > trackEnd) break;
            final noteNum = bytes[offset++];
            final velocity = bytes[offset++];
            final key = (channel << 8) | noteNum;

            if (eventType == 0x90 && velocity > 0) {
              // Note On
              activeNotes[key] = _ActiveNote(tick, velocity);
            } else {
              // Note Off
              final started = activeNotes.remove(key);
              if (started != null && tick > started.startTick) {
                rawNotes.add(
                  _RawNote(
                    midiNote: noteNum,
                    startTick: started.startTick,
                    endTick: tick,
                    velocity: started.velocity,
                  ),
                );
              }
            }
          } else if (eventType == 0xA0 ||
              eventType == 0xB0 ||
              eventType == 0xE0) {
            offset += 2;
          } else if (eventType == 0xC0 || eventType == 0xD0) {
            offset += 1;
          } else {
            break;
          }
        }
      }
      offset = trackEnd;
    }

    // Sort tempo map and convert ticks to seconds
    tempoEvents.sort((a, b) => a.tick.compareTo(b.tick));
    double tickToSeconds(int targetTick) {
      var seconds = 0.0;
      var lastTick = 0;
      var currentUsPerQuarter = 500000;
      for (final tempo in tempoEvents) {
        if (tempo.tick >= targetTick) break;
        seconds +=
            ((tempo.tick - lastTick) / ticksPerQuarter) *
            (currentUsPerQuarter / 1000000.0);
        lastTick = tempo.tick;
        currentUsPerQuarter = tempo.usPerQuarter;
      }
      seconds +=
          ((targetTick - lastTick) / ticksPerQuarter) *
          (currentUsPerQuarter / 1000000.0);
      return seconds;
    }

    final notes =
        rawNotes
            .map(
              (n) => MidiNote(
                midiNote: n.midiNote,
                startTime: tickToSeconds(n.startTick),
                endTime: tickToSeconds(n.endTick),
                velocity: n.velocity,
              ),
            )
            .toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return notes;
  }

  static _VlqResult _readVlq(Uint8List bytes, int offset, int limit) {
    var value = 0;
    var pos = offset;
    for (var i = 0; i < 4 && pos < limit; i++) {
      final byte = bytes[pos++];
      value = (value << 7) | (byte & 0x7F);
      if ((byte & 0x80) == 0) break;
    }
    return _VlqResult(value, pos);
  }
}

class _VlqResult {
  final int value;
  final int nextOffset;
  const _VlqResult(this.value, this.nextOffset);
}

class _TempoEvent {
  final int tick;
  final int usPerQuarter;
  const _TempoEvent(this.tick, this.usPerQuarter);
}

class _ActiveNote {
  final int startTick;
  final int velocity;
  const _ActiveNote(this.startTick, this.velocity);
}

class _RawNote {
  final int midiNote;
  final int startTick;
  final int endTick;
  final int velocity;
  const _RawNote({
    required this.midiNote,
    required this.startTick,
    required this.endTick,
    required this.velocity,
  });
}
