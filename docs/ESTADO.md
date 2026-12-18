# Estado de Kiji (17/12/2026)

Archivo vivo: se actualiza al empezar y al terminar cada sesión larga.

## Dónde quedó todo

- **Publicada:** 0.9.0 (05/12/2026, `master` `65609c6`, etiqueta `v0.9.0`).
- **No habrá 0.9.1 (decisión del 17/12):** todo sale junto en la **1.0.0**. El PR #52 se cerró sin unir («Se incluye en
  la 1.0»); la rama `release/0.9.1` queda de respaldo (no borrarla). `v1.0` ya tiene todos sus arreglos (comprobado el
  17/12: solver, extractor, prueba diaria y `solver/` firmado, idénticos).
- **1.0 en curso:** rama `v1.0` (desde la 0.9.1), versión **1.0.0+18** (sin etiqueta ni release), subida a GitHub, sin
  PR. Ver «1.0» abajo. **Decisión (16/12):** la 1.0 es la versión más grande y la última por un tiempo: todo lo del plan
  entra en ella. Solver firmado: dónde lo busca la app y qué comprobar al publicar, en `docs/SOLVER.md`.
- **Issue #51** (prueba diaria del extractor): **cerrado** por la corrida de prueba del 16/12 en `release/0.9.1`
  (VISIONOS «bloqueo» desde la IP de GitHub + solver ✅ → «aviso»).
- **winget:** PR microsoft/winget-pkgs#490138 (0.8.6) sigue abierto: CLA firmado, `Azure-Pipeline-Passed`,
  `Policy-Test-1.2`, esperando a un moderador de Microsoft desde el 26/11. Nada que hacer de nuestro lado.

## Arreglos de la 0.9.1 (ahora dentro de la 1.0)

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
  - **Sonido 8D (solo Android, apagado de fábrica, sin probar):** en Sonido, con los efectos encendidos. Un
    `DynamicsProcessing` propio (`SoundEffects.kt`, `Spatial8D`) mueve la ganancia de cada oído cada 30 ms: una
    vuelta cada 8 s, solo baja (oído lejano hasta −14 dB, −2 dB «detrás») y suma una sala chica si no hay reverb.
    Compila (APK dev debug). **En la PC no hay forma estable:** la libavfilter de mpv solo trae `equalizer`
    (`apulsator`, `pan`, `stereotools`, `volume`, `biquad` y otros fallan, y un filtro que falla detiene el
    audio); `equalizer` por canal funciona fijo, pero cambiarlo en marcha (`af-command`) no tiene efecto.
- **Reproductor inmersivo de fábrica en el teléfono** solo en instalaciones nuevas (sin `settings.json`); quien ya
  eligió conserva su modo. Selector «Tipo de reproductor» (Clásico / Compacto / Inmersivo) en Ajustes → Reproductor.
  Si en el teléfono no convence, se revierte (`firstRunSettings` en `settings_store.dart`).
- **Calidad y Rayos X** (`lib/features/audio_quality/`), todo en el dispositivo:
  - Etiqueta bajo el artista en el reproductor («24-bit / 44,1 kHz», «Opus 148 kbps»), leída de la cabecera
    (FLAC, WAV, Ogg Opus/Vorbis, WebM, MP4/ALAC, MP3) o del formato que mandó YouTube.
  - **Ficha de la pista** (menú de la canción → Ficha de la pista): fuente, formato, bitrate, frecuencia,
    profundidad, canales, duración, tamaño y ubicación.
  - **Rayos X** (solo archivos del dispositivo y descargas; no en streaming): espectrograma de 30 s y corte de
    agudos; con un FLAC dice si *probablemente* es genuino o viene de un MP3/AAC (nunca lo afirma; la ficha aclara en
    una línea que es una estimación). PC: mpv vuelca PCM (estéreo, se promedia a mono en Dart); Android: `pcm` en `kiji/loudness`
    (MediaCodec, sin probar).
