# Mantenimiento de Kiji sin estar encima

Para quien cuida Kiji mientras no hay desarrollo activo. Todo se hace en PowerShell, dentro de la copia local
del repo. Donde dice `<llave>` va la ruta de la llave privada del solver: nunca se copia al repo, a un chat ni a
un correo.

## En una frase

Si te llega un correo de GitHub, mira la tabla. Casi siempre no hay que hacer nada. Lo que sí vale la pena es
**firmar el solver** cuando el mecánico abre un PR: son cinco minutos.

| Aviso | ¿Hago algo? |
|---|---|
| PR **«Solver de YouTube: yt-dlp/ejs X.Y.Z (falta firmar)»** | **Sí.** Sección 1. |
| Issue **«…(falta firmar)»** (el mecánico no pudo abrir el PR) | **Sí.** Abre el enlace del issue y sigue la sección 1. |
| Issue **«Prueba diaria del extractor: YouTube no da el audio»** | **Sí, en unos días.** No suena nada hace 3 días. Si hay PR del mecánico, sección 1. Si no, sección 2. |
| Issue de una persona con «no suena YouTube» | Compruébalo en tu teléfono. Si a ti también te falla, sección 2. |
| Aviso de seguridad de GitHub sobre un **secreto filtrado** | **Sí, el mismo día.** Sección 4. |
| Correo de GitHub: «Scheduled workflow disabled» | **Sí, un clic.** Sección 3. |
| Corrida con aviso amarillo («suena con respaldo», «bloqueo») | No. Kiji sigue sonando, o YouTube bloqueó a los servidores de GitHub. |
| Una corrida roja suelta de CI o Pages | No, si no estabas cambiando nada. Suele ser la red. |
| PR de Dependabot o de versiones de paquetes | No. Con Kiji funcionando, actualizar paquetes trae más riesgo que ventaja. |
| Ideas, preguntas, estrellas y forks | No hay apuro. |
| PR del bot de Scoop (Excavator) o de winget | No. Se resuelven solos o los revisa Microsoft. |

## 1. Firmar un solver nuevo (el mecánico abrió un PR)

**Qué pasó:** YouTube cambió su reproductor. El mecánico probó la última versión de yt-dlp/ejs, vio que funciona y
dejó un candidato sin firmar. Kiji **no lo usa** hasta que lo firmes; unir el PR sin firmar no arregla ni rompe nada.

1. Abre el PR y mira que la tabla diga ✅ en la versión nueva. Entra al enlace de yt-dlp/ejs y comprueba que esa
   versión existe y no tiene avisos raros.
2. En PowerShell (cambia `X.Y.Z` por la versión del PR):

   ```powershell
   cd <carpeta del repo>
   git fetch
   git switch mecanico/solver-X.Y.Z
   flutter pub get
   dart run tool/solver_sign.dart accept <llave>
   ```

   Tiene que terminar en «Listo: el candidato quedó firmado». Si dice que la llave no es la de Kiji, no cambió nada:
   revisa la ruta.
3. Sube la firma:

   ```powershell
   git add -A solver
   git commit -m "Solver X.Y.Z firmado"
   git push
   ```

4. En GitHub, une el PR (*Merge*). En *Files changed* solo debe haber cambios dentro de `solver/`.
5. Comprueba que quedó publicado:

   ```powershell
   git switch master; git pull
   dart run tool/solver_sign.dart verify
   ```

   Debe decir «Firma válida» con la serie nueva. Las apps 1.0 o más nuevas lo bajan solas: enseguida si el suyo falla,
   y si no, en unas 12 horas. No hace falta sacar una versión.

## 2. Versión de emergencia (el solver no alcanza)

Solo si YouTube no suena en Kiji y no hay PR del mecánico que lo arregle.

