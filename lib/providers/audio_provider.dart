import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import '../models/audio_models.dart';
import '../services/dart_yin_pitch_detector.dart';

// Platform channel names (Android & iOS native YIN)
const String _methodChannelName = 'minioke.app/audio_record';
const String _eventChannelName = 'minioke.app/audio_stream';

// Method names
const String _startRecording = 'startRecording';
const String _stopRecording = 'stopRecording';
const String _getMinBufferSize = 'getMinBufferSize';
const String _hasPermission = 'hasRecordPermission';

// Maximum frames to store (3+ minutes at ~25-50fps)
const int _maxRecordedFrames = 10000;

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final engine = AudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

/// True on Android and iOS where the native Kotlin/Swift YIN service is registered.
bool get kSupportsNativeAudio =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

final pitchStreamProvider = StreamProvider<PitchFrame>((ref) {
  final engine = ref.read(audioEngineProvider);
  return engine.pitchStream;
});

class _IsRecordingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setRecording(bool value) => state = value;
}

final isRecordingProvider = NotifierProvider<_IsRecordingNotifier, bool>(
  _IsRecordingNotifier.new,
);

class _MicPermissionNotifier extends Notifier<MicPermission> {
  @override
  MicPermission build() => MicPermission.undetermined;

  void setPermission(MicPermission value) => state = value;
}

final micPermissionProvider =
    NotifierProvider<_MicPermissionNotifier, MicPermission>(
      _MicPermissionNotifier.new,
    );

enum MicPermission { undetermined, granted, denied, permanentlyDenied }

/// Unified AudioEngine:
/// - Uses native Kotlin/Swift YIN pitch detection on Android & iOS.
/// - Uses pure-Dart YIN pitch detection on Web & Desktop via `record` PCM stream.
/// - All emitted [PitchFrame.timestamp] values are normalized to **seconds**
///   relative to recording start so they align with [ReferenceNoteGenerator] and [ScoreEngine].
class AudioEngine {
  final StreamController<PitchFrame> _pitchController =
      StreamController<PitchFrame>.broadcast();
  bool _isInitialized = false;
  bool _isRecording = false;
  final List<PitchFrame> _recordedFrames = [];

  // Native channels (Android / iOS)
  final MethodChannel? _methodChannel = kSupportsNativeAudio
      ? const MethodChannel(_methodChannelName)
      : null;
  final EventChannel? _eventChannel = kSupportsNativeAudio
      ? const EventChannel(_eventChannelName)
      : null;
  StreamSubscription<dynamic>? _eventSubscription;

  // Cross-platform Dart YIN stream (Web / Desktop)
  AudioRecorder? _dartRecorder;
  StreamSubscription<Uint8List>? _pcmSubscription;
  final DartYinPitchDetector _dartYin = DartYinPitchDetector(
    sampleRate: 16000,
    bufferSize: 1024,
  );
  final List<double> _pcmSampleBuffer = [];

  double? _recordingStartTimeMs;

  Stream<PitchFrame> get pitchStream => _pitchController.stream;
  bool get isRecording => _isRecording;
  List<PitchFrame> get recordedFrames => List.unmodifiable(_recordedFrames);

  /// All platforms (Android, iOS, Web, Desktop) now support real-time pitch detection.
  bool get supportsRecording => true;

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (kSupportsNativeAudio) {
      _eventSubscription = _eventChannel!.receiveBroadcastStream().listen(
        _onPitchEvent,
        onError: _onPitchError,
        onDone: _onPitchDone,
      );
    }

