package app.shidd.workout

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.EventChannel
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Sends what the user says to Flutter for as long as Flutter listens.
 *
 * The usual way to use Android's recogniser stops after a few silent seconds
 * and beeps each time it starts. Here the app records the microphone itself and
 * hands the sound over as one long session, which needs Android 13.
 *
 * Commands are in English only: on the test phone no recogniser supports Arabic.
 */
class VoiceCommands(private val activity: Activity) : EventChannel.StreamHandler {
    companion object {
        const val PERMISSION_REQUEST = 7301
        private const val RATE = 16000
        private const val RETRY_MS = 600L
        private const val MAX_FAILURES = 5

        fun supported(activity: Activity) =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                SpeechRecognizer.isRecognitionAvailable(activity)

        @RequiresApi(Build.VERSION_CODES.TIRAMISU)
        private fun intent(audio: ParcelFileDescriptor) =
            Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                .putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
                .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                .putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                .putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE, audio)
                .putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_CHANNEL_COUNT, 1)
                .putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_ENCODING, AudioFormat.ENCODING_PCM_16BIT)
                .putExtra(RecognizerIntent.EXTRA_AUDIO_SOURCE_SAMPLING_RATE, RATE)
                .putExtra(RecognizerIntent.EXTRA_SEGMENTED_SESSION, RecognizerIntent.EXTRA_AUDIO_SOURCE)
    }

    private val main = Handler(Looper.getMainLooper())
    private var events: EventChannel.EventSink? = null
    private var failures = 0
    private var session: Session? = null

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        failures = 0
        events = sink
        if (!supported(activity)) {
            fail("unavailable")
        } else if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            start()
        } else {
            activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), PERMISSION_REQUEST)
        }
    }

    override fun onCancel(arguments: Any?) {
        events = null
        stop()
    }

    fun onPermission(granted: Boolean) {
        if (events == null) return
        if (granted) start() else fail("permission")
    }

    private fun fail(code: String) {
        stop()
        events?.error(code, null, null)
    }

    private fun stop() {
        main.removeCallbacksAndMessages(null)
        session?.close()
        session = null
    }

    private fun start() {
        stop()
        if (events == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        session = Session()
    }

    private fun send(results: Bundle?, final: Boolean) {
        val text = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()
        failures = 0
        if (final || !text.isNullOrEmpty()) {
            events?.success(mapOf("text" to (text ?: ""), "final" to final))
        }
    }

    @RequiresApi(Build.VERSION_CODES.TIRAMISU)
    private inner class Session : RecognitionListener {
        private val pipe = ParcelFileDescriptor.createPipe()
        private val recognizer = SpeechRecognizer.createSpeechRecognizer(activity)

        @Volatile private var open = true

        init {
            recognizer.setRecognitionListener(this)
            recognizer.startListening(intent(pipe[0]))
            thread(name = "voice-commands") { record() }
        }

        @SuppressLint("MissingPermission") // Checked in onListen.
        private fun record() {
            val size = maxOf(
                AudioRecord.getMinBufferSize(RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT),
                RATE / 5,
            )
            val microphone = AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION, RATE,
                AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, size,
            )
            try {
                ParcelFileDescriptor.AutoCloseOutputStream(pipe[1]).use { output ->
                    val buffer = ByteArray(RATE / 5)
                    microphone.startRecording()
                    while (open) {
                        val count = microphone.read(buffer, 0, buffer.size)
                        if (count <= 0) break
                        output.write(buffer, 0, count)
                    }
                }
            } catch (_: IOException) {
                // The recogniser closed its end; its listener starts again.
            } catch (_: IllegalStateException) {
                main.post { if (open) fail("microphone") }
            } finally {
                microphone.release()
            }
        }

        fun close() {
            open = false
            recognizer.destroy()
            pipe[0].close()
        }

        private fun again() {
            if (!open) return
            close()
            main.postDelayed({ start() }, RETRY_MS)
        }

        override fun onPartialResults(results: Bundle?) = send(results, false)
        override fun onSegmentResults(results: Bundle) = send(results, true)
        override fun onEndOfSegmentedSession() = again()
        override fun onResults(results: Bundle?) {
            send(results, true)
            again()
        }

        override fun onError(error: Int) = when (error) {
            SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> fail("permission")
            SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED,
            SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE -> fail("language")
            else -> if (++failures < MAX_FAILURES) again() else fail("unavailable")
        }

        override fun onReadyForSpeech(params: Bundle?) {
            events?.success(null)
        }
        override fun onBeginningOfSpeech() = Unit
        override fun onRmsChanged(rmsdB: Float) = Unit
        override fun onBufferReceived(buffer: ByteArray?) = Unit
        override fun onEndOfSpeech() = Unit
        override fun onEvent(eventType: Int, params: Bundle?) = Unit
    }
}
