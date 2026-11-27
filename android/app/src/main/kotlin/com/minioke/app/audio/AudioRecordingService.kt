package com.minioke.app.audio

import android.app.Service
import android.content.Intent
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Binder
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Foreground service for continuous audio recording during singing
 * Runs YIN pitch detection in real-time and streams results via callback
 */
class AudioRecordingService : Service() {

    private val binder = AudioBinder()
    private var audioRecord: AudioRecord? = null
    private var isRecording = false
    private var recordingThread: Thread? = null
    private var pitchCallback: PitchCallback? = null
    private val yinDetector = YinPitchDetector()

    private val CHANNEL_ID = "AudioRecordingChannel"
    private val NOTIFICATION_ID = 1001

    interface PitchCallback {
        fun onPitchDetected(result: YinPitchDetector.PitchResult)
        fun onError(error: String)
    }

    inner class AudioBinder : Binder() {
        fun getService(): AudioRecordingService = this@AudioRecordingService
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onBind(intent: Intent): IBinder {
        return binder
    }

    override fun onStartCommand(intent: Intent, flags: Int, startId: Int): Int {
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)
        return START_STICKY
    }

    fun startRecording(callback: PitchCallback) {
        if (isRecording) return

        pitchCallback = callback
        isRecording = true

        val bufferSize = AudioRecord.getMinBufferSize(
            YinPitchDetector.DEFAULT_SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        ) * 4

        audioRecord = AudioRecord(
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            YinPitchDetector.DEFAULT_SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            bufferSize
        )

        if (audioRecord?.state != AudioRecord.STATE_INITIALIZED) {
            pitchCallback?.onError("AudioRecord initialization failed")
            isRecording = false
            return
        }

        audioRecord?.startRecording()

        recordingThread = Thread(this::recordingLoop, "AudioRecordingThread")
        recordingThread?.priority = Thread.MAX_PRIORITY
        recordingThread?.start()
    }

    fun stopRecording() {
        isRecording = false
        recordingThread?.interrupt()
        recordingThread?.join(1000)
        recordingThread = null

        audioRecord?.stop()
        audioRecord?.release()
        audioRecord = null

        pitchCallback = null
        stopForeground(true)
        stopSelf()
    }

    private fun recordingLoop() {
        val bufferSize = YinPitchDetector.DEFAULT_BUFFER_SIZE
        val shortBuffer = ShortArray(bufferSize)
        val floatBuffer = FloatArray(bufferSize)

        while (isRecording && !Thread.currentThread().isInterrupted) {
            val readCount = audioRecord?.read(shortBuffer, 0, bufferSize) ?: 0

            if (readCount > 0) {
                // Convert short to float (-1.0 to 1.0)
                for (i in 0 until readCount) {
                    floatBuffer[i] = shortBuffer[i] / 32768.0f
                }

                // Process with YIN
                val result = yinDetector.process(floatBuffer)
                result?.let { pitchCallback?.onPitchDetected(it) }
            } else if (readCount < 0) {
                pitchCallback?.onError("AudioRecord read error: $readCount")
            }
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = android.app.NotificationChannel(
                CHANNEL_ID,
                "Audio Recording",
                android.app.NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Microphone recording for karaoke scoring"
                setShowBadge(false)
            }
            val manager = getSystemService(android.app.NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): android.app.Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle("MiniOke Recording")
            .setContentText("Listening to your voice...")
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setOngoing(true)
            .setShowWhen(false)
            .build()
    }

    override fun onDestroy() {
        stopRecording()
        super.onDestroy()
    }
}