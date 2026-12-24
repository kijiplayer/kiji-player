package io.github.kijiplayer.kiji

import android.media.audiofx.AudioEffect
import android.media.audiofx.DynamicsProcessing
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import android.media.audiofx.PresetReverb
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Los efectos de "Sonido" (ecualizador, refuerzo de bajos y reverb), con los efectos de audio del
 * sistema, enganchados a la sesión de audio del reproductor de Kiji.
 *
 * Reglas (0.8.2: antes el ecualizador lo creaba just_audio al cargar cada canción y, si Android no
 * podía crearlo, ninguna canción sonaba hasta reiniciar la app):
 *  - un solo juego de efectos, el de la sesión actual: al cambiar de sesión se sueltan
 *    (`release()`) y se crean otra vez; también al cerrar el reproductor y al destruir el motor;
 *  - ningún efecto se usa sin comprobar que se creó;
 *  - si uno no se puede crear, la música suena igual, sin él: se registra una sola vez y Dart lo
 *    muestra suave en la pantalla de Sonido.
 */
object SoundEffects {
    private const val TAG = "Kiji"
    private var session = 0
    private var equalizer: Eq? = null
    private var bass: BassBoost? = null
    private var reverb: PresetReverb? = null
    private var spatial: Spatial8D? = null

    /** Lo que ya se avisó en el registro (cada falla, una sola vez hasta que vuelva a andar). */
    private val warned = mutableSetOf<String>()

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "kiji/sound").setMethodCallHandler { call, result ->
            when (call.method) {
                "capabilities" -> result.success(capabilities())
                "bands" -> result.success(bands(call.argument<Int>("session") ?: 0))
                "apply" -> {
                    val id = call.argument<Int>("session") ?: 0
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val gains = call.argument<List<Double>>("gains") ?: emptyList()
                    val strength = call.argument<Double>("bass") ?: 0.0
                    val mode = call.argument<Int>("reverb") ?: 0
                    val spatialOn = call.argument<Boolean>("spatial") ?: false
                    val headroomDb = call.argument<Double>("headroomDb") ?: 0.0
                    result.success(apply(id, enabled, gains, strength, mode, spatialOn, headroomDb))
                }
                "release" -> {
                    release()
                    result.success(null)
                }
                "count" -> result.success(listOfNotNull<Any>(equalizer, bass, reverb, spatial).size)
                else -> result.notImplemented()
            }
        }
    }

    private fun capabilities(): Map<String, Boolean> {
        val types = try {
            AudioEffect.queryEffects().map { it.type }
        } catch (e: Exception) {
            Log.w(TAG, "=== SONIDO: no se pudo listar los efectos: ${e.javaClass.simpleName} ===")
            emptyList()
        }
        return mapOf(
            "equalizer" to types.contains(AudioEffect.EFFECT_TYPE_EQUALIZER),
            // Con el ecualizador de 10 bandas, los bajos van en él (ver [apply]).
            "bass" to (types.contains(AudioEffect.EFFECT_TYPE_BASS_BOOST) ||
                (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
                    types.contains(AudioEffect.EFFECT_TYPE_DYNAMICS_PROCESSING))),
            "reverb" to types.contains(AudioEffect.EFFECT_TYPE_PRESET_REVERB),
            "spatial" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
                types.contains(AudioEffect.EFFECT_TYPE_DYNAMICS_PROCESSING)),
        )
    }

    private fun warnOnce(key: String, message: String) {
        if (warned.add(key)) Log.w(TAG, "=== SONIDO: $message ===")
    }

    private fun useSession(id: Int) {
        if (id == session) return
        release()
        session = id
    }

    /**
     * El ecualizador de la sesión, creado una sola vez; null si Android no lo pudo crear.
     * 0.9: 10 bandas con DynamicsProcessing (Android 9+), como en la PC. Si no se puede crear, el
     * ecualizador del sistema (las bandas que dé el teléfono, casi siempre 5), como antes.
     */
    private fun equalizerFor(id: Int): Eq? {
        useSession(id)
        equalizer?.let { return it }
        val tenBands = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                TenBandEq(id)
            } catch (e: Exception) {
                warnOnce("eq10", "sin el ecualizador de 10 bandas, se usa el del sistema: ${e.javaClass.simpleName}")
                null
            }
        } else null
        val eq = tenBands ?: try {
            SystemEq(Equalizer(0, id))
        } catch (e: Exception) {
            warnOnce("eq", "el ecualizador no está disponible (la música suena sin él): ${e.javaClass.simpleName}")
            return null
        }
        equalizer = eq
        warned.remove("eq")
        return eq
    }

    /** Bandas del ecualizador (Hz y dB); null si ahora no hay ecualizador. */
    private fun bands(id: Int): Map<String, Any>? {
        if (id == 0) return null
        val eq = equalizerFor(id) ?: return null
        return try {
            mapOf("centers" to eq.centers(), "minDb" to eq.minDb(), "maxDb" to eq.maxDb())
        } catch (e: Exception) {
            warnOnce("bands", "no se pudieron leer las bandas: ${e.javaClass.simpleName}")
            null
        }
    }

    /** Un ecualizador: el de 10 bandas o el del sistema. */
    private interface Eq {
        fun centers(): List<Double>
        fun minDb(): Double
        fun maxDb(): Double
        fun setGains(gains: List<Double>)
        fun setEnabled(on: Boolean)
        fun release()
    }

    private class SystemEq(private val eq: Equalizer) : Eq {
        override fun centers() = (0 until eq.numberOfBands).map { eq.getCenterFreq(it.toShort()) / 1000.0 }
        override fun minDb() = eq.bandLevelRange[0] / 100.0
        override fun maxDb() = eq.bandLevelRange[1] / 100.0
        override fun setGains(gains: List<Double>) {
            val range = eq.bandLevelRange
            for (i in 0 until minOf(eq.numberOfBands.toInt(), gains.size)) {
                val level = (gains[i] * 100).toInt().coerceIn(range[0].toInt(), range[1].toInt())
                eq.setBandLevel(i.toShort(), level.toShort())
            }
        }
        override fun setEnabled(on: Boolean) {
            eq.enabled = on
        }
        override fun release() = eq.release()
    }

    /** 10 bandas (las mismas que la PC y los presets), con el pre-ecualizador de DynamicsProcessing. */
    @android.annotation.TargetApi(Build.VERSION_CODES.P)
    private class TenBandEq(id: Int) : Eq {
        private val bands = listOf(31.0, 62.0, 125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0, 8000.0, 16000.0)

        /** También lo usa el sonido 8D (ver [Spatial8D]). */
        val effect: DynamicsProcessing

        init {
            val config = DynamicsProcessing.Config.Builder(
                DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION,
                2, // canales (estéreo)
                true, bands.size, // pre-ecualizador con 10 bandas
                false, 0, // sin compresor multibanda
                false, 0, // sin post-ecualizador
                true, // limitador
            ).build()
            effect = DynamicsProcessing(0, id, config)
            // Lo que el ecualizador sube de más en una canción ya grabada al tope: el limitador baja solo esos picos,
            // sin tocar el resto. Sin él se recortaban (se oía rasposo). El mismo grupo para los dos canales: si uno
            // se pasa, bajan juntos y la música no se corre de lado.
            effect.setLimiterAllChannelsTo(
                DynamicsProcessing.Limiter(true, true, 0, LIMIT_ATTACK_MS, LIMIT_RELEASE_MS, LIMIT_RATIO, LIMIT_DB, 0f),
            )
            setGains(List(bands.size) { 0.0 })
        }

        /** Cada banda llega hasta la mitad (geométrica) del camino a la siguiente; la última, a 20 kHz. */
        private fun cutoff(i: Int): Float =
            if (i == bands.size - 1) 20000f else Math.sqrt(bands[i] * bands[i + 1]).toFloat()

        override fun centers() = bands
        override fun minDb() = -15.0
        override fun maxDb() = 15.0
        override fun setGains(gains: List<Double>) {
            for (i in bands.indices) {
                val db = gains.getOrElse(i) { 0.0 }.coerceIn(-15.0, 15.0 + BASS_DB).toFloat()
                effect.setPreEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, cutoff(i), db))
            }
        }
        /** El margen, antes de las bandas. Con el 8D andando ([moving]) lo suma él (ver [Spatial8D.baseDb]). */
        fun setInput(db: Float, moving: Boolean) {
            if (!moving) effect.setInputGainAllChannelsTo(db)
        }
        override fun setEnabled(on: Boolean) {
            effect.enabled = on
        }
        override fun release() = effect.release()
    }

    /**
     * Devuelve qué quedó andando ("eq", "bass", "reverb") y si el margen ya va aquí ("headroom"); con la sesión 0, nada.
     *
     * El margen ([headroomDb], 0 o menos) entra antes del ecualizador de 10 bandas. En el volumen del reproductor no
     * servía: DynamicsProcessing se queda con el volumen de la sesión y lo aplica al final, después del limitador. La
     * canción subida llegaba entera al limitador, que la aplastaba, y encima bajaba por el margen (hasta 23 dB menos).
     */
    private fun apply(
        id: Int, enabled: Boolean, gains: List<Double>, strength: Double, mode: Int, spatialOn: Boolean, headroomDb: Double,
    ): Map<String, Boolean> {
        if (id == 0) {
            release()
            return mapOf("eq" to false, "bass" to false, "reverb" to false, "spatial" to false, "headroom" to false)
        }
        useSession(id)
        val inputDb = headroomDb.coerceIn(-40.0, 0.0).toFloat()
        val eqOn = enabled && gains.any { it != 0.0 }
        val eightD = enabled && spatialOn && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
        val wantsBass = enabled && strength > 0
        val eqOk = if (!eqOn && !eightD && !wantsBass && equalizer == null) true else try {
            val eq = equalizerFor(id)
            if (eq == null) false else {
                val wanted = if (eqOn) gains else List(gains.size) { 0.0 }
                if (eq is TenBandEq) eq.setInput(inputDb, moving = eightD)
                eq.setGains(if (wantsBass && eq is TenBandEq) withBass(eq.centers(), wanted, strength) else wanted)
                // El 8D mueve la ganancia de entrada del de 10 bandas: tiene que estar encendido.
                eq.setEnabled(eqOn || ((eightD || wantsBass) && eq is TenBandEq))
                true
            }
        } catch (e: Exception) {
            warnOnce("eq-apply", "no se pudo aplicar el ecualizador: ${e.javaClass.simpleName}")
            false
        }
        // Los bajos van en el ecualizador de 10 bandas, como en la PC. El BassBoost del sistema solo acompaña al
        // ecualizador del sistema: junto al de 10 bandas se disputan el volumen de la sesión, el BassBoost se queda
        // con uno viejo y la música salía muy baja, o muda si se tocaba en pausa.
        val bassOn = wantsBass && equalizer !is TenBandEq
        val bassOk = if (!bassOn && bass == null) true else try {
            val effect = bass ?: BassBoost(0, id).also { bass = it }
            if (effect.strengthSupported) effect.setStrength((strength.coerceIn(0.0, 1.0) * 1000).toInt().toShort())
            effect.enabled = bassOn
            warned.remove("bass")
            true
        } catch (e: Exception) {
            warnOnce("bass", "refuerzo de bajos no disponible: ${e.javaClass.simpleName}")
            false
        }
        // Con 8D y sin reverb elegida, una sala chica: ayuda a que el sonido parezca alrededor y no adentro.
        val reverbOn = enabled && (mode != 0 || eightD)
        val reverbOk = if (!reverbOn && reverb == null) true else try {
            val effect = reverb ?: PresetReverb(0, id).also { reverb = it }
            // Sala: una sala mediana. Estadio: un salón grande (el más amplio que da Android).
            effect.preset = when (mode) {
                2 -> PresetReverb.PRESET_LARGEHALL
                1 -> PresetReverb.PRESET_MEDIUMROOM
                else -> PresetReverb.PRESET_SMALLROOM
            }
            effect.enabled = reverbOn
            warned.remove("reverb")
            true
        } catch (e: Exception) {
            warnOnce("reverb", "reverb no disponible: ${e.javaClass.simpleName}")
            false
        }
        val spatialOk = if (!eightD && spatial == null) true else try {
            spatial?.baseDb = if (equalizer is TenBandEq) inputDb else 0f
            if (eightD) {
                (spatial ?: Spatial8D(id, (equalizer as? TenBandEq)?.effect).also {
                    it.baseDb = if (equalizer is TenBandEq) inputDb else 0f
                    spatial = it
                }).start()
            } else {
                spatial?.stop()
            }
            warned.remove("spatial")
            true
        } catch (e: Exception) {
            warnOnce("spatial", "sonido 8D no disponible: ${e.javaClass.simpleName}")
            spatial?.release()
            spatial = null
            false
        }
        return mapOf(
            "eq" to eqOk, "bass" to bassOk, "reverb" to reverbOk, "spatial" to spatialOk,
            "headroom" to (eqOk && equalizer is TenBandEq),
        )
    }

    /** Suelta los tres efectos (cambio de sesión, reproductor cerrado o motor destruido). */
    fun release() {
        for (release in listOfNotNull(
            // Primero el 8D: usa el efecto del ecualizador.
            spatial?.let { it::release },
            equalizer?.let { it::release },
            bass?.let { it::release },
            reverb?.let { it::release },
        )) {
            try {
                release()
            } catch (e: Exception) {
                Log.w(TAG, "=== SONIDO: al soltar un efecto: ${e.javaClass.simpleName} ===")
            }
        }
        equalizer = null
        bass = null
        reverb = null
        spatial = null
        session = 0
    }

    /**
     * Sonido 8D (1.0): la ganancia de entrada de cada canal del DynamicsProcessing. Android tiene uno solo por
     * sesión: con uno aparte, el 8D dejaba sin efecto al ecualizador. Por eso usa el de las 10 bandas ([shared]) y
     * solo crea uno propio si el ecualizador es el del sistema.
     * Cada [TICK_MS] se recalcula: la música da una vuelta cada [PERIOD_MS]. Solo baja (nunca sube, así no
     * recorta): el oído lejano baja hasta [DEPTH_DB] y, cuando el sonido pasa "por detrás", los dos bajan un poco.
     */
    @android.annotation.TargetApi(Build.VERSION_CODES.P)
    private class Spatial8D(id: Int, private val shared: DynamicsProcessing?) {
        private val effect: DynamicsProcessing
        private val handler = Handler(Looper.getMainLooper())
        private var running = false

        /** El margen de seguridad que ya lleva la entrada: el giro va encima. */
        var baseDb = 0f
        private val startedAt = SystemClock.elapsedRealtime()

        init {
            effect = shared ?: DynamicsProcessing(
                0,
                id,
                DynamicsProcessing.Config.Builder(
                    DynamicsProcessing.VARIANT_FAVOR_TIME_RESOLUTION,
                    2,
                    false, 0,
                    false, 0,
                    false, 0,
                    false,
                ).build(),
            )
        }

        private val tick = object : Runnable {
            override fun run() {
                if (!running) return
                val (left, right) = gainsAt(SystemClock.elapsedRealtime() - startedAt)
                try {
                    effect.setInputGainbyChannel(0, baseDb + left)
                    effect.setInputGainbyChannel(1, baseDb + right)
                } catch (e: Exception) {
                    Log.w(TAG, "=== SONIDO: 8D se detuvo: ${e.javaClass.simpleName} ===")
                    running = false
                    return
                }
                handler.postDelayed(this, TICK_MS)
            }
        }

        fun start() {
            if (shared == null) effect.enabled = true
            if (running) return
            running = true
            handler.post(tick)
        }

        fun stop() {
            running = false
            handler.removeCallbacks(tick)
            try {
                effect.setInputGainAllChannelsTo(baseDb)
                if (shared == null) effect.enabled = false
            } catch (e: Exception) {
                Log.w(TAG, "=== SONIDO: al apagar 8D: ${e.javaClass.simpleName} ===")
            }
        }

        fun release() {
            running = false
            handler.removeCallbacks(tick)
            if (shared == null) effect.release()
        }
    }

    /** Refuerzo de bajos al máximo, en dB: el mismo que en la PC (`maxBassDb` en Dart). */
    private const val BASS_DB = 10.0

    /** [gains] con el refuerzo de bajos sumado: una campana ancha en 62 Hz, como el filtro de la PC. */
    @JvmStatic
    fun withBass(centers: List<Double>, gains: List<Double>, strength: Double): List<Double> =
        centers.mapIndexed { i, hz ->
            val share = when {
                hz < 50 -> 0.7
                hz < 100 -> 1.0
                hz < 200 -> 0.7
                hz < 400 -> 0.25
                else -> 0.0
            }
            gains.getOrElse(i) { 0.0 } + strength.coerceIn(0.0, 1.0) * BASS_DB * share
        }

    private const val LIMIT_ATTACK_MS = 1f
    private const val LIMIT_RELEASE_MS = 60f
    private const val LIMIT_RATIO = 20f

    /**
     * El limitador de Android mira el nivel medio de cada bloque, no los picos: con -1,5 no actuaba nunca y un rock ya
     * grabado al tope recortaba 8 veces más con «Electrónica». Con -8 (medido con canciones reales) recorta menos que
     * el original, y las canciones con aire ni lo notan (0,2 dB).
     */
    private const val LIMIT_DB = -8f

    private const val TICK_MS = 30L
    private const val PERIOD_MS = 8000.0
    private const val DEPTH_DB = -14f
    private const val BEHIND_DB = -2f

    /** Ganancia (dB) de cada oído a los [elapsedMs] ms: paneo de igual potencia, normalizado para no subir nunca. */
    @JvmStatic
    fun gainsAt(elapsedMs: Long): Pair<Float, Float> {
        val angle = 2 * Math.PI * (elapsedMs % PERIOD_MS.toLong()) / PERIOD_MS
        val pan = Math.sin(angle) // -1 izquierda … 1 derecha
        val left = Math.cos((pan + 1) * Math.PI / 4)
        val right = Math.sin((pan + 1) * Math.PI / 4)
        val top = maxOf(left, right)
        fun db(v: Double) = maxOf(DEPTH_DB.toDouble(), 20 * Math.log10(maxOf(v / top, 1e-6))).toFloat()
        val behind = (BEHIND_DB * (1 - Math.cos(angle)) / 2).toFloat()
        return Pair(db(left) + behind, db(right) + behind)
    }
}
