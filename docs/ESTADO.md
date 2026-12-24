# Estado de Kiji (24/12/2026)

Archivo vivo: se actualiza al empezar y al terminar cada sesión larga.

## Dónde quedó todo

- **Publicada:** 0.9.0 (05/12/2026, `master` `65609c6`, etiqueta `v0.9.0`).
- **No habrá 0.9.1 (decisión del 17/12):** todo sale junto en la **1.0.0**. El PR #52 se cerró sin unir («Se incluye en
  la 1.0»); la rama `release/0.9.1` queda de respaldo (no borrarla). `v1.0` ya tiene todos sus arreglos (comprobado el
  17/12: solver, extractor, prueba diaria y `solver/` firmado, idénticos).
- **1.0 en curso:** rama `v1.0` (desde la 0.9.1), versión **1.0.0+18** (sin etiqueta ni release), subida a GitHub, con
  el PR borrador #53 hacia `master` (solo para el CI: no unir sin el «publica»). Ver «1.0» abajo. **Decisión (16/12):** la 1.0 es la versión más grande y la última por un tiempo: todo lo del plan
  entra en ella. Solver firmado: dónde lo busca la app y qué comprobar al publicar, en `docs/SOLVER.md`.
- **Issue #51** (prueba diaria del extractor): **cerrado** por la corrida de prueba del 16/12 en `release/0.9.1`
  (VISIONOS «bloqueo» desde la IP de GitHub + solver ✅ → «aviso»).
- **winget:** PR microsoft/winget-pkgs#490138 (0.8.6) sigue abierto: CLA firmado, `Azure-Pipeline-Passed`,
  `Policy-Test-1.2`, esperando a un moderador de Microsoft desde el 26/11. Nada que hacer de nuestro lado.

## Prueba en Android (24/12, EN PAUSA desde las 14:36)

**La 1.0 aún no está lista para «publica».** Lista exacta para seguir, con herramientas y medidas, en `kiji-interno\qa-1.0\android\RETOMAR.md`.

- **Arreglado, con prueba:** 55 problemas, en la sección 6b de `docs/QA-1.0.md`. El más importante: tocar play unos 2 s después de abrir Kiji
  dejaba el reproductor trabado hasta reiniciar la app (`lib/providers/player_opener.dart`). **La 0.9.0 publicada también lo tiene**, en
  Android y en la PC. Comprobado en el teléfono con la 1.0.
- **Bien en el teléfono:** reproducción local, YouTube, descargas y servidores, estilos, estadísticas y logros, letra al 200 %, navegación por
  botones, corte de internet, sincronización por enlace en los dos sentidos y casi 2 horas de música seguidas sin cortes ni crecer la memoria.
- **Issue #54** (extractor): cerrado, falsa alarma (YouTube bloquea los servidores de GitHub). Puede repetirse en `master` hasta unir la 1.0.
- **Falta:** una ronda completa del emulador con el código final, 0.9.0 contra 1.0, 30 min con la pantalla apagada, la columna Android de
  `QA-1.0.md`, QR y auriculares con David, la instalación en la Kiji normal y los instaladores finales.

## Auditoría completa en Windows (22/12, segunda sesión)

Inventario y resultado de cada elemento en **`docs/QA-1.0.md`**. La columna **Android** está vacía: se llena en la próxima
sesión con las mismas pruebas, en Kiji Dev.

- Se tocó cada botón, interruptor, deslizador y campo de cada pantalla en la app real (`tool/qa_windows.dart controles`), se
  probaron las funciones de punta a punta y los casos difíciles (`integracion`) y se revisaron 35 combinaciones de ventana,
  estilo, tema, idioma y tamaño de texto (`visual`).
- Los problemas encontrados están arreglados, con la prueba que cuida cada uno, en la sección 6 de `QA-1.0.md`.
- **Sin probar en Windows:** SMB contra un servidor real, sincronización con un teléfono real, cuentas reales (YouTube,
  Last.fm, ListenBrainz, Gemini) y todo lo que solo existe en Android.
