package com.minioke.app.audio

/**
 * YIN Pitch Detection Algorithm
 * Ported from Aubio/TarsosDSP for Android
 * Detects fundamental frequency with high accuracy for singing voice
 */
class YinPitchDetector(
    private val sampleRate: Int = 44100,
    private val bufferSize: Int = 2048,
    private val threshold: Float = 0.15f
) {

    private val yinBuffer = FloatArray(bufferSize / 2)
    private val probability = FloatArray(bufferSize / 2)
    private var initialized = false

    data class PitchResult(
        val frequency: Float,
        val confidence: Float,
        val rms: Float,
        val timestamp: Long
    )

    /**
     * Process audio buffer and return pitch detection result
     */
    fun process(audioBuffer: FloatArray): PitchResult? {
        if (audioBuffer.size < bufferSize) return null

        // Calculate RMS
        var sumSq = 0f
        for (i in 0 until bufferSize) {
            sumSq += audioBuffer[i] * audioBuffer[i]
        }
        val rms = kotlin.math.sqrt(sumSq / bufferSize)

        // Skip if too quiet
        if (rms < 0.01f) {
            return PitchResult(0f, 0f, rms, System.currentTimeMillis())
        }

        // YIN algorithm - difference function
        val tauMax = bufferSize / 2
        var tauMin = 2

        // Step 1: Difference function
        for (tau in 0 until tauMax) {
            var diff = 0f
            for (i in 0 until tauMax) {
                val delta = audioBuffer[i] - audioBuffer[i + tau]
                diff += delta * delta
            }
            yinBuffer[tau] = diff
        }

        // Step 2: Cumulative mean normalized difference
        yinBuffer[0] = 1f
        var runningSum = 0f
        for (tau in 1 until tauMax) {
            runningSum += yinBuffer[tau]
            yinBuffer[tau] = if (runningSum > 0f) {
                yinBuffer[tau] * tau / runningSum
            } else {
                1f
            }
        }

        // Step 3: Absolute threshold
        var tau = tauMin
        while (tau < tauMax) {
            if (yinBuffer[tau] < threshold) {
                while (tau + 1 < tauMax && yinBuffer[tau + 1] < yinBuffer[tau]) {
                    tau++
                }
                break
            }
            tau++
        }

        if (tau >= tauMax || tau <= tauMin) {
            return PitchResult(0f, 0f, rms, System.currentTimeMillis())
        }

        // Step 4: Parabolic interpolation for better precision
        val betterTau = parabolicInterpolation(tau)

        // Step 5: Calculate frequency and confidence
        val frequency = sampleRate.toFloat() / betterTau
        val confidence = (1f - yinBuffer[tau]).coerceIn(0f, 1f)

        // Validate frequency range for singing (80Hz - 1000Hz)
        if (frequency < 80f || frequency > 1000f || confidence < 0.3f) {
            return PitchResult(0f, 0f, rms, System.currentTimeMillis())
        }

        return PitchResult(frequency, confidence, rms, System.currentTimeMillis())
    }

    private fun parabolicInterpolation(tau: Int): Float {
        if (tau <= 0 || tau >= yinBuffer.size - 1) return tau.toFloat()

        val y0 = yinBuffer[tau - 1]
        val y1 = yinBuffer[tau]
        val y2 = yinBuffer[tau + 1]

        val denominator = 2 * (y0 - 2 * y1 + y2)
        if (denominator == 0f) return tau.toFloat()

        val delta = (y0 - y2) / denominator
        return tau + delta
    }

    companion object {
        const val DEFAULT_SAMPLE_RATE = 44100
        const val DEFAULT_BUFFER_SIZE = 2048
        const val DEFAULT_THRESHOLD = 0.15f
    }
}