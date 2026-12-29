# QA de Kiji 1.0

Todo lo que se puede tocar o ver en Kiji 1.0, pantalla por pantalla, con la app real. Primera pasada: **Windows, 22/12/2026**.
Segunda: **Android, 23 al 25/12/2026**, en un teléfono con Android 16 y en emuladores con Android 10, 12 y 14.

- **1434 elementos** tocables en **76 pantallas, hojas y secciones** (más los de adentro de cada una).
- ✅ funciona · ⚠️ revisar · ❌ falla · — no aplica en esa plataforma.
- Todos los datos son inventados (canciones, artistas y letras). La música real se probó con copias temporales, sin anotar títulos.

## Cómo repetirlo

En Windows (compila una vez y reparte las pantallas entre varios procesos; no toca los datos de la Kiji instalada):

```
dart run tool/qa_windows.dart controles     # toca todo y anota qué cambió
dart run tool/qa_windows.dart visual        # 35 combinaciones de tamaño, estilo, tema, idioma y texto, con capturas
dart run tool/qa_windows.dart integracion   # funciones de punta a punta
```

`--solo inicio,cola` limita a unas pantallas; los resultados y las capturas quedan en la carpeta `QA_SALIDA`.

En Android es igual, pero **solo en emuladores** (en un teléfono, estas pruebas borran los datos de la app). Reparte el trabajo
entre los que estén abiertos:

```
dart run tool/qa_android.dart compilar                      # el APK de pruebas, una vez
dart run tool/qa_android.dart controles
dart run tool/qa_android.dart visual
dart run tool/qa_android.dart integracion --solo casos_dificiles,quieto,translation
```

En el teléfono, a mano y en Kiji Dev (skill `kiji-telefono`): llamadas, audífonos, Bluetooth, widgets y pantalla apagada.

«Notas» dice qué cambió en Windows: `cambia de pantalla`, `guarda datos`, `reproducción`, `ajuste`,
`abre una hoja o un diálogo`, `cambia lo que se ve`.

## 1. Atajos de teclado

| Atajo | Qué hace | Windows | Android | Notas |
|---|---|---|---|---|
| Espacio | Reproducir o pausar | ✅ | ✅ | No actúa mientras se escribe. Android: teclado conectado al teléfono |
| ← / → | Retroceder o adelantar 5 s | ✅ | ✅ | |
| ↑ / ↓ | Volumen ±10 % | ✅ | — | En el teléfono mueven la selección; el volumen es el de Android |
| Teclas multimedia | Reproducir/pausar, siguiente, anterior | ✅ | ✅ | En Android, también las del auricular |
| Ctrl+K (⌘K) | Ir al buscador desde cualquier pantalla | ✅ | ✅ | No salta la bienvenida; nada en modo mini |
| Esc | Salir de la selección, de la letra o del reproductor a pantalla completa | ✅ | ✅ | |
| Ctrl+A | Elegir todas, con la selección abierta | ✅ | ✅ | |
| Ctrl+clic / Shift+clic | Elegir una o un tramo | ✅ | — | |
| ← / → en «Tu resumen» | Pasar de tarjeta | ✅ | ✅ | |
| Atajos globales (Ctrl+Alt+…) | Controlar con Kiji en segundo plano | ✅ | — | Apagados de fábrica. El registro en Windows se simuló para no quitarle teclas a otros programas |

## 2. Gestos

| Gesto | Dónde | Windows | Android | Notas |
|---|---|---|---|---|
| Clic derecho | Canciones, álbumes, artistas, resultados, presets | ✅ | — | Abre el mismo menú que mantener |
| Mantener presionado | Canciones, playlists, letra, momentos, teatro, tarjetas de Inicio | ✅ | ✅ | |
| Arrastrar la manija | Cola, playlist, fuentes de letras | ✅ | ✅ | |
| Deslizar a la izquierda | Cola: quitar | ✅ | ✅ | |
| Arrastrar | Onda, arco del reproductor inmersivo, deslizadores | ✅ | ✅ | |
| Deslizar hacia arriba | Reproductor: abre la letra | ✅ | ✅ | No debe chocar con el gesto de inicio de Android. Comprobado: Android solo actúa en el borde de abajo |
| Deslizar hacia abajo | Cerrar el reproductor y las hojas | ✅ | ✅ | |
| Tirar para actualizar | Inicio, Biblioteca | ✅ | ✅ | En la PC hay botón para lo mismo |
| Sacudir | Reacciones de teatro | — | ✅ | Solo teléfono |

## 3. Funciones de punta a punta

| Función | Windows | Android | Prueba y notas |
|---|---|---|---|
| Música local (MP3, M4A, FLAC, WAV) | ✅ | ✅ | `musica_real`: 7 archivos reales copiados; suenan, saltan y mezclan. Android: `sonido_real`, con música libre de verdad |
| YouTube Music sin cuenta | ✅ | ✅ | `app_0_9_1`, `extractor_playback`, `extractor_forms`, con internet. Android: `extractor_playback` y a mano |
| Descargas y letra junto a la canción | ✅ | ✅ | `download_engines`, `descarga_con_letra`. También una descarga dañada y una cortada a la mitad |
| Internet Archive (FLAC libre) | ✅ | ✅ | `servidores`: busca, muestra licencia y suena |
| Servidores: Navidrome/Subsonic y WebDAV | ✅ | ✅ | `servidores`, contra servidores locales |
| Servidores: SMB | ⚠️ | ⚠️ | Sin probar con un servidor SMB de verdad (experimental) |
| Cola, aleatorio, repetir, vaciar | ✅ | ✅ | `casos_dificiles`, `gestos` |
| Mezcla entre canciones y sin silencios | ✅ | ✅ | `crossfade`, `audio_lab`. Android: `crossfade`, `sin_silencios` |
| Volumen parejo | ✅ | ✅ | `volumen_parejo`. Android: `efectos_android`, `sonido_real` |
| Ecualizador, bajos, velocidad y tono | ✅ | ✅ | `sonido_pc`. 8D en Windows: `ocho_d`, medido en la salida. Reverb y distorsión: solo Android. Android: `efectos_android`, medido en la señal |
| Ficha y Rayos X | ✅ | ✅ | `rayos_x`: distingue un FLAC real de uno hecho desde MP3. Android: a mano, con los dos |
| Letras: fuentes, karaoke, pantalla completa, desfase | ✅ | ✅ | `controles`, con letra inventada |
| Traducción en el dispositivo | ✅ | ✅ | `translation`, `webview_largo`. En Android hace falta un WebView de 2021 o más nuevo |
| Traducción con Gemini | ⚠️ | ⚠️ | Pantallas y avisos ✅; sin llamada real (hace falta una clave personal) |
| Ruleta, DJ Kiji, Tu resumen, logros, pósters | ✅ | ✅ | `experiencia`, `controles` |
| Siete estilos, tema en vivo, tienda de estilos | ✅ | ✅ | `identidad`. Android: `visual` |
| Fondos: imagen y video | ✅ | ✅ | `fondo_video_pc`. Android: a mano |
| Ícono a juego | ✅ | ✅ | `app_icon`. Android: a mano |
| Modo mini | ✅ | — | `experiencia` |
| Isla de música, modo auto | ✅ | ✅ | `experiencia` |
| Sincronizar con el teléfono | ⚠️ | | Pantallas y servidor en la PC ✅ (pruebas automáticas); falta con un teléfono de verdad |
| Importar playlists (archivo y enlace) | ✅ | ✅ | `controles` y pruebas automáticas. Una de 200 canciones por enlace y una .m3u8 |
| Copia de seguridad: hacer, restaurar, carpeta | ✅ | ✅ | `backup_folder` |
| Buscador y Ctrl+K | ✅ | ✅ | `casos_dificiles` |
| Bienvenida, Personaliza Kiji, Qué hay de nuevo | ✅ | ✅ | `controles`, `recorrido`. Android: también en una instalación nueva |
| Descifrador firmado y su reserva | ✅ | ✅ | `solver_firmado`: rechaza uno manipulado |
| Sesión de YouTube, Last.fm y ListenBrainz | ⚠️ | ⚠️ | Pantallas ✅; sin cuentas reales. Android: sincronizar con YouTube Music sí, con una cuenta real |
| Inicio con Windows, navegador, selector de archivos, compartir | ✅ | — | Simulados: se comprobó qué se pide, sin tocar la PC |
| Widgets, notificación, audífonos, batería, Android Auto | — | | Solo Android |
| Pausar al silenciar, retomar con Bluetooth, vibrar | — | | Solo Android (en la PC ya no se muestran) |

## 4. Casos difíciles

| Caso | Windows | Android | Notas |
|---|---|---|---|
| Sin internet | ✅ | ✅ | `recorrido` y `controles` |
| Biblioteca vacía | ✅ | ✅ | Todas las pantallas |
| 5.000 canciones | ✅ | ✅ | Se desplaza sin trabarse |
| Títulos larguísimos, emojis, árabe, combinados, en blanco | ✅ | ✅ | |
| Cambiar de canción muy rápido | ✅ | ✅ | Suena la última elegida |
| Cerrar y abrir a mitad de una canción | ✅ | ✅ | Vuelve al mismo segundo, en pausa |
| Archivo dañado, vacío o borrado en la cola | ✅ | ✅ | Avisa y sigue con la siguiente |

## 5. Visual

78 pantallas × 35 combinaciones: ventanas mínima (360×560), 800×600, 1280×720, 1920×1080 y 2560×1440; los siete estilos; claro y
oscuro (el tema claro solo existe en Nocturne); español e inglés; texto al 100 % y al 130 %. Se busca texto cortado, encimado o
fuera de la ventana, y se miran las capturas.

| Revisión | Windows | Android | Notas |
|---|---|---|---|
| Nada cortado, encimado ni fuera de la ventana | ✅ | ✅ | |
| Estilos, tema claro y acentos legibles | ✅ | ✅ | Contraste 4,5:1 (`style_test`, `selected_contrast_test`). En las hojas de vidrio, `hoja_contraste_test` |
| Texto al 130 % | ✅ | ✅ | |

## 6. Problemas encontrados y arreglados (Windows)

