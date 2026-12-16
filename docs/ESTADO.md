# Estado de Kiji (16/12/2026)

Archivo vivo: se actualiza al empezar y al terminar cada sesión larga.

## Dónde quedó todo

- **Publicada:** 0.9.0 (05/12/2026, `master` `65609c6`, etiqueta `v0.9.0`). `master` limpio, sin stashes.
- **PR abiertos en Kiji:** ninguno. Muchas ramas viejas ya unidas (bloques de la 0.9, versiones 0.6–0.9): no se tocan.
- **Issue abierto:** #51 «Prueba diaria del extractor» (`error`, `extractor`), del 06/12. La prueba diaria
  volvió a pasar del 07/12 al 16/12 (VISIONOS volvió a funcionar), pero el issue sigue abierto: se cierra solo con la
  próxima corrida en verde que lo detecte, o a mano.
- **CI:** la última corrida de CI (`master`, 05/12) quedó en verde; Linux tiene `continue-on-error` y todavía no compila
  (WPE WebKit, ver `CLAUDE.md` §7). La prueba diaria del extractor: verde desde el 07/12.
- **winget:** PR microsoft/winget-pkgs#490138 (0.8.6) abierto. CLA firmado, validación automática aprobada
  (`Azure-Pipeline-Passed`), con la etiqueta `Policy-Test-1.2`: espera la revisión manual de un moderador de Microsoft
  desde el 26/11. Sin cambios desde entonces.
- **Trabajo previo de la 0.9.1:** no había nada (ni ramas, ni commits, ni archivos a medias).

## Qué falla hoy

- **El solver (todas las formas que descifran: WEB_REMIX, TVHTML5_SIMPLY…)** falla con
  `preparar: a.addOnDisposeCallback is not a function`. Kiji suena solo por VISIONOS.
  - Causa: el preprocesado del solver de yt-dlp/ejs **0.8.0** borra las llamadas de herencia del reproductor
    (`g.z(Sub, Base)`); el reproductor nuevo crea al cargar un objeto de una de esas clases y revienta
    (yt-dlp/ejs#79). La variante TV que se bajaba desde la 0.9.0 ya también trae ese patrón.
  - Arreglo de yt-dlp: **ejs 0.9.0** (05/12/2026, PR yt-dlp/ejs#81, «prototype helper»).

## Qué se hace en esta sesión

Rama `release/0.9.1`:
1. Solver a ejs 0.9.0 (copiado sin modificar) con el puente nuevo (`require` propio y `jsc.default`).
2. Respaldo en Windows: si una forma revienta, la cadena sigue hasta VISIONOS.
3. Solver actualizable y firmado (Ed25519), con interruptor en Ajustes.
4. Prueba diaria: «suena con respaldo» = aviso; «no suena nada» = falla.
5. «Reproduciendo desde» con el nombre de la playlist.
6. Versión 0.9.1, notas ES/EN, APK e instalador. **Sin publicar.**

Después, rama `v1.0` (desde la 0.9.1): Inicio nuevo con la ruleta «Aleatorio», reproductor nuevo, PC compacta,
almacenamiento y Linux.

## Cosas a medias que no son de la 0.9.1 ni de la 1.0 (no se tocan)

- itch.io: borrar las subidas viejas de la 0.8.6 y nombrar las de la 0.9.0 (David).
- SourceForge: confirmar que copió la 0.9.0.
- Carpeta `.vscode/` sin seguimiento en la copia local (no es de Kiji; se deja como está).
