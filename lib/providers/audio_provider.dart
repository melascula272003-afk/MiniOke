import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:record/record.dart';

// Platform channel names (mobile only)
const String _methodChannelName = 'minioke.app/audio_record';
const String _eventChannelName = 'minioke.app/audio_stream';

// Method names
const String _startRecording = 'startRecording';
const String _stopRecording = 'stopRecording';
const String _getMinBufferSize = 'getMinBufferSize';
const String _hasPermission = 'hasRecordPermission';

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final engine = AudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

/// Whether the current platform supports native audio recording with pitch detection
bool get kSupportsNativeAudio => !kIsWeb;

final pitchStreamProvider = StreamProvider<PitchFrame>((ref) {
  final engine = ref.read(audioEngineProvider);
  return engine.pitchStream;
});

class _IsRecordingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
}

final isRecordingProvider = NotifierProvider<_IsRecordingNotifier, bool>(
  _IsRecordingNotifier.new,
);

class _MicPermissionNotifier extends Notifier<MicPermission> {
  @override
  MicPermission build() => MicPermission.undetermined;
}

final micPermissionProvider =
    NotifierProvider<_MicPermissionNotifier, MicPermission>(
      _MicPermissionNotifier.new,
    );

enum MicPermission { undetermined, granted, denied, permanentlyDenied }

class AudioEngine {
  final StreamController<PitchFrame> _pitchController =
      StreamController<PitchFrame>.broadcast();
  bool _isInitialized = false;
  bool _isRecording = false;
  final List<PitchFrame> _recordedFrames = [];

  // Platform channels (mobile only)
  final MethodChannel? _methodChannel = kIsWeb
      ? null
      : const MethodChannel(_methodChannelName);
  final EventChannel? _eventChannel = kIsWeb
      ? null
      : const EventChannel(_eventChannelName);
  StreamSubscription<dynamic>? _eventSubscription;
  double? _recordingStartTime;

  Stream<PitchFrame> get pitchStream => _pitchController.stream;
  bool get isRecording => _isRecording;
  List<PitchFrame> get recordedFrames => List.unmodifiable(_recordedFrames);

  /// Whether this platform supports native audio recording with pitch detection
  bool get supportsRecording => kSupportsNativeAudio;

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (!kSupportsNativeAudio) {
      // On web, we don't have native pitch detection
      _isInitialized = true;
      return;
    }

    // Subscribe to pitch events from native
    _eventSubscription = _eventChannel!.receiveBroadcastStream().listen(
      _onPitchEvent,
      onError: _onPitchError,
      onDone: _onPitchDone,
    );

    _isInitialized = true;
  }

  Future<void> startRecording() async {
    if (!supportsRecording) {
      throw UnsupportedError(
        'Real-time pitch detection and scoring is only available in the MiniOke mobile app. '
        'Please download the app from the Play Store or App Store to sing and get scored!',
      );
    }

    if (_isRecording) return;

    final permissionRecorder = AudioRecorder();
    try {
      if (!await permissionRecorder.hasPermission()) {
        throw StateError('Microphone permission is required to sing.');
      }
    } finally {
      await permissionRecorder.dispose();
    }

    try {
      _recordingStartTime = DateTime.now().millisecondsSinceEpoch.toDouble();
      final result = await _methodChannel!.invokeMethod<bool>(_startRecording);
      if (result == true) {
        _isRecording = true;
        _recordedFrames.clear();
      } else {
        _recordingStartTime = null;
        throw Exception('Failed to start recording');
      }
    } on PlatformException catch (e) {
      _recordingStartTime = null;
      throw Exception('Recording error: ${e.message}');
    }
  }

  Future<void> stopRecording() async {
    if (!supportsRecording || !_isRecording) return;

    try {
      await _methodChannel!.invokeMethod<bool>(_stopRecording);
      _isRecording = false;
      _recordingStartTime = null;
    } on PlatformException catch (e) {
      throw Exception('Stop recording error: ${e.message}');
    }
  }

  Future<bool> checkPermission() async {
    if (!supportsRecording) return false;

    try {
      final result = await _methodChannel!.invokeMethod<bool>(_hasPermission);
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<int> getMinBufferSize() async {
    if (!supportsRecording) return 4096;

    try {
      final result = await _methodChannel!.invokeMethod<int>(_getMinBufferSize);
      return result ?? 4096;
    } on PlatformException {
      return 4096;
    }
  }

  void _onPitchEvent(dynamic event) {
    if (!_isRecording) return;

    try {
      if (event is! Map) {
        throw const FormatException('Expected a pitch event map.');
      }
      final map = Map<String, dynamic>.from(event);
      final frame = PitchFrame(
        timestamp:
            (map['timestamp'] as num).toDouble() - (_recordingStartTime ?? 0),
        frequencyHz: (map['frequency'] as num).toDouble(),
        confidence: (map['confidence'] as num).toDouble(),
        rms: (map['rms'] as num).toDouble(),
      );

      _recordedFrames.add(frame);
      _pitchController.add(frame);
    } catch (error, stackTrace) {
      _pitchController.addError(
        FormatException('Invalid native pitch event: $error'),
        stackTrace,
      );
    }
  }

  void _onPitchError(Object error) {
    // Handle native errors
    if (_isRecording) {
      _pitchController.addError(error);
    }
  }

  void _onPitchDone() {
    // Stream closed
  }

  void addPitchFrame(PitchFrame frame) {
    if (_isRecording) {
      _recordedFrames.add(frame);
      _pitchController.add(frame);
    }
  }

  List<PitchFrame> getRecordedPitchFrames() {
    return List.unmodifiable(_recordedFrames);
  }

  void dispose() {
    _eventSubscription?.cancel();
    _pitchController.close();
    _isInitialized = false;
    _recordedFrames.clear();
    _isRecording = false;
  }
}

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
}

const double ln2 = 0.6931471805599453;