| # | Problema | Prueba que lo cuida |
|---|---|---|
| 1 | Un archivo dañado, vacío o borrado dejaba la cola detenida | `casos_dificiles` |
| 2 | Ctrl+K solo funcionaba en la pantalla principal | `desktop_test`, `casos_dificiles` |
| 3 | El arco del reproductor inmersivo no se podía arrastrar por los costados | `qa_controles_test` |
| 4 | La duración pasaba por 0:00 al cambiar de canción | `casos_dificiles` |
| 5 | El volumen se perdía al vaciar la cola | `casos_dificiles` |
| 6 | Modo mini desbordado 30 px con «Marcar en la onda» | `accesibilidad_10_test` |
| 7 | Borrar registros e informes no actualizaba la pantalla (dos lugares) | `errores_silenciosos_test` |
| 8 | Last.fm: «Guardar» no hacía nada sin las dos claves | `qa_controles_test` |
| 9 | Registro: el nombre de usuario de Windows en rutas con espacios | `reports_test` |
| 10 | Registro: títulos de canciones y texto de las búsquedas | `reports_test` |
| 11 | Seis errores que no quedaban en el registro | `errores_silenciosos_test` |
| 12 | Diez botones sin acción para el lector de pantalla | `accesibilidad_10_test` |
| 13 | Botones pegados a su fila para el lector de pantalla | `accesibilidad_10_test` |
| 14 | Colores de acento, playlist y canción sin nombre ni estado | `qa_controles_test` |
| 15 | mpv dejaba dos errores en el registro por cada canción | — |
| 16 | «Agregar servidor» se desbordaba en la ventana mínima | `ventana_minima_test` |
| 17 | Títulos de pantallas cortados con «…» en la ventana mínima | `ventana_minima_test` |
| 18 | «Reproducir», «Aleatorio», el temporizador, el buscador y otros botones cortados | `qa_windows visual` |
| 19 | Letra a pantalla completa con tema claro: botones invisibles | `lyrics_fullscreen_test` |
| 20 | Reproductor a 1280×720: los botones de abajo quedaban cortados | `ventana_minima_test` |
| 21 | Panel de la cola: los títulos no se leían | `gestos` |
| 22 | Barra lateral: «Configuración» partida y desborde de 2 px con letra grande | `qa_windows visual` |
| 23 | Tu racha: el mes no entraba en la pantalla en ventanas grandes | `ventana_minima_test` |
| 24 | Botones verdes en Papel y celestes en Recorte, ajenos al estilo | `selected_contrast_test` |
| 25 | Cuenta: el texto quedaba en una tira al lado del botón | `qa_windows visual` |
| 26 | Tarjeta de YouTube Music pegada a los bordes en Playlists | `qa_windows visual` |
| 27 | Tres ajustes que en la PC no hacían nada | `ventana_minima_test` |
| 28 | «Calculadas en tu teléfono», también en la PC | — |
| 29 | Dos pruebas mal hechas: una escribía en los datos reales y otra usaba archivos que no existían | `translation`, `crossfade` |
| 30 | Temporizador, «En un momento exacto»: «−5 s» en 0:00 y «+5 s» al final se veían activos y no hacían nada | `sleep_timer_moment_test` |
| 31 | Colores de acento y de la canción: sin nombre para el lector de pantalla (salió al arreglar otro punto) | `qa_controles_test` |

## 6b. Problemas encontrados y arreglados (Android)

