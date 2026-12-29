<p align="center">
  <b>Kiji Player — free open-source music player for Android and Windows.</b><br>
  <a href="https://kijiplayer.github.io/kiji-player/">Download it at kijiplayer.github.io/kiji-player</a>
</p>

<p align="center">
  <b>English</b> | <a href="README.es.md">Español</a>
</p>

<p align="center">
  <img src="assets/branding/kiji_logo.svg" width="112" height="112" alt="Kiji Player logo">
</p>

<h1 align="center">Kiji Player</h1>

<p align="center">
  A free, open-source music player for Android and Windows.<br>
  No ads, no payments, no tracking.
</p>

---

Kiji plays the music on your device, YouTube Music without an account, and your own server. Everything
that is yours (the queue, playlists, history, stats and downloads) stays on your device.

**Listen**
- A Home that starts with the **Shuffle wheel**: spin it when you don't know what to play. DJ Kiji builds a
  mix from what you listen to.
- Your files, YouTube Music, free music in FLAC from the Internet Archive (Creative Commons and public
  domain, with the license always shown), and your Navidrome, Subsonic-compatible or WebDAV server.
- Downloads to listen offline, with their lyrics.
- Synced lyrics and word-by-word karaoke, translated on the device itself if you like.

**Sound**
- 10-band equalizer (Android 9 or newer, and Windows), bass, speed, pitch, crossfade and gapless playback.
- Even volume, so no song startles you, and an X-ray that estimates whether a FLAC came from an MP3.

**Yours**
- Seven styles, from a green terminal to a wooden turntable, plus your color, font and background, a style
  for each song, and community themes.
- An immersive player, a compact one, car mode, and an always-on-top mini mode on Windows.
- Your recap by week, month or year, listening streaks, and theater reactions 🍅🌹.
- Widgets and icon packs on Android.

**No lock-in**
- Phone and PC in sync over your own Wi‑Fi, encrypted, with no cloud.
- Import from Spotify, Apple Music, SoundCloud, YouTube, Echo Music, Metrolist and `.m3u`. Full backups.
- In English and Spanish.

## Privacy

Kiji has no telemetry, no analytics, no ads and no servers of its own. Signing in is always optional. Your
recap, your recommendations and DJ Kiji are worked out on your device. The network is used for what you ask
for (playing, searching, lyrics) and for a few checks you can turn off in Settings. The details are in the
[privacy policy](https://kijiplayer.github.io/kiji-player/privacy/).

## Screenshots

<p align="center">
  <img src="docs/capturas/inicio_en.png" width="180" alt="Home with the Shuffle wheel">
  <img src="docs/capturas/reproductor_en.png" width="180" alt="Immersive player">
  <img src="docs/capturas/letras_en.png" width="180" alt="Synced lyrics">
  <img src="docs/capturas/resumen_en.png" width="180" alt="Your recap">
</p>
<p align="center">
  <img src="docs/capturas/biblioteca_en.png" width="180" alt="Library">
  <img src="docs/capturas/playlist_en.png" width="180" alt="Playlist with its own header">
  <img src="docs/capturas/buscar_en.png" width="180" alt="Search: Surprise me, moods and genres">
</p>
<p align="center">
  <img src="docs/capturas/pc_en.png" width="744" alt="Kiji on Windows">
</p>

<p align="center"><sub>Songs, artists, covers and lyrics in the screenshots are made up.</sub></p>

## Installation

Versions are published on [Releases](https://github.com/kijiplayer/kiji-player/releases). Kiji runs
on Android 7 or newer, on Windows 10/11 and on Linux (beta).

**Linux (beta):** download `Kiji-Player-Linux-x86_64.AppImage`, make it executable (`chmod +x`) and open it. It runs on
64-bit distributions from 2022 onwards (tested on Ubuntu 22.04 and 24.04, Debian 12 and Fedora). In this beta there is
no signing in, no lyrics translation, no phone sync, and server passwords aren't remembered.

<p>
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/kijiplayer/kiji-player"><img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Get it on Obtainium" height="54"></a>
  <a href="https://kijiplayer.itch.io/kiji-player"><img src="docs/site/img/itchio.svg" alt="Available on itch.io" height="54"></a>
  <a href="https://alternativeto.net/software/kiji-player/about/?utm_source=badge&utm_medium=referral"><img src="https://alternativeto.net/static/badges/badge-compact-color.svg" alt="Kiji Player | AlternativeTo" height="54"></a>
  <a href="https://sourceforge.net/p/kiji-player/"><img alt="Download Kiji Player" src="https://sourceforge.net/sflogo.php?type=18&amp;group_id=4178842" width=200></a>
</p>

With Obtainium, Kiji updates on Android straight from those releases. If it asks which APK to use, pick `Kiji-Player.apk` (works on every phone) or the one for your architecture (`arm64-v8a` on most phones).

On Windows you can also install it with [Scoop](https://scoop.sh):

```pwsh
scoop bucket add kiji https://github.com/kijiplayer/scoop-kiji
scoop install kiji/kiji-player
```

Also available on [SourceForge](https://sourceforge.net/projects/kiji-player/) and [itch.io](https://kijiplayer.itch.io/kiji-player).

To build it yourself you need [Flutter](https://flutter.dev) 3.47 or newer:

```bash
flutter pub get
flutter build apk --flavor prod   # Android
flutter build windows             # Windows
```

The Android APK can be rebuilt and checked against the published one: see
[docs/REPRODUCIBLE_BUILDS.md](docs/REPRODUCIBLE_BUILDS.md).

## Contributing

Bug reports, ideas and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how
to build, test and send changes (in English and Spanish), and issues labeled
[`good first issue`](https://github.com/kijiplayer/kiji-player/labels/good%20first%20issue) are a
good place to start. If YouTube playback breaks, [docs/EXTRACTOR.md](docs/EXTRACTOR.md) explains how
the extractor works and how to fix it.

## License and credits

Kiji is free software under the [GNU GPL-3.0](LICENSE) license.

It builds on the work of [Echo Music](https://github.com/EchoMusicApp/Echo-Music) and
[Metrolist](https://github.com/MetrolistGroup/Metrolist), two free music players for Android, and of
the projects they come from. The full list, with what was taken from each one, is in
[CREDITS.md](CREDITS.md).

Kiji is built with the help of AI: much of its code is written with an AI assistant, and every change is
reviewed and approved by a person. The app itself uses AI only if you turn on lyrics translation with
Gemini, with your own key.

Kiji is an independent project, compatible with YouTube Music. It is not affiliated with or endorsed
by Google or YouTube.
