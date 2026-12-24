package io.github.kijiplayer.kiji

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteOrder
import java.util.concurrent.Executors
import kotlin.math.log10
import kotlin.math.sqrt

/**
 * Volumen de un archivo de audio del dispositivo (canal `kiji/loudness`), para la onda en vivo del
 * modo alto rendimiento. Decodifica el archivo con MediaCodec: no usa el micrófono ni el
 * Visualizer (que pide ese permiso). Devuelve un valor por cada `stepMs` ms, de 0 a 255
 * (de −60 dBFS a 0 dBFS de RMS), igual que `envelopeFromPcm16` en Dart.
 */
object LoudnessAnalyzer {
    private const val TAG = "KijiOnda"
    private const val DECIMATION = 4

    // Un archivo por vez y fuera del hilo principal.
    private val worker = Executors.newSingleThreadExecutor()

    // Los tramos cortos van aparte: no esperan a que termine el análisis de una canción entera.
    private val slices = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    // "cancel" lo sube: el análisis en curso (de otra canción) se corta en el próximo bloque.
    @Volatile private var generation = 0

    private class Cancelled : Exception()

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "kiji/loudness").setMethodCallHandler { call, result ->
            if (call.method == "cancel") {
                generation++
                return@setMethodCallHandler result.success(null)
            }
            // Rayos X (1.0): un tramo del archivo en PCM mono de 16 bits, a su frecuencia real.
            if (call.method == "pcm") {
                val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("args", "sin ruta", null)
                val start = call.argument<Double>("start") ?: 0.3
                val seconds = call.argument<Int>("seconds") ?: 30
                slices.execute {
                    try {
                        val pcm = pcm(path, start, seconds)
                        main.post { result.success(pcm) }
                    } catch (e: Exception) {
                        Log.w(TAG, "No se pudo leer el tramo para Rayos X: ${e.javaClass.simpleName}")
                        main.post { result.error("rayosx", "${e.javaClass.simpleName}: ${e.message}", null) }
                    }
                }
                return@setMethodCallHandler
            }
            if (call.method != "analyze") return@setMethodCallHandler result.notImplemented()
            val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("args", "sin ruta", null)
            val stepMs = call.argument<Int>("stepMs") ?: 40
            val mine = generation
            worker.execute {
                try {
                    val levels = analyze(path, stepMs) { generation != mine }
                    main.post { result.success(levels) }
                } catch (e: Cancelled) {
                    main.post { result.error("cancelada", "otra canción", null) }
                } catch (e: Exception) {
                    Log.w(TAG, "No se pudo analizar el volumen: ${e.javaClass.simpleName}")
                    main.post { result.error("onda", "${e.javaClass.simpleName}: ${e.message}", null) }
                }
            }
        }
    }

    private fun analyze(path: String, stepMs: Int, cancelled: () -> Boolean): ByteArray {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            extractor.setDataSource(path)
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: error("sin pista de audio")
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec.configure(format, null, null, 0)
            codec.start()

            var sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            val out = java.io.ByteArrayOutputStream()
            var window = sampleRate * stepMs / 1000
            var sum = 0.0
            var count = 0
            val info = MediaCodec.BufferInfo()
            var inputDone = false
            var outputDone = false
            while (!outputDone) {
                if (cancelled()) throw Cancelled()
                // Se llenan todas las entradas libres sin esperar: el decodificador nunca queda ocioso.
                while (!inputDone) {
                    val index = codec.dequeueInputBuffer(0)
                    if (index < 0) break
                    val size = extractor.readSampleData(codec.getInputBuffer(index)!!, 0)
                    if (size < 0) {
                        codec.queueInputBuffer(index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputDone = true
                    } else {
                        codec.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
                        extractor.advance()
                    }
                }
                val index = codec.dequeueOutputBuffer(info, 2_000)
                when {
                    index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        sampleRate = codec.outputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        channels = codec.outputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                        window = sampleRate * stepMs / 1000
                    }
                    index >= 0 -> {
                        // PCM de 16 bits (lo de siempre de MediaCodec): se mezclan los canales. Para el
                        // volumen alcanza con 1 de cada 4 muestras (4 veces menos trabajo).
                        val pcm = codec.getOutputBuffer(index)!!.order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
                        val end = (info.offset + info.size) / 2
                        var at = info.offset / 2
                        while (at + channels <= end) {
                            var mono = 0.0
                            for (c in 0 until channels) mono += pcm.get(at + c) / 32768.0
                            mono /= channels
                            sum += mono * mono
                            at += channels * DECIMATION
                            count += DECIMATION
                            if (count >= window) {
                                out.write(levelByte(sqrt(sum * DECIMATION / count)))
                                sum = 0.0
                                count = 0
                            }
                        }
                        codec.releaseOutputBuffer(index, false)
                        if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
                    }
                }
            }
            return out.toByteArray()
        } finally {
            // Siempre se sueltan el decodificador y el extractor (el sistema tiene pocos).
            runCatching { codec?.stop() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo detener el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { codec?.release() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo soltar el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { extractor.release() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo soltar el extractor: ${it.javaClass.simpleName} ===") }
        }
    }

    /**
     * Rayos X: [seconds] s desde [start] (0..1 de la duración), mezclados a mono. Devuelve 4 bytes con la
     * frecuencia (entero, little endian) y después las muestras de 16 bits.
     */
    private fun pcm(path: String, start: Double, seconds: Int): ByteArray {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            extractor.setDataSource(path)
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: error("sin pista de audio")
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            if (format.containsKey(MediaFormat.KEY_DURATION)) {
                val duration = format.getLong(MediaFormat.KEY_DURATION)
                extractor.seekTo((duration * start).toLong(), MediaExtractor.SEEK_TO_CLOSEST_SYNC)
            }
            codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec.configure(format, null, null, 0)
            codec.start()
            var sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            val out = java.io.ByteArrayOutputStream()
            var written = 0
            val info = MediaCodec.BufferInfo()
            var inputDone = false
            var outputDone = false
            while (!outputDone && written < sampleRate.toLong() * seconds) {
                while (!inputDone) {
                    val index = codec.dequeueInputBuffer(0)
                    if (index < 0) break
                    val size = extractor.readSampleData(codec.getInputBuffer(index)!!, 0)
                    if (size < 0) {
                        codec.queueInputBuffer(index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputDone = true
                    } else {
                        codec.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
                        extractor.advance()
                    }
                }
                val index = codec.dequeueOutputBuffer(info, 2_000)
                when {
                    index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        sampleRate = codec.outputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        channels = codec.outputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                    }
                    index >= 0 -> {
                        val pcm = codec.getOutputBuffer(index)!!.order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
                        val end = (info.offset + info.size) / 2
                        var at = info.offset / 2
                        while (at + channels <= end) {
                            var mono = 0
                            for (c in 0 until channels) mono += pcm.get(at + c)
                            val v = mono / channels
                            out.write(v and 0xFF)
                            out.write((v shr 8) and 0xFF)
                            written++
                            at += channels
                        }
                        codec.releaseOutputBuffer(index, false)
                        if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
                    }
                }
            }
            val header = java.nio.ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN).putInt(sampleRate).array()
            return header + out.toByteArray()
        } finally {
            runCatching { codec?.stop() }
                .onFailure { Log.w("Kiji", "=== RAYOS X: no se pudo detener el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { codec?.release() }
                .onFailure { Log.w("Kiji", "=== RAYOS X: no se pudo soltar el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { extractor.release() }
                .onFailure { Log.w("Kiji", "=== RAYOS X: no se pudo soltar el extractor: ${it.javaClass.simpleName} ===") }
        }
    }

    private fun levelByte(rms: Double): Int {
        if (rms <= 0) return 0
        val db = 20 * log10(rms)
        return (((db + 60) / 60).coerceIn(0.0, 1.0) * 255).toInt()
    }
}
