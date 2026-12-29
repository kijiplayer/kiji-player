# Estado de Kiji (29/12/2026)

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

## Rediseño de Biblioteca, Playlist y Buscar (29/12)

Elegido por David en `kiji-interno\diseno-1.0\` y construido en `v1.0`. Capturas de todos los estilos y tamaños en `kiji-interno\qa-1.0\rediseno\capturas\`
(se rehacen con `test/capturas_rediseno_test.dart`).

- **Playlist:** `track_collection_view.dart` + `collection_header.dart` (también Me gusta y las listas inteligentes). La cabecera de cada una, su orden y
  cuándo se abrió se guardan en `playlist_looks.json`: solo en el dispositivo, no van en la copia ni en la sincronización.
- **Buscar:** `search_screen.dart`, `suggestions_panel.dart` y `lib/features/discover/` (Sorpréndeme, ánimos, géneros con dibujos hechos en código).
  Las sugerencias mandan a YouTube lo mismo que ya mandaba la búsqueda; «Tendencia» sale de sus listas de éxitos, sin cuenta.
- **Biblioteca:** `library_home.dart`, `library_shelves.dart` y `library_playlists.dart`; el filtro y «sin repetidas» en `domain/library_playlists.dart`.
- **Mini-reproductor:** Me gusta, anterior, pausa, siguiente y la barra fina. «Agregar a playlist» pasó a mantener presionado.

Decisiones tomadas sin preguntar, para revisar:
- «Recientes» en una playlist es lo que se escuchó hace poco; el orden de fábrica es el de la playlist. Reordenar y quitar están en «…».
- En la Biblioteca, sin música del dispositivo el acceso «Artistas» pasa a ser «Canciones» (los artistas salen de esa música). Lo demás está en «Más».
- En la Estantería cada portada lleva su nombre debajo: la referencia no los tenía, pero dos portadas parecidas no se distinguían.
- La Estantería se sugiere desde 12 playlists, una sola vez.
- Una playlist se oculta por repetida solo si tiene el mismo nombre y las mismas canciones que su par de YouTube Music. Si difieren en algo, se ven las dos.
- «Según tu momento» usa la hora del dispositivo. Sin conexión, Sorpréndeme elige de tu música.
- Las capturas públicas de `lanzamiento-1.0\` muestran las pantallas viejas: hay que rehacer las de Biblioteca, Playlist y Buscar.
- 29/12/2026: Sorpréndeme con filtros guardados, canal Estable / Beta (la 1.0 sale como final) y plan de `docs/KIJI-WIDGETS.md` (sin programar).
- Por arreglar: textos grises del reproductor poco legibles cuando la portada da un fondo claro (visto en el teléfono).

## Prueba en Android (23 a 25/12, EN PAUSA)

**29/12:** arreglado que YouTube se quedara cargando en Android (sesión anónima rechazada); filas 68 a 70 de `docs/QA-1.0.md`.

**La 1.0 aún no está lista para «publica».** Lo que falta, según dónde se puede hacer:

**(a) En un emulador o en la nube** (`.github/workflows/qa-android.yml`)
- [ ] Revisión visual completa con el código final: vertical y horizontal, los siete estilos, claro y oscuro, letra grande.
- [ ] Casos difíciles, efectos de sonido, gestos, mezcla, sin silencios, descargas, traducción, recorrido y «quieto», en Android 10, 12 y 14.
- [x] SMB contra servidores de verdad (Samba y Windows), con el cliente nuevo, también dentro de la app en Android y en la PC.
- [x] 0.9.0 contra 1.0: arranque, memoria, CPU y fluidez (`docs/RENDIMIENTO_1.0.md`).
- [ ] Que al abrir no aparezca el estilo de fábrica.
- [ ] Que con el reproductor sonando no salga «Impeller validation» en el registro.
- [x] Instaladores finales de `release.yml` (sin publicar): Release `52531750049`, código `2ff60c0`, en `kiji-interno\lanzamiento-1.0\instaladores\`.
  El AppImage es de la corrida `52534250336` (`691890a`: mismo código de la app, con sus librerías de respaldo arregladas).

**(b) Con el celular de verdad**
- [ ] Instalar la Kiji Dev final (`adb install -r`, respaldo antes) y mirar Inicio, reproductor y hojas.
- [ ] Al abrir, que no aparezca el estilo de fábrica (grabar una apertura).
- [ ] 30 minutos con la pantalla apagada, sin cortes.
- [ ] Notificación, pantalla de bloqueo y widgets con la versión final.
- [ ] Actualizar la Kiji normal de la 0.9.0 a la 1.0 firmada y ver que conserva todo (solo si lo demás está limpio).

**(c) Con David presente** (15 a 20 minutos). Lo que puede probar solo, sin la PC, está en `docs/PRUEBAS-DAVID.md`.
- [ ] Escanear el QR de la sincronización.
- [ ] Auriculares Bluetooth: se pausa al desconectar y sigue al volver.
- [ ] Escuchar: 8D y tres canciones (bajos, muy fuerte, dos de volumen distinto).
- [ ] Salida bit-perfect con un DAC USB, si tiene uno. Sin esa prueba queda oculta.

Resultado de cada elemento en la columna Android de `docs/QA-1.0.md`; los problemas y la prueba que cuida cada uno, en su sección 6b (66, todos
arreglados). Las mismas pruebas se repiten con `dart run tool/qa_android.dart compilar|controles|visual|integracion` (solo en emuladores).

- **El más importante:** tocar play apenas se abre Kiji podía dejar el reproductor trabado hasta reiniciar la app (`lib/providers/player_opener.dart`).
  **La 0.9.0 publicada también lo tiene**, en Android y en la PC. Comprobado en un teléfono con la 1.0: 11 de 11.
- **Emuladores (Android 10, 12 y 14):** cada control de cada pantalla (77 pantallas y hojas, sin errores), ventanas, estilos, idiomas y tamaños de texto,
  casos difíciles, sonido medido en la señal, YouTube, descargas, descifrador firmado, permisos negados, llamadas y widgets.
- **Teléfono:** reproducción, YouTube, descargas, servidores, estilos, estadísticas, sincronización por enlace y casi 2 horas de música sin cortes.
- **Issue #54** (extractor): cerrado, falsa alarma (YouTube bloquea los servidores de GitHub). Puede repetirse en `master` hasta unir la 1.0.
- **Sin probar:** Last.fm, ListenBrainz y Gemini con cuentas reales, Android Auto en un auto y bit-perfect por DAC USB (oculto, no se anuncia).

## Auditoría completa en Windows (22/12, segunda sesión)

Inventario y resultado de cada elemento en **`docs/QA-1.0.md`**.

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
pero al terminar vuelve a subir la página de descarga desde `master`, sin cambios (deja de pasar al unir `v1.0`: `pages.yml`).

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
   *Latest*; firma `CN=Kiji Player`, huella `4734c315…`. Linux va como beta: `Kiji_Player_1.0.0_Linux_x86_64.AppImage` y su copia
   `Kiji-Player-Linux-x86_64.AppImage` (el nombre fijo que usa la página).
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
- **Linux (beta), 26/12:** un solo archivo AppImage con GTK, mpv y la bandeja adentro. Se compila en Ubuntu 22.04
  (`.github/actions/linux`, `tool/appimage.sh`) para que abra en distribuciones de 2022 en adelante, y se prueba en contenedores de
  Ubuntu 22.04 y 24.04, Debian 12 y Fedora con pantalla y sonido virtuales (`tool/qa_linux.sh`, `qa-pc.yml`). Sin WebView
  (`hasWebView`): por eso no hay inicio de sesión, traducción, sincronización con el teléfono ni descifrador en esa forma. Las contraseñas de los
  servidores no se recuerdan (no hay almacén cifrado). Falta que alguien lo use en un escritorio de verdad.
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
  - **Sonido 8D (Android y Windows, apagado de fábrica):** en Sonido, con los efectos encendidos. Un
    `DynamicsProcessing` propio (`SoundEffects.kt`, `Spatial8D`) mueve la ganancia de cada oído cada 30 ms: una
    vuelta cada 8 s, solo baja (oído lejano hasta −14 dB, −2 dB «detrás») y suma una sala chica si no hay reverb.
    **En Windows** (26/12) no pasa por mpv, que no tiene cómo: `windows/runner/spatial_audio.cpp` mueve el volumen de cada
    oído de la propia Kiji en el mezclador de Windows cada 20 ms. Medido en la nube grabando la salida: gira, sin chasquidos ni
    cortes, y al apagarlo o cerrar los dos oídos quedan iguales (`tool/qa_ocho_d.py`). En Linux no aparece.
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
  - **Isla de música** (teléfono y PC, ajuste en Apariencia, encendida): en el teléfono está siempre junto a la cámara mientras haya algo en la cola
    (29/12/2026); se estira al cambiar de canción y se abre con controles y progreso. No sale en el reproductor girado ni en el modo auto. En la PC ancha
    aparece solo al cambiar de canción (`lib/widgets/music_island.dart`).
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
    audio original con `format=raw`), WebDAV (credenciales en la cabecera) y **SMB** (Windows, NAS, Samba). Antes de guardar
    prueba la conexión; la lista va en `remote/servers.json` **sin contraseñas** y cada contraseña cifrada con
    DPAPI/Keystore (`SecretStore`, `server_<id>`). Las canciones se guardan sin credenciales (se agregan al sonar).
  - Suenan en el reproductor como las demás: también **sin silencios** y con **mezcla entre canciones**.
  - **SMB (26/12):** cliente propio en `lib/features/remote/data/smb2/` (SMB 2, NTLMv2, con firma). El anterior (`smb_connect`)
    entregaba bytes dañados y no servía con Windows. Probado en la nube con servidores de verdad (`qa-pc.yml`): Samba de fábrica, con firma
    obligatoria y con SMB 2.0.2; 3000 archivos, clave mala, saltos, y el servidor reiniciado a mitad de la canción.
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

- **Salida bit-perfect por DAC USB (26/12), oculta:** hecha (`BitPerfect.kt`, `lib/features/bit_perfect/`; Android 14 o más nuevo, 16 bits
  estéreo), apagada de fábrica y con su aviso. Solo aparece en Kiji Dev con un DAC conectado, porque nadie la probó todavía con uno. Al
  comprobarla: quitar `isDevBuild` de `dacOutputProvider` y pasar `MODIFY_AUDIO_SETTINGS` al manifiesto principal. No se anuncia.

## Qué falla hoy

- **Linux (beta):** probado solo en contenedores con pantalla virtual, no en un escritorio de verdad.
- Rayos X con MP3 muy saturados: el recorte llena los agudos y el corte sale alto (un FLAC hecho desde uno así podría
  pasar por genuino). Es un límite del método.

## Pendiente en Android

Lo hecho y lo que falta, arriba y en `docs/QA-1.0.md`. Además, solo después de unir `v1.0` a `master`:
que la app baje el solver firmado de `master` y que la tienda de estilos muestre el catálogo.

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