| # | Problema | Prueba que lo cuida |
|---|---|---|
| 1 | Los servidores propios por HTTP (Navidrome, WebDAV en casa) no conectaban: Android bloqueaba el tráfico sin cifrar | `android_manifest_test` |
| 2 | La isla de música, aun escondida, gastaba batería dibujando | `experiencia` |
| 3 | Ecualizador: al desplazar la pantalla se movían las bandas | `sound_screen_test` |
| 4 | El sonido 8D anulaba el ecualizador y Volumen parejo (compiten por el mismo efecto del sistema) | `sound_screen_test`, `efectos_android` |
| 5 | Una descarga se perdía si Kiji se cerraba a mitad | `downloads_test` |
| 6 | Sin silencios: la duración mostrada era la de la canción anterior | `sin_silencios` |
| 7 | Almacenamiento contaba dos veces la caché de audio y no contaba los idiomas de traducción | `storage_screen_test` |
| 8 | Reproductor inmersivo: faltaban Sonido, temporizador, momento, playlist y ficha | `controles` |
| 9 | Playlist, Descargadas, ficha y Tu resumen cortados con el teléfono en horizontal | `playlist_screen_test`, `wrapped_test` |
| 10 | Letra del sistema al 200 %: tarjetas y botones que se salían | `letra_grande_android_test` |
| 11 | La barra de la notificación avanzaba a 1× con otra velocidad puesta | `media_notification_test` |
| 12 | Al pasar canciones rápido se pedía la letra de todas y LRCLIB frenaba a Kiji | `lyrics_word_race_test` |
| 13 | Pantalla dividida: el mini-reproductor se desbordaba 12–52 px | `letra_grande_android_test` |
| 14 | Tableta con teclado abierto: Buscar se desbordaba | `letra_grande_android_test`, `casos_dificiles` |
| 15 | Si YouTube frena las búsquedas, el aviso le echaba la culpa a la conexión | `search_screen_test` |
| 16 | «Estadísticas» abría «Tu resumen»: la semana, los logros y los artistas del mes no tenían entrada | `inicio_accesos_test` |
| 17 | La tarjeta de racha y la frase del día no se mostraban, aunque sus interruptores seguían en Ajustes | `inicio_accesos_test` |
| 18 | «En 1 días», «1 horas de música» y parecidos | `inicio_accesos_test` |
| 19 | Tus artistas: nombres tapados por el círculo de al lado | `home_v1_test` |
| 20 | Los archivos de un servidor sin datos contaban al servidor como artista | `home_v1_test` |
| 21 | Selector de íconos: el lector de pantalla leía nombres internos | `app_icon_test` |
| 22 | El logo era un cuadro negro en Papel y Recorte | `selected_contrast_test` |
| 23 | La portada que no llegó por falta de internet no volvía a pedirse | `portada_reintento_test` |
| 24 | Fila de controles del reproductor, 0,2 px fuera en columnas angostas | `controles_angostos_test` |
| 25 | Reproductor inmersivo: las marcas del arco pasaban por encima de las esquinas de la portada | `immersive_player_test` |
| 26 | Portadas de las descargas borrosas y mal encuadradas: a una cuadrada con fondo liso se le recortaba el fondo (15 de 60). Las ya guardadas se recuperan solas | `cover_trim_test`, `cover_upgrade_test` |
| 27 | Una portada vertical se veía borrosa al llenar el cuadro | `cover_image_test` |
| 28 | Volumen parejo: la primera vez, una canción fuerte subía a todo volumen a los 5 s y bajaba de golpe al terminar el análisis (9 a 45 s en el teléfono) | `normalize_volume_test`; falta oírlo en el teléfono |
| 29 | Ecualizador en Android: una canción grabada al tope se recortaba (9 veces más golpes con «Bajos»). Ahora hay un limitador, con el umbral medido con cinco canciones reales: un rock ya grabado al tope pasó de 2.071 recortes a 0 con «Electrónica» | `sonido_real`, a mano |
| 30 | Sonido en Android: los bajos, la reverb y el 8D podían desaparecer (y no sonar) hasta volver a abrir Kiji: lo que informa el teléfono se pisaba con un estado viejo | `equalizer_test` |
| 31 | La prueba diaria del extractor avisaba «YouTube no da el audio» cuando solo estaba frenada la búsqueda, o cuando YouTube bloqueaba a los servidores de GitHub (#54, falsa alarma) | `extractor_live_result_test` |
| 32 | Reproductor abierto: la onda y otros adornos pedían 120 cuadros por segundo y cada uno redibujaba la pantalla entera (más batería que la música misma). Ahora, unos 30: el reproductor bajó de 124–130 % a 52 % de un núcleo en el celular | `ornament_loop_test`, `quieto` |
| 33 | Android: con el refuerzo de bajos y el ecualizador a la vez, la música salía muy baja, o muda si se tocaban en pausa (también en la 0.9.0): los dos efectos del sistema se disputaban el volumen. Los bajos van ahora en el ecualizador, como en la PC | `efectos_android`, `sonido_real` |
| 34 | Android: con el preset «Bajos» y los bajos al máximo la música bajaba 23 dB. El margen de seguridad iba en el volumen, que Android aplica después del limitador: se bajaba dos veces. Ahora va en la entrada del ecualizador | `sound_effects_android_test`, `efectos_android`, `sonido_real` |
| 35 | Sincronizar con la PC: después de un rato sin usarse, el primer intento se perdía (Wi‑Fi dormido) y salía «No se pudo sincronizar». Ahora insiste tres veces | `phone_sync_test` |
| 36 | «Volumen parejo» en Android: una canción de YouTube no se nivelaba la primera vez que sonaba. El motor nativo recibía el volumen que informa YouTube y no lo pasaba | `extractor_engines_test`, a mano en el teléfono |
| 37 | Android: si se negó el permiso de la música y Android ya no lo vuelve a preguntar, el botón «Conceder permiso» no hacía nada. Ahora abre los ajustes de Kiji y, al volver con el permiso dado, la música aparece sola | `library_home_test` |
| 38 | Android 10 y anteriores: la copia de seguridad en la carpeta pública no se podía guardar nunca (también en la 0.9.0): faltaba declarar el permiso, y sin él ahora se guarda en la carpeta de Kiji | `android_manifest_test` |
| 39 | Widget Controles: en Android 10 y 11 salía «No se pudo cargar el widget» (usaba un elemento que los widgets no admiten) | `identity_icons_widgets_test` |
| 40 | Widget Portada: estirado si el hueco del lanzador no es cuadrado. Ahora la portada va entera sobre su fondo desenfocado | `identity_icons_widgets_test` |
| 41 | Widgets en Android 10 y 11: esquinas dentadas, y con una portada clara el artista casi no se leía. Esquinas a tamaño real y velo según la portada (4,5:1 o más; medido 5,3:1 en el peor punto) | capturas en el emulador |
| 42 | Widgets: recién puestos mostraban una canción vieja hasta el próximo cambio; al pasar canciones rápido podía quedar la anterior; y con Kiji cerrada ❤️ y 🍅 no hacían nada | `identity_icons_widgets_test`, `home_widgets_order_test` |
| 43 | Widgets: textos en el idioma del teléfono y no en el de Kiji; «1 días»; en Teatro el título chocaba con la cenefa | `home_widgets_test`, capturas |
| 44 | Batería: con varios adornos a la vista (el disco de «Sonando ahora» y la llama de la racha; la onda y el anillo del reproductor) cada uno pedía sus cuadros y se sumaban: 60 o más por segundo. Ahora llevan el mismo compás: 30 en total | `ornament_loop_test`, `quieto_test` |
| 45 | Buscar: mientras se escribía ya decía «Sin resultados», antes de buscar nada; y si una parte de la búsqueda fallaba y el resto venía vacío, también | `search_screen_test` |
| 46 | Géneros y estados de ánimo en el idioma anterior al cambiar el de Kiji (en la bienvenida: elegir «Español» con el teléfono en inglés los dejaba en inglés) | `search_screen_test` |
| 47 | Política de privacidad: faltaba decir que Kiji comprueba solo si YouTube sigue respondiendo (y cómo apagarlo) y que un archivo se baja de jsDelivr | Red revisada en el emulador, `privacy_link_test` |
| 48 | Nocturne: el resplandor del play no respiraba en Android (quedaba siempre a plena intensidad) y dejaba unos 25 errores por segundo en el registro mientras sonaba | `nocturne_test`, registro del emulador |
| 49 | Avisos largos (sin conexión, YouTube frenando, listas vacías) pegados al borde y sin centrar; en Buscar la pestaña elegida quedaba fuera de la vista | `search_screen_test` |
| 50 | Importar por enlace: una playlist de YouTube Music de más de 50 llegaba cortada a 50 sin avisar y con el nombre «YouTube Music»; ahora entra completa y con su nombre (también al abrirla desde Kiji). Si la página de Spotify, Apple Music o SoundCloud corta la lista, se avisa | `link_import_test`, enlace real en el emulador |
| 51 | Letra: en piezas instrumentales mostraba «[Música]» (anotación de los subtítulos automáticos de YouTube) como si fuera letra | `lyrics_screen_test` |
| 52 | Tocar play unos 2 s después de abrir Kiji (justo cuando prepara sola la canción restaurada), o varias canciones seguidas al abrir: quedaba en pausa sin decir nada, o el reproductor se trababa y ninguna canción sonaba hasta reiniciar la app (también en la 0.9.0, en Android y en Windows). Ahora un play gana siempre, y si el reproductor se traba se suelta solo | `test/player_opener_test.dart`, `test/play_al_abrir_test.dart` e `integration_test/casos_dificiles_test.dart` |
| 53 | Tocar play en una canción de internet no mostraba nada durante unos segundos, y el aviso de «no se pudo reproducir» tapaba el play y culpaba a YouTube aunque la canción estuviera descargada. Ahora gira un anillo alrededor del play (y la notificación responde al toque), los avisos salen arriba y dicen lo que pasó | `test/cargando_test.dart` |
| 54 | Sin conexión, una cola de un servidor propio (o una cola entera que no abre, con «repetir») daba vueltas sin parar entre las canciones, con un aviso por cada una. Y un corte mientras estaba en pausa hacía sonar la música sola. Ahora se detiene con un solo aviso, y en pausa nada suena solo | `test/play_al_abrir_test.dart` |
| 55 | Una descarga dañada no sonaba nunca, aunque hubiera internet; y una a medias saltaba a la canción siguiente sin decir nada al acabarse lo guardado. Ahora suenan por internet (la que está a medias sigue desde donde se cortó), avisa que se puede descargar otra vez y no borra nada | `play_al_abrir_test`, a mano en el emulador |
| 56 | Sincronizar con la PC: si el router le daba otra dirección a la PC (pasa cada tanto), el teléfono no la encontraba más hasta escanear el QR otra vez. Ahora «Sincronizar ahora» la busca en la misma red Wi‑Fi y recuerda la nueva | `phone_sync_test` |
| 57 | Teclado físico (tabletas, Chromebook): después de salir de Kiji y volver, ninguna tecla hacía nada (espacio, flechas, Ctrl+K, Ctrl+A, Esc) hasta tocar otra cosa: Android dejaba la pantalla de Kiji sin el foco. Ahora lo recupera al volver | a mano en el emulador (4 de 4), `android_manifest_test` |
| 58 | Traducción en el dispositivo: en teléfonos con un Android System WebView anterior a 2023 el motor no cargaba nunca («La traducción no está disponible ahora»). Ahora carga de la forma que aceptan todos. (Con uno anterior a 2021 sigue sin poder: hay que actualizarlo desde Play Store) | `translation`, en el emulador con WebView 113 |
| 59 | Batería: con canciones cortas, el avance se avisaba hasta 40 veces por segundo y cada aviso volvía a dibujar la pantalla; ahora 5, como en las demás | `play_al_abrir_test`, `quieto` |
| 60 | En las hojas de vidrio, los botones de texto y el gris secundario casi no se leían donde el vidrio brilla (1,6 a 3:1; la regla es 4,5:1). El brillo de las hojas es más suave y esos botones usan el acento aclarado (u oscurecido) lo justo. | `test/hoja_contraste_test.dart` |
| 61 | Mientras se buscaba una canción de YouTube, la notificación y la pantalla de bloqueo decían «sonando» con el tiempo de la canción anterior (con internet lento, varios segundos). Ahora dicen «cargando» desde 0:00. | `test/play_al_abrir_test.dart` |
| 62 | Rayos X y la onda se quedaban minutos en «Analizando…» con algunos FLAC (los de bloques muy chicos, que suelen ser MP3 convertidos). Si Android ya entrega el audio sin comprimir, se lee directo: 30 s en 2 a 5 segundos. | `efectos_android` (FLAC de bloques muy chicos) |
| 63 | En la PC, el avance se redibujaba unas 40 veces por segundo (el motor avisa así) y gastaba de más. Ahora va al mismo paso que en el teléfono: 5 por segundo; mover la barra se ve al instante. | `play_al_abrir_test`, `quieto` en Windows |
| 64 | En la PC, en pausa y con la barra llevada hasta el final, tocar play no hacía nada (mpv no avisa que terminó). Ahora sigue con la siguiente, como en Android. | `play_al_abrir_test`, `casos_dificiles` en Windows |
| 65 | En Android con teclado, ↑ y ↓ cambiaban un volumen propio de Kiji que en el teléfono no se ve: con unas teclas quedaba en silencio sin explicación. Ahora solo pasa en la PC, donde el volumen está en la barra. | `desktop_test` |
| 66 | Al abrir, Kiji aparecía con el estilo de fábrica antes de pasar al elegido: un instante, pero un segundo entero la primera vez después de actualizar. Ahora la primera imagen espera a los ajustes. | `first_frame_test`, y una grabación en un teléfono |
| 67 | Las carpetas compartidas (SMB) no servían de verdad: contra Samba el audio llegaba dañado y contra Windows la conexión se cortaba. La biblioteca que se usaba reutilizaba la memoria de una lectura en la siguiente y no firmaba. Ahora Kiji trae su propio cliente, con firma, y si el servidor se reinicia sigue desde donde iba. | `smb2_test` contra Samba y Windows de verdad (`qa-pc.yml`) |
| 68 | Las canciones de YouTube se quedaban cargando y las descargas nuevas no empezaban: YouTube rechazaba la sesión anónima, el motor de Android probaba formas lentas durante minutos y Kiji lo esperaba sin límite. Ahora pide otra sesión y reintenta; si no contesta en 5 s, busca a la vez el otro motor. | `extractor_stuck_test` y, en el celular, dos rechazos reales (1,2 y 1,5 s), canciones seguidas y descargas nuevas |
| 69 | Con la PC apagada, la sincronización reintentaba sin parar y llenaba el registro de errores. Ahora hay un solo aviso y los intentos se espacian (1, 5, 15 y 60 min). | `phone_sync_test` |
| 70 | Al desplazarse, las tarjetas de vidrio altas mostraban una franja oscura a la izquierda. | `vidrio_alto_test` y capturas del celular |
| 71 | En una pantalla muy baja (pantalla dividida) la vista Simple de la letra se salía por abajo con el texto al 200 % y casi no dejaba lugar para la letra. Ahora quedan la letra y solo los controles. | `letra_simple_baja_test` y la revisión visual en la nube |
| 72 | Linux: el AppImage no abría en un sistema sin `libharfbuzz`, `libusb` o `libgraphite2`. Ahora las lleva y usa solo las que falten. | `tool/qa_linux.sh` en Ubuntu, Debian y Fedora |
| 73 | Buscar en la playlist: al tocarlo, el teclado achicaba la pantalla, la cabecera se armaba de nuevo y el cuadro se cerraba sin dejar escribir. | `playlist_screen_test` |
| 74 | Buscar: al ocultar las búsquedas recientes con el ojo, desaparecía también el botón para volver a mostrarlas. Ahora la tarjeta «Recientes» se pliega y ofrece «Activar». | `search_screen_test` |
| 75 | Sin conexión, algunas pantallas (Buscar, Biblioteca, letras, ficha) podían romperse al leer un dato que había fallado al cargar. | `discover_test`, `search_screen_test` |
| 76 | Linux sin NetworkManager: un error sin capturar al escuchar la conexión. | `tool/qa_linux.sh` en Ubuntu, Debian y Fedora |
| 77 | Mantener presionado el mini-reproductor (u otro vidrio) y soltar cuando ya se abrió otra pantalla dejaba un error en el registro. | `glass_release_test` |
| 78 | Con «reducir animaciones», las tarjetas que cambian de alto daban un error de dibujo. | `discover_test`, `playlist_screen_test` |
| 79 | Celular: al cerrar el buscador de una playlist, la barra encogida quedaba puesta y el teclado podía volver a salir solo. El cuadro ahora suelta el foco cuando se cierra el teclado, en toda la app (`KeyboardFocus`). | `playlist_screen_test`; celular |
| 80 | Celular: con todas las playlists en YouTube Music, la Biblioteca decía «Todavía no tienes playlists» encima de ellas. Ahora es un solo estante. | `library_playlists_test`; celular |
| 81 | Celular: la tarjeta «Recientes» desaparecía justo después de activarla, por no tener búsquedas todavía. Ahora queda siempre a la vista; con letra grande, el botón pasa debajo del texto. | `search_screen_test`, `l10n_layout_test`; celular |
| 82 | Celular: TalkBack leía dos veces los botones redondos de vidrio. | `playlist_screen_test`; celular |
| 83 | Celular: «8 h 42 min» se partía en dos líneas en la cabecera de la playlist. | Celular |
| 84 | Celular: «Atrás» con canciones seleccionadas salía de la playlist. Ahora primero quita la selección, en todas las listas. | `playlist_screen_test`; celular |
| 85 | Celular: el artista del mini-reproductor se leía mal sobre el vidrio real (2,4:1). Ahora pasa de 4,5:1 en los siete estilos. | `style_test`; celular |
| 86 | Celular en horizontal: las filas de la playlist quedaban debajo de la cámara. | `playlist_screen_test`; celular |
| 87 | Pruebas de la nube: «gestos», «experiencia» y el recorrido buscaban botones que el rediseño movió, o tocaban la isla antes de que terminara de llegar. Eran las pruebas, no la app. | `qa-android.yml` |

## 7. Todos los elementos

Con «no aplica» o ⚠️ en una nota se explica por qué. Los elementos «desactivados» se comprobaron en el estado en que no
corresponde usarlos.

### inicio

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: ya está elegido |
| — | Buscar | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Biblioteca | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar canciones, artistas… Ctrl K | fila | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Girar la ruleta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | SIGUE DONDE QUEDASTE Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproducir todo | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Mira Solenne | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Mira Solenne | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + guarda datos + cambia lo que se ve |
| — | Mezclar | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | DJ Kiji | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Ecualizador | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Estadísticas | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Modo auto | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargas | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Red | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Escucha algo hoy y empieza tu racha Esta semana: 0 de 7 días FRASE DEL DÍA «Puedo resistir | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Ocultar la tarjeta de racha | botón | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Compartir la frase | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Tu semana 0 minutos — artista top 0 días de racha | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### buscar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar | botón | ✅ | — | Tocar: ya está elegido |
| — | Biblioteca | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar canciones, artistas... | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Qué buscar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Qué buscar | Todo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Artistas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Álbumes | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Playlists | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | En mi computadora | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | ¡Ponle play! | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Género | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Década | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ánimo | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | País o idioma | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Nunca escuché | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Ver todo | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| — | Feliz | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Tranquilo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Con energía | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Melancólico | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Concentrado | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Romántico | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Rock | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Hip-hop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pop Latino | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Dance y electrónica | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Clásica | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Jazz | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | R&B y soul | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Pausar al terminar esta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Quitar de la cola | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### buscar-escribiendo

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar | botón | ✅ | — | Tocar: ya está elegido |
| — | Biblioteca | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | mar | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Borrar lo escrito | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Qué buscar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Qué buscar | Todo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Artistas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Álbumes | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | Playlists | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué buscar | En mi computadora | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Todo | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Canciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Artistas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Álbumes | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Playlists | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En mi computadora | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Quiero una Respuesta Canción · Grupo Marabu | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Completar con «Quiero una Respuesta» | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Marco Antonio Solís Artista | botón | ✅ | — | Tocar: ya no está |
| — | Completar con «Marco Antonio Solís» | botón | ✅ | — | Tocar: ya no está |
| — | Marlboro Rojo Canción · Fuerza Regida | botón | ✅ | — | Tocar: ya no está |
| — | Completar con «marlboro rojo» | botón | ✅ | — | Tocar: ya no está |
| — | Marc Anthony Artista | botón | ✅ | — | Tocar: ya no está |
| — | Completar con «marc anthony» | botón | ✅ | — | Tocar: ya no está |
| — | marabu Búsqueda | botón | ✅ | — | Tocar: ya no está |
| — | Completar con «marabu» | botón | ✅ | — | Tocar: ya no está |
| — | marco antonio solis Búsqueda | botón | ✅ | — | Tocar: ya no está |
| — | Completar con «marco antonio solis» | botón | ✅ | — | Tocar: ya no está |
| — | marlboro rojo Búsqueda | botón | ✅ | — | Tocar: ya no está |
| — | marc anthony Búsqueda Tendencia | botón | ✅ | — | Tocar: ya no está |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Pausar al terminar esta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Quitar de la cola | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### generos

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Pop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Rock | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Hip-hop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pop Latino | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Dance y electrónica | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Clásica | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Jazz | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | R&B y soul | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Africana | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Árabe | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Bachata | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Blues | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Bollywood e India | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Brasileña | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Country | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Cristiana y góspel | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Cumbia | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Décadas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Familia | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Folk y tradicional | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Funk brasileño | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Hiphop en español | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Indie y alternativa | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | K-Pop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Mandopop y cantopop | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Metal | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Música mexicana | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Música regional y popular | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Musicales y bandas sonoras | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pop japonés | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reggae y caribeña | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Rock en español | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Tropical | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Urbano | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Vallenato | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Calma | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Concentración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Dormir | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ejercicio | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Energía | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Fiesta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Gaming | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Navidad | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Romance | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sentirse bien | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Transporte | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Triste | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |

### biblioteca

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Biblioteca | botón | ✅ | — | Tocar: ya está elegido |
| — | Buscar canciones, artistas… Ctrl K | fila | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | No mostrar más | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Iniciar sesión | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Buscar en tu biblioteca | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Filtrar playlists | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Filtrar playlists | Todas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Mías | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | YouTube Music | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Descargadas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Fijadas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Cómo se ve la Biblioteca | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Recientes | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Recientes | Recientes | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Recientes | Nombre | botón | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Recientes | Cantidad de canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Todas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Mías | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | YT | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargadas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Fijada Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Pausar al terminar esta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Quitar de la cola | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| — | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Nueva | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Late Night Drive 4 canciones Fijada | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Me gusta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Momentos | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Artistas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### biblioteca-estanteria

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Biblioteca | botón | ✅ | — | Tocar: ya está elegido |
| — | Buscar canciones, artistas… Ctrl K | fila | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | No mostrar más | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Iniciar sesión | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Me gusta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Momentos | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Artistas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más | Qué ver en la Biblioteca | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Cerrar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Música de este dispositivo Las canciones guardadas en el teléfono o la PC aparecen en la B | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Playlists | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Canciones | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Descargadas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Artistas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Álbumes | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más › Qué ver en la Biblioteca | Carpetas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más | Canciones 6 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más | Descargadas 0 canciones · sin internet | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más | Carpetas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más | Listas inteligentes Calculadas en tu dispositivo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más | Música libre en FLAC Internet Archive · licencias libres | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más | Servidores y carpetas en red Navidrome, Subsonic, WebDAV, SMB | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Tus playlists | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Nueva | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Nueva | Nombre de la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| Nueva | Cancelar | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Nueva | Guardar | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Buscar en tu biblioteca | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cómo se ve la Biblioteca | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Aleatorio | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Editar Nombre, descripción y color | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Cambiar foto | botón | ✅ | — | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Más opciones | Personalizar cabecera Imagen, tamaño y difuminado. Solo en este dispositivo. | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Desfijar | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Descargar toda la playlist | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Compartir La lista de canciones como texto | botón | ✅ | — | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| Más opciones | Exportar .m3u8 (otras apps) o .csv (planillas) | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Borrar la playlist Se puede deshacer | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### biblioteca-mas

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Qué ver en la Biblioteca | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Qué ver en la Biblioteca | Cerrar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Qué ver en la Biblioteca | Música de este dispositivo Las canciones guardadas en el teléfono o la PC aparecen en la B | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Playlists | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Canciones | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Descargadas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Artistas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Álbumes | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Carpetas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Canciones 6 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargadas 0 canciones · sin internet | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Carpetas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Listas inteligentes Calculadas en tu dispositivo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Música libre en FLAC Internet Archive · licencias libres | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Servidores y carpetas en red Navidrome, Subsonic, WebDAV, SMB | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |

### biblioteca-buscar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Configuración | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | SALUD DEL EXTRACTOR Sin usar todavía | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Late Night Drive | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Inicio | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Buscar | botón | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Biblioteca | botón | ✅ | — | Tocar: ya está elegido |
| — | Buscar canciones, artistas… Ctrl K | fila | ✅ | — | Tocar: cambia de pestaña + cambia lo que se ve |
| — | Fijada Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + guarda datos + cambia lo que se ve |
| Más opciones | Aleatorio | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Editar Nombre, descripción y color | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Cambiar foto | botón | ✅ | — | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Más opciones | Personalizar cabecera Imagen, tamaño y difuminado. Solo en este dispositivo. | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Desfijar | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Descargar toda la playlist | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Compartir La lista de canciones como texto | botón | ✅ | — | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| Más opciones | Exportar .m3u8 (otras apps) o .csv (planillas) | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Borrar la playlist Se puede deshacer | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Atrás | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | a | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Borrar la búsqueda | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Sonando | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letra | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Sonido | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | — | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | — | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:10 | deslizador | ✅ | — | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | — | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar la cola | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Modo mini | botón | ✅ | — | Tocar: modo mini + cambia lo que se ve |

### biblioteca-albums

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Lemon Static June Arbor | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Volver a escanear | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Ver en cuadrícula | botón | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### biblioteca-artists

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Aurelio Fen 1 canción · 1 álbum | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Volver a escanear | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### biblioteca-downloads

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Límite de espacio Sin límite Sin límite | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Descargar solo con WiFi No usa tus datos móviles | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Todo | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### biblioteca-folders

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | tonos 6 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Dejar de leer esta carpeta | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Agregar carpeta | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Volver a escanear | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### biblioteca-playlists

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Filtrar playlists | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Filtrar playlists | Todas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Mías | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | YouTube Music | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Descargadas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar playlists | Fijadas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Recientes | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Recientes | Recientes | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Recientes | Nombre | botón | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Recientes | Cantidad de canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Todas | botón | ✅ | — | Tocar: ya está elegido |
| — | Mías | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | YT | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargadas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Fijada Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + guarda datos + cambia lo que se ve |
| Más opciones | Aleatorio | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Editar Nombre, descripción y color | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Cambiar foto | botón | ✅ | — | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Más opciones | Personalizar cabecera Imagen, tamaño y difuminado. Solo en este dispositivo. | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Desfijar | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Descargar toda la playlist | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Compartir La lista de canciones como texto | botón | ✅ | — | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| Más opciones | Exportar .m3u8 (otras apps) o .csv (planillas) | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Borrar la playlist Se puede deshacer | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ver en cuadrícula | botón | ✅ | — | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Atrás | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |

### biblioteca-que-ver

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cerrar | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Música de este dispositivo Las canciones guardadas en el teléfono o la PC aparecen en la B | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Playlists | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Canciones | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Descargadas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Artistas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Álbumes | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Carpetas | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |

### biblioteca-songs

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Paper Lanterns LOCAL Mira Solenne · 375 KB Night Orchard 0:24 | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Volver a escanear | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Ver en cuadrícula | botón | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Buscar en esta lista | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Todas | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Descargadas | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | En el equipo | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Recientes | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Recientes | Recientes | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Recientes | Título | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Recientes | Artista | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Recientes | Duración | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| Recientes | Cerrar menú | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### listas-inteligentes

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Me gusta Las canciones que marcaste con ♥ · 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más escuchadas Las 25 que más veces escuchaste en Kiji · 6 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Escuchadas hace poco Las últimas 25 que escuchaste · 6 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Favoritas olvidadas Con ♥, que no escuchas hace más de un mes · 0 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargadas Todo lo que guardaste para escuchar sin conexión · 0 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Nunca escuchadas De tu música del dispositivo, las que todavía no escuchaste en Kiji · 0 c… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### lista-downloaded

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Aleatorio | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### lista-forgottenFavorites

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Aleatorio | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### lista-liked

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Paper Lanterns Mira Solenne Night Orchard 0:24 | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Opciones de «Paper Lanterns» | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Quitar de me gusta | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Reproducir a continuación | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Agregar a la cola | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Agregar a playlist | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Ficha de la pista | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Editar etiquetas | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Personalizar Foto, título y artista (solo en Kiji) | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Compartir El título y el artista (es un archivo de este dispositivo) | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Compartir tarjeta Una imagen con la portada, el título y el artista | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Opciones de «Paper Lanterns» | Pausar al terminar esta El temporizador para cuando termine esta canción | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| — | 2 Slow Comet Aurelio Fen Slow Comet 0:24 | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Todas | botón | ✅ | — | Tocar: ya está elegido |
| — | Recientes | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Artistas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Orden de la playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Buscar en la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Filtrar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Aleatorio | botón | ✅ | — | Tocar: SIN EFECTO |
| — | Reproducir | botón | ✅ | — | Tocar: SIN EFECTO |
| — | Atrás | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Aleatorio | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Personalizar cabecera Imagen, tamaño y difuminado. Solo en este dispositivo. | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |

### lista-mostPlayed

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Aleatorio | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Buscar en esta lista | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### lista-neverPlayed

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Aleatorio | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### lista-recent

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Aleatorio | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Buscar en esta lista | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### playlist

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Paper Lanterns Mira Solenne Night Orchard 0:24 | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Opciones de «Paper Lanterns» | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Quitar de la playlist | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Agregar a me gusta | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Reproducir a continuación | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Agregar a la cola | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Agregar a playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Ficha de la pista | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Editar etiquetas | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Personalizar Foto, título y artista (solo en Kiji) | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Compartir El título y el artista (es un archivo de este dispositivo) | botón | ✅ | — | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Compartir tarjeta Una imagen con la portada, el título y el artista | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de «Paper Lanterns» | Pausar al terminar esta El temporizador para cuando termine esta canción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | 2 Neon Rainfall Kaiyo & the Lanterns Wet Asphalt 0:24 | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Agregar a me gusta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Todas | botón | ✅ | — | Tocar: ya está elegido |
| — | Recientes | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Artistas | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Orden de la playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Orden de la playlist | Orden de la playlist | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Orden de la playlist | Más recientes | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Orden de la playlist | Título | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Orden de la playlist | Artista | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| Orden de la playlist | Duración | botón | — | — | no se repitió: al tocar el anterior, la lista cambió |
| — | Buscar en la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Filtrar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Filtrar | Todas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar | Recientes | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Filtrar | Me gusta | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Aleatorio | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Atrás | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Compartir | botón | ✅ | — | Tocar: compartir texto |
| — | Más opciones | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reproducir | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Aleatorio | botón | ✅ | — | Tocar: cambia de pantalla + reproducción + cambia lo que se ve |
| Más opciones | Editar Nombre, descripción y color | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Cambiar foto | botón | ✅ | — | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Más opciones | Personalizar cabecera Imagen, tamaño y difuminado. Solo en este dispositivo. | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Reordenar canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Desfijar | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Descargar toda la playlist | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Compartir La lista de canciones como texto | botón | ✅ | — | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| Más opciones | Exportar .m3u8 (otras apps) o .csv (planillas) | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Borrar la playlist Se puede deshacer | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve; Mantener: abre una hoja o un diálogo + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |

### playlist-cabecera

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Portada | botón | ✅ | — | Tocar: guarda datos |
| — | Una foto | botón | ✅ | — | Tocar: elegir archivo |
| — | Ninguna | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Grande | botón | ✅ | — | Tocar: guarda datos |
| — | Compacta | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Difuminar la imagen | interruptor | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | 50 por ciento | deslizador | ✅ | — | Mover: ya no está |

### playlist-personalizar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cambiar foto | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Nombre | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Descripción (opcional) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Color 1 | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Restaurar original («Late Night Drive», sin foto ni color) | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### reproductor-compact

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Minimizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más opciones | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Estilo de esta canción Fondo, color y vista de la letra solo para esta canción | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Modo auto Botones gigantes y el título grande, para usar de un vistazo. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Reproductor inmersivo La portada con un arco de progreso, la letra grande y los botones al… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Modo compacto Todo en menos espacio (ideal para una ventana chica) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Pantalla completa Portada grande y las barras se esconden solas | botón | ✅ | ✅ | Tocar: cambia de pantalla + pantalla completa + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Cola | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonido | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:00 | deslizador | ✅ | ✅ | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | ✅ | ya está en 0:00: no puede bajar más (ahora se ve apagado) |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Guardar este momento | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Guardar este momento | Este segundo (0:00) | botón | ✅ | ✅ | Tocar: ya está elegido |
| Guardar este momento | Un tramo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Guardar este momento | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### reproductor-immersive

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Minimizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Posición de la canción | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Cola | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Letra | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Compartir | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más opciones | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Estilo de esta canción Fondo, color y vista de la letra solo para esta canción | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Modo auto Botones gigantes y el título grande, para usar de un vistazo. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Reproductor inmersivo La portada con un arco de progreso, la letra grande y los botones al… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Modo compacto Todo en menos espacio (ideal para una ventana chica) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Pantalla completa Portada grande y las barras se esconden solas | botón | ✅ | ✅ | Tocar: cambia de pantalla + pantalla completa + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| Más opciones | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Sonido | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Temporizador | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Guardar este momento | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Agregar a playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Ficha de la pista | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### reproductor-menu

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Estilo de esta canción Fondo, color y vista de la letra solo para esta canción | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Modo auto Botones gigantes y el título grande, para usar de un vistazo. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reproductor inmersivo La portada con un arco de progreso, la letra grande y los botones al… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Modo compacto Todo en menos espacio (ideal para una ventana chica) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Pantalla completa Portada grande y las barras se esconden solas | botón | ✅ | ✅ | Tocar: cambia de pantalla + pantalla completa + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonido | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Guardar este momento | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Agregar a playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ficha de la pista | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### reproductor-normal

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Minimizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Más opciones | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Estilo de esta canción Fondo, color y vista de la letra solo para esta canción | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Modo auto Botones gigantes y el título grande, para usar de un vistazo. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Reproductor inmersivo La portada con un arco de progreso, la letra grande y los botones al… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Modo compacto Todo en menos espacio (ideal para una ventana chica) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Pantalla completa Portada grande y las barras se esconden solas | botón | ✅ | ✅ | Tocar: cambia de pantalla + pantalla completa + cambia lo que se ve |
| — | Tirar un tomate | botón | ✅ | ✅ | Tocar: guarda datos |
| — | Tirar una rosa | botón | ✅ | ✅ | Tocar: guarda datos |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Calidad: 16-bit / 8 kHz 16-bit / 8 kHz | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Cola | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonido | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:00 | deslizador | ✅ | ✅ | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | ✅ | ya está en 0:00: no puede bajar más (ahora se ve apagado) |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Guardar este momento | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Guardar este momento | Este segundo (0:00) | botón | ✅ | ✅ | Tocar: ya está elegido |
| Guardar este momento | Un tramo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Guardar este momento | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Reproducir | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Reproducir | Ahora no | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Reproducir | Permitir | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### reproductor-pantalla-completa

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Minimizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Salir de pantalla completa | botón | ✅ | ✅ | Tocar: pantalla completa + cambia lo que se ve |
| — | Más opciones | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Estilo de esta canción Fondo, color y vista de la letra solo para esta canción | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Modo auto Botones gigantes y el título grande, para usar de un vistazo. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Más opciones | Reproductor inmersivo La portada con un arco de progreso, la letra grande y los botones al… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Modo compacto Todo en menos espacio (ideal para una ventana chica) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Más opciones | Pantalla completa Portada grande y las barras se esconden solas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Tirar un tomate | botón | ✅ | ✅ | Tocar: guarda datos |
| — | Tirar una rosa | botón | ✅ | ✅ | Tocar: guarda datos |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Calidad: 16-bit / 8 kHz 16-bit / 8 kHz | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Cola | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sonido | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Temporizador | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador | 5 min | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | 1 h 30 | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Otro número de minutos | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Temporizador | Iniciar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| Temporizador | Al terminar esta canción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temporizador › En un momento exacto Elige | 0:00 | deslizador | ✅ | ✅ | Mover: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | −5 s | botón | ✅ | ✅ | ya está en 0:00: no puede bajar más (ahora se ve apagado) |
| Temporizador › En un momento exacto Elige | +5 s | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Temporizador › En un momento exacto Elige | Listo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temporizador | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Guardar este momento | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Guardar este momento | Este segundo (0:00) | botón | ✅ | ✅ | Tocar: ya está elegido |
| Guardar este momento | Un tramo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| Guardar este momento | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| Más opciones | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### cola

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Paper Lanterns Mira Solenne Arrastrar para mover | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Más opciones | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Más opciones | Pausar al terminar esta | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Quitar de la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| Más opciones | Cerrar menú | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### letra

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cerrar la letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pantalla completa | botón | ✅ | ✅ | Tocar: pantalla completa + guarda datos + cambia lo que se ve |
| — | Cambiar la vista: Simple | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Opciones de la letra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Traducir | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Sincronizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Compartir líneas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Elegir fuente | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Buscar otra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Importar .lrc | botón | ✅ | ✅ | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Opciones de la letra | Chico | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Normal | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Grande | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Automático | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Una columna | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Dos columnas | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Ahora: The sun is warm today | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | We walk along the river | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Paper lanterns in the trees | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Counting stars we cannot see | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Hold the light a little longer | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Every street becomes a song | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | — | Mover: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | — | Tocar: reproducción + cambia lo que se ve |
| — | Chico | botón | ✅ | — | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Normal | botón | ✅ | — | Tocar: ya está elegido |
| — | Grande | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Automático | botón | ✅ | — | Tocar: ya está elegido |
| — | Una columna | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Dos columnas | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Izquierda | botón | ✅ | — | Tocar: ya está elegido |
| — | Centrada | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Traducción | interruptor | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Traducción | Traducción en el dispositivo Privada: se hace en tu dispositivo y, después de bajar el idi… | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Traducción | Traducción con IA BETA Usa Gemini de Google y tu clave. Las líneas de la letra salen del d… | fila | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Traducción | Ajustes de traducción | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | −0,5 s | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | +0,5 s | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| Opciones de la letra | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | The sun is warm today | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Ahora: We walk along the river | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |

### letra-pantalla-completa

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cerrar la letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Salir de pantalla completa | botón | ✅ | ✅ | Tocar: pantalla completa + cambia lo que se ve |
| — | Opciones de la letra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Traducir | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Sincronizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Compartir líneas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Elegir fuente | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Buscar otra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Importar .lrc | botón | ✅ | ✅ | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Opciones de la letra | Chico | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Normal | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Grande | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Automático | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Una columna | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Dos columnas | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ahora: The sun is warm today | fila | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | We walk along the river | fila | ✅ | — | Tocar: cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Paper lanterns in the trees | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Counting stars we cannot see | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Hold the light a little longer | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Every street becomes a song | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| Opciones de la letra | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | The sun is warm today | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Ahora: We walk along the river | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |

### letra-showcase

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cerrar la letra | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pantalla completa | botón | ✅ | — | Tocar: pantalla completa + cambia lo que se ve |
| — | Cambiar la vista: Completo | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Opciones de la letra | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Traducir | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Sincronizar | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Compartir líneas | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Elegir fuente | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Buscar otra | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Importar .lrc | botón | ✅ | — | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Opciones de la letra | Chico | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Normal | botón | ✅ | — | Tocar: ya está elegido |
| Opciones de la letra | Grande | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Automático | botón | ✅ | — | Tocar: ya está elegido |
| Opciones de la letra | Una columna | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Dos columnas | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ahora: The sun is warm today | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | We walk along the river | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Paper lanterns in the trees | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Counting stars we cannot see | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Hold the light a little longer | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Every street becomes a song | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Reproducir | botón | ✅ | — | Tocar: reproducción + guarda datos + cambia lo que se ve |

### letra-simple

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cerrar la letra | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pantalla completa | botón | ✅ | ✅ | Tocar: pantalla completa + guarda datos + cambia lo que se ve |
| — | Cambiar la vista: Escaparate | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Opciones de la letra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Traducir | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Sincronizar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Compartir líneas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Opciones de la letra | Elegir fuente | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Buscar otra | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Opciones de la letra | Importar .lrc | botón | ✅ | ✅ | Tocar: cambia de pantalla + elegir archivo + cambia lo que se ve |
| Opciones de la letra | Chico | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Normal | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Grande | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Automático | botón | ✅ | ✅ | Tocar: ya está elegido |
| Opciones de la letra | Una columna | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Dos columnas | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Opciones de la letra | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ahora: The sun is warm today | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | We walk along the river | fila | ✅ | — | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Paper lanterns in the trees | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Counting stars we cannot see | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Hold the light a little longer | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Every street becomes a song | fila | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Progreso de la canción | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| — | Aleatorio: apagado | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Repetir: toda la cola | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Volumen 0 % | deslizador | ✅ | ✅ | Mover: reproducción + cambia lo que se ve |
| Opciones de la letra | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | The sun is warm today | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |
| — | Ahora: We walk along the river | fila | — | ✅ | Tocar: reproducción + cambia lo que se ve; Mantener: cambia lo que se ve |

### letra-traducir

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Traducción en el dispositivo Privada: se hace en tu dispositivo y, después de bajar el idi… | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Traducción con IA BETA Usa Gemini de Google y tu clave. Las líneas de la letra salen del d… | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ajustes de traducción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### cancion-estilo

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | El general | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | #7C5CFF | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | #3D7BFF | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #3DF5FF | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #2EE6A6 | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #8BC34A | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #FFD54F | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #FF9800 | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #FF7A45 | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #E53935 | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #FF3D8B | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #B388FF | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | #9E9E9E | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Elegir una imagen o un GIF | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Elegir un video | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Completo | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Simple | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Escaparate | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Volver al estilo general | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### cancion-etiquetas

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Título | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Artista | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Álbum | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Elegir portada | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### cancion-ficha

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Ver Rayos X | botón | — | ✅ | Tocar: cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### cancion-menu

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Reproducir a continuación | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a la cola | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ficha de la pista | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Editar etiquetas | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Personalizar Foto, título y artista (solo en Kiji) | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Compartir El título y el artista (es un archivo de este dispositivo) | botón | ✅ | ✅ | Tocar: cambia de pantalla + compartir texto + cambia lo que se ve |
| — | Compartir tarjeta Una imagen con la portada, el título y el artista | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Pausar al terminar esta El temporizador para cuando termine esta canción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### cancion-personalizar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Cambiar foto | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Título | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Artista | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Restaurar original | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### cancion-tarjeta

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Sonando ahora | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Vinilo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Póster | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Story | botón | ✅ | — | Tocar: ya está elegido |
| — | Post | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Square | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Compartir imagen | botón | ✅ | ✅ | Tocar: compartir imagen |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Historia | botón | — | ✅ | Tocar: ya está elegido |
| — | Publicación | botón | — | ✅ | Tocar: cambia lo que se ve |
| — | Cuadrado | botón | — | ✅ | Tocar: cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### agregar-a-playlist

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### momento-nuevo

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Este segundo (0:04) | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Un tramo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### momentos

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### temporizador

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | 5 min | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | 1 h | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | 1 h 30 | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Otro número de minutos | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Iniciar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Al terminar esta canción | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Al terminar la cola Para "hasta una canción", elígela en la Cola (menú ⋮ → luna). | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | En un momento exacto Elige el segundo de la canción que suena | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| En un momento exacto Elige | 0:08 | deslizador | ✅ | ✅ | Mover: cambia lo que se ve |
| En un momento exacto Elige | −5 s | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| En un momento exacto Elige | +5 s | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| En un momento exacto Elige | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| En un momento exacto Elige | Listo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Marcar en la onda Toca la onda del reproductor donde quieres que se pause | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| En un momento exacto Elige | Cerrar | fila | — | ✅ | Tocar: cambia lo que se ve |

### sonido

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Efectos Apagados: la música suena tal cual. | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Normal | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Bajos | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Voz | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Rock | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Electrónica | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Acústico | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Noche | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Guardar como preset | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Guardar como preset | Nombre del preset | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Guardar como preset | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Guardar como preset | Guardar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Prender | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | 50% | deslizador | ✅ | — | Mover: guarda datos + cambia lo que se ve |
| — | Volver a lo normal | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Mantener entre canciones Apagado, la velocidad y el tono vuelven a lo normal con cada canc… | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Sin silencios entre canciones La siguiente entra sin corte, como en un disco en vivo. Solo… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Volumen parejo Baja las canciones más fuertes para que todas suenen parecido, también las … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Un perfil por dispositivo El parlante, los auriculares con cable y el Bluetooth recuerdan … | interruptor | — | ✅ | Tocar: guarda datos + cambia lo que se ve |
| Guardar como preset | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | 31 Hz: 0.0 dB | deslizador | — | ✅ | Mover: guarda datos + cambia lo que se ve |
| — | 1 kHz: 0.0 dB | deslizador | — | ✅ | Mover: SIN EFECTO |
| — | Refuerzo de bajos: 0 % | deslizador | — | ✅ | Mover: cambia lo que se ve |
| — | Velocidad: 1.00x | deslizador | — | ✅ | Mover: cambia lo que se ve |
| — | Tono: 0 | deslizador | — | ✅ | Mover: cambia lo que se ve |
| — | Apagado | botón | — | ✅ | Tocar: ya está elegido |
| — | Sala | botón | — | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Estadio | botón | — | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Sonido 8D La música gira despacio alrededor de tu cabeza. Mejor con auriculares. | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Mezcla entre canciones: No | deslizador | — | ✅ | Mover: cambia un ajuste + guarda datos + cambia lo que se ve |

### modo-auto

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Salir | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Quitar de me gusta | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Anterior | botón | ✅ | ✅ | Tocar: reproducción |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |

### estadisticas

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Tu resumen | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### resumen

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Esta semana | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Este mes | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Este año | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Resúmenes anteriores | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Resúmenes anteriores | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### racha

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Mes anterior | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Mes siguiente | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Compartir tu racha | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### racha-compartir

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Compartir imagen | botón | ✅ | ✅ | Tocar: compartir imagen |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### teatro

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Compartir esta tarjeta | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### descargas

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Límite de espacio Sin límite Sin límite | botón | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Descargar solo con WiFi No usa tus datos móviles | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### almacenamiento

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Ver | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Limpiar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### musica-libre

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar discos libres | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### servidor-agregar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Tipo Subsonic / Navidrome | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tipo Subsonic / Navidrome | Subsonic / Navidrome | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tipo Subsonic / Navidrome | WebDAV | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tipo Subsonic / Navidrome | Carpeta compartida (SMB) | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Nombre (opcional) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Dirección | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Usuario | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Contraseña | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Probar y guardar | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Cerrar | fila | — | ✅ | Tocar: cambia lo que se ve |
| Tipo Subsonic / Navidrome | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### servidores

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar servidor | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar servidor | Tipo Subsonic / Navidrome | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar servidor › Tipo Subsonic / Navidrome | Subsonic / Navidrome | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar servidor › Tipo Subsonic / Navidrome | WebDAV | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar servidor › Tipo Subsonic / Navidrome | Carpeta compartida (SMB) | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar servidor | Nombre (opcional) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar servidor | Dirección | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar servidor | Usuario | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar servidor | Contraseña | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar servidor | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar servidor | Probar y guardar | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar servidor | Cerrar | fila | — | ✅ | Tocar: cambia lo que se ve |
| Agregar servidor › Tipo Subsonic / Navidrome | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### importar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Elegir archivo | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Pega el enlace de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Importar enlace | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | ¿Prefieres iniciar sesión en YouTube Music? Trae tus Me gusta y tus playlists sin pegar en… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | .m3u8 | botón | ✅ | ✅ | Tocar: guardar archivo (561 bytes) + cambia lo que se ve |
| — | .csv | botón | ✅ | ✅ | Tocar: guardar archivo (601 bytes) + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### copias

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Copia automática diaria Última copia: hoy [hora] | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Cambiar | botón | ✅ | ✅ | Tocar: elegir carpeta |
| — | Hacer una copia ahora | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Exportar a un archivo | botón | ✅ | ✅ | Tocar: guardar archivo (379119 bytes) + cambia lo que se ve |
| — | Restaurar… | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Restaurar… | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Restaurar… | Restaurar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Restaurar desde un archivo… | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Restaurar… | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### sincronizar

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Permitir que el teléfono se conecte Solo mientras Kiji está abierto. Si Windows pregunta, … | interruptor | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Apariencia Estilo, tema, colores y tipografía | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Reproducción Mezcla entre canciones, sin silencios y Volumen parejo | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Código de la PC | campo | — | ✅ | Escribir: cambia lo que se ve |
| — | Emparejar | botón | — | ✅ | Tocar: cambia lo que se ve |

### cuenta

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Iniciar sesión con Google | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ofrecer iniciar sesión cuando una canción lo necesite Como mucho una vez por canción. | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### fuentes-de-letras

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Arrastrar para cambiar el orden 1. LRCLIB Recibe: título, artista, álbum y duración | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 2. YouLyPlus Recibe: título, artista, álbum, duración e id… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 3. PaxSenix Recibe: título y artista | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 4. Unison Recibe: id del video, o título, artista y duraci… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 5. Better Lyrics Recibe: título, artista, álbum y duración | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 6. KuGou Recibe: título, artista y duración | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 7. Subtítulos de YouTube Recibe: id del video (a YouTube) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Arrastrar para cambiar el orden 8. YouTube Music Recibe: id del video (a YouTube Music) | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### traduccion

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Traducir al Español | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Traducir al Español | Español | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Traducir al Español | Inglés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Portugués | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Francés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Italiano | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Alemán | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Neerlandés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Catalán | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Polaco | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Ruso | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Ucraniano | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Turco | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Árabe | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Hebreo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Hindi | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Japonés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Coreano | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Chino (simplificado) | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Traducir al Español | Chino (tradicional) | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Traducir al Español | Indonesio | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Vietnamita | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Tailandés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Sueco | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Danés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Noruego | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Finés | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Griego | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Checo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Rumano | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Traducir al Español | Húngaro | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| — | Traducir con Gemini Apagado. Antes de activarlo vas a ver qué implica. | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Traducir al Español | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### carpetas-excluidas

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Quitar | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Agregar por nombre | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar por nombre | Nombre de la carpeta | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar por nombre | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar por nombre | Agregar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Elegir carpeta | botón | ✅ | ✅ | Tocar: elegir carpeta |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar por nombre | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### salud-del-extractor

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Probar todas las formas ahora | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Bajar y usar yt-dlp (≈18 MB) | botón | ✅ | — | Tocar: guarda datos + cambia lo que se ve |
| — | Formas retiradas (YouTube ya no las permite) · 7 | fila | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### registros

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Enviar al desarrollador | botón | ✅ | ✅ | Tocar: enlace github.com |
| — | Descargar informe (.txt) | botón | ✅ | ✅ | Tocar: guardar archivo (173 bytes) + cambia lo que se ve |
| — | Borrar el registro | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Borrar el registro | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Borrar el registro | Borrar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Vacío. | campo | ✅ | ✅ | Mantener: cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | — | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | — | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Borrar el registro | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### creditos

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### novedades

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Empezar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### tienda-de-estilos

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Instalar desde un archivo (.kijitheme) | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Reintentar | botón | ✅ | ✅ | sin red a propósito: vuelve a intentar y el resultado es el mismo |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### acento

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Nocturne (violeta y cian) | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Aurora (verde y violeta) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Brasa (naranja y rosa) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Menta (verde y celeste) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Océano (azul y cian) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #7C5CFF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #3D7BFF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #3DF5FF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #2EE6A6 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #8BC34A | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #FFD54F | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #FF9800 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #FF7A45 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #E53935 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #FF3D8B | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #B388FF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | #9E9E9E | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | 70% | deslizador | ✅ | ✅ | Mover: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Código (hex) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### personaliza

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Saltar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Nocturne. Oscuro, con vidrio, brillos y la aurora del color de cada canción. | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Grafito. Vidrio de museo: blanco y negro, grises y transparencias. | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Papel. Claro y tranquilo, como leer un libro. | botón | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Marea. Mar de noche: azul profundo, turquesa y vidrio. | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Recorte. Collage de papel: crema, tinta negra y un rojo vivo. | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Consola. Una terminal: negro, verde fósforo y letra de máquina. | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Tocadiscos. Madera, ámbar y la portada girando como un vinilo. | botón | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: cambia lo que se ve |

### bienvenida

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Silenciar | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Saltar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Español | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos |
| — | English | botón | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Siguiente | botón | ✅ | ✅ | Tocar: cambia lo que se ve |

### configuracion-about

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: ya está elegido |
| — | Buscar actualizaciones Una vez por día pregunta a GitHub si hay una versión nueva y te mue… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Buscar ahora | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Página oficial Descargas y novedades de Kiji, en el navegador | botón | ✅ | ✅ | Tocar: enlace kijiplayer.github.io |
| — | Política de privacidad Qué guarda Kiji y a qué servicios se conecta. Se abre en el navegad… | botón | ✅ | ✅ | Tocar: enlace kijiplayer.github.io |
| — | Qué hay de nuevo Lo nuevo de esta versión, en tarjetas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ver bienvenida otra vez Las pantallas del primer inicio. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Créditos Los proyectos libres en los que se basa Kiji. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |

### configuracion-account

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: ya está elegido |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta de YouTube Music Opcional: tus Me gusta y playlists en Kiji. Kiji funciona igual si… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Iniciar sesión | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Scrobbling a ListenBrainz Opcional: guarda lo que escuchas en tu cuenta de ListenBrainz. A… | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Scrobbling a ListenBrainz Opcional: guarda | Tu token de ListenBrainz | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Scrobbling a ListenBrainz Opcional: guarda | ¿Dónde está mi token? | botón | ✅ | ✅ | Tocar: enlace listenbrainz.org |
| Scrobbling a ListenBrainz Opcional: guarda | Conectar | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Scrobbling a Last.fm Apagado. Opcional: lo que escuchas, en tu cuenta de Last.fm | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Scrobbling a Last.fm Apagado. Opcional: | Clave de API (API key) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Scrobbling a Last.fm Apagado. Opcional: | Secreto compartido (shared secret) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Scrobbling a Last.fm Apagado. Opcional: | Guardar | botón | ✅ | ✅ | desactivado en este estado, como corresponde |
| Scrobbling a Last.fm Apagado. Opcional: | Crear una clave | botón | ✅ | ✅ | Tocar: enlace www.last.fm |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Scrobbling a ListenBrainz Opcional: guarda | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### configuracion-appearance

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: ya está elegido |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Liquid Glass real Vidrio transparente con refracción y animaciones tipo agua en la barra, … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Refracción en el borde del vidrio Refracción de verdad y un poco de arcoíris en el borde d… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Tema en vivo El fondo late con la música que suena. Con canciones en el dispositivo sigue … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Tarjeta de racha en Inicio Días seguidos escuchando, tu mejor racha y la semana. Todo qued… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Frase del día en Inicio Frases de escritores, músicos y poetas de dominio público, elegida… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Idioma Español | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Idioma Español | Sistema | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Idioma Español | Español | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Idioma Español | English | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + cambia lo que se ve |
| — | Personaliza Kiji Estilo, color, fuente y fondo, con la vista previa en vivo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Estilo Nocturne | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ícono a juego con el estilo El ícono de Kiji toma los colores de tu estilo y de tu acento. | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ícono de la app El de siempre, a juego con el estilo o uno de los paquetes | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | El de siempre | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos |
| Ícono de la app El | Ícono a juego con el estilo | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | nocturne | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | aurora | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | ember | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | mint | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | ocean | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | graphite | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | paper | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | marea | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | recorte | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | consola | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | tocadiscos | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | neon | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | neon_lima | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | minimal | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | minimal_dark | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | pastel | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | pastel_lila | botón | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Tema Oscuro | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tema Oscuro | Oscuro | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Tema Oscuro | Más oscuro (negro puro) | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tema Oscuro | Claro | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Color de acento Nocturne (violeta y cian) | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Color de acento Nocturne (violeta | Nocturne (violeta y cian) | botón | ✅ | ✅ | Tocar: ya está elegido |
| Color de acento Nocturne (violeta | Aurora (verde y violeta) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | Brasa (naranja y rosa) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | Menta (verde y celeste) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | Océano (azul y cian) | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #7C5CFF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #3D7BFF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #3DF5FF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #2EE6A6 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #8BC34A | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #FFD54F | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #FF9800 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #FF7A45 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #E53935 | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #FF3D8B | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #B388FF | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | #9E9E9E | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | 70% | deslizador | ✅ | ✅ | Mover: cambia un ajuste + guarda datos + cambia lo que se ve |
| Color de acento Nocturne (violeta | Código (hex) | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Fondo El del estilo | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Fondo El del estilo | Elegir una imagen o un GIF | botón | ✅ | ✅ | Tocar: elegir archivo |
| Fondo El del estilo | Elegir un video | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Temas Comparte tu estilo como archivo .kiji o usa uno | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Temas Comparte tu estilo como | Tienda de estilos | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Temas Comparte tu estilo como | Exportar mi estilo | botón | ✅ | ✅ | Tocar: guardar archivo (220 bytes) |
| Temas Comparte tu estilo como | Importar un tema | botón | ✅ | ✅ | Tocar: elegir archivo |
| — | Tipografía La del estilo | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tipografía La del estilo | La del estilo | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Tipografía La del estilo | Space Grotesk | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tipografía La del estilo | Inter | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tipografía La del estilo | Newsreader | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tipografía La del estilo | JetBrains Mono | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tipografía La del estilo | La del sistema | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Densidad Cómoda | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Densidad Cómoda | Cómoda | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Densidad Cómoda | Compacta | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Isla de música Al cambiar de canción, una cápsula arriba muestra cuál suena. Tócala para v… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Formato de hora Según el sistema (9:10 PM) | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Formato de hora Según el | Según el sistema (9:10 PM) | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Formato de hora Según el | 12 horas (9:10 PM) | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Formato de hora Según el | 24 horas (21:10) | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Reducir animaciones Sin animaciones decorativas (por ejemplo, el anillo que respira del bo… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Modo alto rendimiento Animaciones a la máxima frecuencia de la pantalla, más partículas, d… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Idioma Español | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Ícono a juego con el | Cambiar el ícono | botón | — | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Ícono de la app El | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Ícono de la app El | Kiji 1/5 | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | Grafito | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | Papel | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | Neón 1/2 | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | Minimal 1/2 | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Ícono de la app El | Pastel 1/2 | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Modo alto rendimiento Animaciones a | Prender igual | botón | — | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### configuracion-desktop

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: ya está elegido |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Iniciar Kiji al encender la PC Kiji arranca en la bandeja, sin abrir la ventana y sin sona… | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Al cerrar la ventana Preguntar | botón | ✅ | — | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Al cerrar la ventana Preguntar | Preguntar | interruptor | ✅ | — | Tocar: ya está elegido |
| Al cerrar la ventana Preguntar | Minimizar a la bandeja | interruptor | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Al cerrar la ventana Preguntar | Salir de Kiji | interruptor | ✅ | — | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Atajos globales Controlan la música aunque Kiji no esté al frente o esté en la bandeja | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Reproducir o pausar Ctrl + Alt + P | botón | ✅ | — | desactivado en este estado, como corresponde |
| — | Canción siguiente Ctrl + Alt + → | botón | ✅ | — | desactivado en este estado, como corresponde |
| — | Canción anterior Ctrl + Alt + ← | botón | ✅ | — | desactivado en este estado, como corresponde |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Kiji Dev Herramientas de Kiji Dev | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### configuracion-lyrics

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: ya está elegido |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Tamaño de las letras Normal | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Tamaño de las letras Normal | Chico | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Tamaño de las letras Normal | Normal | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Tamaño de las letras Normal | Grande | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Diseño Automático | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Diseño Automático | Automático | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Diseño Automático | Una columna | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Diseño Automático | Dos columnas | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Vista Completo | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Vista Completo | Completo | interruptor | ✅ | ✅ | Tocar: ya está elegido |
| Vista Completo | Simple | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| Vista Completo | Escaparate | interruptor | ✅ | ✅ | Tocar: cambia de pantalla + cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Mostrar marca Kiji Un logo chico en una esquina del escaparate | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Fuentes de letras Todas prendidas. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Traducción de letras Al español · en tu dispositivo | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Tamaño de las letras Normal | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### configuracion-player

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: ya está elegido |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Recordar la cola al cerrar Al abrir Kiji, vuelve a la canción y al segundo donde quedó, en… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Saltar las partes sin música En los videos musicales salta intros, finales y diálogos con … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Clásico | botón | ✅ | ✅ | Tocar: ya está elegido |
| — | Compacto | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Inmersivo | botón | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Mostrar nombres de los botones Letra, Cola, Sonido, Temporizador y Momento, con su nombre … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Reacciones de teatro 🍅 y 🌹 en el reproductor (y sacudir el teléfono para un tomate). Con… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Sonido Apagados: la música suena tal cual. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Transición suave entre canciones Apagada No | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | ✅ | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| — | Vibrar con las reacciones Un golpe con cada tomate y uno largo con la ovación. | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Pausar al silenciar Si bajas el volumen del teléfono a cero, la música se pausa; al subirl… | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Retomar al conectar el Bluetooth Al conectar auriculares o un parlante Bluetooth, la canci… | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Música sin cortes en segundo plano Android puede frenar a Kiji con la pantalla apagada. To… | botón | — | ✅ | Tocar: SIN EFECTO |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |

### configuracion-privacy

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: ya está elegido |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Guardar búsquedas recientes Se muestran arriba al buscar y quedan solo en este dispositivo… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + cambia lo que se ve |
| — | Actualizar el descifrador de YouTube Si YouTube cambia, Kiji baja un descifrador nuevo del… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Borrar las búsquedas recientes 0 guardadas en este dispositivo | botón | ✅ | ✅ | Tocar: cambia lo que se ve |
| — | Borrar el historial de escucha 6 canciones recordadas | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Borrar el historial de escucha | Cancelar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Borrar el historial de escucha | Borrar | botón | ✅ | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Pruebas automáticas del extractor Al abrir Kiji (si pasaron 12 h), cada 12 h en la PC y un… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Salud del Extractor Cómo está funcionando YouTube hoy. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Guardar un registro en este dispositivo Ayuda a entender una falla. Sin datos personales, … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ofrecer un informe cuando algo falla Kiji pregunta si quieres avisar al desarrollador. Nun… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ver el registro y los informes Leer el registro, descargar un informe (.txt) o mandarlo al… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Importar desde otra app Playlists, me gusta e historial de Echo, Metrolist, InnerTune u Ou… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Copia de seguridad de Kiji Copia automática diaria · última: hoy [hora] | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |
| Borrar el historial de escucha | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |

### configuracion-storage

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | — | Escribir: cambia lo que se ve |
| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | ✅ | — | Tocar: ya está elegido |
| — | En la PC Bandeja, atajos globales y controles de Windows | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | ✅ | — | Tocar: cambia lo que se ve |
| — | Sincronizar con el teléfono Playlists, «Me gusta», rachas y estadísticas por tu Wi‑Fi, sin… | botón | ✅ | — | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Almacenamiento Cuánto ocupa Kiji y qué se puede limpiar. | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Música de este dispositivo Las canciones guardadas en el teléfono o la PC aparecen en la B… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Qué ver en la Biblioteca Elige qué aparece. Lo que ocultes no se borra. | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Qué ver en la Biblioteca | Cerrar | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué ver en la Biblioteca | Música de este dispositivo Las canciones guardadas en el teléfono o la PC aparecen en la B… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Playlists | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Canciones | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Descargadas | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Artistas | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Álbumes | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Qué ver en la Biblioteca | Carpetas | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Carpetas excluidas Las notas de voz y los audios de WhatsApp, Telegram y las grabadoras no… | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Ocultar audios cortos No muestra en la Biblioteca los audios de menos de 30 segundos (avis… | interruptor | ✅ | — | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Descargar solo con WiFi No usa los datos móviles para descargar. | interruptor | ✅ | ✅ | Tocar: guarda datos + cambia lo que se ve |
| — | Bajar la letra con las descargas Se guarda junto a la canción para verla sin internet. Se … | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Descargar lo que me gusta Al dar me gusta a una canción de YouTube, se baja sola para escu… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Límite de espacio para descargas Usado: 0 B Sin límite | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve. En la PC se abre tocando el valor, a la derecha |
| — | Límite de la caché Lo ya escuchado se guarda para no bajarlo otra vez. Lo más viejo se bor… | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve. En la PC se abre tocando el valor, a la derecha |
| — | Vaciar la caché Libera espacio. Las descargas no se tocan. | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ahorro de datos Con datos móviles, YouTube suena en la calidad más baja (gasta unas 4 vece… | interruptor | ✅ | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ver y borrar descargas | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | ✅ | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | ✅ | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | ✅ | ✅ | Tocar: reproducción + cambia lo que se ve |
| — | Sincronizar con la PC Playlists, «Me gusta», rachas y estadísticas por tu Wi‑Fi, sin nube | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Qué ver en la Biblioteca | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Carpetas de música Elige qué carpetas del teléfono se ven en la Biblioteca | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas | Sincronizar con la PC Playlists, «Me gusta», rachas y estadísticas por tu Wi‑Fi, sin nube | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas | Almacenamiento Cuánto ocupa Kiji y qué se puede limpiar. | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas | Qué ver en la Biblioteca Elige qué aparece. Lo que ocultes no se borra. | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas | Carpetas de música Elige qué carpetas del teléfono se ven en la Biblioteca | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas | Carpetas excluidas Las notas de voz y los audios de WhatsApp, Telegram y las grabadoras no… | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas | Descargar solo con WiFi No usa los datos móviles para descargar. | interruptor | — | ✅ | Tocar: guarda datos + cambia lo que se ve |
| Límite de espacio para descargas | Bajar la letra con las descargas Se guarda junto a la canción para verla sin internet. Se … | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Límite de espacio para descargas | Descargar lo que me gusta Al dar me gusta a una canción de YouTube, se baja sola para escu… | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| Límite de espacio para descargas | Límite de espacio para descargas Usado: 0 B Sin límite | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas › Vaciar la caché Libera espacio. | Cerrar | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas › Vaciar la caché Libera espacio. | Cancelar | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas › Vaciar la caché Libera espacio. | Vaciar | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist | Nueva playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | — | ✅ | Escribir: cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist › Nueva playlist | Cancelar | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist › Nueva playlist | Guardar | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist | Late Night Drive 4 canciones | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Límite de espacio para descargas › Agregar a playlist | Sunday Morning 2 canciones | botón | — | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Límite de la caché Lo ya escuchado se guarda para no bajarlo otra vez. Lo más viejo se bor… | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Vaciar la caché Libera espacio. Las descargas no se tocan. | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Ahorro de datos Con datos móviles, YouTube suena en la calidad más baja (gasta unas 4 vece… | interruptor | — | ✅ | Tocar: cambia un ajuste + guarda datos + cambia lo que se ve |
| — | Ver y borrar descargas | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| — | Reproducir | botón | — | ✅ | Tocar: reproducción + cambia lo que se ve |

### configuracion

| Dónde | Elemento | Tipo | Windows | Android | Notas |
|---|---|---|---|---|---|
| — | Buscar una opción… | campo | ✅ | ✅ | Escribir: cambia lo que se ve |


| — | Apariencia Estilo, tema, colores, letra, idioma y animaciones | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Cuenta YouTube Music opcional: iniciar sesión y sincronizar | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Reproductor y audio Ecualizador, transición, Bluetooth y batería | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Letras Tamaño, fuentes y traducción de las letras | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Descargas y almacenamiento Descargas, caché, espacio, datos móviles y música local | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Privacidad y datos Qué guarda Kiji, historial, copias, registros y cuenta | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Acerca de Versión, novedades, actualizaciones y créditos | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Kiji Dev Herramientas de Kiji Dev | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Atrás | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Paper Lanterns Mira Solenne | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| — | Agregar a playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Sombreado | fila | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Nueva playlist | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cerrar | fila | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Nombre de la playlist | campo | — | ✅ | Escribir: cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Cancelar | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist › Nueva playlist | Guardar | botón | — | ✅ | Tocar: abre una hoja o un diálogo + cambia lo que se ve |
| Agregar a playlist | Late Night Drive 4 canciones | botón | — | ✅ | Tocar: cambia de pantalla + cambia lo que se ve |
| Agregar a playlist | Sunday Morning 2 canciones | botón | — | ✅ | Tocar: cambia de pantalla + guarda datos + cambia lo que se ve |
| — | Reproducir | botón | — | ✅ | Tocar: reproducción + guarda datos + cambia lo que se ve |