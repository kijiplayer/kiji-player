# Solver actualizable y firmado (desde la 0.9.1)

El solver de yt-dlp/ejs (`assets/solver/`) descifra el audio de YouTube en las formas que lo
necesitan (WEB_REMIX, TVHTML5_SIMPLY). Cuando YouTube cambia su reproductor y el solver deja de
servir, se puede mandar uno nuevo **sin sacar una versión de Kiji**:

1. El repo oficial publica `solver/solver.json` (los dos `.js` + un número de serie) y su firma
   `solver/solver.json.sig` en `master`.
2. Kiji pregunta como mucho cada 12 h (y enseguida si el solver falla, como mucho cada 10 min). Es
   una descarga simple de `raw.githubusercontent.com`: sin identificadores, sin estadísticas, sin
   nada del usuario.
3. Kiji comprueba la firma **Ed25519** con la llave pública incluida en la app
   (`lib/features/yt_music/data/solver_keys.dart`). Si no cuadra, lo descarta y sigue con el
   incluido. También lo vuelve a comprobar cada vez que lo carga.
4. Solo lo usa si su serie es **mayor** que la del incluido (`bundledSolverSerial` en
   `solver_updates.dart`). Si el bajado falla, hasta reiniciar vuelve al incluido.
5. Configuración → Privacidad → «Actualizar el descifrador de YouTube» lo apaga.

El solver es código de yt-dlp/ejs copiado **sin modificar** (Unlicense; ver
`assets/solver/LICENSES.md`). Corre dentro de un Web Worker en la WebView, igual que el incluido.

## Dónde lo busca Kiji (y qué hacer al publicar la 1.0)

- Dirección fija en la app (`SolverUpdates.baseUrl`, `solver_updates.dart`):
  `https://raw.githubusercontent.com/kijiplayer/kiji-player/master/solver/` → `solver.json` y `solver.json.sig`.
  Siempre la rama **`master`**, nunca la de la versión.
- Hoy (17/12/2026) `master` **no tiene** `solver/`: el paquete firmado (serie 2, yt-dlp/ejs 0.9.0) está en la rama
  `v1.0`. Mientras tanto, las apps que lo pidan reciben 404 y siguen con el incluido (sin aviso, sin error visible).
- **Al publicar la 1.0** el PR `v1.0` → `master` lleva `solver/`, así que queda en su lugar al unir. Comprobar
  después de unir (no hace falta firmar de nuevo):

  ```powershell
  git checkout master; git pull
  dart run tool/solver_sign.dart verify   # «Firma válida (serie 2, …)»
  curl.exe -sI https://raw.githubusercontent.com/kijiplayer/kiji-player/master/solver/solver.json.sig   # 200
  ```

- La 1.0 trae ese mismo solver incluido (`bundledSolverSerial = 1`); el de `master` tiene serie 2, así que la app lo
  baja una vez y usa el mismo código ya firmado. Es esperado y no molesta.
- Un solver nuevo **antes** de la 1.0 también va a `master` (PR solo con `solver/`): las apps 0.9.0 no lo usan (no traen
  la función), pero así queda listo para la 1.0 y la prueba diaria lo comprueba.

## Una sola vez: crear la llave (David)

La llave **privada** vive solo en `kiji-keys`. Nunca en el repo ni en otra carpeta.

```powershell
cd C:\Users\User\kiji-mudanza\kiji-player
dart run tool/solver_sign.dart keygen C:\Users\User\kiji-keys\solver_ed25519.key
```

- Guarda la privada en esa ruta y escribe la **pública** en `solver_keys.dart`.
- Se niega a guardar la llave dentro del repo y a pisar una que ya exista.
- Haz una copia de la privada junto a las otras llaves de `kiji-keys`.
- Sube `solver_keys.dart` (solo la pública) en el PR de la versión. Las apps que salgan sin la llave
  pública nunca usan un solver bajado.

## Cada vez que haya que mandar un solver nuevo

1. Bajar `yt.solver.lib.js` y `yt.solver.core.js` de la release nueva de
   https://github.com/yt-dlp/ejs/releases (sin modificarlos) a una carpeta fuera del repo.
2. Empaquetar con una serie mayor que la del incluido y que la última publicada:

   ```powershell
   dart run tool/solver_sign.dart pack --serial 2 --source "yt-dlp/ejs 0.9.1" --lib C:\ruta\yt.solver.lib.js --core C:\ruta\yt.solver.core.js
   ```

3. Firmar (comprueba la firma al terminar):

   ```powershell
   dart run tool/solver_sign.dart sign C:\Users\User\kiji-keys\solver_ed25519.key
   ```

4. Commit de `solver/solver.json` y `solver/solver.json.sig` en una rama, PR a `master`. Al unir,
   la prueba diaria del extractor también prueba el solver publicado.
5. Para comprobar sin firmar de nuevo: `dart run tool/solver_sign.dart verify`.

En la versión siguiente de Kiji, copiar esos `.js` a `assets/solver/` y subir `bundledSolverSerial`
al mismo número (así el incluido vuelve a ser el más nuevo).

## El mecánico (`.github/workflows/mecanico.yml`)

Después de cada prueba diaria, si el solver ya no descifra el reproductor, prueba la última versión de
yt-dlp/ejs y abre un PR con ella en `solver/candidato/`, **sin firmar**. La app no mira esa carpeta: unir el
PR sin firmar no cambia nada. Para aceptarlo, en la rama del PR:

```powershell
dart run tool/solver_sign.dart accept C:\Users\User\kiji-keys\solver_ed25519.key
```

Pone el candidato en `solver/`, lo firma y lo comprueba; si la llave no es la de Kiji, no cambia nada.
Pasos completos: [MANTENIMIENTO.md](MANTENIMIENTO.md). Ensayo a mano (con Node): `node tool/solver_mechanic.mjs --forzar`.

## Si se pierde o se filtra la llave privada

- Crear otra con `keygen` (otra ruta) y sacar una versión de Kiji con la pública nueva.
- Si se filtró: quitar la pública vieja de `solver_keys.dart` en esa versión. Las versiones viejas la
  siguen aceptando, pero solo ejecutan el solver dentro del Worker de la WebView (sin acceso a
  archivos ni a la cuenta).
