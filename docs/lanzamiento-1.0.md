# Textos del lanzamiento de Kiji 1.0

Listos para copiar. Nada de esto se publica solo. Los enlaces de descarga funcionan **después** de publicar la v1.0.0.
Capturas: `kiji-interno\lanzamiento-1.0\` (canciones, artistas y portadas inventadas).

Reglas para todos los textos: decir que Kiji se hace con ayuda de IA; Linux siempre como «beta»; no decir
«oficial» de YouTube ni de Google.

---

## 1. GitHub

La release se crea sola al subir la etiqueta, con las notas cortas de `fastlane/.../changelogs/18.txt` y la tabla de
descargas. Después, *Edit release* y pega esto **arriba** de «What's new» (lo demás se deja):

> **Kiji 1.0 is here.** A new Home with the Shuffle wheel, an immersive player, your recap, DJ Kiji, four new styles, and
> your phone and PC in sync over your own Wi‑Fi. Also new: a Linux beta. Still free, with no ads and no tracking.
>
> Update over your current version: your playlists, likes, streaks, downloads and settings stay.
> Full list, in English and Spanish: [CHANGELOG](https://github.com/kijiplayer/kiji-player/blob/master/CHANGELOG.md).

**Descripción del repo** (About):
Free, open-source music player for Android, Windows and Linux (beta): your files, YouTube Music and your own server. No ads, no tracking.

**Topics:** `music-player` `flutter` `android` `windows` `youtube-music` `lyrics` `navidrome` `subsonic` `gplv3` `privacy`

---

## 2. itch.io

**Short description:** Free, open-source music player for your files, YouTube Music and your own server. No ads, no tracking.

**Tags:** `music` `music-player` `open-source` `audio` `lyrics` `equalizer` `free` `privacy` `android` `windows`

**AI disclosure:** Yes → solo *Code*.

**Descripción:**

**Kiji Player 1.0** is a free, open-source music player for Windows and Android. It plays the music on your device, YouTube
Music without an account, and your own Navidrome or WebDAV server. No ads, no payments, no tracking.

**New in 1.0**
- A Home that starts with the Shuffle wheel: spin it when you don't know what to play
- An immersive player that takes on the cover's colors
- Your recap by week, month or year, worked out on your device
- DJ Kiji: a mix built from what you listen to
- Phone and PC in sync over your own Wi‑Fi, encrypted, with no cloud
- Seven styles, community themes, and a mini mode for the PC
- Gapless playback, even volume, a 10-band equalizer and an X‑ray that estimates whether a FLAC is the real thing
- Free music in FLAC from the Internet Archive, always with its license

Everything that is yours stays on your device. Signing in is always optional.

Kiji is open source (GPL-3.0) and is built with the help of AI; every change is reviewed and approved by a person.
Kiji is an independent project, not affiliated with Google or YouTube.

Source code and bug reports: https://github.com/kijiplayer/kiji-player

---

## 3. winget

`wingetcreate` arma el manifiesto. Campos para revisar antes de enviarlo:

- **ShortDescription:** Free, open-source music player for local files, YouTube Music and self-hosted servers.
- **Description:** Kiji Player plays the music on your PC, YouTube Music without an account, and your own Navidrome or WebDAV
  server. It has synced lyrics, a 10-band equalizer, gapless playback, seven styles and an always-on-top mini mode. No ads,
  no payments and no tracking. Kiji is built with the help of AI, and every change is reviewed and approved by a person.
- **ReleaseNotesUrl:** https://github.com/kijiplayer/kiji-player/releases/tag/v1.0.0
- **Tags:** `music` `music-player` `audio` `flac` `lyrics` `equalizer` `navidrome` `subsonic` `open-source`
- **Título del PR:** `New version: KijiPlayer.KijiPlayer version 1.0.0` (si la 0.8.6 sigue sin aceptarse:
  `New package: KijiPlayer.KijiPlayer version 1.0.0`)

---

## 4. Scoop

Se actualiza solo (Excavator, cada 4 horas). Solo cambia la descripción de `bucket/kiji-player.json`:

`"description": "Free, open-source music player for local files, YouTube Music and self-hosted servers"`

---

## 5. Obtainium

No hay ficha que editar: lee las releases de GitHub. Texto para el README o para quien pregunte:

> Add `https://github.com/kijiplayer/kiji-player` in Obtainium. If it asks which APK to use, pick `Kiji-Player.apk` (works on
> every phone) or the one for your architecture (`arm64-v8a` on most phones).

---

## 6. SourceForge