- **Pruebas en Windows (16/12, tercera sesión):** automáticas con audio inventado (`audio_lab_test`,
  `rayos_x_test`, `volumen_parejo_test`) y **manuales con música real de la PC** (copias temporales, ya borradas):
  MP3 locales de 128/192/320 kbps, un FLAC hecho desde un MP3 real y dos canciones de YouTube (Opus). La prueba real
  encontró un error que la inventada no mostraba (la mezcla a mono de mpv recortaba y un MP3 parecía llegar a 22 kHz);
  arreglado. **No hay FLAC reales en la PC:** el caso «FLAC genuino» solo se probó con audio inventado.

- **Etapa 4, Experiencia (16/12, cuarta sesión):**
  - **Modo mini (PC):** botón junto a la cola en la barra de arriba. La ventana pasa a 380×172, siempre encima, sin
    barra de título, con portada, título, onda, anterior/play/siguiente y «Ampliar» (vuelve al tamaño y lugar de antes).
    La app queda debajo sin desarmarse (`lib/features/desktop/mini_mode.dart`).
  - **Isla de música** (teléfono y PC, ajuste en Apariencia, encendida): al cambiar de canción baja una cápsula arriba
    4 s; al tocarla se abre con controles (8 s); tocar el título abre el reproductor. No aparece con el reproductor ni
    la letra abiertos (`lib/widgets/music_island.dart`).
  - **«Tu resumen»** (estilo Wrapped, solo en el dispositivo): semana, mes o año, con historial (meses y años
    anteriores). Tarjetas: minutos, artistas, canciones (con «Escuchar»), tu momento del día y póster para compartir.
    Se abre desde «Tu semana», el acceso «Estadísticas» y la pantalla Estadísticas. El registro guarda canciones y
    horas por día y, pasados 120 días, un resumen por mes (`listening_stats.dart`, `wrapped.dart`).
  - **DJ Kiji** (acceso rápido): mezcla sin servidores con lo que escuchas, en tandas de 3 (tus favoritas, para
    redescubrir, más de tus artistas, algo distinto), nunca el mismo artista dos veces seguidas; anuncia cada tanda
    arriba (`lib/features/dj/dj_kiji.dart`).
  - **Modo auto** (acceso rápido y Más opciones del reproductor): fondo negro, tres botones gigantes, me gusta y salir;
    en horizontal, en fila (`car_mode.dart`).
  - **Logros de escucha** (horas, artistas, días) en Estadísticas, cada uno con póster para compartir; también los
    pósters del resumen. Sin letras.
  - Probado en la app real de Windows: `integration_test/experiencia_test.dart` (tonos inventados) y a mano con 4 MP3
    reales de la PC (copias temporales, borradas) y MONACO de YouTube: isla, DJ Kiji, resumen, modo mini y modo auto.
    Encontró y arregló: avisos desde el Navigator (DJ Kiji y SponsorBlock) que fallaban sin overlay, y desbordes de la
    ventanita al entrar y salir.

- **Música libre en FLAC y servidores (17/12):** `lib/features/remote/`.
  - **Música libre en FLAC** (Biblioteca → Música libre en FLAC): discos del Internet Archive con licencia Creative
    Commons (las seis), CC0 o dominio público; nada más. Solo se consulta al abrir la sección o buscar, sin cuenta.
    Cada disco muestra su licencia con enlace y el de su página. Con FLAC de 24 bits usa solo esos. **Descargar**:
    `<appSupport>/free_music/<identificador>/` con `LICENCIA.txt` (licencia, enlace y página) y el índice con la
    licencia de cada canción; bajada, suena sin red. Algunos nodos del archivo no responden desde algunas redes:
    la carga se corta a los 30 s (`remoteLoadTimeout`) y se salta.
  - **Servidores y carpetas en red** (Biblioteca → Servidores y carpetas en red): Subsonic/Navidrome (token y sal,
    audio original con `format=raw`), WebDAV (credenciales en la cabecera) y **SMB (experimental)**. Antes de guardar
    prueba la conexión; la lista va en `remote/servers.json` **sin contraseñas** y cada contraseña cifrada con
    DPAPI/Keystore (`SecretStore`, `server_<id>`). Las canciones se guardan sin credenciales (se agregan al sonar).
  - Suenan en el reproductor como las demás: también **sin silencios** y con **mezcla entre canciones**.
  - **SMB: experimental.** El código está (`smb_connect`, lectura por partes), pero falta probarlo con un NAS o con
    otra PC de verdad; en esta PC no se pudo armar un servidor SMB de prueba. La app lo marca «(experimental)».
  - Probado en la app real de Windows (`integration_test/servidores_test.dart`, pasos en su encabezado) con un
    Navidrome y un WebDAV (WsgiDAV) locales en `%TEMP%\kiji_servidores` (ya borrados) y música real copiada (4
    canciones pasadas a FLAC, borradas): contraseña mala no se guarda, contraseñas cifradas, WebDAV y Navidrome suenan,
    sin silencios en los dos, mezcla con Navidrome e Internet Archive real (sonar, bajar con licencia y sonar
    desde el dispositivo). Pruebas automáticas: `test/remote_sources_test.dart`. Capturas (solo datos inventados) en
    `kiji-interno\pruebas-1.0\servidores`.

