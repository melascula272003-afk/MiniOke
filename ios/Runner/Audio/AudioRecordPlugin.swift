import Flutter
import Foundation
import AVFoundation

/// iOS platform plugin for audio recording and pitch detection
/// Communicates with Flutter via MethodChannel (commands) and EventChannel (stream)
class AudioRecordPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {

    // Channel names
    private static let methodChannelName = "minioke.app/audio_record"
    private static let eventChannelName = "minioke.app/audio_stream"

    // Method names
    private static let startRecording = "startRecording"
    private static let stopRecording = "stopRecording"
    private static let getMinBufferSize = "getMinBufferSize"
    private static let hasPermission = "hasRecordPermission"

    // Channels
    private var methodChannel: FlutterMethodChannel?
    private var eventChannel: FlutterEventChannel?
    private var eventSink: FlutterEventSink?

    // Audio manager
    private let audioManager = AudioRecordingManager()

    // MARK: - FlutterPlugin

    static func register(with registrar: FlutterPluginRegistrar) {
        let instance = AudioRecordPlugin()
        instance.setupChannels(with: registrar)
        registrar.addApplicationDelegate(instance)
    }

    private func setupChannels(with registrar: FlutterPluginRegistrar) {
        let messenger = registrar.messenger()

        methodChannel = FlutterMethodChannel(name: Self.methodChannelName, binaryMessenger: messenger)
        methodChannel?.setMethodCallHandler { [weak self] call, result in
            self?.handleMethodCall(call, result: result)
        }

        eventChannel = FlutterEventChannel(name: Self.eventChannelName, binaryMessenger: messenger)
        eventChannel?.setStreamHandler(self)

        // Set up audio manager callbacks
        audioManager.setPitchCallback { [weak self] result in
            self?.sendPitchEvent(result)
        }
        audioManager.setErrorCallback { [weak self] error in
            self?.sendErrorEvent(error)
        }
    }

    // MARK: - Method Channel Handler

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case Self.startRecording:
            startRecording(result: result)
        case Self.stopRecording:
            stopRecording(result: result)
        case Self.getMinBufferSize:
            getMinBufferSize(result: result)
        case Self.hasPermission:
            hasPermission(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func startRecording(result: @escaping FlutterResult) {
        do {
            try audioManager.startRecording()
            result(true)
        } catch {
            result(FlutterError(code: "RECORDING_ERROR", message: error.localizedDescription, details: nil))
        }
    }

    private func stopRecording(result: @escaping FlutterResult) {
        audioManager.stopRecording()
        result(true)
    }

    private func getMinBufferSize(result: @escaping FlutterResult) {
        // iOS doesn't have a direct min buffer size, return a reasonable default
        result(4096)
    }

    private func hasPermission(result: @escaping FlutterResult) {
        let hasPermission = audioManager.checkPermission()
        result(hasPermission)
    }

    // MARK: - Event Channel Handler (FlutterStreamHandler)

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    // MARK: - Event Sending

    private func sendPitchEvent(_ result: YinPitchDetector.PitchResult) {
        let map: [String: Any] = [
            "timestamp": result.timestamp * 1000, // Convert to milliseconds
            "frequency": result.frequency,
            "confidence": result.confidence,
            "rms": result.rms
        ]
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(map)
        }
    }

    private func sendErrorEvent(_ error: String) {
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(FlutterError(code: "RECORDING_ERROR", message: error, details: nil))
        }
    }
}