**Summary:** Free, open-source music player for local files, YouTube Music and your own server

**Description:**

Kiji Player is a free, open-source music player for Android and Windows. It plays the music on your device, YouTube Music
without an account, and your own Navidrome, Subsonic-compatible or WebDAV server. No ads, no payments, no tracking.

Version 1.0 brings a new Home with a Shuffle wheel, an immersive player, listening recaps worked out on your device,
encrypted phone-to-PC sync over your own Wi‑Fi, and community themes.

Kiji is built with the help of AI tools; every change is reviewed and approved by a person.

**Features** (una por línea):
- Local files, YouTube Music (no account needed), Navidrome/Subsonic and WebDAV
- Synced lyrics, word by word, saved with your downloads
- 10-band equalizer, gapless playback, crossfade and even volume
- Phone and PC in sync over your local network, encrypted, no cloud
- Seven styles, community themes, and your own background
- Free music in FLAC from the Internet Archive, with its license
- Import playlists from Spotify, Apple Music, YouTube, .m3u and more
- English and Spanish

---

## 7. Uptodown

Se envía desde https://www.uptodown.com/developer con la cuenta y el correo oficiales de Kiji. Sube `Kiji-Player-1.0.0.apk`
(el universal) y el instalador de Windows, con las capturas del teléfono y de la PC.

**Descripción corta (ES):** Tu música, YouTube Music y tu propio servidor en una sola app, sin anuncios.

**Descripción (ES):**

Abres Kiji, no sabes qué poner y giras la ruleta. Doce portadas pasan por la pantalla, una se queda y empieza a sonar.
Puede ser un archivo que ya tenías en el teléfono o algo de YouTube Music. No hace falta crear una cuenta para nada de eso.

Kiji nació para juntar en un solo lugar la música que uno ya tiene y la que está en internet. Lee tus archivos y sus
etiquetas, busca en YouTube Music y, si tienes un servidor Navidrome o una carpeta WebDAV en casa, también lo reproduce. Lo
que descargas queda disponible sin conexión, con su letra sincronizada.

Lo que suele llamar la atención es lo que no hace. No muestra anuncios, no vende una versión «premium» y no sabe quién eres.
Tu resumen del mes, con tus artistas y tus horas de escucha, se calcula en el teléfono y ahí se queda. Si también usas
Kiji en Windows, los dos se sincronizan por el Wi‑Fi de tu casa, sin pasar por ningún servidor.

Para quien se fija en el sonido hay un ecualizador de 10 bandas (en Android 9 o posterior), reproducción sin cortes entre
canciones y un espectrograma que ayuda a detectar un FLAC hecho a partir de un MP3. Para quien se fija en el diseño, siete
estilos muy distintos entre sí, de una terminal verde a un tocadiscos de madera.

Es software libre (GPL-3.0) y su código está en GitHub. Se programa con ayuda de inteligencia artificial, y una persona
revisa y aprueba cada cambio. Es un proyecto independiente, sin relación con Google ni con YouTube.

**Short description (EN):** Your files, YouTube Music and your own server in one app, with no ads.

**Description (EN):**

You open Kiji, can't decide what to play, and spin the wheel. Twelve covers go by, one stays, and it starts playing. It might
be a file you already had on your phone or something from YouTube Music. None of it needs an account.

Kiji was made to bring together the music you already own and the music that's online. It reads your files and their tags,
searches YouTube Music and, if you run a Navidrome server or keep a WebDAV folder at home, plays from there too. Downloads
stay available offline, with their synced lyrics.

What tends to surprise people is what it leaves out. There are no ads, there's no premium tier, and it has no idea who you
are. Your monthly recap, with your artists and listening hours, is worked out on the phone and stays there. If you also use
Kiji on Windows, the two sync over your home Wi‑Fi without going through any server.

If you care about sound, there's a 10-band equalizer (on Android 9 or later), gapless playback and a spectrogram that helps
spot a FLAC made from an MP3. If you care about looks, there are seven very different styles, from a green terminal to a
wooden turntable.

It's free software (GPL-3.0) with its code on GitHub. It's built with the help of artificial intelligence, and a person
reviews and approves every change. It's an independent project, not affiliated with Google or YouTube.

**Si preguntan por los derechos** (respuesta corta):
Kiji no aloja ni distribuye música. Reproduce los archivos del usuario y contenido público de YouTube Music, igual que un
navegador. Su sección de música libre solo incluye discos con licencia Creative Commons o de dominio público del Internet
Archive, con la licencia a la vista.