- **Importar desde los archivos que exportan las apps (17/12):** `lib/features/import/data/export_parsers.dart`.
  Spotify «Descargar tus datos» (el .zip o `Playlist1.json`/`YourLibrary.json`: playlists y me gusta), Apple Music
  (`.xml` de «Exportar playlist/biblioteca», `.txt` en UTF-16, `Apple Music Library Tracks.json` de
  privacy.apple.com) y Google Takeout en .zip (cada CSV de `playlists/`). Probado con archivos inventados
  (`test/import_exports_test.dart`); **falta probar con exportaciones reales** de cada servicio.
- **Last.fm (17/12), apagado de fábrica:** Configuración → Cuenta → «Scrobbling a Last.fm», con aviso de qué se manda
  (artista, título, álbum, duración y hora; nada de «Ahora suena»). Autorización en la página de Last.fm; sesión
  cifrada. Clave de la API: **la de Kiji se agrega al compilar** con los secretos `LASTFM_API_KEY` y
  `LASTFM_API_SECRET` de GitHub Actions (`tool/build_defines.dart`, `release.yml`); **David tiene que crear la cuenta
  de API en https://www.last.fm/api/account/create y cargar esos dos secretos** (sin ellos, la app pide la clave
  propia del usuario). Probado contra un Last.fm de mentira (`test/lastfm_test.dart`); **falta probar con Last.fm de
  verdad** (necesita la clave).

Falta de la 1.0: «Teléfono sincronizado» (no existe sincronización entre teléfono y PC: hay que diseñarla sin
servidores), salida bit-perfect por DAC USB en Android (experimental, apagada, oculta si no queda estable; **sin
empezar**: sin teléfono ni DAC no hay cómo comprobar que sea estable, y la idea es usar
`AudioManager.setPreferredMixerAttributes` con `MIXER_BEHAVIOR_BIT_PERFECT`, solo Android 14+) y todo lo de Android.

## Qué falla hoy

- **SMB (experimental):** sin probar con un servidor de verdad (ni en la PC ni en el teléfono).

- **Linux** compila, pero nadie lo abrió todavía en una Linux de verdad.
- Nada probado en el teléfono el 16/12 (no estaba conectado). En Windows sí: 1029 pruebas, Audio Lab, Rayos X, la
  etapa 4 y la 0.9.1 con YouTube real.
- Rayos X con MP3 muy saturados: el recorte llena los agudos y el corte sale alto (un FLAC hecho desde uno así podría
  pasar por genuino). Es un límite del método.

## Pendiente en Android (cuando se conecte el teléfono)

- Arreglos de la 0.9.1 (en la 1.0): varias canciones de YouTube seguidas, «Reproduciendo desde», el interruptor del
  descifrador y que baje el solver firmado (serie 2; solo después de unir `v1.0` a `master`).
- 1.0: Inicio (ruleta, constelación, Tu semana), reproductor inmersivo, Almacenamiento, Volumen parejo con música del
  teléfono (que el análisis de `kiji/loudness` no trabe la reproducción) y que la lista del teléfono siga sin columnas.
