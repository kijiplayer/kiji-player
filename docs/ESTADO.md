# Estado de Kiji (16/12/2026, al cerrar la tercera sesión del día)

Archivo vivo: se actualiza al empezar y al terminar cada sesión larga.

## Dónde quedó todo

- **Publicada:** 0.9.0 (05/12/2026, `master` `65609c6`, etiqueta `v0.9.0`).
- **0.9.1 lista para «publica» (falta prueba en Android).** Probada en la app real de Windows el 16/12:
  `integration_test/app_0_9_1_test.dart` (3 canciones de YouTube suenan seguidas, «Reproduciendo desde» con la playlist,
  interruptor del descifrador), `solver_firmado_test.dart` (baja el firmado, lo usa, rechaza el manipulado) y
  `extractor_forms_test.dart` (VISIONOS, WEB_REMIX y TVHTML5_SIMPLY 5/5). Llave pública en la app; solver firmado (serie 2) en `solver/`.
- **Rama de la 0.9.1:** rama `release/0.9.1`, **PR #52** hacia `master` («LISTO PARA PUBLICAR»), versión
  0.9.1+17, notas ES/EN. CI en verde (Linux falla como siempre, con `continue-on-error`). Sin etiqueta, sin release.
- **1.0 en curso:** rama `v1.0` (desde la 0.9.1), subida a GitHub, sin PR. Ver «1.0» abajo.
- **Issue #51** (prueba diaria del extractor): **cerrado** por la corrida de prueba del 16/12 en `release/0.9.1`
  (VISIONOS «bloqueo» desde la IP de GitHub + solver ✅ → «aviso»).
- **winget:** PR microsoft/winget-pkgs#490138 (0.8.6) sigue abierto: CLA firmado, `Azure-Pipeline-Passed`,
  `Policy-Test-1.2`, esperando a un moderador de Microsoft desde el 26/11. Nada que hacer de nuestro lado.

## 0.9.1 (PR #52)

