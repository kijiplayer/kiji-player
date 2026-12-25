package io.github.kijiplayer.kiji

import android.content.Intent
import android.os.Build
import android.view.View
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity (en vez de FlutterActivity) comparte el motor de Flutter con el
// servicio de audio, para que la música siga cuando se cierra la pantalla.
// Los demás canales están en KijiChannels (sirven también sin pantalla).
class KijiActivity : AudioServiceActivity() {
    private var links: MethodChannel? = null

    /** El enlace kiji://sync con que se abrió Kiji (el QR de la PC), una sola vez. */
    private fun takeLink(from: Intent?): String? {
        val uri = from?.data ?: return null
        if (from.action != Intent.ACTION_VIEW || uri.scheme != "kiji" || uri.host != "sync") return null
        // Al reabrir desde Recientes, Android repite el intent: ya no cuenta.
        if (from.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return null
        from.data = null
        return uri.toString()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeLink(intent)?.let { links?.invokeMethod("link", it) }
    }

    /** Al salir de Kiji, Flutter esconde su vista y pierde el foco; al volver no lo recupera, y el teclado físico (tabletas,
     *  Chromebook) no hacía nada: ni espacio, ni flechas, ni Ctrl+K. */
    override fun onResume() {
        super.onResume()
        findViewById<View>(FLUTTER_VIEW_ID)?.let { if (!it.hasFocus()) it.requestFocus() }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        links = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kiji/links").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "take") result.success(takeLink(intent)) else result.notImplemented()
            }
        }

        // Modo alto rendimiento: la pantalla a su frecuencia más alta (120/144 Hz) y datos del
        // equipo para sugerir dejarlo apagado en los de gama baja. Reemplaza la versión sin
        // ventana de KijiChannels.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kiji/display")
            .setMethodCallHandler { call, result ->
                @Suppress("DEPRECATION")
                val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display else windowManager.defaultDisplay
                when (call.method) {
                    "setHighRefreshRate" -> {
                        val on = call.arguments as? Boolean ?: false
                        val current = display?.mode
                        val best = display?.supportedModes
                            ?.filter { it.physicalWidth == current?.physicalWidth && it.physicalHeight == current?.physicalHeight }
                            ?.maxByOrNull { it.refreshRate }
                        val params = window.attributes
                        // 0 = lo que decida el sistema (como siempre).
                        params.preferredDisplayModeId = if (on && best != null) best.modeId else 0
                        window.attributes = params
                        // Apagado: null = la decide el sistema. El modo actual no sirve como respuesta:
                        // el cambio se aplica un momento después (antes el registro decía "120 Hz").
                        result.success(if (on) best?.refreshRate?.toDouble() else null)
                    }
                    "deviceInfo" -> result.success(KijiChannels.deviceInfo(this, display))
                    else -> result.notImplemented()
                }
            }
    }
}