- 1.0, tercera sesión: sin silencios entre canciones con ExoPlayer (local → local, YouTube → YouTube, descarga →
  YouTube); Volumen parejo con YouTube; reproductor inmersivo de fábrica en una instalación nueva (en emulador: nunca
  `pm clear` en el teléfono) y que una instalación existente conserve su modo; selector «Tipo de reproductor»;
  etiqueta de calidad y ficha de la pista con música del teléfono; Rayos X con el `pcm` de MediaCodec (que no trabe
  ni tarde más de unos segundos) con un FLAC y un MP3; que «Ver Rayos X» no aparezca con YouTube.
- 1.0, cuarta sesión: **8D con auriculares** (que gire suave, sin clics ni saltos de volumen, que se apague bien y no
  choque con el ecualizador de 10 bandas ni con la reverb elegida; consumo de batería con la pantalla apagada); isla
  de música (arriba, sin tapar la barra de estado ni el recorte de la cámara); modo auto (pantalla completa
  `immersiveSticky`, que al salir vuelvan las barras, en horizontal); avisos de DJ Kiji; «Tu resumen» y compartir
  póster (panel de Android); logros y su póster.

- 1.0, servidores y Música libre (17/12): agregar un Navidrome/WebDAV por la red de la casa (no `127.0.0.1`) y que
  suene con ExoPlayer (WebDAV lleva la cabecera de contraseña: comprobar que ExoPlayer la manda); contraseña cifrada
  con el Keystore (`secrets/server_*.bin`) y que siga después de cerrar Kiji; sin silencios y mezcla con canciones
  del servidor; pantalla apagada (que no se corte); Música libre: buscar, sonar por streaming, bajar un disco
  (avance, cancelar) y sonar en modo avión; portadas de Subsonic en la notificación; SMB contra un NAS o una PC
  con una carpeta compartida (experimental). **Cabeceras sin el proxy de just_audio** (`useProxyForRequestHeaders:
  false`): comprobar en Android el WebDAV y el modo de YouTube «con encabezados» (respaldo de la fuente por pedazos).

## Versión de emergencia (si YouTube rompe VISIONOS antes de la 1.0)

Preparada, **sin publicar**. Solo con el «publica» de David y siguiendo `kiji-release`.

`v1.0` tiene funciones a medio hacer, así que la emergencia **no** se compila desde la punta de `v1.0`: el arreglo se
escribe y se prueba en `v1.0` y se lleva a una rama que sale de `release/0.9.1` (la base de `v1.0`, ya probada en
Windows, con todos los arreglos del extractor).

1. Arreglar en `v1.0` (`lib/features/yt_music/data/yt_clients.dart` y lo que toque), un commit **solo** con el arreglo
   del extractor. Probar: `flutter test test/extractor_fallback_test.dart` y
   `flutter test integration_test/extractor_forms_test.dart -d windows`; también `dart run tool/extractor_pc.dart`.
2. `git switch -c emergencia/0.9.2 origin/release/0.9.1` y `git cherry-pick <commit>`.
3. `dart run tool/version.dart 0.9.2` (queda 0.9.2+19). Notas cortas ES/EN (CHANGELOG, fastlane `19.txt`): los
   arreglos de la 0.9.1 más el de YouTube.
4. Si el arreglo es solo del solver (no de VISIONOS): no hace falta versión. Va como paquete firmado a `master`
   (`docs/SOLVER.md`), pero las apps 0.9.0 no lo bajan: para ellas sigue siendo necesaria la 0.9.2.
5. PR `emergencia/0.9.2` → `master`, CI en verde, «publica» de David → etiqueta `v0.9.2` (release.yml firma y sube),
   Scoop/itch.io como siempre. Al unir, `master` recibe también `solver/` (serie 2).
6. Volver a `v1.0`: `git merge origin/master` y `dart run tool/version.dart 1.0.0` otra vez, para que la 1.0 quede con
   una compilación mayor que la 0.9.2 (+20). Si no, Android no deja actualizar.

## Cosas a medias que no son de la 1.0 (no se tocan)

- itch.io: borrar las subidas viejas de la 0.8.6 y nombrar las de la 0.9.0 (David).
- SourceForge: confirmar que copió la 0.9.0.
- Carpeta `.vscode/` sin seguimiento en la copia local (no es de Kiji; se deja como está).
