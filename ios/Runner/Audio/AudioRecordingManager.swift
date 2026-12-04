import Foundation
import AVFoundation
import Accelerate

/// Manages audio recording and real-time pitch detection on iOS
class AudioRecordingManager {

    // Audio configuration
    private let sampleRate: Double = 44100
    private let bufferSize: Int = 2048
    private let audioEngine = AVAudioEngine()

    // Pitch detection
    private var yinDetector: YinPitchDetector

    // State
    private var isRecording = false
    private var pitchCallback: ((YinPitchDetector.PitchResult) -> Void)?
    private var errorCallback: ((String) -> Void)?

    // Audio format
    private var recordingFormat: AVAudioFormat?

    init() {
        self.yinDetector = YinPitchDetector(
            sampleRate: Int(sampleRate),
            bufferSize: bufferSize,
            threshold: 0.15
        )
    }

    /// Check if microphone permission is granted
    func checkPermission() -> Bool {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            return true
        case .denied, .undetermined:
            return false
        @unknown default:
            return false
        }
    }

    /// Request microphone permission
    func requestPermission(completion: @escaping (Bool) -> Void) {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    /// Set callback for pitch detection results
    func setPitchCallback(_ callback: @escaping (YinPitchDetector.PitchResult) -> Void) {
        self.pitchCallback = callback
    }

    /// Set callback for errors
    func setErrorCallback(_ callback: @escaping (String) -> Void) {
        self.errorCallback = callback
    }

    /// Start recording and pitch detection
    func startRecording() throws {
        guard !isRecording else { return }

        // Configure audio session
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)

        // Get input node and match hardware sample rate (typically 48kHz on iOS)
        let inputNode = audioEngine.inputNode
        recordingFormat = inputNode.outputFormat(forBus: 0)
        let actualSampleRate = Int(recordingFormat?.sampleRate ?? sampleRate)
        if actualSampleRate > 0 {
            self.yinDetector = YinPitchDetector(
                sampleRate: actualSampleRate,
                bufferSize: bufferSize,
                threshold: 0.15
            )
        }

        // Install tap on input node
        inputNode.installTap(onBus: 0, bufferSize: AVAudioFrameCount(bufferSize), format: recordingFormat) { [weak self] buffer, _ in
            self?.processAudioBuffer(buffer)
        }

        // Start audio engine
        try audioEngine.start()
        isRecording = true
    }

    /// Stop recording
    func stopRecording() {
        guard isRecording else { return }

        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        isRecording = false

        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            errorCallback?("Failed to deactivate audio session: \(error.localizedDescription)")
        }
    }

    /// Process audio buffer and run pitch detection
    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0],
              let pitchCallback = pitchCallback else { return }

        let frameLength = Int(buffer.frameLength)
        guard frameLength >= bufferSize else { return }

        // Convert to array
        var audioBuffer = [Float](repeating: 0, count: bufferSize)
        audioBuffer.withUnsafeMutableBufferPointer { ptr in
            ptr.baseAddress?.assign(from: channelData, count: bufferSize)
        }

        // Run YIN pitch detection
        if let result = yinDetector.process(audioBuffer: audioBuffer) {
            pitchCallback(result)
        }
    }
}