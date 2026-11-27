import Foundation
import Accelerate

/// YIN Pitch Detection Algorithm for iOS
/// Ported from Aubio/TarsosDSP for high-accuracy singing pitch detection
class YinPitchDetector {

    let sampleRate: Int
    let bufferSize: Int
    let threshold: Float

    private var yinBuffer: [Float]
    private var probability: [Float]

    struct PitchResult {
        let frequency: Float
        let confidence: Float
        let rms: Float
        let timestamp: TimeInterval
    }

    init(sampleRate: Int = 44100, bufferSize: Int = 2048, threshold: Float = 0.15) {
        self.sampleRate = sampleRate
        self.bufferSize = bufferSize
        self.threshold = threshold
        self.yinBuffer = [Float](repeating: 0, count: bufferSize / 2)
        self.probability = [Float](repeating: 0, count: bufferSize / 2)
    }

    /// Process audio buffer and return pitch detection result
    func process(audioBuffer: [Float]) -> PitchResult? {
        guard audioBuffer.count >= bufferSize else { return nil }

        // Calculate RMS
        var sumSq: Float = 0
        vDSP_measqv(audioBuffer, 1, &sumSq, vDSP_Length(bufferSize))
        let rms = sqrt(sumSq / Float(bufferSize))

        // Skip if too quiet
        guard rms > 0.01 else {
            return PitchResult(frequency: 0, confidence: 0, rms: rms, timestamp: Date().timeIntervalSince1970)
        }

        // YIN algorithm - difference function
        let tauMax = bufferSize / 2
        let tauMin = 2

        // Step 1: Difference function
        for tau in 0..<tauMax {
            var diff: Float = 0
            for i in 0..<tauMax {
                let delta = audioBuffer[i] - audioBuffer[i + tau]
                diff += delta * delta
            }
            yinBuffer[tau] = diff
        }

        // Step 2: Cumulative mean normalized difference
        yinBuffer[0] = 1.0
        var runningSum: Float = 0
        for tau in 1..<tauMax {
            runningSum += yinBuffer[tau]
            yinBuffer[tau] *= Float(tau) / runningSum
        }

        // Step 3: Absolute threshold
        var tau = tauMin
        while tau < tauMax {
            if yinBuffer[tau] < threshold {
                while tau + 1 < tauMax && yinBuffer[tau + 1] < yinBuffer[tau] {
                    tau += 1
                }
                break
            }
            tau += 1
        }

        if tau >= tauMax || tau <= tauMin {
            return PitchResult(frequency: 0, confidence: 0, rms: rms, timestamp: Date().timeIntervalSince1970)
        }

        // Step 4: Parabolic interpolation for better precision
        let betterTau = parabolicInterpolation(tau: tau)

        // Step 5: Calculate frequency and confidence
        let frequency = Float(sampleRate) / betterTau
        let confidence = (1.0 - yinBuffer[tau]).clamped(to: 0.0...1.0)

        // Validate frequency range for singing (80Hz - 1000Hz)
        guard frequency >= 80 && frequency <= 1000 && confidence >= 0.3 else {
            return PitchResult(frequency: 0, confidence: 0, rms: rms, timestamp: Date().timeIntervalSince1970)
        }

        return PitchResult(frequency: frequency, confidence: confidence, rms: rms, timestamp: Date().timeIntervalSince1970)
    }

    private func parabolicInterpolation(tau: Int) -> Float {
        guard tau > 0 && tau < yinBuffer.count - 1 else { return Float(tau) }

        let y0 = yinBuffer[tau - 1]
        let y1 = yinBuffer[tau]
        let y2 = yinBuffer[tau + 1]

        let denominator = 2 * (y0 - 2 * y1 + y2)
        if denominator == 0 { return Float(tau) }

        let delta = (y0 - y2) / denominator
        return Float(tau) + delta
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        if self < range.lowerBound { return range.lowerBound }
        if self > range.upperBound { return range.upperBound }
        return self
    }
}