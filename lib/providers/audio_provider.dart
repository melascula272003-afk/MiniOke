import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';

// Platform channel names
const String _methodChannelName = 'minioke.app/audio_record';
const String _eventChannelName = 'minioke.app/audio_stream';

// Method names
const String _startRecording = 'startRecording';
const String _stopRecording = 'stopRecording';
const String _getMinBufferSize = 'getMinBufferSize';
const String _hasPermission = 'hasRecordPermission';

final audioEngineProvider = Provider<AudioEngine>((ref) {
  return AudioEngine();
});

final pitchStreamProvider = StreamProvider<PitchFrame>((ref) {
  final engine = ref.read(audioEngineProvider);
  return engine.pitchStream;
});

class _IsRecordingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
}

final isRecordingProvider = NotifierProvider<_IsRecordingNotifier, bool>(_IsRecordingNotifier.new);

class _MicPermissionNotifier extends Notifier<MicPermission> {
  @override
  MicPermission build() => MicPermission.undetermined;
}

final micPermissionProvider = NotifierProvider<_MicPermissionNotifier, MicPermission>(_MicPermissionNotifier.new);

enum MicPermission { undetermined, granted, denied, permanentlyDenied }

class AudioEngine {
  final StreamController<PitchFrame> _pitchController = StreamController<PitchFrame>.broadcast();
  bool _isInitialized = false;
  bool _isRecording = false;
  final List<PitchFrame> _recordedFrames = [];

  // Platform channels
  final MethodChannel _methodChannel = const MethodChannel(_methodChannelName);
  final EventChannel _eventChannel = const EventChannel(_eventChannelName);
  StreamSubscription<dynamic>? _eventSubscription;

  Stream<PitchFrame> get pitchStream => _pitchController.stream;
  bool get isRecording => _isRecording;
  List<PitchFrame> get recordedFrames => List.unmodifiable(_recordedFrames);

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Subscribe to pitch events from native
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      _onPitchEvent,
      onError: _onPitchError,
      onDone: _onPitchDone,
    );

    _isInitialized = true;
  }

  Future<void> startRecording() async {
    if (_isRecording) return;

    try {
      final result = await _methodChannel.invokeMethod<bool>(_startRecording);
      if (result == true) {
        _isRecording = true;
        _recordedFrames.clear();
      } else {
        throw Exception('Failed to start recording');
      }
    } on PlatformException catch (e) {
      throw Exception('Recording error: ${e.message}');
    }
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    try {
      await _methodChannel.invokeMethod<bool>(_stopRecording);
      _isRecording = false;
    } on PlatformException catch (e) {
      throw Exception('Stop recording error: ${e.message}');
    }
  }

  Future<bool> checkPermission() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(_hasPermission);
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<int> getMinBufferSize() async {
    try {
      final result = await _methodChannel.invokeMethod<int>(_getMinBufferSize);
      return result ?? 4096;
    } on PlatformException {
      return 4096;
    }
  }

  void _onPitchEvent(dynamic event) {
    if (!_isRecording) return;

    try {
      final map = Map<String, dynamic>.from(event);
      final frame = PitchFrame(
        timestamp: (map['timestamp'] as num).toDouble(),
        frequencyHz: (map['frequency'] as num).toDouble(),
        confidence: (map['confidence'] as num).toDouble(),
        rms: (map['rms'] as num).toDouble(),
      );

      _recordedFrames.add(frame);
      _pitchController.add(frame);
    } catch (e) {
      // Ignore parsing errors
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