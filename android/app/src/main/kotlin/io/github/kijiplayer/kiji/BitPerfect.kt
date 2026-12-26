package io.github.kijiplayer.kiji

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioMixerAttributes
import android.os.Build
import android.util.Log
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Salida bit-perfect por un DAC USB (1.0, experimental, Android 14+): se le pide a Android que mande la música de Kiji al DAC
 * sin mezclarla ni convertirla (`setPreferredMixerAttributes`). Solo pasa si la frecuencia de la canción es una que el DAC
 * acepta; si no, no se pide nada y suena como siempre. Kiji entrega 16 bits: las de 24 también salen en 16.
 *
 * Canal `kiji/dac`: "status" (null si este Android no puede; si no, el DAC y sus frecuencias), "apply" (Hz) y "clear".
 */
object BitPerfect {
    private const val TAG = "Kiji"
    private val music = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    /** El DAC al que se le pidió la salida directa (para soltarlo). */
    private var applied: AudioDeviceInfo? = null

    fun register(context: Context, messenger: BinaryMessenger) {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        MethodChannel(messenger, "kiji/dac").setMethodCallHandler { call, result ->
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                result.success(null)
                return@setMethodCallHandler
            }
            try {
                when (call.method) {
                    "status" -> result.success(status(audio))
                    "apply" -> result.success(apply(audio, call.arguments as? Int ?: 0))
                    "clear" -> {
                        clear(audio)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                Log.w(TAG, "=== DAC: ${call.method} falló: ${e.javaClass.simpleName} ===")
                result.success(if (call.method == "apply") false else null)
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun dac(audio: AudioManager): Pair<AudioDeviceInfo, List<AudioMixerAttributes>>? =
        audio.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
            .filter {
                it.type == AudioDeviceInfo.TYPE_USB_DEVICE || it.type == AudioDeviceInfo.TYPE_USB_HEADSET ||
                    it.type == AudioDeviceInfo.TYPE_USB_ACCESSORY
            }
            .map { device -> device to audio.getSupportedMixerAttributes(device).filter(::usable) }
            .firstOrNull { it.second.isNotEmpty() }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun usable(attributes: AudioMixerAttributes) =
        attributes.mixerBehavior == AudioMixerAttributes.MIXER_BEHAVIOR_BIT_PERFECT &&
            attributes.format.encoding == AudioFormat.ENCODING_PCM_16BIT &&
            attributes.format.channelMask == AudioFormat.CHANNEL_OUT_STEREO

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun status(audio: AudioManager): Map<String, Any?> {
        val found = dac(audio)
        return mapOf(
            "device" to found?.first?.productName?.toString(),
            "rates" to (found?.second?.map { it.format.sampleRate }?.distinct()?.sorted() ?: emptyList<Int>()),
        )
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun apply(audio: AudioManager, rate: Int): Boolean {
        val found = dac(audio)
        val wanted = found?.second?.firstOrNull { it.format.sampleRate == rate }
        if (found == null || wanted == null) {
            clear(audio)
            return false
        }
        val device = found.first
        if (audio.getPreferredMixerAttributes(music, device) == wanted) {
            applied = device
            return true
        }
        clear(audio)
        val ok = audio.setPreferredMixerAttributes(music, device, wanted)
        if (ok) applied = device
        Log.i(TAG, "=== DAC: salida directa a $rate Hz: $ok ===")
        return ok
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun clear(audio: AudioManager) {
        val device = applied ?: return
        applied = null
        audio.clearPreferredMixerAttributes(music, device)
    }
}