- Las compilaciones de prueba de `archivos-de-prueba\` (abajo) son **anteriores** a estos arreglos.

## Sesión del 22/12: identidad, pulido y lanzamiento

**Parte A, Identidad (los 5 puntos hechos):**

1. **Estilos** Marea, Recorte, Consola y Tocadiscos, y «Tema en vivo».
2. **Tienda de estilos** (`.kijitheme`, catálogo en `themes/` de `master`: aparece al unir `v1.0`).
3. **Paquetes de íconos y widgets** Portada, Controles y Racha (Android, sin probar en teléfono).
4. **Sincronización teléfono–PC** (`lib/features/phone_sync/`): red local, cifrada (AES-256-GCM), sin nube. Se empareja con
   un QR o un código de 36 caracteres. Suma, nunca borra; una playlist cambiada en los dos equipos se queda con la más
   reciente. Kiji **no pide la cámara**: el QR se lee con la cámara del teléfono, y si no abre el enlace se escribe el
   código. Probada entre dos equipos simulados en la misma PC; falta con un teléfono de verdad.
5. **Mecánico del solver** (`.github/workflows/mecanico.yml`): si el solver falla, prueba el yt-dlp/ejs nuevo y abre un PR
   **sin firmar**. Pasos para firmarlo en `docs/MANTENIMIENTO.md`. Corre recién cuando esté en `master`.

**Parte B, pulido en Windows:** recorrido automático de toda la app real (`integration_test/recorrido_test.dart`) con datos
inventados. Encontró y se arregló: el reproductor inmersivo se desbordaba en pantallas bajas (también en teléfonos de
360 × 800), botones de playlist cortados, la ficha de la pista con rutas largas, «Música libre» que abría con grabaciones
que no son música, botones de menos de 48 px. Migración desde la 0.9.0 con datos creados por el código de la 0.9.0
(`test/migracion_10_test.dart`). Accesibilidad de las pantallas nuevas: `test/accesibilidad_10_test.dart`. Rendimiento:
`docs/RENDIMIENTO_1.0.md`.

**Parte D, lanzamiento:** changelog, «Qué hay de nuevo», README, privacidad, `docs/lanzamiento-1.0.md` (textos de cada
tienda), `docs/MANTENIMIENTO.md` y capturas oficiales (canciones y portadas inventadas) en `kiji-interno\lanzamiento-1.0\`.

**Probado el 22/12 en Windows:** recorrido de 16 escenarios (ventana mínima a grande, claro/oscuro, los estilos, ES/EN, sin
internet, usuario nuevo): 0 errores. Música real en copias temporales (4 MP3): escaneo, saltos, sin silencios, mezcla y Rayos X.
Solver firmado: se acepta la serie 2 y se rechaza uno manipulado. YouTube: 4 formas funcionan 20 de 20. `flutter analyze` limpio y
1244 pruebas en verde. **No repetido hoy:** Navidrome, WebDAV y SMB (probados el 17/12; SMB sigue experimental).
**Sin instalar:** el instalador de la 1.0 se compiló, pero no se corrió, para no tocar la Kiji instalada en la PC.

**Archivos compilados sin publicar** (Actions, Release `51110884536` a mano, código `d5dea70`), copia en
`kiji-interno\lanzamiento-1.0\archivos-de-prueba\`:

| Archivo | Dónde |
|---|---|
| `Kiji-Player-1.0.0.apk` (universal), `-arm64-v8a`, `-armeabi-v7a`, `-x86_64` | `apk\` (firma `CN=Kiji Player`, `4734c315…`) |
| `Kiji_Player_1.0.0_Windows_Setup.exe` | `windows\` |
| `Kiji_Player-x86_64.AppImage` (de prueba, no va en la release) | `appimage\` |

Son de prueba: los que se publican los compila de nuevo `release.yml` al subir la etiqueta. Correr Release a mano no publica,
pero al terminar vuelve a generar la página de descarga desde `master`.

## Publicar la 1.0 (checklist, solo con el «publica»)

1. **Antes:** la Parte C (teléfono) probada, o la decisión de publicar sin ella. CI de `v1.0` en verde.
   Si se publica otro día: cambiar `kijiBuildDate` en `lib/version.dart` (se ve en «Acerca de»). No usar `tool/version.dart`: subiría la compilación a 19.
2. GitHub → Settings → Actions → General → marcar **«Allow GitHub Actions to create and approve pull requests»**.
3. PR #53: quitar «BORRADOR (no unir)» del título, *Ready for review*, y unirlo a `master` con *Merge*.
4. **Solver en `master`:** abrir
   `https://raw.githubusercontent.com/kijiplayer/kiji-player/master/solver/solver.json` (debe verse la serie 2) y correr
   `dart run tool/solver_sign.dart verify`. Lo mismo con `master/themes/catalog.json` (catálogo de estilos).