1. Espera uno o dos días y mira si [yt-dlp](https://github.com/yt-dlp/yt-dlp/issues) o
   [Metrolist](https://github.com/MetrolistGroup/Metrolist/releases) ya lo resolvieron. Casi siempre el arreglo sale de
   ahí.
2. Comprueba la falla desde tu PC: `dart run tool/extractor_pc.dart --sin-issue`. Muestra qué forma falla y por qué.
3. Crea la rama y arregla. Lo normal es cambiar una versión en `lib/features/yt_music/data/yt_clients.dart`
   (tabla de síntomas en [EXTRACTOR.md](EXTRACTOR.md)):

   ```powershell
   git switch master; git pull
   git switch -c arreglo/1.0.1
   ```

4. Prueba: `flutter analyze`, `flutter test`, `dart run tool/extractor_pc.dart --sin-issue`, y Kiji en tu teléfono.
5. Sube la versión y escribe las notas:

   ```powershell
   dart run tool/version.dart 1.0.1
   ```

   Te dice el número de compilación (N). Escribe dos o tres líneas en `CHANGELOG.md`,
   `fastlane/metadata/android/es-ES/changelogs/N.txt` y `en-US/changelogs/N.txt`.
6. `git add -A`, `git commit -m "1.0.1: YouTube vuelve a sonar"`, `git push -u origin arreglo/1.0.1`. Abre el PR, espera
   el CI en verde y únelo.
7. Publica con la etiqueta (esto sí llega a la gente):

   ```powershell
   git switch master; git pull
   git tag v1.0.1
   git push origin v1.0.1
   ```

   GitHub compila, firma y publica en unos 30 minutos. Obtainium, la página y Scoop se actualizan solos. itch.io, no:
   `.\itch_subir.ps1 1.0.1`.

**Nunca** cambies la clave de firma de Android ni el identificador de la app: quien ya usa Kiji tendría que
desinstalar y perdería sus datos.

## 3. Que las pruebas diarias sigan vivas

GitHub apaga las tareas programadas de un repo público cuando pasan **60 días sin commits**. Te avisa por correo antes.

- Con el correo: Actions → «Prueba diaria del extractor» → **Enable workflow**. Un clic.
- Si están apagadas, el mecánico tampoco corre, porque va después de esa prueba. Kiji sigue funcionando igual.

Para que el mecánico pueda abrir PR (una sola vez): Settings → Actions → General → Workflow permissions → marca
**«Allow GitHub Actions to create and approve pull requests»** → Save. Sin eso deja la rama lista y avisa con un issue.

## 4. Si se filtra una llave

- **La del solver:** crea otra con `keygen` y saca una versión con la pública nueva ([SOLVER.md](SOLVER.md), al final).
- **La de firma de Android:** no publiques nada. Borra los secretos `KIJI_*` del repo (Settings → Secrets and variables →
  Actions) y busca ayuda antes de seguir: no se puede cambiar sin afectar a todos.
- **Un token de GitHub, itch.io u otra tienda:** revócalo en esa página y crea otro.

## 5. Una vez al mes (diez minutos, opcional)

1. Abre Kiji y pon una canción de YouTube.
2. Mira la pestaña Actions: la prueba diaria debe estar en verde.
3. Mira los issues con la etiqueta `error`.

## 6. Publicar una beta (cuando haya algo que probar)

En Kiji, «Configuración → Acerca de → Canal de actualizaciones» viene en **Estable**. Quien elige **Beta** recibe también las pre-releases de GitHub. Los
demás no se enteran: la página de descarga, Scoop y Kiji en Estable solo miran la última versión final. **La 1.0 sale como versión final, no como beta.**

1. Con los cambios unidos a `master` y el CI en verde, sube la versión con `-beta.N`:

   ```powershell
   git switch master; git pull
   git switch -c beta/1.1.0-beta.1
   dart run tool/version.dart 1.1.0-beta.1
   ```

   El número de compilación sube solo, también en las betas. No lo toques: Android no deja instalar encima uno más bajo.
2. Escribe las notas en `CHANGELOG.md` y en los dos `changelogs/N.txt` de fastlane, igual que en una versión normal. La primera línea dice que es una
   versión de prueba y qué hay que probar.
3. Abre el PR, espera el CI y únelo. Después, la etiqueta:

   ```powershell
   git switch master; git pull
   git tag v1.1.0-beta.1
   git push origin v1.1.0-beta.1
   ```

   `release.yml` ve el `-beta.` y la publica como **pre-release**, firmada con la misma clave.
4. Comprueba en la página de Releases que diga **Pre-release** y que la de arriba con **Latest** siga siendo la final. Si no, edita la release y marca
   «Set as a pre-release».
5. En un teléfono con el canal en Beta: «Buscar ahora» tiene que ofrecerla.

**Si la beta sale mal:** arregla y publica `-beta.2`. No borres la anterior ni publiques un número más bajo: a quien ya la instaló no le llegaría.

**Cuando esté lista:** `dart run tool/version.dart 1.1.0` y sección 2, paso 7. Los del canal Beta también reciben la final, porque `1.1.0` es más nueva que
`1.1.0-beta.N`.

**Volver a Estable** no desinstala la beta: Kiji se queda en ella hasta que salga una final más nueva. Para volver antes hay que hacer una copia de
seguridad, desinstalar e instalar la final.

No subas las betas a itch.io, SourceForge, winget ni Scoop: esas tiendas no distinguen una beta de una final.
