# Estado de Kiji (16/12/2026, al cerrar la sesión)

Archivo vivo: se actualiza al empezar y al terminar cada sesión larga.

## Dónde quedó todo

- **Publicada:** 0.9.0 (05/12/2026, `master` `65609c6`, etiqueta `v0.9.0`).
- **0.9.1 lista para «publica» (falta prueba en Android).** Probada en la app real de Windows el 17/12:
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
   `tool/solver_sign.dart`, pasos en `docs/SOLVER.md`. Interruptor en Privacidad. **La llave pública todavía no está:**
   sin ella, la app nunca usa un solver bajado (sigue con el incluido).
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
  `continue-on-error` hasta probar el paquete en una Linux de verdad. AppImage: sin hacer.

Falta de la 1.0: «Teléfono sincronizado» (no existe sincronización entre teléfono y PC: hay que diseñarla sin
servidores), lista de canciones con columnas en la PC, isla del reproductor de la PC, AppImage, Audio Lab y
Calidad/Rayos X (Etapa 3), decidir si el inmersivo es el reproductor de fábrica en el teléfono.

## Qué falla hoy

- **Linux** compila, pero nadie lo abrió todavía en una Linux de verdad.
- Nada probado en el teléfono en esta sesión (no estaba conectado) ni en la app de Windows (Kiji de la PC estaba
  abierto: es de una sola instancia).

## Cosas a medias que no son de la 0.9.1 ni de la 1.0 (no se tocan)

- itch.io: borrar las subidas viejas de la 0.8.6 y nombrar las de la 0.9.0 (David).
- SourceForge: confirmar que copió la 0.9.0.
- Carpeta `.vscode/` sin seguimiento en la copia local (no es de Kiji; se deja como está).