5. **Etiqueta:** `git switch master; git pull; git tag v1.0.0; git push origin v1.0.0`. `release.yml` tarda unos 30 minutos.
6. **Comprobar la release:** 4 APK + `Kiji-Player.apk` + `Kiji-Player-arm64.apk`, 2 instaladores y `SHA256SUMS.txt`; que sea
   *Latest*; firma `CN=Kiji Player`, huella `4734c315…`. Linux no va (`PUBLICAR_LINUX: 'false'` en `release.yml`).
7. **Notas:** pegar arriba el texto de `docs/lanzamiento-1.0.md` §1.
8. **Página:** se actualiza sola al terminar Release (si no: Actions → Pages → *Run workflow*). Mirar también `/privacy/`.
9. **Obtainium:** nada que subir; comprobar que ve la 1.0.0.
10. **Scoop:** Excavator lo actualiza en unas 4 horas (o a mano: Actions en `scoop-kiji`).
11. **itch.io:** `cd C:\Users\User\kiji-interno\tiendas; .\itch_subir.ps1 1.0.0`, y pegar la descripción nueva.
12. **winget:** `wingetcreate update KijiPlayer.KijiPlayer --version 1.0.0 --urls <URL del instalador> --submit`. Si la 0.8.6
    sigue sin aceptarse (PR #490138), actualizar ese PR a la 1.0.0 en vez de abrir otro.
13. **SourceForge:** mirar que copió la release; si no, subir los archivos. Actualizar textos y capturas.
14. **Uptodown (opcional):** textos en `docs/lanzamiento-1.0.md` §7.
15. Actions → «Mecánico del solver» → *Run workflow* una vez, para ver que corre.
16. En Kiji 1.0 instalada: una canción de YouTube, y Configuración → Privacidad → Salud del Extractor.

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
  cifrada. **Solo con la clave de API propia del usuario** (decisión del 17/12: Kiji no trae clave ni usa secretos);
  la pantalla explica los pasos para crearla. Probado contra un Last.fm de mentira (`test/lastfm_test.dart`); falta
  probar con Last.fm de verdad (con una clave propia).

Falta de la 1.0: salida bit-perfect por DAC USB en Android (**sin empezar**: sin teléfono ni DAC no hay cómo comprobar que
sea estable; la idea es `AudioManager.setPreferredMixerAttributes` con `MIXER_BEHAVIOR_BIT_PERFECT`, solo Android 14+) y
probar todo lo de Android. No bloquea la publicación: no se anuncia en ningún lado.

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

- 1.0, identidad (22/12): **sincronizar** con la PC (QR con la cámara del teléfono, código escrito, enlace `kiji://sync` con
  Kiji cerrada y abierta, que vuelva a sincronizar al abrir, y que diga algo claro sin Wi‑Fi); los siete estilos;
  widgets Portada, Controles y Racha; paquetes de íconos; tienda de estilos e instalar un `.kijitheme`; bienvenida de 6
  pantallas; actualizar desde la 0.9.0 instalada sin perder nada; reproductor inmersivo en una pantalla de 360 × 800.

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
