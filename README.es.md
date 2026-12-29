<p align="center">
  <b>Kiji Player — reproductor de música libre y de código abierto para Android y Windows.</b><br>
  <a href="https://kijiplayer.github.io/kiji-player/">Descárgalo en kijiplayer.github.io/kiji-player</a>
</p>

<p align="center">
  <a href="README.md">English</a> | <b>Español</b>
</p>

<p align="center">
  <img src="assets/branding/kiji_logo.svg" width="112" height="112" alt="Logo de Kiji Player">
</p>

<h1 align="center">Kiji Player</h1>

<p align="center">
  Un reproductor de música libre para Android y Windows.<br>
  Sin anuncios, sin pagos y sin rastreo.
</p>

---

Kiji reproduce la música de tu dispositivo, YouTube Music sin cuenta y tu propio servidor. Todo lo tuyo (la
cola, las playlists, el historial, las estadísticas y las descargas) se queda en tu dispositivo.

**Escuchar**
- Un Inicio que empieza con la **ruleta «Aleatorio»**: gírala cuando no sepas qué poner. DJ Kiji arma una
  mezcla con lo que escuchas.
- Tus archivos, YouTube Music, música libre en FLAC del Internet Archive (Creative Commons y dominio
  público, con la licencia siempre a la vista) y tu servidor Navidrome, compatible con Subsonic o WebDAV.
- Descargas para escuchar sin conexión, con su letra.
- Letras sincronizadas y karaoke palabra por palabra, con traducción en el propio dispositivo si quieres.

**Sonido**
- Ecualizador de 10 bandas (Android 9 o más nuevo, y Windows), bajos, velocidad, tono, mezcla entre
  canciones y reproducción sin silencios.
- Volumen parejo, para que ninguna canción te sorprenda, y Rayos X, que estima si un FLAC viene de un MP3.

**Tuyo**
- Siete estilos, de una terminal verde a un tocadiscos de madera, más tu color, tu letra y tu fondo, un
  estilo para cada canción y temas de la comunidad.
- Reproductor inmersivo o compacto, modo auto y, en Windows, un modo mini siempre encima.
- Tu resumen por semana, mes o año, rachas y reacciones de teatro 🍅🌹.
- Widgets y paquetes de íconos en Android.

**Sin ataduras**
- El teléfono y la PC se sincronizan por tu Wi‑Fi, con cifrado y sin nube.
- Importa desde Spotify, Apple Music, SoundCloud, YouTube, Echo Music, Metrolist y `.m3u`. Copia de
  seguridad completa.
- En español e inglés.

## Privacidad

Kiji no tiene telemetría, analíticas, anuncios ni servidores propios. Iniciar sesión es siempre opcional. Tu
resumen, tus recomendaciones y DJ Kiji se calculan en tu dispositivo. La red se usa para lo que pides
(reproducir, buscar, letras) y para unas pocas comprobaciones que se apagan en Configuración. El detalle está
en la [política de privacidad](https://kijiplayer.github.io/kiji-player/privacy/).

## Capturas

<p align="center">
  <img src="docs/capturas/inicio_es.png" width="180" alt="Inicio con la ruleta">
  <img src="docs/capturas/reproductor_es.png" width="180" alt="Reproductor inmersivo">
  <img src="docs/capturas/letras_es.png" width="180" alt="Letra sincronizada">
  <img src="docs/capturas/resumen_es.png" width="180" alt="Tu resumen">
</p>
<p align="center">
  <img src="docs/capturas/biblioteca_es.png" width="180" alt="Biblioteca">
  <img src="docs/capturas/playlist_es.png" width="180" alt="Playlist con su cabecera">
  <img src="docs/capturas/buscar_es.png" width="180" alt="Buscar: Sorpréndeme, ánimos y géneros">
</p>
<p align="center">
  <img src="docs/capturas/pc_es.png" width="744" alt="Kiji en Windows">
</p>

<p align="center"><sub>Las canciones, artistas, portadas y letras de las capturas son inventadas.</sub></p>

## Instalación

Las versiones se publican en [Releases](https://github.com/kijiplayer/kiji-player/releases). Kiji
funciona en Android 7 o más nuevo, en Windows 10/11 y en Linux (beta).

**Linux (beta):** descarga `Kiji-Player-Linux-x86_64.AppImage`, dale permiso de ejecución (`chmod +x`) y ábrelo. Funciona
en distribuciones de 64 bits de 2022 en adelante (probado en Ubuntu 22.04 y 24.04, Debian 12 y Fedora). En esta beta no hay
inicio de sesión, traducción de letras ni sincronización con el teléfono, y las contraseñas de los servidores no se recuerdan.

<p>
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/kijiplayer/kiji-player"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Consíguelo en Obtainium" height="54"></a>
  <a href="https://kijiplayer.itch.io/kiji-player"><img src="docs/site/img/itchio.svg" alt="Disponible en itch.io" height="54"></a>
  <a href="https://alternativeto.net/software/kiji-player/about/?utm_source=badge&utm_medium=referral"><img src="https://alternativeto.net/static/badges/badge-compact-color.svg" alt="Kiji Player | AlternativeTo" height="54"></a>
  <a href="https://sourceforge.net/p/kiji-player/"><img alt="Download Kiji Player" src="https://sourceforge.net/sflogo.php?type=18&amp;group_id=4178842" width=200></a>
</p>

Con Obtainium, Kiji se actualiza en Android directamente desde esas versiones. Si pregunta qué APK usar, elige `Kiji-Player.apk` (sirve en cualquier teléfono) o el de tu arquitectura (`arm64-v8a` en la mayoría).

En Windows también se puede instalar con [Scoop](https://scoop.sh):

```pwsh
scoop bucket add kiji https://github.com/kijiplayer/scoop-kiji
scoop install kiji/kiji-player
```

También disponible en [SourceForge](https://sourceforge.net/projects/kiji-player/) e [itch.io](https://kijiplayer.itch.io/kiji-player).

Para compilarlo tú mismo necesitas [Flutter](https://flutter.dev) 3.47 o más nuevo:

```bash
flutter pub get
flutter build apk --flavor prod   # Android
flutter build windows             # Windows
```

El APK de Android se puede volver a compilar y comparar con el publicado: ver
[docs/REPRODUCIBLE_BUILDS.md](docs/REPRODUCIBLE_BUILDS.md).

## Licencia y créditos

Kiji es software libre bajo la licencia [GNU GPL-3.0](LICENSE).

Se basa en el trabajo de [Echo Music](https://github.com/EchoMusicApp/Echo-Music) y
[Metrolist](https://github.com/MetrolistGroup/Metrolist), dos reproductores libres para Android, y
de los proyectos de los que ellos descienden. La lista completa, con qué se tomó de cada uno, está
en [CREDITS.md](CREDITS.md).

Kiji se programa con ayuda de inteligencia artificial: buena parte del código se escribe con un asistente
de IA, y cada cambio lo revisa y aprueba una persona. La app solo usa IA si activas la traducción de letras
con Gemini, con tu propia clave.

Kiji es un proyecto independiente, compatible con YouTube Music. No está afiliado ni respaldado por
Google ni YouTube.