1. **Solver de yt-dlp/ejs 0.9.0** (sin modificar) y puente nuevo (`require` propio, `jsc.default`). Causa del error
   `a.addOnDisposeCallback is not a function`: el preprocesado de ejs 0.8.0 borraba las llamadas de herencia del
   reproductor nuevo (yt-dlp/ejs#79). Probado en Edge sin ventana con el reproductor de hoy (`fa0822aa`), variantes TV y
   principal: `n` y firma bien (la 0.8.0 fallaba igual que en la app). También en GitHub (Node): ✅.
2. **Respaldo en la PC:** si una forma revienta (solver, PO token), la cadena sigue con la siguiente hasta VISIONOS
   (`test/extractor_fallback_test.dart`).
3. **Solver actualizable y firmado (Ed25519):** `lib/features/yt_music/data/solver_updates.dart`, herramienta
   `tool/solver_sign.dart`, pasos en `docs/SOLVER.md`. Interruptor en Privacidad. **Llave lista (16/12):** David la creó
   (privada solo en `kiji-keys` y en un pendrive); la pública está en `solver_keys.dart` y `solver/` trae el ejs 0.9.0
   firmado (serie 2). Probado en Windows: usa el firmado y rechaza uno con un byte cambiado.
4. **Prueba diaria:** prueba también el solver (`tool/solver_check.mjs`). «Suena con respaldo» = aviso (sin correo de
   falla); «no suena nada» = falla.
5. **«Reproduciendo desde»** dice el nombre de la playlist, álbum o artista.

## 1.0 (rama `v1.0`)

Hecho, con pruebas y capturas con datos inventados (`test/capturas_inicio_test.dart`, solo con `KIJI_CAPTURAS`):

- **Inicio nuevo:** saludo con hora y racha → ruleta «Aleatorio» (12 portadas en arco, punto blanco, un solo botón de
  vidrio, ~3 s frenando, al azar entre biblioteca y YouTube sin pesos, nunca la misma dos veces, vibra en cada tic,
  fundido con «reducir movimiento», sin red solo biblioteca, suena sola) → Continuar escuchando → Tus artistas
  (constelación) → accesos rápidos (Mezclar, Ecualizador, Estadísticas, Descargas, Red) → Para ti → Tu semana.
  Registro de escucha por día y artista, solo en el dispositivo (`listening_stats.json`), y pantalla Estadísticas.
- **Reproductor inmersivo** (Más opciones → Reproductor inmersivo): degradado del color de la portada, arco de 41
  marcas que se arrastra, letra grande palabra por palabra (solo después de tocar «Letra»), columna de vidrio (me gusta,
  cola, letra, compartir, más), título y artista abajo a la izquierda.
- **PC:** Inicio en dos columnas (ruleta grande; Sonando con vinilo y barras, Tu semana, accesos), panel derecho con
  pestañas Sonando / Letra / Cola, densidad Cómoda/Compacta (Apariencia).
- **Almacenamiento** (Descargas y almacenamiento → Almacenamiento): descargas, caché de audio, portadas y temporales;
  limpia solo caché de audio y temporales, con confirmación. Las descargas nunca se borran desde ahí.
- **Linux compila en verde** en el CI de `v1.0` (16/12, corrida 49830714923): `tool/patch_linux_plugins.dart` (WPE 2.54 y
  punteros sin iniciar de `hotkey_manager_linux`) y `linux/CMakeLists.txt` sin `-Werror`. Sigue con
  `continue-on-error` hasta probar el paquete en una Linux de verdad.
- **AppImage de prueba** (no se publica): `tool/appimage.sh` lo arma tras `flutter build linux`; el CI lo abre 20 s en
  una pantalla virtual (xvfb) y lo deja como artefacto `appimage-de-prueba` (7 días). Primera corrida (49853365489, 16/12): ✅ armado (57 MB) y abierto 20 s. Usa GTK, mpv y WebKit del sistema.
- **PC, listas en columnas** (`lib/widgets/track_columns.dart`): título y artista, álbum y duración con encabezado, en
  playlists y en Canciones de la biblioteca, solo con ventana ancha (≥ 1000 px). El teléfono queda igual.
- **PC, reproductor tipo isla:** la barra de abajo flota como cápsula con tinte de la portada, sombra y la forma de onda.
- **Audio Lab (Etapa 3):**
  - **«Volumen parejo»** (apagado de fábrica), solo baja: música del dispositivo y descargas con el análisis de la onda
    (hasta −18 dBFS, tope −12 dB); **YouTube por streaming** con el dato de volumen que ya manda YouTube en la respuesta
    del reproductor (`loudnessDb`, o `trackAbsoluteLoudnessLkfs` en VISIONOS), sin pedidos extra. Se guarda en
    `yt_audio_info.json` (solo el dispositivo). Entre canciones conserva el nivel anterior hasta saber el nuevo.
  - **Sin silencios entre canciones** (ajuste `gapless`, encendido de fábrica; se apaga solo con mezcla entre
    canciones, temporizador o repetir una): ~12 s antes del final, la siguiente se agrega a la lista del mismo
    reproductor y pasa sin recargar. Locales, descargas, caché y YouTube ya resuelto. En la PC, `prefetch-playlist`.
  - **8D / espacial: no se hizo.** La libavfilter de mpv en la PC no trae los filtros necesarios (`apulsator`, `pan`,
    `stereotools`, probados el 16/12: fallan, y un filtro que falla detiene el audio); en Android no se podía probar hoy.
- **Reproductor inmersivo de fábrica en el teléfono** solo en instalaciones nuevas (sin `settings.json`); quien ya
  eligió conserva su modo. Selector «Tipo de reproductor» (Clásico / Compacto / Inmersivo) en Ajustes → Reproductor.
  Si en el teléfono no convence, se revierte (`firstRunSettings` en `settings_store.dart`).
- **Calidad y Rayos X** (`lib/features/audio_quality/`), todo en el dispositivo:
  - Etiqueta bajo el artista en el reproductor («24-bit / 44,1 kHz», «Opus 148 kbps»), leída de la cabecera
    (FLAC, WAV, Ogg Opus/Vorbis, WebM, MP4/ALAC, MP3) o del formato que mandó YouTube.
  - **Ficha de la pista** (menú de la canción → Ficha de la pista): fuente, formato, bitrate, frecuencia,
    profundidad, canales, duración, tamaño y ubicación.
  - **Rayos X:** espectrograma de 30 s y corte de agudos; con un FLAC dice si parece genuino o hecho desde un
    MP3/AAC. PC: mpv vuelca PCM (estéreo, se promedia a mono en Dart); Android: `pcm` en `kiji/loudness`
    (MediaCodec, sin probar).
- **Pruebas en Windows (16/12, tercera sesión):** automáticas con audio inventado (`audio_lab_test`,
  `rayos_x_test`, `volumen_parejo_test`) y **manuales con música real de la PC** (copias temporales, ya borradas):
  MP3 locales de 128/192/320 kbps, un FLAC hecho desde un MP3 real y dos canciones de YouTube (Opus). La prueba real
  encontró un error que la inventada no mostraba (la mezcla a mono de mpv recortaba y un MP3 parecía llegar a 22 kHz);
  arreglado. **No hay FLAC reales en la PC:** el caso «FLAC genuino» solo se probó con audio inventado.

Falta de la 1.0: «Teléfono sincronizado» (no existe sincronización entre teléfono y PC: hay que diseñarla sin
servidores), 8D/espacial (ver arriba) y todo lo de Android.

## Qué falla hoy

- **Linux** compila, pero nadie lo abrió todavía en una Linux de verdad.
- Nada probado en el teléfono el 16/12 (no estaba conectado). En Windows sí: 1018 pruebas, Audio Lab, Rayos X y la
  0.9.1 con YouTube real.
- Rayos X con MP3 muy saturados: el recorte llena los agudos y el corte sale alto (un FLAC hecho desde uno así podría
  pasar por genuino). Es un límite del método.

## Pendiente en Android (cuando se conecte el teléfono)

- 0.9.1: varias canciones de YouTube seguidas, «Reproduciendo desde», el interruptor del descifrador y que baje el
  solver firmado (serie 2) con la llave nueva.
- 1.0: Inicio (ruleta, constelación, Tu semana), reproductor inmersivo, Almacenamiento, Volumen parejo con música del
  teléfono (que el análisis de `kiji/loudness` no trabe la reproducción) y que la lista del teléfono siga sin columnas.
- 1.0, tercera sesión: sin silencios entre canciones con ExoPlayer (local → local, YouTube → YouTube, descarga →
  YouTube); Volumen parejo con YouTube; reproductor inmersivo de fábrica en una instalación nueva (en emulador: nunca
  `pm clear` en el teléfono) y que una instalación existente conserve su modo; selector «Tipo de reproductor»;
  etiqueta de calidad y ficha de la pista con música del teléfono; Rayos X con el `pcm` de MediaCodec (que no trabe
  ni tarde más de unos segundos) con un FLAC y un MP3.

## Cosas a medias que no son de la 0.9.1 ni de la 1.0 (no se tocan)

- itch.io: borrar las subidas viejas de la 0.8.6 y nombrar las de la 0.9.0 (David).
- SourceForge: confirmar que copió la 0.9.0.
- Carpeta `.vscode/` sin seguimiento en la copia local (no es de Kiji; se deja como está).
