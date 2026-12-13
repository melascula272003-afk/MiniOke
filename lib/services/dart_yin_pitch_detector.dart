import 'dart:math';
import 'dart:typed_data';
import '../models/audio_models.dart';

/// Pure-Dart YIN pitch detector for Web & Desktop (0-cost cross-platform fallback).
/// Operates on signed 16-bit little-endian PCM samples.
class DartYinPitchDetector {
  final int sampleRate;
  final int bufferSize;
  final double threshold;

  final Float64List _yinBuffer;

  DartYinPitchDetector({
    this.sampleRate = 16000,
    this.bufferSize = 1024,
    this.threshold = 0.15,
  }) : _yinBuffer = Float64List(bufferSize ~/ 2);

  /// Processes a Float64List of normalized audio samples (-1.0 to 1.0)
  /// and returns a PitchFrame with [timestampSeconds].
  PitchFrame? process(Float64List audioBuffer, double timestampSeconds) {
    if (audioBuffer.length < bufferSize) return null;

    // Calculate RMS energy
    var sumSq = 0.0;
    for (var i = 0; i < bufferSize; i++) {
      final s = audioBuffer[i];
      sumSq += s * s;
    }
    final rms = sqrt(sumSq / bufferSize);

    // Silence gate
    if (rms < 0.01) {
      return PitchFrame(
        timestamp: timestampSeconds,
        frequencyHz: 0,
        confidence: 0,
        rms: rms,
      );
    }

    final tauMax = bufferSize ~/ 2;
    const tauMin = 2;

    // Step 1: Difference function
    for (var tau = 0; tau < tauMax; tau++) {
      var diff = 0.0;
      for (var i = 0; i < tauMax; i++) {
        final delta = audioBuffer[i] - audioBuffer[i + tau];
        diff += delta * delta;
      }
      _yinBuffer[tau] = diff;
    }

    // Step 2: Cumulative mean normalized difference
    _yinBuffer[0] = 1.0;
    var runningSum = 0.0;
    for (var tau = 1; tau < tauMax; tau++) {
      runningSum += _yinBuffer[tau];
      _yinBuffer[tau] = runningSum > 0.0
          ? _yinBuffer[tau] * tau / runningSum
          : 1.0;
    }

    // Step 3: Absolute threshold
    var tau = tauMin;
    while (tau < tauMax) {
      if (_yinBuffer[tau] < threshold) {
        while (tau + 1 < tauMax && _yinBuffer[tau + 1] < _yinBuffer[tau]) {
          tau++;
        }
        break;
      }
      tau++;
    }

    if (tau >= tauMax || tau <= tauMin) {
      return PitchFrame(
        timestamp: timestampSeconds,
        frequencyHz: 0,
        confidence: 0,
        rms: rms,
      );
    }

    // Step 4: Parabolic interpolation
    final betterTau = _parabolicInterpolation(tau);

    // Step 5: Frequency and confidence
    final frequency = sampleRate / betterTau;
    final confidence = (1.0 - _yinBuffer[tau]).clamp(0.0, 1.0);

    // Singing voice range: 80 Hz - 1000 Hz
    if (frequency < 80.0 || frequency > 1000.0 || confidence < 0.3) {
      return PitchFrame(
        timestamp: timestampSeconds,
        frequencyHz: 0,
        confidence: 0,
        rms: rms,
      );
    }

    return PitchFrame(
      timestamp: timestampSeconds,
      frequencyHz: frequency,
      confidence: confidence,
      rms: rms,
    );
  }

  double _parabolicInterpolation(int tau) {
    if (tau <= 0 || tau >= _yinBuffer.length - 1) return tau.toDouble();
    final y0 = _yinBuffer[tau - 1];
    final y1 = _yinBuffer[tau];
    final y2 = _yinBuffer[tau + 1];
    final denom = 2.0 * (y0 - 2.0 * y1 + y2);
    if (denom == 0.0) return tau.toDouble();
    return tau + (y0 - y2) / denom;
  }

  /// Helper to convert PCM-16 little-endian bytes to normalized Float64 samples.
  static Float64List pcm16BytesToFloats(Uint8List bytes) {
    final sampleCount = bytes.length ~/ 2;
    final data = ByteData.sublistView(bytes);
    final floats = Float64List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      floats[i] = data.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return floats;
  }
}
