package io.github.kijiplayer.kiji

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.nio.Buffer
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.ShortBuffer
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
        val out = java.io.ByteArrayOutputStream()
        PcmReader(path).use { reader ->
            var sum = 0.0
            var count = 0
            // Dónde empezar en el tramo siguiente: el salto de 4 en 4 sigue de uno a otro (si no, con tramos de tamaño
            // raro la onda se iba corriendo respecto de la canción).
            var at = 0
            while (true) {
                if (cancelled()) throw Cancelled()
                val pcm = reader.next() ?: break
                val channels = reader.channels
                val window = reader.sampleRate * stepMs / 1000
                // Se mezclan los canales. Para el volumen alcanza con 1 de cada 4 muestras (4 veces menos trabajo).
                while (at + channels <= pcm.limit()) {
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
                at -= pcm.limit()
            }
        }
        return out.toByteArray()
    }

    /**
     * Rayos X: [seconds] s desde [start] (0..1 de la duración), mezclados a mono. Devuelve 4 bytes con la
     * frecuencia (entero, little endian) y después las muestras de 16 bits.
     */
    private fun pcm(path: String, start: Double, seconds: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        PcmReader(path, start).use { reader ->
            var written = 0L
            while (written < reader.sampleRate.toLong() * seconds) {
                val pcm = reader.next() ?: break
                val channels = reader.channels
                var at = 0
                while (at + channels <= pcm.limit()) {
                    var mono = 0
                    for (c in 0 until channels) mono += pcm.get(at + c)
                    val v = mono / channels
                    out.write(v and 0xFF)
                    out.write((v shr 8) and 0xFF)
                    written++
                    at += channels
                }
            }
            val header = ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN).putInt(reader.sampleRate).array()
            return header + out.toByteArray()
        }
    }

    /** Lee un archivo de audio como PCM de 16 bits, por tramos, desde [start] (0..1 de la duración). */
    private class PcmReader(path: String, start: Double = 0.0) : AutoCloseable {
        private val extractor = MediaExtractor()
        private var codec: MediaCodec? = null
        private val info = MediaCodec.BufferInfo()
        private var buffer: ByteBuffer? = null
        private var pending = -1
        private var inputDone = false
        private var outputDone = false

        var sampleRate = 0
            private set
        var channels = 0
            private set

        init {
            try {
                extractor.setDataSource(path)
                val track = (0 until extractor.trackCount).firstOrNull {
                    extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
                } ?: error("sin pista de audio")
                extractor.selectTrack(track)
                val format = extractor.getTrackFormat(track)
                if (start > 0 && format.containsKey(MediaFormat.KEY_DURATION)) {
                    extractor.seekTo((format.getLong(MediaFormat.KEY_DURATION) * start).toLong(), MediaExtractor.SEEK_TO_CLOSEST_SYNC)
                }
                sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                val mime = format.getString(MediaFormat.KEY_MIME)!!
                if (mime == MediaFormat.MIMETYPE_AUDIO_RAW && encoding(format) == AudioFormat.ENCODING_PCM_16BIT) {
                    // FLAC y WAV: Android ya los entrega decodificados. Pasarlos además por un decodificador no hacía falta,
                    // y con un FLAC de bloques muy chicos (47 muestras) Rayos X tardaba minutos.
                    buffer = ByteBuffer.allocateDirect(maxOf(1 shl 18, size(format)))
                } else {
                    codec = MediaCodec.createDecoderByType(mime).apply {
                        configure(format, null, null, 0)
                        start()
                    }
                }
            } catch (e: Exception) {
                close()
                throw e
            }
        }

        private fun encoding(format: MediaFormat) =
            if (format.containsKey("pcm-encoding")) format.getInteger("pcm-encoding") else AudioFormat.ENCODING_PCM_16BIT

        private fun size(format: MediaFormat) =
            if (format.containsKey(MediaFormat.KEY_MAX_INPUT_SIZE)) format.getInteger(MediaFormat.KEY_MAX_INPUT_SIZE) else 0

        /** El siguiente tramo (vale hasta el próximo pedido), o null al terminar el archivo. */
        fun next(): ShortBuffer? {
            val codec = codec ?: return nextRaw()
            if (pending >= 0) codec.releaseOutputBuffer(pending, false)
            pending = -1
            while (!outputDone) {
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
                if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    sampleRate = codec.outputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                    channels = codec.outputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                } else if (index >= 0) {
                    pending = index
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
                    return samples(codec.getOutputBuffer(index)!!, info.offset, info.offset + info.size)
                }
                // Sin salida todavía: se devuelve un tramo vacío, así quien lee puede cancelar.
                if (index < 0) return EMPTY
            }
            return null
        }

        private fun nextRaw(): ShortBuffer? {
            val data = buffer!!
            (data as Buffer).clear()
            val size = extractor.readSampleData(data, 0)
            if (size < 0) return null
            extractor.advance()
            return samples(data, 0, size)
        }

        // Como `Buffer`: los `limit` y `position` de ByteBuffer que devuelven ByteBuffer no existen en Android viejos.
        private fun samples(data: ByteBuffer, from: Int, to: Int): ShortBuffer {
            (data as Buffer).limit(to)
            (data as Buffer).position(from)
            return data.slice().order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
        }

        /** Siempre se sueltan el decodificador y el extractor (el sistema tiene pocos). */
        override fun close() {
            runCatching { codec?.stop() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo detener el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { codec?.release() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo soltar el decodificador: ${it.javaClass.simpleName} ===") }
            runCatching { extractor.release() }
                .onFailure { Log.w("Kiji", "=== ONDA: no se pudo soltar el extractor: ${it.javaClass.simpleName} ===") }
        }

        private companion object {
            val EMPTY: ShortBuffer = ShortBuffer.allocate(0)
        }
    }

    private fun levelByte(rms: Double): Int {
        if (rms <= 0) return 0
        val db = 20 * log10(rms)
        return (((db + 60) / 60).coerceIn(0.0, 1.0) * 255).toInt()
    }
}
