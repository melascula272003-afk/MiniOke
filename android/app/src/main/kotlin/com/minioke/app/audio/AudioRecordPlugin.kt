package com.minioke.app.audio

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Audio recording plugin - registers platform channels for audio recording and pitch detection
 */
class AudioRecordPlugin private constructor(
    private val context: Context,
    private val binaryMessenger: io.flutter.plugin.common.BinaryMessenger
) {

    companion object {
        private const val METHOD_CHANNEL = "minioke.app/audio_record"
        private const val EVENT_CHANNEL = "minioke.app/audio_stream"
        private const val START_RECORDING = "startRecording"
        private const val STOP_RECORDING = "stopRecording"
        private const val GET_MIN_BUFFER_SIZE = "getMinBufferSize"
        private const val HAS_PERMISSION = "hasRecordPermission"

        fun register(context: Context, flutterEngine: FlutterEngine) {
            AudioRecordPlugin(
                context,
                flutterEngine.dartExecutor.binaryMessenger
            ).setupChannels()
        }
    }

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var recordingService: AudioRecordingService? = null
    private var serviceConnection: android.content.ServiceConnection? = null
    private var isBound = false
    private var isBinding = false
    private var pendingStartResult: MethodChannel.Result? = null

    private fun setupChannels() {
        methodChannel = MethodChannel(binaryMessenger, METHOD_CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                START_RECORDING -> startRecording(result)
                STOP_RECORDING -> stopRecording(result)
                GET_MIN_BUFFER_SIZE -> getMinBufferSize(result)
                HAS_PERMISSION -> checkPermission(result)
                else -> result.notImplemented()
            }
        }

        eventChannel = EventChannel(binaryMessenger, EVENT_CHANNEL)
        eventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })

    }

    private fun bindRecordingService() {
        if (isBound && recordingService != null) return
        if (isBinding) return

        isBinding = true
        serviceConnection = object : android.content.ServiceConnection {
            override fun onServiceConnected(name: android.content.ComponentName, service: android.os.IBinder) {
                val binder = service as AudioRecordingService.AudioBinder
                recordingService = binder.getService()
                isBound = true
                isBinding = false
                pendingStartResult?.let { result ->
                    pendingStartResult = null
                    startRecordingOnBoundService(result)
                }
            }

            override fun onServiceDisconnected(name: android.content.ComponentName) {
                recordingService = null
                isBound = false
                isBinding = false
            }
        }

        val intent = Intent(context, AudioRecordingService::class.java)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            if (!context.bindService(intent, serviceConnection!!, Context.BIND_AUTO_CREATE)) {
                isBinding = false
                serviceConnection = null
                context.stopService(intent)
                pendingStartResult?.error("BIND_FAILED", "Could not bind the recording service", null)
                pendingStartResult = null
            }
        } catch (error: SecurityException) {
            isBinding = false
            context.stopService(intent)
            pendingStartResult?.error("PERMISSION_DENIED", error.message, null)
            pendingStartResult = null
        } catch (error: RuntimeException) {
            isBinding = false
            context.stopService(intent)
            pendingStartResult?.error("SERVICE_START_FAILED", error.message, null)
            pendingStartResult = null
        }
    }

    private fun unbindRecordingService() {
        if (isBound && serviceConnection != null) {
            context.unbindService(serviceConnection!!)
            isBound = false
        }
        recordingService = null
        serviceConnection = null
    }

    private fun startRecording(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            context.checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) !=
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            result.error("PERMISSION_DENIED", "Microphone permission has not been granted", null)
            return
        }

        if (isBound && recordingService != null) {
            startRecordingOnBoundService(result)
            return
        }
        if (pendingStartResult != null) {
            result.error("BUSY", "A recording request is already being prepared", null)
            return
        }
        pendingStartResult = result
        bindRecordingService()
    }

    private fun startRecordingOnBoundService(result: MethodChannel.Result) {
        val service = recordingService
        if (!isBound || service == null) {
            result.error("NOT_READY", "Recording service is not bound", null)
            return
        }

        val started = service.startRecording(object : AudioRecordingService.PitchCallback {
            override fun onPitchDetected(pitchResult: YinPitchDetector.PitchResult) {
                val map = mapOf(
                    "timestamp" to pitchResult.timestamp,
                    "frequency" to pitchResult.frequency,
                    "confidence" to pitchResult.confidence,
                    "rms" to pitchResult.rms
                )
                mainHandler.post {
                    eventSink?.success(map)
                }
            }

            override fun onError(error: String) {
                mainHandler.post {
                    eventSink?.error("RECORDING_ERROR", error, null)
                }
            }
        })

        if (started) {
            result.success(true)
        } else {
            result.error("RECORDING_FAILED", "Could not start microphone capture", null)
        }
    }

    private fun stopRecording(result: MethodChannel.Result) {
        if (isBound && recordingService != null) {
            recordingService?.stopRecording()
            unbindRecordingService()
        }
        result.success(true)
    }

    private fun getMinBufferSize(result: MethodChannel.Result) {
        val minSize = android.media.AudioRecord.getMinBufferSize(
            YinPitchDetector.DEFAULT_SAMPLE_RATE,
            android.media.AudioFormat.CHANNEL_IN_MONO,
            android.media.AudioFormat.ENCODING_PCM_16BIT
        )
        result.success(minSize * 4)
    }

    private fun checkPermission(result: MethodChannel.Result) {
        val hasPermission = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            context.checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) ==
                android.content.pm.PackageManager.PERMISSION_GRANTED
        } else {
            true // Pre-M permissions granted at install
        }
        result.success(hasPermission)
    }
}