    _isInitialized = true;
  }

  Future<void> startRecording() async {
    if (_isRecording) return;

    if (kSupportsNativeAudio) {
      await _startNativeRecording();
    } else {
      await _startDartPcmRecording();
    }
  }

  Future<void> _startNativeRecording() async {
    final permissionRecorder = AudioRecorder();
    try {
      if (!await permissionRecorder.hasPermission()) {
        throw StateError('Microphone permission is required to sing.');
      }
    } finally {
      await permissionRecorder.dispose();
    }

    try {
      _recordingStartTimeMs = DateTime.now().millisecondsSinceEpoch.toDouble();
      final result = await _methodChannel!.invokeMethod<bool>(_startRecording);
      if (result == true) {
        _isRecording = true;
        _recordedFrames.clear();
      } else {
        _recordingStartTimeMs = null;
        throw Exception('Failed to start recording');
      }
    } on PlatformException catch (e) {
      _recordingStartTimeMs = null;
      throw Exception('Recording error: ${e.message}');
    }
  }

  Future<void> _startDartPcmRecording() async {
    final recorder = AudioRecorder();
    if (!await recorder.hasPermission()) {
      await recorder.dispose();
      throw StateError('Microphone permission is required to sing.');
    }

    _dartRecorder = recorder;
    _pcmSampleBuffer.clear();
    _recordedFrames.clear();
    _recordingStartTimeMs = DateTime.now().millisecondsSinceEpoch.toDouble();

    final stream = await recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
      ),
    );

    _isRecording = true;
    _pcmSubscription = stream.listen(
      (Uint8List chunk) {
        if (!_isRecording) return;
        final floats = DartYinPitchDetector.pcm16BytesToFloats(chunk);
        _pcmSampleBuffer.addAll(floats);

        while (_pcmSampleBuffer.length >= _dartYin.bufferSize) {
          final window = Float64List.fromList(
            _pcmSampleBuffer.sublist(0, _dartYin.bufferSize),
          );
          // 50% hop overlap for responsive ~31fps pitch updates at 16kHz
          _pcmSampleBuffer.removeRange(0, _dartYin.bufferSize ~/ 2);

          final elapsedSeconds =
              ((DateTime.now().millisecondsSinceEpoch.toDouble() -
                          (_recordingStartTimeMs ?? 0)) /
                      1000.0)
                  .clamp(0.0, double.infinity);

          final frame = _dartYin.process(window, elapsedSeconds);
          if (frame != null) {
            _addFrame(frame);
            if (!_pitchController.isClosed) {
              _pitchController.add(frame);
            }
          }
        }
      },
      onError: (Object error) {
        if (_isRecording && !_pitchController.isClosed) {
          _pitchController.addError(error);
        }
      },
    );
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    if (kSupportsNativeAudio) {
      try {
        await _methodChannel!.invokeMethod<bool>(_stopRecording);
      } on PlatformException catch (e) {
        throw Exception('Stop recording error: ${e.message}');
      } finally {
        _isRecording = false;
        _recordingStartTimeMs = null;
      }
    } else {
      _isRecording = false;
      _recordingStartTimeMs = null;
      await _pcmSubscription?.cancel();
      _pcmSubscription = null;
      try {
        await _dartRecorder?.stop();
      } catch (_) {
        // Ignore stop errors if stream already ended
      }
      await _dartRecorder?.dispose();
      _dartRecorder = null;
      _pcmSampleBuffer.clear();
    }
  }

  Future<bool> checkPermission() async {
    if (!kSupportsNativeAudio) {
      final recorder = AudioRecorder();
      try {
        return await recorder.hasPermission();
      } finally {
        await recorder.dispose();
      }
    }

    try {
      final result = await _methodChannel!.invokeMethod<bool>(_hasPermission);
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<MicPermission> checkAndRequestPermission() async {
    final recorder = AudioRecorder();
    try {
      final hasPermission = await recorder.hasPermission();
      if (hasPermission) return MicPermission.granted;
      return kIsWeb ? MicPermission.undetermined : MicPermission.denied;
    } finally {
      await recorder.dispose();
    }
  }

  Future<int> getMinBufferSize() async {
    if (!kSupportsNativeAudio) return 2048;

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
      final rawTimestampMs = (map['timestamp'] as num).toDouble();
      final elapsedSeconds =
          ((rawTimestampMs - (_recordingStartTimeMs ?? rawTimestampMs)) /
                  1000.0)
              .clamp(0.0, double.infinity);

      final frame = PitchFrame(
        timestamp: elapsedSeconds,
        frequencyHz: (map['frequency'] as num).toDouble(),
        confidence: (map['confidence'] as num).toDouble(),
        rms: (map['rms'] as num).toDouble(),
      );

      _addFrame(frame);
      if (!_pitchController.isClosed) {
        _pitchController.add(frame);
      }
    } catch (error, stackTrace) {
      if (!_pitchController.isClosed) {
        _pitchController.addError(
          FormatException('Invalid native pitch event: $error'),
          stackTrace,
        );
      }
    }
  }

  void _addFrame(PitchFrame frame) {
    _recordedFrames.add(frame);
    if (_recordedFrames.length > _maxRecordedFrames) {
      _recordedFrames.removeRange(
        0,
        _recordedFrames.length - _maxRecordedFrames,
      );
    }
  }

  void _onPitchError(Object error) {
    if (_isRecording && !_pitchController.isClosed) {
      _pitchController.addError(error);
    }
  }

  void _onPitchDone() {}

  void addPitchFrame(PitchFrame frame) {
    if (_isRecording) {
      _addFrame(frame);
      if (!_pitchController.isClosed) {
        _pitchController.add(frame);
      }
    }
  }

  List<PitchFrame> getRecordedPitchFrames() {
    return List.unmodifiable(_recordedFrames);
  }

  void dispose() {
    _eventSubscription?.cancel();
    _pcmSubscription?.cancel();
    _dartRecorder?.dispose();
    _pitchController.close();
    _isInitialized = false;
    _recordedFrames.clear();
    _pcmSampleBuffer.clear();
    _isRecording = false;
  }
}
