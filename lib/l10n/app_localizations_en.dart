// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navLibrary => 'Library';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSearchHint => 'Search a setting…';

  @override
  String get errorReportTitle => 'Something went wrong in Kiji';

  @override
  String errorReportBody(String summary) {
    return '$summary.\n\nWould you like to let the developer know? GitHub opens with a report already written, without your name, your files or your accounts. You can read it before sending it.';
  }

  @override
  String get errorReportSend => 'Send to the developer';

  @override
  String get errorReportDownload => 'Download report (.txt)';

  @override
  String get errorReportNoThanks => 'No, thanks';

  @override
  String get estable => 'Stable';

  @override
  String get youtubePuedeLimitarOSuspenderCuentas =>
      'YouTube may limit or suspend accounts used in unofficial apps. We recommend using a secondary account, not your main one.';

  @override
  String get tuSesionSeGuardaCifradaSolo =>
      'Your session is stored encrypted on this device only and is sent only to YouTube. It is never written to Kiji\'s log. Signing out deletes everything. Kiji doesn\'t collect any of your data, signed in or not.';

  @override
  String get cuenta => 'Account';

  @override
  String sesionIniciada(Object? p0) {
    return 'Signed in$p0';
  }

  @override
  String get lasCancionesConRestriccionDeEdad =>
      'Age-restricted songs are requested with your account.';

  @override
  String get iniciarSesionConGoogle => 'Sign in with Google';

  @override
  String get cerrarSesionYBorrarla => 'Sign out and delete session';

  @override
  String get sesionCerradaYBorrada => 'Signed out and session deleted.';

  @override
  String get ofrecerIniciarSesionCuandoUnaCancion =>
      'Offer to sign in when a song needs it';

  @override
  String get comoMuchoUnaVezPorCancion => 'At most once per song.';

  @override
  String get noSePudoCompletarElInicio =>
      'Couldn\'t finish signing in. Please try again.';

  @override
  String get estaCancionNecesitaUnaCuenta => 'This song needs an account';

  @override
  String youtubeMarcoConRestriccionDeEdad(Object? p0, Object? p1) {
    return 'YouTube marked “$p0” as age-restricted and only plays it for signed-in accounts. If you want, you can sign in with Google to play it. It\'s optional.\n\n$p1';
  }

  @override
  String get noVolverAPreguntar => 'Don\'t ask again';

  @override
  String get iniciarSesion => 'Sign in';

  @override
  String get esaEsLaCarpetaDeKiji =>
      'That\'s Kiji\'s folder. Kiji Dev keeps its backups separately: choose another one.';

  @override
  String get kijiNoPuedeGuardarEnEsa =>
      'Kiji can\'t save to that folder. Choose another one.';

  @override
  String noSePudoHacerLaCopia(Object? p0) {
    return 'Couldn\'t create the backup in $p0.';
  }

  @override
  String get elArchivoNoEsUnaCopia =>
      'This file isn\'t a Kiji backup (or it\'s from a newer version).';

  @override
  String get elArchivoEstaDanadoONo =>
      'The file is damaged or isn\'t a Kiji backup.';

  @override
  String get copiaDeSeguridad => 'Backup';

  @override
  String get unaCopiaDeTusPlaylistsMe =>
      'A copy of your playlists, likes, history, settings, custom covers and your download list (without the audio). It\'s your own file, on your device: it never goes to a server. The last 7 are kept.';

  @override
  String get copiaAutomaticaDiaria => 'Daily automatic backup';

  @override
  String ultimaCopia(Object? p0) {
    return 'Last backup: $p0';
  }

  @override
  String get carpeta => 'Folder';

  @override
  String get buscando => 'Searching…';

  @override
  String get cambiar => 'Change';

  @override
  String get volverALaCarpetaDeFabrica => 'Back to the default folder';

  @override
  String get noSePudoHacerLaCopia2 => 'Couldn\'t create the backup';

  @override
  String get hacerUnaCopiaAhora => 'Back up now';

  @override
  String get copias => 'BACKUPS';

  @override
  String get noHayCopiasEnEstaCarpeta => 'There are no backups in this folder.';

  @override
  String get restaurar => 'Restore…';

  @override
  String get restaurarDesdeUnArchivo => 'Restore from a file…';

  @override
  String get porEjemploUnaCopiaDeOtro =>
      'For example, a backup from another phone or from your PC.';

  @override
  String get carpetaParaLasCopiasDeKiji => 'Folder for Kiji backups';

  @override
  String lasCopiasSeVanAGuardar(Object? p0) {
    return 'Backups will be saved in $p0';
  }

  @override
  String get eligeUnaCopiaDeKiji => 'Choose a Kiji backup';

  @override
  String get restaurarEstaCopia => 'Restore this backup?';

  @override
  String get cancelar => 'Cancel';

  @override
  String get restaurar2 => 'Restore';

  @override
  String noSePudoRestaurar(Object? p0) {
    return 'Couldn\'t restore: $p0';
  }

  @override
  String get listoLoQueTeniasAntesQuedo =>
      'Done. What you had before was saved in a “before restoring” backup.';

  @override
  String get volverABajarTusDescargas => 'Download your songs again?';

  @override
  String get cancionesDescargadas => 'downloaded songs';

  @override
  String laCopiaTieneElAudioNo(Object? p0) {
    return 'The backup has $p0. Audio isn\'t included in backups: it can be downloaded again from YouTube (respecting “Wi-Fi only”).';
  }

  @override
  String get ahoraNo => 'Not now';

  @override
  String get volverABajar => 'Download again';

  @override
  String bajandoLasDemasNo(Object? p0, Object? p1) {
    return 'Downloading $p0. Not the rest: $p1';
  }

  @override
  String get deUnCelularAndroid => ' (from an Android phone)';

  @override
  String get deUnaPcConWindows => ' (from a Windows PC)';

  @override
  String get meGusta => 'likes';

  @override
  String get cancion => 'song';

  @override
  String get cancionDescargada => 'downloaded song';

  @override
  String get caratulaPersonalizada => 'custom cover';

  @override
  String get caratulasPersonalizadas => 'custom covers';

  @override
  String copiaEnElHistorialElAudio(
    Object? p0,
    Object? p1,
    Object? p2,
    Object? p3,
    Object? p4,
    Object? p5,
    Object? p6,
    Object? p7,
  ) {
    return 'Backup from $p0$p1$p2:\n• $p3\n• $p4\n• $p5 in your history\n• $p6 (audio is downloaded again)\n$p7\nIt replaces your current playlists, likes, history and settings. First, Kiji saves a backup of what you have now, so you can go back.';
  }

  @override
  String get noSePudoUsarEsaImagen => 'Couldn\'t use that image.';

  @override
  String get personalizarCancion => 'Customize song';

  @override
  String get soloCambiaComoSeVeEn =>
      'This only changes how it looks in Kiji. The music file isn\'t touched.';

  @override
  String get cambiarFoto => 'Change photo';

  @override
  String get titulo => 'Title';

  @override
  String original(Object? p0) {
    return 'Original: $p0';
  }

  @override
  String get artista => 'Artist';

  @override
  String get listo => 'Done';

  @override
  String get guardar => 'Save';

  @override
  String get volvioAComoEra => 'Back to how it was';

  @override
  String get restaurarOriginal => 'Restore original';

  @override
  String get personalizarPlaylist => 'Customize playlist';

  @override
  String get nombre => 'Name';

  @override
  String get descripcionOpcional => 'Description (optional)';

  @override
  String get color => 'COLOR';

  @override
  String restaurarOriginalSinFotoNiColor(Object? p0) {
    return 'Restore original (“$p0”, no photo or color)';
  }

  @override
  String get eligeUnaFoto => 'Choose a photo';

  @override
  String get noSePudoAbrirEsaImagen => 'Couldn\'t open that image.';

  @override
  String get recortar => 'Crop';

  @override
  String get noSePudoRecortarEsaImagen => 'Couldn\'t crop that image.';

  @override
  String kijiBuscoOtraVersionEnYoutube(Object? p0) {
    return '$p0 Kiji looked for another version on YouTube Music and there isn\'t one.';
  }

  @override
  String get seCortoLaConexionAlReintentar =>
      'The connection dropped. Retrying picks up where it left off.';

  @override
  String get youtubeNoEntregoElAudioCon =>
      'YouTube didn\'t deliver the audio with any of the methods Kiji tried. This usually fixes itself: try again in a while or look for another version.';

  @override
  String get youtubeCortoLaDescargaAMitad =>
      'YouTube cut the download halfway. Retrying will try another method.';

  @override
  String get noQuedaEspacioEnElDispositivo =>
      'There\'s no space left on the device.';

  @override
  String get noSePudoDescargarReintentaEn =>
      'Couldn\'t download. Try again in a while.';

  @override
  String get tieneRestriccionDeEdadYoutubeNo =>
      'It\'s age-restricted: YouTube won\'t allow downloading it without signing in. You can look for another version.';

  @override
  String get youtubeMusicYaNoLaOfrece =>
      'YouTube Music no longer offers it (it was removed or isn\'t available in your country).';

  @override
  String get elVideoEsPrivado => 'The video is private.';

  @override
  String get elVideoFueBorradoDeYoutube =>
      'The video was deleted from YouTube.';

  @override
  String get noEstaDisponibleEnTuPais => 'It isn\'t available in your country.';

  @override
  String get descargadas => 'Downloaded';

  @override
  String get borrarTodas => 'Delete all';

  @override
  String conErrorVerCuales(Object? p0) {
    return '$p0 failed: see which';
  }

  @override
  String get descargando => 'Downloading';

  @override
  String get buscaUnaCancionYTocaEl =>
      'Search for a song and tap the download icon to listen offline.';

  @override
  String get borrarDescarga => 'Delete download';

  @override
  String get borrarTodasLasDescargas => 'Delete all downloads';

  @override
  String get borrarTodasLasDescargas2 => 'Delete all downloads?';

  @override
  String get descargarSoloConWifi => 'Download on Wi-Fi only';

  @override
  String get noUsaTusDatosMoviles => 'Doesn\'t use your mobile data';

  @override
  String get limiteDeEspacio => 'Storage limit';

  @override
  String usadoDe(Object? p0, Object? p1) {
    return 'Used $p0 of $p1';
  }

  @override
  String get descargada => 'Downloaded';

  @override
  String get descargar => 'Download';

  @override
  String get noSePudoDescargarVerPor => 'Couldn\'t download: see why';

  @override
  String get cancelarDescarga => 'Cancel download';

  @override
  String get noSePudoDescargar => 'Couldn\'t download.';

  @override
  String get descargarCancion => 'Download song';

  @override
  String teQuedanLibres(Object? p0) {
    return 'You have $p0 free.';
  }

  @override
  String vaAOcuparSeGuardaDentro(Object? p0, Object? p1, Object? p2) {
    return '“$p0”\n\nIt will take up $p1.\n$p2\n\nIt\'s saved inside Kiji, not in your music folder.';
  }

  @override
  String get cancelarLaDescarga => 'Cancel the download?';

  @override
  String get seBorraLoQueSeHabia =>
      'What was already downloaded for this song will be deleted.';

  @override
  String get seguir => 'Continue';

  @override
  String get borrarLaDescarga => 'Delete the download?';

  @override
  String dejaDeOcuparEspacioSiEsta(Object? p0) {
    return '“$p0” will stop taking up space. If it\'s in your queue, it stays: it will play from the internet again.';
  }

  @override
  String get borrar => 'Delete';

  @override
  String get enEsperaParaDescargar => 'Waiting to download';

  @override
  String get laDescargaFallo => 'The download failed';

  @override
  String porCiento(Object? p0) {
    return ' $p0 percent';
  }

  @override
  String descargando2(Object? p0) {
    return 'Downloading$p0';
  }

  @override
  String get descargandoOtraVez => 'Downloading again…';

  @override
  String get buscarOtraVersion => 'Look for another version';

  @override
  String get noHayOtraVersionDeEsta =>
      'There\'s no other version of this song on YouTube Music.';

  @override
  String get iniciarSesionParaBajarla => 'Sign in to download it';

  @override
  String get reintentarPruebaOtrasFormas => 'Retry (tries other methods)';

  @override
  String get quitarDeLaLista => 'Remove from the list';

  @override
  String noSePudieronDescargar(Object? p0) {
    return '$p0 couldn\'t be downloaded';
  }

  @override
  String get reintentarTodas => 'Retry all';

  @override
  String reintentando(Object? p0) {
    return 'Retrying $p0';
  }

  @override
  String get parlante => 'Speaker';

  @override
  String get auricularesConCable => 'Wired headphones';

  @override
  String get electronica => 'Electronic';

  @override
  String get ecualizador2 => 'Equalizer';

  @override
  String get unPerfilPorDispositivo => 'One profile per device';

  @override
  String elParlanteLosAuricularesConCable(Object? p0) {
    return 'The speaker, wired headphones and Bluetooth each remember their own profile, and it switches automatically when you connect them. Now playing on: $p0.';
  }

  @override
  String get perfil => 'PROFILE';

  @override
  String get personalizado => 'Custom';

  @override
  String get bandas => 'BANDS';

  @override
  String get sinAlternativa => 'no alternative';

  @override
  String get sinConexion => 'No connection';

  @override
  String get ningunaFormaEstaPudiendoBajarCanciones =>
      'No method can download songs from YouTube right now. Check the Extractor Health.';

  @override
  String get falloLaPruebaDiaria => 'The daily test failed';

  @override
  String elMotorAFallo(Object? p0) {
    return 'Engine A failed ($p0)';
  }

  @override
  String get actualizarElDescifrador => 'Update the YouTube decoder';

  @override
  String get actualizarElDescifradorNota =>
      'If YouTube changes, Kiji downloads a new decoder from the official repository and only uses it if its signature is valid. Nothing of yours is sent.';

  @override
  String laFormaFallo(Object? p0) {
    return 'The method failed ($p0)';
  }

  @override
  String get elMotorANoRespondio => 'Engine A didn\'t respond';

  @override
  String get tieneRestriccionDeEdad => 'It\'s age-restricted';

  @override
  String get youtubeDiceQueNoEstaDisponible =>
      'YouTube says it isn\'t available';

  @override
  String innertubexNoLaReproduce(Object? p0) {
    return 'InnerTubeX can\'t play it ($p0)';
  }

  @override
  String motorA(Object? p0) {
    return 'Engine A: $p0';
  }

  @override
  String get elMotorANoDioUrl => 'Engine A didn\'t return a URL';

  @override
  String laListaHlsNoRespondeHttp(Object? p0) {
    return 'The HLS playlist isn\'t responding (HTTP $p0)';
  }

  @override
  String youtubeNoDijoElTamanoDel(Object? p0) {
    return 'YouTube didn\'t report the audio size (HTTP $p0)';
  }

  @override
  String elUltimoByteNoLlegoHttp(Object? p0) {
    return 'The last byte didn\'t arrive (HTTP $p0)';
  }

  @override
  String noSePudoPedirElUltimo(Object? p0) {
    return 'Couldn\'t request the last byte ($p0)';
  }

  @override
  String get falloLaPrueba => 'The test failed';

  @override
  String get sinAudio => 'No audio';

  @override
  String get todaviaNoSeProbo => 'Not tested yet.';

  @override
  String get cancionesNormalesNingunaFormaFuncionaAho =>
      'Regular songs: ✗ no method works right now';

  @override
  String get conRestriccionDeEdadNecesitanCuenta =>
      'Age-restricted: they need an account (not counted as failures)';

  @override
  String get fallo => 'failed';

  @override
  String get youtubeCortoElAudioAMitad =>
      'YouTube cut the audio halfway through the song';

  @override
  String get youtubePidioConfirmarQueNoEs =>
      'YouTube asked to confirm it\'s not a bot';

  @override
  String get elVideoEsPrivado2 => 'The video is private';

  @override
  String get elVideoFueBorrado => 'The video was deleted';

  @override
  String get estaBloqueadoEnTuPais => 'It\'s blocked in your country';

  @override
  String get sinConexion2 => 'no connection';

  @override
  String get requiereCuentaRestriccionDeEdad =>
      '🔞 Needs an account (age-restricted)';

  @override
  String get noEstaDisponibleEnYoutube => 'Not available on YouTube';

  @override
  String get bloqueadaEnTuPais => 'Blocked in your country';

  @override
  String get motorAInnertubex => 'Engine A · InnerTubeX';

  @override
  String get motorBKiji => 'Engine B · Kiji';

  @override
  String get motorCYtDlp => 'Engine C · yt-dlp';

  @override
  String resolvedstreamKbps(Object? p0, Object? p1, Object? p2) {
    return 'ResolvedStream($p0, $p1 kbps$p2)';
  }

  @override
  String noReconozcoElFormatoDeKiji(Object? p0) {
    return 'I don\'t recognize the format of “$p0”. Kiji reads .backup, .m3u, .m3u8 and .csv.';
  }

  @override
  String get elArchivoDeCopiaDeSeguridad => 'The backup file is damaged.';

  @override
  String get estaCopiaDeSeguridadNoTiene =>
      'This backup doesn\'t have the song database (song.db).';

  @override
  String get noSePudoLeerLaBase =>
      'Couldn\'t read the song database in the backup.';

  @override
  String get laBaseNoTieneElFormato =>
      'The database isn\'t in Echo / Metrolist format.';

  @override
  String laListaNoTieneCanciones(Object? p0) {
    return 'The playlist “$p0” has no songs.';
  }

  @override
  String noTieneCanciones(Object? p0) {
    return '“$p0” has no songs.';
  }

  @override
  String noEncontreColumnasDeCancionesEn(Object? p0) {
    return 'I couldn\'t find song columns in “$p0” (I looked for \"Track Name\", \"Title\" or \"Video ID\").';
  }

  @override
  String seVanACrear(Object? p0) {
    return '$p0 will be created';
  }

  @override
  String sinEncontrar(Object? p0) {
    return '$p0 not found';
  }

  @override
  String enElHistorial(Object? p0) {
    return '$p0 in history';
  }

  @override
  String tambien(Object? p0) {
    return '. Also: $p0';
  }

  @override
  String get artistaDesconocido => 'Unknown artist';

  @override
  String cancionDeYoutube(Object? p0) {
    return 'YouTube song ($p0)';
  }

  @override
  String get eligeElArchivoDeLaOtra => 'Choose the file from the other app';

  @override
  String get elArchivoNoTieneCancionesPara =>
      'The file has no songs to import.';

  @override
  String get noSePudoLeerElArchivo => 'Couldn\'t read the file.';

  @override
  String get importacionDeshechaSeQuitoTodoLo =>
      'Import undone: everything it added was removed.';

  @override
  String get importarYExportar => 'Import and export';

  @override
  String get traeTusPlaylistsMeGustaE =>
      'Bring your playlists, likes and history from Echo Music, Metrolist, InnerTune or OuterTune (.backup), .m3u/.m3u8 lists, Spotify\'s “Download your data” (the .zip or Playlist1.json), Apple Music (.xml or .txt from “Export Playlist”), YouTube Music\'s Google Takeout (.zip or .csv) or Exportify CSV. Before importing you\'ll see what gets added; nothing you already have is deleted or changed.';

  @override
  String get importacionesAnteriores => 'PREVIOUS IMPORTS';

  @override
  String playlistsSinEncontrar(Object? p0, int p1, Object? p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 playlists',
      one: '1 playlist',
    );
    return '$p0 · $_temp0 · $p2 not found';
  }

  @override
  String get deshacer => 'Undo';

  @override
  String get elegirArchivo => 'Choose file';

  @override
  String leyendo(Object? p0) {
    return 'Reading “$p0”…';
  }

  @override
  String buscandoLasCancionesEnKijiDe(Object? p0, Object? p1) {
    return 'Looking for the songs in Kiji: $p0 of $p1';
  }

  @override
  String vistaPrevia(Object? p0) {
    return 'PREVIEW · $p0';
  }

  @override
  String yMas(Object? p0) {
    return '• and $p0 more';
  }

  @override
  String get siYaTienesUnaPlaylistCon =>
      'If you already have a playlist with the same name, the new one is called \"(imported)\".';

  @override
  String get importar2 => 'Import';

  @override
  String playlistsCreadasMeGustaYCanciones(int p0, int p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 playlists created',
      one: '1 playlist created',
    );
    String _temp1 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 likes',
      one: '1 like',
    );
    String _temp2 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 new songs',
      one: '1 new song',
    );
    return '$_temp0, $_temp1 and $_temp2 in your history.';
  }

  @override
  String get deshacerLaImportacion => 'Undo the import';

  @override
  String get deshacerLaImportacion2 => 'Undo the import?';

  @override
  String get seQuitanLasPlaylistsMeGusta =>
      'The playlists, likes and history added by that import will be removed. What you already had isn\'t touched.';

  @override
  String get exportarTusPlaylists => 'EXPORT YOUR PLAYLISTS';

  @override
  String get todaviaNoTienesPlaylists => 'You don\'t have any playlists yet.';

  @override
  String get eligeUnaCarpetaConMusica => 'Choose a folder with music';

  @override
  String get canciones => 'Songs';

  @override
  String get playlists => 'Playlists';

  @override
  String get carpetas => 'Folders';

  @override
  String get eligeLaCarpetaDondeGuardasTu =>
      'Choose the folder where you keep your music. Kiji only reads the folders you choose.';

  @override
  String get elegirCarpeta => 'Choose folder';

  @override
  String get kijiNecesitaPermisoParaLeerTu =>
      'Kiji needs permission to read your local music.';

  @override
  String get concederPermiso => 'Grant permission';

  @override
  String get noSePudoLeerLaBiblioteca => 'Couldn\'t read the local library.';

  @override
  String get reintentar => 'Retry';

  @override
  String get noSeEncontroMusicaEnEste => 'No music was found on this device.';

  @override
  String get carpetasQueLeeKiji => 'Folders Kiji reads';

  @override
  String get quitarUnaCarpetaNoBorraNingun =>
      'Removing a folder doesn\'t delete any files.';

  @override
  String get dejarDeLeerEstaCarpeta => 'Stop reading this folder';

  @override
  String get agregarCarpeta => 'Add folder';

  @override
  String get espacio => 'STORAGE';

  @override
  String usadosPorKiji(Object? p0) {
    return '$p0 used by Kiji';
  }

  @override
  String libresCanciones(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 songs',
      one: '1 song',
    );
    return '$p0 free · $_temp0';
  }

  @override
  String get todo => 'All';

  @override
  String get local => 'LOCAL';

  @override
  String get elServicioDeLetrasNoRespondio =>
      'the lyrics service didn\'t respond';

  @override
  String noRespondio(Object? p0) {
    return '$p0 didn\'t respond';
  }

  @override
  String get youlyplusNoRespondio => 'YouLyPlus didn\'t respond';

  @override
  String get youtubeNoRespondio => 'YouTube didn\'t respond';

  @override
  String get incluidaEnElArchivo => 'Embedded in the file';

  @override
  String get importadaPorTi => 'Imported by you';

  @override
  String get subtitulosDeYoutube => 'YouTube subtitles';

  @override
  String get eligeUnaCancion => 'Choose a song';

  @override
  String get noSePudoBuscarLaLetra => 'Couldn\'t search for the lyrics.';

  @override
  String get instrumental => 'Instrumental ♪';

  @override
  String get noEncontramosLaLetraDeEsta =>
      'We couldn\'t find the lyrics for this song in any source.';

  @override
  String get buscarAMano => 'Search manually';

  @override
  String get buscarLaLetraAMano => 'Search for the lyrics manually';

  @override
  String get buscandoEnTodasLasFuentes => 'Searching all sources…';

  @override
  String get tampocoSeEncontroConEsosDatos =>
      'Nothing found with those details either.';

  @override
  String get unaFuente => 'a source';

  @override
  String encontradaEn(Object? p0) {
    return 'Found on $p0.';
  }

  @override
  String noSePudoBuscar(Object? p0) {
    return 'Couldn\'t search ($p0).';
  }

  @override
  String get eligeUnArchivoLrc => 'Choose a .lrc file';

  @override
  String get letraImportada => 'Lyrics imported.';

  @override
  String get eseArchivoNoTieneUnaLetra =>
      'That file doesn\'t contain lyrics Kiji can understand.';

  @override
  String get cerrarLaLetra => 'Close lyrics';

  @override
  String get opcionesDeLaLetra => 'Lyrics options';

  @override
  String get traducir => 'Translate';

  @override
  String get sincronizarAdelantarOAtrasar => 'Sync (earlier or later)';

  @override
  String get compartirLineas => 'Share lines';

  @override
  String fuente(Object? p0) {
    return 'Source: $p0';
  }

  @override
  String get laLetraVaDespues => 'Lyrics are late';

  @override
  String get laLetraVaAntes => 'Lyrics are early';

  @override
  String get volverALaCancion => 'Back to the song';

  @override
  String get comoTexto => 'As text';

  @override
  String get comoImagen => 'As image';

  @override
  String get letraSinSincronizar => 'UNSYNCED LYRICS';

  @override
  String get historia916 => 'Story 9:16';

  @override
  String get cuadrado11 => 'Square 1:1';

  @override
  String get vertical45 => 'Portrait 4:5';

  @override
  String get horizontal169 => 'Landscape 16:9';

  @override
  String get soloTexto => 'Text only';

  @override
  String get portadaDifuminada => 'Blurred cover';

  @override
  String get colorDeLaCancion => 'Song color';

  @override
  String get oscuro => 'Dark';

  @override
  String get traduccion => 'Translation';

  @override
  String get ambas => 'Both';

  @override
  String get compartirComoImagen => 'Share as image';

  @override
  String get formato => 'Format';

  @override
  String get fondo => 'Background';

  @override
  String get texto => 'Text';

  @override
  String get logoDeKiji => 'Kiji logo';

  @override
  String get compartirImagen => 'Share image';

  @override
  String get fuenteDeLaLetra => 'Lyrics source';

  @override
  String get tocaUnaFuenteQueTengaLa =>
      'Tap a source that has the lyrics to use it for this song.';

  @override
  String get buscarConOtroTituloOArtista =>
      'Search with another title or artist';

  @override
  String get importarUnArchivoLrc => 'Import a .lrc file';

  @override
  String get cambiarElOrdenDeLasFuentes => 'Change the order of sources';

  @override
  String get sincronizada => 'Synced';

  @override
  String get sinSincronizar => 'Not synced';

  @override
  String get noLaTiene => 'Doesn\'t have it';

  @override
  String get noRespondio2 => 'Didn\'t respond';

  @override
  String get apagada => 'Off';

  @override
  String get esLaQueVesAhora => 'It\'s the one you see now';

  @override
  String deDeA(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '“$p0” by $p1, from $p2 to $p3';
  }

  @override
  String momentoGuardadoEn(Object? p0) {
    return 'Moment saved at $p0';
  }

  @override
  String get ver => 'View';

  @override
  String get momentos2 => 'Moments';

  @override
  String get guardaElSegundoExactoDeUna =>
      'Save the exact second of a song (the solo, the chorus) with the player\'s \"Moment\" button. They show up here so you can go back to them with one tap.';

  @override
  String get repetirEsteTramo => 'Repeat this section';

  @override
  String get compartir => 'Share';

  @override
  String get seBorroElMomento => 'Moment deleted';

  @override
  String tramoDeA(Object? p0, Object? p1) {
    return 'Section from $p0 to $p1';
  }

  @override
  String momentoEn(Object? p0) {
    return 'Moment at $p0';
  }

  @override
  String repitiendo(Object? p0, Object? p1) {
    return 'Repeating $p0–$p1';
  }

  @override
  String get dejarDeRepetir => 'Stop repeating';

  @override
  String repitiendoDeA(Object? p0, Object? p1) {
    return 'Repeating from $p0 to $p1';
  }

  @override
  String get guardarUnMomento => 'Save a moment';

  @override
  String esteSegundo(Object? p0) {
    return 'This second ($p0)';
  }

  @override
  String get unTramo => 'A section';

  @override
  String deA(Object? p0, Object? p1) {
    return 'From $p0 to $p1';
  }

  @override
  String get vuelveAlPrincipioDelTramoAl =>
      'Goes back to the start of the section when it reaches the end.';

  @override
  String get meGusta2 => 'Liked';

  @override
  String get lasCancionesQueMarcasteCon => 'The songs you marked with ♥.';

  @override
  String get masEscuchadas => 'Most played';

  @override
  String get las25QueMasVecesEscuchaste =>
      'The 25 you\'ve played the most in Kiji.';

  @override
  String get escuchadasHacePoco => 'Recently played';

  @override
  String get lasUltimas25QueEscuchaste => 'The last 25 you played.';

  @override
  String get favoritasOlvidadas => 'Forgotten favorites';

  @override
  String get conQueNoEscuchasHaceMas =>
      'With ♥, but you haven\'t played them in over a month.';

  @override
  String get todoLoQueGuardasteParaEscuchar =>
      'Everything you saved to listen offline.';

  @override
  String get nuncaEscuchadas => 'Never played';

  @override
  String get deTuMusicaDelDispositivoLas =>
      'From the music on your device, the ones you haven\'t played in Kiji yet.';

  @override
  String canciones2(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 songs',
      one: '1 song',
    );
    return '“$p0” ($_temp0)\n';
  }

  @override
  String get reproducir => 'Play';

  @override
  String get aleatorio => 'Shuffle';

  @override
  String get editar => 'Edit';

  @override
  String get nombreDescripcionYColor => 'Name, description and color';

  @override
  String get fijarArriba => 'Pin to top';

  @override
  String get descargarTodaLaPlaylist => 'Download the whole playlist';

  @override
  String get laListaDeCancionesComoTexto => 'The song list as text';

  @override
  String get exportar => 'Export';

  @override
  String get m3u8OtrasAppsOCsvPlanillas =>
      '.m3u8 (other apps) or .csv (spreadsheets)';

  @override
  String get borrarLaPlaylist => 'Delete the playlist';

  @override
  String get sePuedeDeshacer => 'Can be undone';

  @override
  String get exportarComo => 'Export as';

  @override
  String get m3u8ParaOtrasAppsDeMusica => '.m3u8 — for other music apps';

  @override
  String get csvParaPlanillas => '.csv — for spreadsheets';

  @override
  String get estaPlaylistNoTieneCancionesDe =>
      'This playlist has no YouTube songs to download.';

  @override
  String cancionesParaBajar(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 songs',
      one: '1 song',
    );
    return '$_temp0 to download.';
  }

  @override
  String yaEstabanDescargadasSeSaltean(Object? p0) {
    return '$p0 were already downloaded: they\'re skipped.';
  }

  @override
  String sonArchivosTuyosNoHaceFalta(Object? p0) {
    return '$p0 are your own files: no need to download them.';
  }

  @override
  String ocupanUnosEstimadoPorLaDuracion(Object? p0) {
    return 'They take up about $p0 (estimated from the duration).';
  }

  @override
  String espacioLibre(Object? p0) {
    return 'Free space: $p0.';
  }

  @override
  String get tienesSoloConWifiSiNo =>
      'You have \"Wi-Fi only\" on: without Wi-Fi, the download waits paused.';

  @override
  String get noEntraEnElEspacioLibre =>
      'It doesn\'t fit in the device\'s free space.';

  @override
  String de(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0: $p1 of $p2$p3';
  }

  @override
  String get cerrar => 'Close';

  @override
  String get pausar => 'Pause';

  @override
  String get verCuales => 'See which';

  @override
  String get reintentarLasFallidas => 'Retry the failed ones';

  @override
  String get nuevaPlaylist => 'New playlist';

  @override
  String get nombreDeLaPlaylist => 'Playlist name';

  @override
  String get agregarAPlaylist => 'Add to playlist';

  @override
  String seCreo(Object? p0) {
    return 'Created “$p0”';
  }

  @override
  String seAgregoA(Object? p0) {
    return 'Added to “$p0”';
  }

  @override
  String get tusPlaylists => 'YOUR PLAYLISTS';

  @override
  String get nueva => 'New';

  @override
  String get todaviaNoCreasteNingunaMantenPresionada =>
      'You haven\'t created any yet. Long-press a song → \"Add to playlist\".';

  @override
  String get fijada => 'Pinned';

  @override
  String segundosGuardadosDeTusCanciones(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 saved seconds',
      one: '1 saved second',
    );
    return '$_temp0 from your songs';
  }

  @override
  String get listasInteligentesCalculadasEnTuTelefono =>
      'SMART LISTS · CALCULATED ON YOUR DEVICE';

  @override
  String get masOpciones => 'More options';

  @override
  String get estaPlaylistYaNoExiste => 'This playlist no longer exists.';

  @override
  String seBorro(Object? p0) {
    return 'Deleted “$p0”';
  }

  @override
  String get noSePudoDescargar2 => 'Couldn\'t download';

  @override
  String get porQueNoSeDescargo => 'Why it wasn\'t downloaded';

  @override
  String get quitarDeLaPlaylist => 'Remove from playlist';

  @override
  String seQuito(Object? p0) {
    return 'Removed “$p0”';
  }

  @override
  String get arrastrarParaMover => 'Drag to move';

  @override
  String importadaDe(Object? p0, Object? p1) {
    return '$p0 · imported from $p1';
  }

  @override
  String get ningunaCancionConEsteFiltro => 'No songs match this filter.';

  @override
  String deDescargadas(Object? p0, Object? p1) {
    return '$p0 of $p1 downloaded';
  }

  @override
  String conError(Object? p0) {
    return '· $p0 failed';
  }

  @override
  String get todas => 'All';

  @override
  String get sinDescargar => 'Not downloaded';

  @override
  String get conError2 => 'Failed';

  @override
  String regla(Object? p0) {
    return 'Rule: $p0';
  }

  @override
  String get porAhoraNoHayCancionesQue =>
      'For now there are no songs that match the rule.';

  @override
  String get cola => 'Queue';

  @override
  String get eligeUnaCancionParaEmpezar => 'Choose a song to start.';

  @override
  String seQuitoDeLaCola(Object? p0) {
    return 'Removed “$p0” from the queue';
  }

  @override
  String get pausarAlTerminarEsta => 'Pause after this one';

  @override
  String get quitarDeLaCola => 'Remove from queue';

  @override
  String get reproducirAContinuacion => 'Play next';

  @override
  String suenaDespuesDeEsta(Object? p0) {
    return '“$p0” plays after this one';
  }

  @override
  String get agregarALaCola => 'Add to queue';

  @override
  String seAgregoAlFinalDeLa(Object? p0) {
    return '“$p0” was added to the end of the queue';
  }

  @override
  String get personalizar2 => 'Customize';

  @override
  String get fotoTituloYArtistaSoloEn =>
      'Photo, title and artist (only in Kiji)';

  @override
  String get elTituloYElArtistaEs =>
      'The title and artist (it\'s a file on this device)';

  @override
  String get elTemporizadorParaCuandoTermineEsta =>
      'The timer stops when this song ends';

  @override
  String laMusicaSeVaAPausar(Object? p0) {
    return 'The music will pause when “$p0” ends';
  }

  @override
  String get reproducirTodo => 'Play all';

  @override
  String get buscandoMusicaParaTi => 'Finding music for you…';

  @override
  String porqueEscuchaste(Object? p0) {
    return 'Because you listened to $p0';
  }

  @override
  String get mezclaParaTi => 'Mix for you';

  @override
  String get tusFavoritasNuevas => 'your favorites + new ones';

  @override
  String get descubre => 'Discover';

  @override
  String get relacionadasDeYoutubeMusic => 'related from YouTube Music';

  @override
  String get paraEmpezar => 'To get started';

  @override
  String get eligeUnEstilo => 'pick a style';

  @override
  String get sinConexionLosGenerosAparecenCuando =>
      'No connection: genres will appear when the internet is back.';

  @override
  String get estadosDeAnimo => 'MOODS';

  @override
  String get generos => 'GENRES';

  @override
  String get noSePudoCargarRevisaTu => 'Couldn\'t load. Check your connection.';

  @override
  String seGuardoEnTusPlaylists(Object? p0) {
    return 'Saved “$p0” to your playlists';
  }

  @override
  String get guardarEnKiji => 'Save to Kiji';

  @override
  String algoFalloEn(Object? p0) {
    return 'Something went wrong in $p0';
  }

  @override
  String get unaCancionNoSePudoReproducir =>
      'A song couldn\'t be played with any method';

  @override
  String get reproduccion => 'playback';

  @override
  String videoCaminosAgotados(Object? p0) {
    return 'video $p0: all paths exhausted';
  }

  @override
  String get noSePudoAbrirElNavegador => 'Couldn\'t open the browser.';

  @override
  String get guardarInforme => 'Save report';

  @override
  String get borrarElRegistro => 'Delete the log?';

  @override
  String get seBorraTodoLoGuardadoSi =>
      'Everything saved will be deleted. If the log is on, it keeps recording from now on.';

  @override
  String get registrosEInformes => 'Logs and reports';

  @override
  String get elRegistroGuardadoEstaApagadoSolo =>
      'The saved log is off: only this session\'s log is used, and it\'s deleted when you close Kiji.';

  @override
  String get borrarElRegistro2 => 'Delete the log';

  @override
  String get erroresDeEstaSesion => 'ERRORS IN THIS SESSION';

  @override
  String get ninguno => 'None. 🎉';

  @override
  String get elRegistroLoUltimoTalComo =>
      'THE LOG (LATEST, EXACTLY AS IT\'S SENT)';

  @override
  String get creditos => 'Credits';

  @override
  String get noSePudieronLeerLosCreditos => 'Couldn\'t read the credits.';

  @override
  String get reproductorYAudio => 'Player and audio';

  @override
  String get contenido => 'Content';

  @override
  String get letras2 => 'Lyrics';

  @override
  String get apariencia => 'Appearance';

  @override
  String get almacenamiento => 'Storage';

  @override
  String get privacidad => 'Privacy';

  @override
  String get actualizaciones => 'Updates';

  @override
  String get acercaDe => 'About';

  @override
  String get kijiDev => 'Kiji Dev';

  @override
  String get borrarLaBusqueda => 'Clear search';

  @override
  String get noHayNingunaOpcionConEse => 'There\'s no setting with that name.';

  @override
  String get recordarLaColaAlCerrar => 'Remember the queue on close';

  @override
  String get alAbrirKijiVolverALa =>
      'When opening Kiji, go back to the song and the second where you left off (paused).';

  @override
  String get guardarCola => 'save queue';

  @override
  String get alAbrirKijiVuelveALa =>
      'When you open Kiji, it goes back to the song and the second where you left off, paused.';

  @override
  String get apagado => 'Off';

  @override
  String get transicionSuaveEntreCanciones => 'Smooth transition between songs';

  @override
  String get elFinalDeUnaCancionY =>
      'The end of one song and the start of the next play at the same time.';

  @override
  String sElFinalDeUnaCancion(Object? p0) {
    return '$p0 s: the end of one song and the start of the next play at the same time.';
  }

  @override
  String get transicionSuave => 'Crossfade';

  @override
  String get pausarAlSilenciar => 'Pause when muted';

  @override
  String get siBajasElVolumenACero =>
      'If you turn the volume down to zero, the music pauses; turn it up and it continues.';

  @override
  String get volumenCero => 'zero volume';

  @override
  String get siBajasElVolumenDelTelefono =>
      'If you turn the phone\'s volume down to zero, the music pauses; turn it up and it continues. Android only.';

  @override
  String get retomarAlConectarElBluetooth => 'Resume when Bluetooth connects';

  @override
  String get alConectarAuricularesOUnParlante =>
      'When you connect Bluetooth headphones or a speaker, the paused song continues on its own.';

  @override
  String get alConectarAuricularesOUnParlante2 =>
      'When you connect Bluetooth headphones or a speaker, the song that was paused continues on its own (like in Echo).';

  @override
  String get ocultarAudiosCortos => 'Hide short audio files';

  @override
  String get noMostrarEnLaBibliotecaLos =>
      'Don\'t show audio files shorter than 30 seconds in the Library.';

  @override
  String get noMuestraEnLaBibliotecaLos =>
      'Doesn\'t show audio files shorter than 30 seconds in the Library (notifications, game sounds). Nothing is deleted.';

  @override
  String get fuentesDeLetras => 'Lyrics sources';

  @override
  String get dondeBuscaKijiLasLetrasCada =>
      'Where Kiji looks for lyrics; each source can be turned off.';

  @override
  String get traduccionDeLetras => 'Lyrics translation';

  @override
  String get enTuTelefonoAnonimaOCon =>
      'On your device (private) or with AI (Beta).';

  @override
  String get enTuTelefono => 'on your device';

  @override
  String al(Object? p0, Object? p1) {
    return 'To $p0 · $p1';
  }

  @override
  String get reducirAnimaciones => 'Reduce animations';

  @override
  String get sinAnimacionesDecorativasComoElAnillo =>
      'No decorative animations, like the breathing ring on the play button.';

  @override
  String get sinAnimacionesDecorativasPorEjemploEl =>
      'No decorative animations (for example, the breathing ring on the play button).';

  @override
  String get noUsaLosDatosMovilesPara =>
      'Doesn\'t use mobile data for downloads.';

  @override
  String get limiteDeEspacioParaDescargas => 'Storage limit for downloads';

  @override
  String usado(Object? p0) {
    return 'Used: $p0';
  }

  @override
  String get limiteDeLaCache => 'Cache limit';

  @override
  String get loQueYaEscuchasteSeGuarda =>
      'What you\'ve already listened to is kept so it isn\'t downloaded again.';

  @override
  String get loYaEscuchadoSeGuardaPara =>
      'What you\'ve already listened to is kept so it isn\'t downloaded again. The oldest is deleted automatically.';

  @override
  String get vaciarLaCache => 'Clear the cache';

  @override
  String get liberaEspacioLasDescargasNoSe =>
      'Frees up space. Downloads aren\'t touched.';

  @override
  String get vaciarLaCache2 => 'Clear the cache?';

  @override
  String get lasCancionesQueYaEscuchasteSe =>
      'Songs you\'ve already listened to will be downloaded again next time. Downloads aren\'t touched.';

  @override
  String get vaciar => 'Clear';

  @override
  String get cacheVaciada => 'Cache cleared';

  @override
  String get ahorroDeDatos => 'Data saver';

  @override
  String get conDatosMovilesYoutubeSuenaEn =>
      'On mobile data, YouTube plays in low quality. On Wi-Fi, in the best.';

  @override
  String get conDatosMovilesYoutubeSuenaEn2 =>
      'On mobile data, YouTube plays in the lowest quality (about 4 times less data). On Wi-Fi, always in the best.';

  @override
  String get verYBorrarDescargas => 'View and delete downloads';

  @override
  String get sinConexion3 => 'offline';

  @override
  String get queGuardaKiji => 'What Kiji stores';

  @override
  String get sinCuentasSinAnunciosYSin =>
      'No accounts, no ads and no telemetry.';

  @override
  String get sinCuentasSinAnunciosYSin2 =>
      'No accounts, no ads and no telemetry. Your queue, downloads, history and likes are stored only on this device.';

  @override
  String get letrasYTraduccion => 'Lyrics and translation';

  @override
  String get queSeEnviaAlBuscarO =>
      'What\'s sent when searching for or translating lyrics.';

  @override
  String get alAbrirUnaLetraCadaFuente =>
      'When you open lyrics, each source receives only the title, artist, album, duration or video id. Translation on your device sends nothing (only the language model is downloaded, once). Gemini is optional and off: if you turn it on, the lyric lines go to Google with your key, which is stored encrypted on this device only.';

  @override
  String get actualizacionesYGithub => 'Updates and GitHub';

  @override
  String get queVeGithubCuandoKijiBusca =>
      'What GitHub sees when Kiji checks for a new version.';

  @override
  String get recomendacionesDeInicio => 'Home recommendations';

  @override
  String get queSeLePideAYoutube =>
      'What\'s requested from YouTube Music for \"Because you listened to\", \"Mix\" and \"Discover\".';

  @override
  String get tuGustoSeCalculaEnEste =>
      'Your taste is calculated on this device. YouTube Music is only asked, without an account, for songs related to up to 5 you\'ve listened to (just their id). Your history never leaves here.';

  @override
  String get borrarLasBusquedasRecientes => 'Clear recent searches';

  @override
  String get lasQueAparecenEnBuscarAntes =>
      'The ones shown in Search before you type.';

  @override
  String guardadasEnEsteDispositivo(Object? p0) {
    return '$p0 saved on this device';
  }

  @override
  String get busquedasBorradas => 'Searches cleared';

  @override
  String get borrarElHistorialDeEscucha => 'Clear listening history';

  @override
  String get vaciaEscuchadoRecientementeYParaTi =>
      'Empties \"Recently played\" and \"For you\".';

  @override
  String cancionesRecordadas(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 songs',
      one: '1 song',
    );
    return '$_temp0 remembered';
  }

  @override
  String get borrarElHistorial => 'Clear the history?';

  @override
  String get inicioDejaDeMostrarEscuchadoRecientement =>
      'Home stops showing \"Recently played\" and \"For you\" until you listen to music again. No songs or downloads are deleted.';

  @override
  String get historialBorrado => 'History cleared';

  @override
  String get datosDelReproductorDeYoutubeGithub =>
      'YouTube player data (GitHub)';

  @override
  String get queSeConsultaParaPoderDescifrar =>
      'What\'s checked to be able to decipher the audio.';

  @override
  String get youtubeCambiaSuReproductorCadaPocos =>
      'YouTube changes its player every few days. To keep deciphering the audio, Kiji downloads a public table at most every 6 hours (player_configs.json from the free zemer-cipher project, on GitHub), just like Echo and Metrolist. GitHub sees that request as a page visit; nothing of yours is sent.';

  @override
  String get pruebasAutomaticasDelExtractor => 'Automatic extractor tests';

  @override
  String get cada12HPruebaLasFormas =>
      'Every 12 h it tests the methods with control songs; it only warns you if they all fail.';

  @override
  String get alAbrirKijiSiPasaron12 =>
      'When you open Kiji (if 12 h have passed), every 12 h on PC and once a day on Android (only on Wi-Fi and when the battery isn\'t low). It uses 3 control songs, never your data. It only warns you if no method works.';

  @override
  String get saludDelExtractor => 'Extractor Health';

  @override
  String get comoEstaFuncionandoYoutubeHoy => 'How YouTube is working today.';

  @override
  String get cuentaDeGoogleOpcional => 'Google account (optional)';

  @override
  String get soloParaCancionesQueYoutubeEntrega =>
      'Only for songs that YouTube plays only for accounts.';

  @override
  String get iniciarSesion2 => 'sign in';

  @override
  String get cerrarSesion => 'sign out';

  @override
  String get sesionIniciada2 => 'Signed in';

  @override
  String get tocaParaVerOCerrarLa => 'Tap to view or end the session.';

  @override
  String get guardarUnRegistroEnEsteDispositivo => 'Keep a log on this device';

  @override
  String get ayudaAEntenderUnaFallaSin =>
      'Helps understand a problem. No personal data, takes at most 1 MB and never leaves the device unless you send it.';

  @override
  String get ofrecerUnInformeCuandoAlgoFalla =>
      'Offer a report when something fails';

  @override
  String get kijiPreguntaSiQuieresAvisarAl =>
      'Kiji asks if you want to let the developer know. It never sends anything on its own.';

  @override
  String get verElRegistroYLosInformes => 'View the log and reports';

  @override
  String get leerElRegistroDescargarUnInforme =>
      'Read the log, download a report (.txt) or send it to the developer.';

  @override
  String get herramientasDeDesarrollo => 'Developer tools';

  @override
  String get registroEnVivoExtractorCacheY =>
      'Live log, extractor, cache and downloads.';

  @override
  String get buscarActualizaciones => 'Check for updates';

  @override
  String get unaVezPorDiaPreguntaA =>
      'Once a day it asks GitHub if there\'s a new version. It only downloads it if you tap Update.';

  @override
  String get unaVezPorDiaPreguntaA2 =>
      'Once a day it asks GitHub if there\'s a new version and shows you what\'s new. It never downloads or installs anything on its own: only if you tap Update, and after checking the file.';

  @override
  String get versionDeKiji => 'Kiji version';

  @override
  String get buscarAhoraYVerLasNovedades => 'Check now and see what\'s new.';

  @override
  String get buscarAhora => 'check now';

  @override
  String get importarDesdeOtraApp => 'Import from another app';

  @override
  String get echoMetrolistInnertuneOutertuneM3uExport =>
      'Echo, Metrolist, InnerTune, OuterTune, .m3u, Spotify, Apple Music, Google Takeout and Exportify.';

  @override
  String get playlistsMeGustaEHistorialDe =>
      'Playlists, likes and history from Echo, Metrolist, InnerTune or OuterTune (.backup), .m3u, and the files exported by Spotify, Apple Music, Google Takeout or Exportify. Also export your playlists.';

  @override
  String get copiaDeSeguridadDeKiji => 'Kiji backup';

  @override
  String get copiaDiariaAutomaticaEnDocumentosKiji =>
      'Daily automatic backup in Documents/Kiji; restore with a preview.';

  @override
  String get copiaAutomaticaApagada => 'Automatic backup off';

  @override
  String ultima(Object? p0) {
    return 'last: $p0';
  }

  @override
  String get softwareLibreGpl30 => 'Free software (GPL-3.0).';

  @override
  String canalCompiladaElSoftwareLibreGpl(Object? p0, Object? p1) {
    return '$p0 channel · built on $p1\nFree software (GPL-3.0). No payments, no ads and no telemetry.';
  }

  @override
  String get losProyectosLibresEnLosQue =>
      'The free projects Kiji is based on.';

  @override
  String get temporizadorLaMusicaQuedoEnPausa =>
      'Timer: the music is paused. Sleep well.';

  @override
  String get enUnosMinutos => 'In a few minutes';

  @override
  String get minutos => 'Minutes';

  @override
  String get alTerminarEstaCancion => 'When this song ends';

  @override
  String get estaCancion => 'This song';

  @override
  String get alTerminarLaCola => 'When the queue ends';

  @override
  String get finDeLaCola => 'End of queue';

  @override
  String get hastaUnaCancionDeLaCola => 'Until a song in the queue';

  @override
  String get hastaCancion => 'Until song';

  @override
  String get enUnMomentoExacto => 'At an exact moment';

  @override
  String get momentoExacto => 'Exact moment';

  @override
  String get laCancion => 'the song';

  @override
  String seQuitoDeLaColaEl(Object? p0) {
    return 'Removed “$p0” from the queue: the timer was turned off.';
  }

  @override
  String get cambioLaCancionElTemporizadorDe =>
      'The song changed: the exact-moment timer was turned off.';

  @override
  String get temporizador => 'Sleep timer';

  @override
  String get laMusicaBajaDeAPoco =>
      'The music fades out during the last 30 seconds (or less, if there\'s not much left) and stays paused.';

  @override
  String alTerminar(Object? p0) {
    return 'When “$p0” ends';
  }

  @override
  String enElDe(Object? p0, Object? p1) {
    return 'At $p0 of “$p1”';
  }

  @override
  String get activo => 'ACTIVE';

  @override
  String faltan(Object? p0) {
    return '$p0 left';
  }

  @override
  String get apagarElTemporizador => 'Turn off the timer';

  @override
  String get enUnosMinutos2 => 'IN A FEW MINUTES';

  @override
  String get otroNumeroDeMinutos => 'Another number of minutes';

  @override
  String get de1A600 => 'From 1 to 600';

  @override
  String get iniciar => 'Start';

  @override
  String get paraHastaUnaCancionEligelaEn =>
      'For \"until a song\", pick it in the Queue (⋮ menu → moon).';

  @override
  String get eligeElSegundoDeLaCancion =>
      'Choose the second of the song that\'s playing';

  @override
  String get marcarEnLaOnda => 'Mark on the waveform';

  @override
  String get tocaLaOndaDelReproductorDonde =>
      'Tap the player\'s waveform where you want it to pause';

  @override
  String get pausarEnEsteMomento => 'Pause at this moment';

  @override
  String get eseMomentoYaPasoLaMusica =>
      'That moment already passed: the music will pause when it gets back there (if you go back or the song repeats).';

  @override
  String laMusicaSeVaAPausar2(Object? p0, Object? p1) {
    return 'The music will pause at $p0$p1.';
  }

  @override
  String get tocaLaOndaDondeQuieresQue =>
      'Tap the waveform where you want it to pause';

  @override
  String get youtubeNoDijoElTamanoDel2 =>
      'YouTube didn\'t report the audio size';

  @override
  String youtubeRechazoElAudioHttpY(Object? p0) {
    return 'YouTube rejected the audio (HTTP $p0) and there was no other URL';
  }

  @override
  String youtubeRechazoElAudioHttp(Object? p0) {
    return 'YouTube rejected the audio (HTTP $p0)';
  }

  @override
  String get reproduccion2 => 'Playback';

  @override
  String get controlesDeLaMusicaQueEsta =>
      'Controls for the music that\'s playing';

  @override
  String get sinConexionAInternet => 'No internet connection.';

  @override
  String get llegasteAlLimiteGratuitoDeGemini =>
      'You\'ve reached Gemini\'s free limit for today. Try again tomorrow.';

  @override
  String get laClaveNoEsValidaRevisala =>
      'The key isn\'t valid. Please check it.';

  @override
  String get googleRechazoLaClaveOEl =>
      'Google rejected the key (or the free tier isn\'t available in your country).';

  @override
  String geminiNoRespondioHttp(Object? p0) {
    return 'Gemini didn\'t respond (HTTP $p0).';
  }

  @override
  String get geminiRespondioAlgoQueKijiNo =>
      'Gemini replied with something Kiji doesn\'t understand.';

  @override
  String get geminiDevolvioOtraCantidadDeLineas =>
      'Gemini returned a different number of lines. Please try again.';

  @override
  String get noSePudoSaberEnQue =>
      'Couldn\'t tell what language the lyrics are in.';

  @override
  String laLetraYaEstaEn(Object? p0) {
    return 'The lyrics are already in $p0.';
  }

  @override
  String get noSePudoConsultarLaLista =>
      'Couldn\'t get the list of languages (offline?).';

  @override
  String todaviaNoHayTraduccionDeA(Object? p0, Object? p1) {
    return 'There\'s no translation from $p0 to $p1 yet.';
  }

  @override
  String get faltaLaClaveDeGeminiConfiguracion =>
      'The Gemini key is missing (Settings → Lyrics → Translation).';

  @override
  String get espanol => 'Spanish';

  @override
  String get ingles => 'English';

  @override
  String get portugues => 'Portuguese';

  @override
  String get frances => 'French';

  @override
  String get italiano => 'Italian';

  @override
  String get aleman => 'German';

  @override
  String get neerlandes => 'Dutch';

  @override
  String get catalan => 'Catalan';

  @override
  String get polaco => 'Polish';

  @override
  String get ruso => 'Russian';

  @override
  String get ucraniano => 'Ukrainian';

  @override
  String get turco => 'Turkish';

  @override
  String get arabe => 'Arabic';

  @override
  String get hebreo => 'Hebrew';

  @override
  String get hindi => 'Hindi';

  @override
  String get japones => 'Japanese';

  @override
  String get coreano => 'Korean';

  @override
  String get chinoSimplificado => 'Chinese (Simplified)';

  @override
  String get chinoTradicional => 'Chinese (Traditional)';

  @override
  String get indonesio => 'Indonesian';

  @override
  String get vietnamita => 'Vietnamese';

  @override
  String get tailandes => 'Thai';

  @override
  String get sueco => 'Swedish';

  @override
  String get danes => 'Danish';

  @override
  String get noruego => 'Norwegian';

  @override
  String get fines => 'Finnish';

  @override
  String get griego => 'Greek';

  @override
  String get checo => 'Czech';

  @override
  String get rumano => 'Romanian';

  @override
  String get hungaro => 'Hungarian';

  @override
  String get laLetraSeTraduceDentroDe =>
      'The lyrics are translated inside your device. Nothing is sent to anyone and you stay anonymous. The translation model is downloaded only once per language (the server only knows someone downloaded that language, not which song). It\'s good for understanding the lyrics, although it sometimes sounds literal.';

  @override
  String get tituloArtistaAlbumYDuracion => 'title, artist, album and duration';

  @override
  String get tituloArtistaAlbumDuracionEId =>
      'title, artist, album, duration and video id';

  @override
  String get tituloYArtista => 'title and artist';

  @override
  String get idDelVideoOTituloArtista =>
      'video id, or title, artist and duration';

  @override
  String get tituloArtistaYDuracion => 'title, artist and duration';

  @override
  String get idDelVideoAYoutube => 'video id (to YouTube)';

  @override
  String get idDelVideoAYoutubeMusic => 'video id (to YouTube Music)';

  @override
  String get kijiBuscaLaLetraPrimeroEn =>
      'Kiji looks for lyrics first in the file (no internet) and then in these sources, in this order, until one has them. Drag to change the order. It only searches when you open the lyrics, and each source receives only what\'s listed below; nothing of yours.';

  @override
  String get arrastrarParaCambiarElOrden => 'Drag to change the order';

  @override
  String recibe(Object? p0) {
    return 'Receives: $p0';
  }

  @override
  String get originalYTraduccionSeVenLinea =>
      'Original and translation are shown line by line (in the lyrics: ⋮ → Translate lyrics). Each translation is saved so it isn\'t repeated.';

  @override
  String get traducirAl => 'Translate to';

  @override
  String get n1EnTuTelefonoAnonimo => '1 · On your device (anonymous)';

  @override
  String get idiomasBajados => 'DOWNLOADED LANGUAGES';

  @override
  String get ningunoTodaviaSeBajanSolosAvisando =>
      'None yet: they download automatically (telling you the size) the first time you translate.';

  @override
  String get n2ConIaGemini => '2 · With AI (Gemini)';

  @override
  String get traducirConGemini => 'Translate with Gemini';

  @override
  String get apagadoAntesDeActivarloVasA =>
      'Off. Before turning it on you\'ll see what it involves.';

  @override
  String get usarGeminiParaTraducir => 'Use Gemini to translate';

  @override
  String get siLoApagasSeTraduceEn =>
      'If you turn it off, translation happens on your device.';

  @override
  String get pierdesParteDelAnonimatoLasLineas =>
      'You lose some anonymity: the lyric lines are sent to Google, linked to your Google account (through the key).';

  @override
  String get enElNivelGratuitoGoogleUsa =>
      'On the free tier, Google uses that content to improve its products and people at Google may read it (Google says it separates it from your account first).';

  @override
  String get kijiNoEnviaTuNombreTu =>
      'Kiji does NOT send your name, your history or your library: only the lyric lines and the target language.';

  @override
  String get requisitosDeGoogleTener18Anos =>
      'Google\'s requirements: you must be 18 or older. In Europe, the UK and Switzerland the free tier isn\'t allowed for this.';

  @override
  String get antesDeUsarGemini => 'Before using Gemini';

  @override
  String get queCambiaSiActivasLaTraduccion =>
      'What changes if you turn on translation with Gemini';

  @override
  String get siNoQuieresNadaDeEsto =>
      'If you don\'t want any of this, translation on your device is still available and anonymous.';

  @override
  String get entiendoActivar => 'I understand, turn on';

  @override
  String get mejorNo => 'No, thanks';

  @override
  String get pegaLaClavePrimero => 'Paste the key first.';

  @override
  String get noSePudoGuardarLaClave =>
      'Couldn\'t save the encrypted key on this device.';

  @override
  String get laClaveAndaGuardadaCifrada => 'The key works. Saved encrypted.';

  @override
  String mientrasTantoPuedesTraducirEnEl(Object? p0) {
    return '$p0 Meanwhile you can translate on your device.';
  }

  @override
  String get comoConseguirTuClave => 'HOW TO GET YOUR KEY';

  @override
  String get n1EntraAAistudioGoogleCom =>
      '1. Go to aistudio.google.com with your Google account.';

  @override
  String get abrir => 'Open';

  @override
  String get n2TocaGetApiKeyCreate =>
      '2. Tap \"Get API key\" → \"Create API key\" (no card needed).';

  @override
  String get n3CopiaLaClaveYPegala => '3. Copy the key and paste it below.';

  @override
  String get n4TocaProbar => '4. Tap \"Test\".';

  @override
  String get n5EligeElModeloKijiRecomienda =>
      '5. Choose the model (Kiji recommends the lightest one, Flash-Lite).';

  @override
  String get claveDeGemini => 'Gemini key';

  @override
  String get pegar => 'Paste';

  @override
  String get probar => 'Test';

  @override
  String get borrarClave => 'Delete key';

  @override
  String get claveBorradaDeEsteDispositivo => 'Key deleted from this device.';

  @override
  String get modelo => 'Model';

  @override
  String modelo2(Object? p0) {
    return 'Model: $p0';
  }

  @override
  String noSePudoTraducir(Object? p0) {
    return 'Couldn\'t translate: $p0';
  }

  @override
  String paraTraducirDelEnTuTelefono(Object? p0, Object? p1) {
    return 'To translate from $p0 on your device, $p1 needs to be downloaded (only once). The server only knows someone downloaded that language, not which song.';
  }

  @override
  String bajar(Object? p0) {
    return 'Download $p0';
  }

  @override
  String get traducirEnElTelefono => 'Translate on the device';

  @override
  String get nunca => 'never';

  @override
  String get recien => 'just now';

  @override
  String haceMin(Object? p0) {
    return '$p0 min ago';
  }

  @override
  String kiji(Object? p0) {
    return 'Kiji $p0';
  }

  @override
  String get abrirLaPaginaOficial => 'Open the official page';

  @override
  String hayUnaVersionNueva(Object? p0) {
    return 'There\'s a new version: $p0';
  }

  @override
  String ultimaConsulta(Object? p0) {
    return 'Last checked: $p0.';
  }

  @override
  String get buscarAhora2 => 'Check now';

  @override
  String get todaviaNoHayVersionesPublicadas =>
      'No versions have been published yet.';

  @override
  String tienesLaUltimaVersion(Object? p0) {
    return 'You have the latest version ($p0).';
  }

  @override
  String get noSePudoConsultarRevisaTu =>
      'Couldn\'t check. Check your connection.';

  @override
  String get sinTitulo => 'Untitled';

  @override
  String get obtenidoOk => 'obtained OK';

  @override
  String get enLaPcTodaviaNoSe => 'HLS playlists can\'t be played on PC yet';

  @override
  String get noSePudoLeerLaPagina => 'Couldn\'t read the embedded player page';

  @override
  String get enEsteDispositivoNoSePuede =>
      'This device can\'t decipher (no WebView)';

  @override
  String get noSePudoUbicarElReproductor =>
      'Couldn\'t locate the YouTube player';

  @override
  String youtubeRechazoElPedido(Object? p0) {
    return 'YouTube rejected the request ($p0)';
  }

  @override
  String get youtubeRespondioVacio => 'YouTube returned an empty response';

  @override
  String get sinEstado => 'No status';

  @override
  String get sinFormatosDeAudio => 'no audio formats';

  @override
  String get elFormatoNoTraeUrlNi => 'The format has no URL or signature';

  @override
  String get laFirmaCifradaVinoIncompleta =>
      'The encrypted signature was incomplete';

  @override
  String get formatoCifradoEnUnaFormaQue =>
      'Encrypted format in a method that doesn\'t decipher';

  @override
  String get sinRespuesta => 'no response';

  @override
  String noSePudoDescifrarLaFirma(Object? p0) {
    return 'Couldn\'t decipher the signature: $p0';
  }

  @override
  String noSePudoTransformarElParametro(Object? p0) {
    return 'Couldn\'t transform the \"n\" parameter: $p0';
  }

  @override
  String get youtubeNoEntregoLaListaHls =>
      'YouTube didn\'t deliver the HLS playlist';

  @override
  String get laListaHlsNoTraeAudio =>
      'The HLS playlist has no audio-only stream';

  @override
  String get laListaDeAudioHlsVino => 'The HLS audio playlist was empty';

  @override
  String unSegmentoHlsNoBajaHttp(Object? p0) {
    return 'An HLS segment won\'t download (HTTP $p0)';
  }

  @override
  String laListaHlsFallo(Object? p0) {
    return 'The HLS playlist failed: $p0';
  }

  @override
  String get youtubeSoloDejaBajarElPrimer =>
      'YouTube only allows downloading the first minute (HTTP 403 at the end of the file)';

  @override
  String elAudioNoRespondeHttp(Object? p0) {
    return 'The audio isn\'t responding (HTTP $p0)';
  }

  @override
  String elAudioNoResponde(Object? p0) {
    return 'The audio isn\'t responding ($p0)';
  }

  @override
  String get audioDirectoSinDescifrar => 'Direct audio, no deciphering.';

  @override
  String get listaHlsDeSegmentosChicosOtro =>
      'HLS playlist of small segments (a different server than direct VISIONOS). Not stored in the cache.';

  @override
  String get televisorSimpleDescifraConElSolver =>
      'Simple TV; deciphers with the solver and sends a PO token.';

  @override
  String get comoTvhtml5SimplyPeroPidiendoA =>
      'Like TVHTML5_SIMPLY, but requesting from music.youtube.com.';

  @override
  String get entregaSoloElPrimerMibMedido =>
      'Only delivers the first MiB (measured with InnerTubeX, 10/18/2026).';

  @override
  String get youtubeRespondeVolverACargarLa =>
      'YouTube replies \"reload the page\" (InnerTubeX: test only).';

  @override
  String get televisorDescifraConElSolver => 'TV; deciphers with the solver.';

  @override
  String get youtubeYaNoLeDaFormatos =>
      'YouTube no longer gives it audio formats (InnerTubeX: NO_PLAYABLE_STREAM).';

  @override
  String get versionViejaDeAndroidVrDe =>
      'Old version of ANDROID_VR, as a control.';

  @override
  String get youtubeYaNoLeDaFormatos2 =>
      'YouTube no longer gives it audio formats (InnerTubeX: broken).';

  @override
  String get sueleDarSoloElPrimerMinuto =>
      'It usually gives only the first minute.';

  @override
  String get laWebDeYoutubeMusicDescifra =>
      'The YouTube Music website; deciphers with the solver and sends a PO token.';

  @override
  String get elReproductorIncrustadoUsaElVisitor =>
      'The embedded player; uses the visitor from the embed page (like InnerTubeX 0.8.4).';

  @override
  String get necesitaUnPoTokenLigadoA =>
      'Needs a PO token tied to the page, which Kiji doesn\'t generate (measured on 10/18/2026).';

  @override
  String get laWebParaCelularesDescifraCon =>
      'The mobile website; deciphers with the solver and sends a PO token.';

  @override
  String get enEsteDispositivoNoHayWebview =>
      'This device has no WebView to decipher';

  @override
  String get aPlaylist => 'A playlist';

  @override
  String get noSePudoAbrirRevisaTu => 'Couldn\'t open. Check your connection.';

  @override
  String get canciones3 => 'SONGS';

  @override
  String get albumesYSingles => 'ALBUMS AND SINGLES';

  @override
  String haceH(Object? p0) {
    return '$p0 h ago';
  }

  @override
  String ultimaPruebaAutomaticaSePruebaCon(Object? p0, Object? p1) {
    return 'Last automatic test: $p0. It tests with $p1 control songs, never with your history; the test requests the last byte of the audio to find the methods that cut off after a minute.';
  }

  @override
  String get probarTodasLasFormasAhora => 'Test all methods now';

  @override
  String formasRetiradasYoutubeYaNoLas(Object? p0) {
    return 'Retired methods (YouTube no longer allows them) · $p0';
  }

  @override
  String falloCon(Object? p0, Object? p1) {
    return 'Failed with $p0: $p1';
  }

  @override
  String get sinProbarTodavia => 'Not tested yet';

  @override
  String ultimaVezQueAnduvo(Object? p0) {
    return 'Last time it worked: $p0';
  }

  @override
  String ultimoProblema(Object? p0) {
    return 'Last problem: $p0';
  }

  @override
  String noSePudoInstalar(Object? p0) {
    return 'Couldn\'t install: $p0';
  }

  @override
  String get opcionalYSoloEnLaPc =>
      'Optional and PC only. If engines A and B can\'t handle a song, Kiji can use yt-dlp, a well-known free program. It\'s downloaded from its official GitHub page (about 18 MB), its fingerprint is verified, and it updates only once a week. Nothing is downloaded unless you ask.';

  @override
  String get instalado => 'Installed';

  @override
  String get quitarYtDlp => 'Remove yt-dlp';

  @override
  String get bajarYUsarYtDlp18 => 'Download and use yt-dlp (≈18 MB)';

  @override
  String get artistas => 'Artists';

  @override
  String get albumes => 'Albums';

  @override
  String get misArchivos => 'My files';

  @override
  String get idiomasDeTraduccion => 'Translation languages';

  @override
  String get idiomasDeTraduccionNota =>
      'The ones you downloaded to translate lyrics offline.';

  @override
  String get busquedaFrenada =>
      'YouTube isn\'t answering searches right now. Try again in a while.';

  @override
  String get noSePudoBuscarRevisaTu =>
      'Couldn\'t search. Check your internet connection.';

  @override
  String get recientes => 'RECENT';

  @override
  String get quitar => 'Remove';

  @override
  String get tePuedeGustar => 'You might like';

  @override
  String get segunLoQueEscuchas => 'based on what you listen to';

  @override
  String get exploraPorEstilo => 'Explore by style';

  @override
  String get generosYAnimosDeYoutubeMusic =>
      'genres and moods from YouTube Music';

  @override
  String get noSePudoReproducirEstaCancion => 'Couldn\'t play this song.';

  @override
  String get buscarCancionesArtistas => 'Search songs, artists...';

  @override
  String get sinResultados => 'No results';

  @override
  String get buscaEntreTuMusicaGuardadaY =>
      'Search your saved music and downloads';

  @override
  String get noHayCoincidenciasEnTusArchivos => 'No matches in your files';

  @override
  String get soloSePuedenDescargarCancionesDe =>
      'Only YouTube songs can be downloaded.';

  @override
  String get estasSinWifiYElegisteDescargar =>
      'You\'re not on Wi-Fi and you chose to download on Wi-Fi only. You can change this in Library → Downloaded.';

  @override
  String get noHayEspacioSuficienteEnEl =>
      'There isn\'t enough space on the device.';

  @override
  String get superariaElLimiteDeEspacioPara =>
      'It would exceed the storage limit for downloads you chose. You can change it or delete downloads in Library → Downloaded.';

  @override
  String get enPausa => 'Paused';

  @override
  String terminoAntesDeTiempoEnS(Object? p0, Object? p1) {
    return 'ended early at $p0 s of $p1 s';
  }

  @override
  String get caminosAgotados => 'all paths exhausted';

  @override
  String elVideoTieneRestriccionOEsta(Object? p0) {
    return '“$p0”: the video is restricted or blocked; playing its “Song” version.';
  }

  @override
  String get elAudioNoSePudoAbrir => 'The audio couldn\'t be opened';

  @override
  String sinConexionSeguimosConQueEsta(Object? p0) {
    return 'No connection. Continuing with “$p0”, which is saved on your device.';
  }

  @override
  String get sinConexionLaMusicaQuedoEn =>
      'No connection: the music is paused. When the internet is back, tap play.';

  @override
  String get pasamosALaSiguiente => 'Moving on to the next one.';

  @override
  String get youtubeNoEstaDejandoReproducirAhora =>
      'YouTube isn\'t allowing playback right now. Try again in a while or listen to your saved music.';

  @override
  String get cargando => 'Loading';

  @override
  String get noSePudoReproducirTocaPlay =>
      'Couldn\'t play it. Tap play to try again.';

  @override
  String descargaDanadaSuenaPorInternet(Object? p0) {
    return 'The download of “$p0” is damaged: playing it online. You can download it again.';
  }

  @override
  String noSePudoReproducirPasamosA(Object? p0) {
    return 'Couldn\'t play “$p0”. Moving on to the next one.';
  }

  @override
  String get seCortoDuranteLaReproduccion => 'It cut off during playback';

  @override
  String get lasCancionesDeEstaColaYa =>
      'The songs in this queue are no longer on the device.';

  @override
  String yaNoEstaEnElDispositivo(Object? p0) {
    return '“$p0” is no longer on the device. Moving on to the next one.';
  }

  @override
  String get lasCancionesDeTuUltimaCola =>
      'The songs in your last queue are no longer on the device.';

  @override
  String get verDescargadas => 'View downloads';

  @override
  String hayUnaVersionNuevaDeKiji(Object? p0) {
    return 'There\'s a new version of Kiji ($p0).';
  }

  @override
  String get buenosDias => 'Good morning';

  @override
  String get buenasTardes => 'Good afternoon';

  @override
  String get buenasNoches => 'Good evening';

  @override
  String get escuchadoRecientemente => 'Recently played';

  @override
  String get tusMasEscuchadas => 'Your most played';

  @override
  String get calculadoEnTuTelefono => 'calculated on your device';

  @override
  String get sinInternet => 'offline';

  @override
  String get sigueDondeQuedaste => 'PICK UP WHERE YOU LEFT OFF';

  @override
  String get loQueEscuchesApareceAquiTodo =>
      'What you listen to shows up here. Everything is calculated on your device; nothing leaves it.';

  @override
  String get buscarMusica => 'Search music';

  @override
  String get tusPlaylists2 => 'Your playlists';

  @override
  String get nueva2 => '+ New';

  @override
  String get tuBiblioteca => 'YOUR LIBRARY';

  @override
  String get descargadas2 => 'DOWNLOADED';

  @override
  String get minimizar => 'Minimize';

  @override
  String get reproduciendoDesde => 'PLAYING FROM';

  @override
  String get escucharSinConexion => 'Listen offline';

  @override
  String get descargarDentroDeKiji => 'Download inside Kiji';

  @override
  String get cancionGuardadaEnElDispositivo => 'Song saved on the device';

  @override
  String get yaSuenaSinConexion => 'Already plays offline';

  @override
  String get comoEstaFuncionandoYoutubeHoy2 => 'How YouTube is working today';

  @override
  String get descargadaSuenaSinConexion => 'Downloaded: plays offline';

  @override
  String get repetirApagado => 'Repeat: off';

  @override
  String get repetirTodaLaCola => 'Repeat: whole queue';

  @override
  String get repetirEstaCancion => 'Repeat: this song';

  @override
  String get aleatorioApagado => 'Shuffle: off';

  @override
  String get anterior => 'Previous';

  @override
  String get siguiente => 'Next';

  @override
  String get letra => 'Lyrics';

  @override
  String temporizadorActivo(Object? p0) {
    return 'Sleep timer on: $p0';
  }

  @override
  String get momento => 'Moment';

  @override
  String get guardarEsteMomento => 'Save this moment';

  @override
  String get tusListas => 'YOUR LISTS';

  @override
  String get tusPlaylistsVanAAparecerAqui =>
      'Your playlists will show up here.';

  @override
  String get sinUsarTodavia => 'Not used yet';

  @override
  String get saludDelExtractor2 => 'EXTRACTOR HEALTH';

  @override
  String get buscarCancionesArtistas2 => 'Search songs, artists…';

  @override
  String get aContinuacion => 'Up next';

  @override
  String volumen(Object? p0) {
    return 'Volume $p0%';
  }

  @override
  String get temporizadorActivo2 => 'Sleep timer on';

  @override
  String get mostrarLaCola => 'Show the queue';

  @override
  String get guardarPlaylist => 'Save playlist';

  @override
  String seGuardo(Object? p0) {
    return 'Saved “$p0”';
  }

  @override
  String get noSePudoGuardarElArchivo => 'Couldn\'t save the file.';

  @override
  String get progresoDeLaCancion => 'Song progress';

  @override
  String get pausaDelTemporizador => 'Timer pause';

  @override
  String get sinSesion => 'Not signed in';

  @override
  String get kijiFuncionaSinCuenta =>
      'Kiji works fully without an account. Signing in is optional and only needed for songs that YouTube plays only for accounts (for example, age-restricted ones).';

  @override
  String get todaviaNoHayCopias => 'No backups yet.';

  @override
  String get copiaHecha => 'Backup done';

  @override
  String nCancionesDescargadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloaded songs',
      one: '1 downloaded song',
    );
    return '$_temp0';
  }

  @override
  String bajandoNCanciones(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count songs',
      one: 'Downloading 1 song',
    );
    return '$_temp0';
  }

  @override
  String hoyA(Object? time) {
    return 'today $time';
  }

  @override
  String ayerA(Object? time) {
    return 'yesterday $time';
  }

  @override
  String get noEsUnaImagenQueKijiPuedaLeer =>
      'It\'s not an image Kiji can read';

  @override
  String get elArchivoNoTieneUnaLetra =>
      'The file doesn\'t contain lyrics Kiji can understand';

  @override
  String get puedesBuscarOtraVersionSufijo =>
      ' You can look for another version.';

  @override
  String get oBuscaOtraVersionSufijo => ' or look for another version';

  @override
  String get unTamanoDesconocido => 'an unknown size';

  @override
  String get noSePudoSaberElEspacioLibre =>
      'Couldn\'t find out how much free space is left.';

  @override
  String get listoYaEstaDescargada => 'Done! It\'s downloaded.';

  @override
  String get reintentarIgual => 'Retry anyway';

  @override
  String get noQuedaNingunaConError => 'None left with errors. 🎉';

  @override
  String get falloLaDescarga => 'The download failed';

  @override
  String get enCola => 'Queued';

  @override
  String bytesDe(Object? done, Object? total) {
    return '$done of $total';
  }

  @override
  String get todaviaNoDescargasteNada => 'You haven\'t downloaded anything yet';

  @override
  String nCanciones(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get sinLimite => 'No limit';

  @override
  String get lasBandasAparecenCuandoSuena =>
      'The bands appear when something starts playing.';

  @override
  String get cortaAntesDelFinal =>
      'Cuts off before the end (HTTP 403 on the last byte)';

  @override
  String cancionesNormalesFormas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Regular songs: ✓ $count methods working',
      one: 'Regular songs: ✓ 1 method working',
    );
    return '$_temp0';
  }

  @override
  String haceNDias(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String anduvoCon(Object? song, Object? ms) {
    return 'Worked with $song ($ms ms)';
  }

  @override
  String get ytDlpListo =>
      'yt-dlp is ready and verified. It\'s used only if engines A and B fail.';

  @override
  String haceNHoras(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get sinConexionMinuscula => 'no connection';

  @override
  String get ytDlpTardoDemasiado => 'yt-dlp took too long';

  @override
  String ytDlpFallo(Object? error) {
    return 'yt-dlp failed ($error)';
  }

  @override
  String get ytDlpRespondioAlgoRaro => 'yt-dlp returned something strange';

  @override
  String get ytDlpNoDioUrl => 'yt-dlp didn\'t return a URL';

  @override
  String get falloEstaForma => 'This method failed';

  @override
  String get googleTakeoutCsv => 'Google Takeout from YouTube Music (.csv)';

  @override
  String noSePudoBuscarLaLetraPorque(Object? reason) {
    return 'Couldn\'t search for the lyrics ($reason). Try again in a while.';
  }

  @override
  String get quitarLaTraduccion => 'Remove translation';

  @override
  String get elegirLaFuente => 'Choose the source';

  @override
  String get sinDesfase => 'No offset';

  @override
  String get tocaLasLineasQueQuieresCompartir =>
      'Tap the lines you want to share';

  @override
  String nLineasElegidas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines selected',
      one: '1 line selected',
    );
    return '$_temp0';
  }

  @override
  String preguntandoALasFuentes(Object? pending) {
    return 'Asking the sources… ($pending)';
  }

  @override
  String get enUso => 'In use';

  @override
  String momentoDesde(Object? title, Object? artist, Object? at) {
    return '“$title” by $artist, from $at';
  }

  @override
  String tramoGuardado(Object? from, Object? to) {
    return 'Section saved: $from–$to';
  }

  @override
  String get playlistSinNombre => 'Untitled playlist';

  @override
  String get yaEstanTodasDescargadas => 'They\'re all downloaded already.';

  @override
  String get espacioLibreDesconocido => 'Free space: unknown.';

  @override
  String nDescargadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloaded',
      one: '1 downloaded',
    );
    return '$_temp0';
  }

  @override
  String nFallaron(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed',
      one: '1 failed',
    );
    return '$_temp0';
  }

  @override
  String conErrorSufijo(Object? count) {
    return ' ($count failed)';
  }

  @override
  String yaEstabaEn(Object? name) {
    return 'It was already in “$name”';
  }

  @override
  String get laColaEstaVacia => 'The queue is empty';

  @override
  String get esLaUltimaCancionDeLaCola => 'This is the last song in the queue';

  @override
  String despuesDeEstaN(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs after this one',
      one: '1 song after this one',
    );
    return '$_temp0';
  }

  @override
  String get quitarLaPausaProgramada => 'Remove the scheduled pause';

  @override
  String get conUnEnlaceDeSongLink =>
      'With a song.link link that opens in any music app';

  @override
  String elRegistroGuardadoOcupa(Object? size) {
    return 'The saved log takes up $size. It doesn\'t contain your name, accounts, keys or internet addresses. It only leaves the device if you send it.';
  }

  @override
  String nSegundos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get todasPrendidas => 'All on.';

  @override
  String nApagadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count off.',
      one: '1 off.',
    );
    return '$_temp0';
  }

  @override
  String get conGemini => 'with AI (Beta)';

  @override
  String get privacidadActualizaciones =>
      'If \"Check for updates\" is on, once a day Kiji asks GitHub for the latest published version. GitHub sees that request as a page visit (your IP and that it\'s Kiji); nothing of yours is sent. If you tap Update, the file is downloaded from GitHub just like from the page. You can turn it off in Settings → Updates.';

  @override
  String get soloParaCancionesConCuenta =>
      'Only for songs that YouTube plays only for accounts.';

  @override
  String get todaviaSinCopias => 'no backups yet';

  @override
  String get yaPasoPausaCuandoVuelva =>
      'Already passed: pauses when it gets back there';

  @override
  String get esperandoEsaCancion => 'Waiting for that song';

  @override
  String deDuracion(Object? duration) {
    return 'of $duration';
  }

  @override
  String get cuandoVuelvaAhiSufijo => ' (when it gets back there)';

  @override
  String get motorYModelosDeFirefox =>
      'Engine and models from Firefox Translations (Mozilla, MPL-2.0 license).';

  @override
  String get activadoPierdesAnonimato =>
      'On. You lose some anonymity when using it.';

  @override
  String get laClaveAndaSinModelos =>
      'The key works, but there are no text models.';

  @override
  String get claveGuardadaPegaOtra =>
      'Key saved (paste another one to change it)';

  @override
  String get estaVersionNoTraeNotas => 'This version has no release notes.';

  @override
  String get todaviaNoSeConsulto => 'Not checked yet.';

  @override
  String get noSePuedeReproducir => 'can\'t be played';

  @override
  String get youtubeNoDejaProbarMotorC =>
      'YouTube isn\'t allowing playback right now. You can try engine C (yt-dlp) in Settings → Extractor Health.';

  @override
  String get quitarDeMeGusta => 'Remove from liked';

  @override
  String get aleatorioActivado => 'Shuffle: on';

  @override
  String youtubeFuncionaNFormas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'YouTube works ($count methods)',
      one: 'YouTube works (1 method)',
    );
    return '$_temp0';
  }

  @override
  String get youtubeConProblemas => 'YouTube has problems';

  @override
  String get ocultarLaCola => 'Hide the queue';

  @override
  String hayVersionNuevaPunto(Object? version) {
    return 'There\'s a new version: $version.';
  }

  @override
  String get informeDeKijiPlayer => 'Kiji Player report';

  @override
  String informeVersion(Object? version) {
    return 'Version: $version';
  }

  @override
  String informeSistema(Object? system) {
    return 'System: $system';
  }

  @override
  String informeFecha(Object? date) {
    return 'Date: $date';
  }

  @override
  String informeQuePaso(Object? summary) {
    return 'What happened: $summary';
  }

  @override
  String informeDonde(Object? where) {
    return 'Where: $where';
  }

  @override
  String informeDetalle(Object? detail) {
    return 'Details: $detail';
  }

  @override
  String get informePila => 'Stack:';

  @override
  String informeRegistro(Object? count) {
    return 'Log (last $count lines, no personal data):';
  }

  @override
  String get informeDeKiji => 'Kiji report';

  @override
  String informeError(Object? summary) {
    return 'Error: $summary';
  }

  @override
  String get laPantalla => 'the screen';

  @override
  String seBorranNDelDispositivo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count songs will be deleted from the device. They stay in your queue: they\'ll play from the internet again.',
      one: '1 song will be deleted from the device. It stays in your queue: it\'ll play from the internet again.',
    );
    return '$_temp0';
  }

  @override
  String get cable => 'Wired';

  @override
  String perfilDe(Object? profile) {
    return 'PROFILE: $profile';
  }

  @override
  String ahoraLinea(Object? line) {
    return 'Now: $line';
  }

  @override
  String get desfijar => 'Unpin';

  @override
  String get vacio => 'Empty.';

  @override
  String get no => 'No';

  @override
  String nMin(Object? minutes) {
    return '$minutes min';
  }

  @override
  String get recomendadoSufijo => ' (recommended)';

  @override
  String get album => 'Album';

  @override
  String get probando => 'Testing…';

  @override
  String get idioma => 'Language';

  @override
  String get idiomaDescripcion =>
      'System, Spanish or English. Changes instantly.';

  @override
  String get idiomaDelSistema => 'System';

  @override
  String get bienvenidaSaltar => 'Skip';

  @override
  String get bienvenidaSiguiente => 'Next';

  @override
  String get bienvenidaEmpezar => 'Get started';

  @override
  String get bienvenidaSilenciar => 'Mute';

  @override
  String get bienvenidaActivarSonido => 'Turn sound on';

  @override
  String get bienvenidaHola => 'Hello';

  @override
  String get bienvenidaSoyKiji => 'This is Kiji, your music player.';

  @override
  String get bienvenidaEligeTuIdioma => 'Choose your language';

  @override
  String get bienvenidaQueEsKiji => 'What Kiji is';

  @override
  String get bienvenidaQueEsKijiNota =>
      'A free music player for Android and Windows.';

  @override
  String get bienvenidaTarjeta1Titulo => 'No ads, no payments and no tracking';

  @override
  String get bienvenidaTarjeta1Texto =>
      'Nothing to buy, nothing following you. Just music.';

  @override
  String get bienvenidaTarjeta2Titulo => 'YouTube Music and your music';

  @override
  String get bienvenidaTarjeta2Texto =>
      'Search YouTube Music without an account and play the files on your device too, all in one place.';

  @override
  String get bienvenidaTarjeta3Titulo => 'Lyrics, downloads and sleep timer';

  @override
  String get bienvenidaTarjeta3Texto =>
      'Synced lyrics (and translations), songs to listen to offline and a timer for falling asleep.';

  @override
  String get bienvenidaHistoriaTitulo => 'The story';

  @override
  String get bienvenidaHistoria1 =>
      'Kiji is an independent project. It started from something simple: wanting to listen to music in peace, without ads getting in the way and without having to pay or sign up.';

  @override
  String get bienvenidaHistoria2 =>
      'It\'s free software, licensed under GPL-3.0: the code is open so anyone can read it, improve it or learn from it.';

  @override
  String get bienvenidaHistoria3 =>
      'Kiji is built with the help of artificial intelligence, and every change is reviewed and approved by a person before it reaches you.';

  @override
  String get bienvenidaHistoria4 =>
      'Thanks to Echo Music and Metrolist: Kiji learns a lot from their free work.';

  @override
  String get bienvenidaAjustaATuGusto => 'Make it yours';

  @override
  String get bienvenidaOpcionalNota =>
      'All of this is optional. If you leave it as it is, Kiji works just as well.';

  @override
  String get bienvenidaTraducirLetrasAl => 'Translate lyrics to';

  @override
  String get bienvenidaCalidad => 'Best quality on mobile data';

  @override
  String get bienvenidaCalidadMejor => 'Always the best quality available.';

  @override
  String get bienvenidaCalidadAhorro =>
      'On mobile data, low quality (about 4 times less data). On Wi-Fi, the best.';

  @override
  String get bienvenidaAhorroDeDatos => 'Download on Wi-Fi only';

  @override
  String get bienvenidaAhorroDeDatosTexto =>
      'Downloads don\'t use your mobile data.';

  @override
  String get bienvenidaSeCambiaEnConfiguracion =>
      'You can change this later in Settings.';

  @override
  String get bienvenidaKijiNoRecopilaNada => 'Kiji collects nothing';

  @override
  String get bienvenidaPrivacidadTexto =>
      'No usage statistics, no ads and no required accounts. Your music, your history and your settings stay on this device.';

  @override
  String bienvenidaPaginaDe(Object? page, Object? total) {
    return 'Page $page of $total';
  }

  @override
  String get verBienvenidaOtraVez => 'Show welcome again';

  @override
  String get verBienvenidaOtraVezTexto => 'The screens from the first launch.';

  @override
  String get traducirLaLetra => 'Translate lyrics';

  @override
  String get traduccionEnElTelefono => 'On-device translation';

  @override
  String get traduccionEnElTelefonoTexto =>
      'Private: done on your device, with no internet once the language is downloaded.';

  @override
  String get traduccionConIa => 'AI translation';

  @override
  String get traduccionConIaTexto =>
      'Uses Google Gemini with your key. The lyric lines leave your device.';

  @override
  String get traduccionConIaPreparar =>
      'Set it up first: turn it on and add your key.';

  @override
  String get beta => 'Beta';

  @override
  String get ajustesDeTraduccion => 'Translation settings';

  @override
  String nPlaylists(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String nMeGusta(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String unoYOtro(String a, String b) {
    return '$a and $b';
  }

  @override
  String get copiaArticuloDiaRelativo => '';

  @override
  String get copiaArticuloFecha => '';

  @override
  String get formatoDeHora => 'Time format';

  @override
  String get formatoDeHoraDescripcion =>
      '12 or 24 hours; by default, the system\'s';

  @override
  String horaDelSistema(String ejemplo) {
    return 'System default ($ejemplo)';
  }

  @override
  String hora12(String ejemplo) {
    return '12-hour ($ejemplo)';
  }

  @override
  String hora24(String ejemplo) {
    return '24-hour ($ejemplo)';
  }

  @override
  String get descargarLoQueMeGusta => 'Download what I like';

  @override
  String get descargarLoQueMeGustaDescripcion =>
      'When you like a YouTube song, it downloads by itself so you can play it offline. Respects \"Wi-Fi only\".';

  @override
  String nEsperandoParaBajarse(int n, String motivo) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs are waiting to download: $motivo',
      one: '1 song is waiting to download: $motivo',
    );
    return '$_temp0';
  }

  @override
  String nBajandoseSolas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs left to download',
      one: '1 song left to download',
    );
    return '$_temp0';
  }

  @override
  String get tambienLasQueYaTeGustan => 'Also the ones you already like?';

  @override
  String tambienLasQueYaTeGustanTexto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'There are $n liked YouTube songs that aren\'t downloaded yet.',
      one: 'There is 1 liked YouTube song that isn\'t downloaded yet.',
    );
    return '$_temp0';
  }

  @override
  String get soloLasNuevas => 'Only new ones';

  @override
  String tambienEsasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Download those $n too',
      one: 'Download that one too',
    );
    return '$_temp0';
  }

  @override
  String get novedadesDeEstaVersion => 'What\'s new in this version';

  @override
  String novedadesDeEstaVersionDescripcion(String version) {
    return 'What changed in Kiji $version';
  }

  @override
  String get estaVersionNoTraeNovedades =>
      'This version has no list of changes.';

  @override
  String get menuLetraLeer => 'Reading';

  @override
  String get menuLetraAjustar => 'Adjust and share';

  @override
  String get menuLetraSincronizar => 'Sync';

  @override
  String get menuLetraBuscarOtra => 'Search again';

  @override
  String get menuLetraImportar => 'Import .lrc';

  @override
  String get menuLetraElegirFuente => 'Choose source';

  @override
  String get tamanoDeLasLetras => 'Lyrics size';

  @override
  String get tamanoDeLasLetrasDescripcion => 'How big song lyrics look';

  @override
  String get tamanoChico => 'Small';

  @override
  String get tamanoNormal => 'Normal';

  @override
  String get tamanoGrande => 'Large';

  @override
  String nSeleccionadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get seleccionarTodas => 'Select all';

  @override
  String get quitarSeleccion => 'Clear selection';

  @override
  String get seleccionAPlaylist => 'To playlist';

  @override
  String get seleccionDescargar => 'Download';

  @override
  String get seleccionAContinuacion => 'Play next';

  @override
  String get seleccionAlFinal => 'Add to queue';

  @override
  String get seleccionMas => 'More';

  @override
  String get seleccionQuitar => 'Remove';

  @override
  String get seleccionBorrarDescargas => 'Delete downloads';

  @override
  String nSuenanDespues(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs play after this one',
      one: '1 song plays after this one',
    );
    return '$_temp0';
  }

  @override
  String nAlFinalDeLaCola(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Added $n songs to the end of the queue',
      one: 'Added 1 song to the end of the queue',
    );
    return '$_temp0';
  }

  @override
  String descargarNCanciones(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Download $n songs?',
      one: 'Download 1 song?',
    );
    return '$_temp0';
  }

  @override
  String get descargarNCancionesTexto =>
      'They download two at a time, in the background. If Wi-Fi (with \"Wi-Fi only\") or space is missing, they wait and continue by themselves.';

  @override
  String nSeSaltean(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n were already downloaded or aren\'t from YouTube: skipped.',
      one: '1 was already downloaded or isn\'t from YouTube: skipped.',
    );
    return '$_temp0';
  }

  @override
  String get nadaParaDescargar =>
      'They\'re already downloaded or not from YouTube.';

  @override
  String nPorBajarse(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs on their way',
      one: '1 song on its way',
    );
    return '$_temp0';
  }

  @override
  String nQuitadasDeLaPlaylist(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Removed $n songs',
      one: 'Removed 1 song',
    );
    return '$_temp0';
  }

  @override
  String borrarNDescargas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Delete $n downloads?',
      one: 'Delete 1 download?',
    );
    return '$_temp0';
  }

  @override
  String get borrarNDescargasTexto =>
      'Only the audio saved inside Kiji is deleted; the songs stay in your playlists and can be downloaded again. Your music files are not touched.';

  @override
  String nDescargasBorradas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deleted $n downloads',
      one: 'Deleted 1 download',
    );
    return '$_temp0';
  }

  @override
  String get tema => 'Theme';

  @override
  String get temaDescripcion => 'Dark, darker (pure black) or light';

  @override
  String get temaOscuro => 'Dark';

  @override
  String get temaMasOscuro => 'Darker (pure black)';

  @override
  String get temaClaro => 'Light';

  @override
  String get colorDeAcento => 'Accent color';

  @override
  String get colorDeAcentoDescripcion =>
      'The gradient of buttons, the wave and selections';

  @override
  String get acentoNocturne => 'Nocturne (violet and cyan)';

  @override
  String get acentoAurora => 'Aurora (green and violet)';

  @override
  String get acentoEmber => 'Ember (orange and pink)';

  @override
  String get acentoMint => 'Mint (green and sky blue)';

  @override
  String get acentoOcean => 'Ocean (blue and cyan)';

  @override
  String get tipografia => 'Font';

  @override
  String get tipografiaDescripcion =>
      'The style\'s own (Space Grotesk in Nocturne, Inter in Graphite, Newsreader and Inter in Paper), one of the fonts included in Kiji, or the system font';

  @override
  String get tipografiaKiji => 'The style\'s own';

  @override
  String get tipografiaSistema => 'System font';

  @override
  String nEmpiezanASonar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nothing was playing: $n songs start playing',
      one: 'Nothing was playing: 1 song starts playing',
    );
    return '$_temp0';
  }

  @override
  String get seccionPc => 'On the computer';

  @override
  String get alCerrarLaVentana => 'When closing the window';

  @override
  String get alCerrarDescripcion =>
      'Keep playing in the system tray or quit Kiji completely';

  @override
  String get alCerrarPreguntar => 'Ask';

  @override
  String get alCerrarBandeja => 'Minimize to tray';

  @override
  String get alCerrarSalir => 'Quit Kiji';

  @override
  String get cerrarDialogoTitulo => 'What should ✕ do?';

  @override
  String get cerrarDialogoTexto =>
      'Kiji can keep playing in the system tray, next to the clock, or quit completely. You can change this in Settings → On the computer.';

  @override
  String get bandejaAbrir => 'Open Kiji';

  @override
  String get bandejaSalir => 'Quit';

  @override
  String get atajosGlobales => 'Global shortcuts';

  @override
  String get atajosGlobalesDescripcion =>
      'Control the music even when Kiji is in the background or in the tray';

  @override
  String get atajoPlayPausa => 'Play or pause';

  @override
  String get atajoSiguiente => 'Next song';

  @override
  String get atajoAnterior => 'Previous song';

  @override
  String get atajoSinAsignar => 'Not set';

  @override
  String get atajoGrabar =>
      'Press the combination, with Ctrl, Alt, Shift or Win';

  @override
  String get atajoNecesitaModificador =>
      'It needs Ctrl, Alt, Shift or Win (or an F key)';

  @override
  String get atajoEnUso => 'That shortcut is already used by another action';

  @override
  String get atajosDeFabrica => 'Restore defaults';

  @override
  String get atajosAviso =>
      'If another program already uses the same combination, it won\'t work in Kiji: pick another one.';

  @override
  String get controlesDeWindows => 'Windows media controls';

  @override
  String get controlesDeWindowsDescripcion =>
      'The song shows up in the volume flyout and the lock screen; media keys always work';

  @override
  String get teclaEspacio => 'Space';

  @override
  String get atajoOcupado =>
      'Another program already uses this shortcut: pick another one';

  @override
  String get modoAltoRendimiento => 'High performance mode';

  @override
  String get modoAltoRendimientoDescripcion =>
      'Animations at the screen\'s highest refresh rate, more particles, real blur and richer colors. Uses more battery.';

  @override
  String get modoAltoRendimientoGamaBaja =>
      'This device is low-end: better to keep it off.';

  @override
  String modoAltoRendimientoPantalla(int hz) {
    return 'Your screen goes up to $hz Hz.';
  }

  @override
  String get modoAltoRendimientoConfirmar => 'Turn it on anyway?';

  @override
  String get modoAltoRendimientoConfirmarTexto =>
      'On this device it may run slower and use more battery. You can turn it off anytime.';

  @override
  String get prenderIgual => 'Turn on anyway';

  @override
  String get bateriaTitulo => 'Uninterrupted music in the background';

  @override
  String get bateriaExplicacion =>
      'With the screen off, Android may hold Kiji back to save battery and the music stops (it happens a lot on Motorola, Xiaomi and Samsung). If you allow it, Android lets Kiji keep playing. You can change it anytime in Settings → Player and audio.';

  @override
  String get bateriaPermitir => 'Allow';

  @override
  String get bateriaActiva =>
      'Done: Android doesn\'t hold Kiji back in the background.';

  @override
  String get bateriaPendiente =>
      'Android may hold Kiji back with the screen off. Tap to let it keep playing.';

  @override
  String get buscarEnLaPlaylist => 'Search this playlist';

  @override
  String get borrarBusqueda => 'Clear search';

  @override
  String get estilo => 'Style';

  @override
  String get estiloDescripcion => 'Same features, a different look';

  @override
  String get estiloPregunta => 'How do you want Kiji to look?';

  @override
  String get estiloPreguntaTexto =>
      'The features are the same; only the look changes. You can change it anytime in Settings → Appearance.';

  @override
  String get estiloNocturne => 'Nocturne';

  @override
  String get estiloNocturneFrase =>
      'Dark, with glass, glow and an aurora in the colors of each song.';

  @override
  String get estiloGrafito => 'Graphite';

  @override
  String get estiloGrafitoFrase =>
      'Museum glass: black and white, greys and transparency.';

  @override
  String get estiloPapel => 'Paper';

  @override
  String get estiloPapelFrase => 'Light and calm, like reading a book.';

  @override
  String get estiloMarea => 'Tide';

  @override
  String get estiloMareaFrase =>
      'Sea at night: deep blue, turquoise and glass.';

  @override
  String get estiloRecorte => 'Cutout';

  @override
  String get estiloRecorteFrase =>
      'Paper collage: cream, black ink and a bright red.';

  @override
  String get estiloConsola => 'Console';

  @override
  String get estiloConsolaFrase =>
      'A terminal: black, phosphor green and machine type.';

  @override
  String get estiloTocadiscos => 'Turntable';

  @override
  String get estiloTocadiscosFrase =>
      'Wood, amber and the cover spinning like vinyl.';

  @override
  String continuarConEstilo(String estilo) {
    return 'Continue with $estilo';
  }

  @override
  String get soloEnNocturne => 'Only in the Nocturne style';

  @override
  String get alineacionDeLaLetra => 'Alignment';

  @override
  String get alinearIzquierda => 'Left';

  @override
  String get alinearCentro => 'Centered';

  @override
  String get sincroniaDeLaLetra => 'Sync';

  @override
  String get ajustesDeLaLetra => 'LYRICS SETTINGS';

  @override
  String get calculadoEnEstaPc => 'calculated on this PC';

  @override
  String vecesEscuchada(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String puestoN(int n) {
    return 'No. $n';
  }

  @override
  String get disenoDeLaLetra => 'Layout';

  @override
  String get disenoAutomatico => 'Automatic';

  @override
  String get disenoUnaColumna => 'One column';

  @override
  String get disenoDosColumnas => 'Two columns';

  @override
  String get modoDelPanel => 'View';

  @override
  String get panelCompleto => 'Full';

  @override
  String get panelSimple => 'Simple';

  @override
  String get panelEscaparate => 'Showcase';

  @override
  String cambiarVistaDeLaLetra(String modo) {
    return 'Change the view: $modo';
  }

  @override
  String get mostrarMarcaKiji => 'Show Kiji mark';

  @override
  String get mostrarMarcaKijiDescripcion =>
      'A small logo in a corner of the showcase';

  @override
  String get descargasYAlmacenamiento => 'Downloads and storage';

  @override
  String get privacidadYDatos => 'Privacy and data';

  @override
  String get seccionAparienciaDescripcion =>
      'Style, theme, colors, font, language and animations';

  @override
  String get seccionReproductorDescripcion =>
      'Equalizer, crossfade, Bluetooth and battery';

  @override
  String get seccionLetrasDescripcion =>
      'Size, sources and translation of the lyrics';

  @override
  String get seccionDescargasDescripcion =>
      'Downloads, cache, space, mobile data and local music';

  @override
  String get seccionPcDescripcion =>
      'Tray, global shortcuts and Windows controls';

  @override
  String get seccionPrivacidadDescripcion =>
      'What Kiji keeps, history, backups, logs and account';

  @override
  String get seccionAcercaDescripcion =>
      'Version, what\'s new, updates and credits';

  @override
  String get seccionDevDescripcion => 'Kiji Dev tools';

  @override
  String get disenoDeLaLetraDescripcion =>
      'One or two columns (automatic: two on the computer and in landscape)';

  @override
  String get modoDelPanelDescripcion =>
      'Full, Simple or Showcase (to record and share)';

  @override
  String get queHayDeNuevo => 'What\'s new';

  @override
  String get queHayDeNuevoSubtitulo => 'What Kiji 0.7 brings, in a few words.';

  @override
  String get queHayDeNuevoDescripcion =>
      'What\'s new in this version, in cards';

  @override
  String get empezar => 'Get started';

  @override
  String get nuevoEstilosTitulo => 'Three styles';

  @override
  String get nuevoEstilosTexto =>
      'Nocturne, Graphite and Paper: the same features with a different look. Change it in Settings → Appearance.';

  @override
  String get nuevoOndaTitulo => 'The live wave';

  @override
  String get nuevoOndaTexto =>
      'With high performance on, the player\'s wave jumps with the song\'s real loudness, without using the microphone.';

  @override
  String get nuevoLetrasTitulo => 'Lyrics your way';

  @override
  String get nuevoLetrasTexto =>
      'Three views (Full, Simple and Showcase) and two columns on the computer and with the phone in landscape.';

  @override
  String get nuevoBluetoothTitulo => 'Music keeps going with Bluetooth';

  @override
  String get nuevoBluetoothTexto =>
      'If your headphones disconnect for a moment, Kiji waits and resumes on its own. It never plays through the speaker unless you ask.';

  @override
  String get nuevoAleatorioTitulo => 'Real shuffle';

  @override
  String get nuevoAleatorioTexto =>
      'The queue shows the actual order the songs will play in.';

  @override
  String get nuevoBuscarPlaylistTitulo => 'Search inside a playlist';

  @override
  String get nuevoBuscarPlaylistTexto =>
      'Every playlist has its own search, to find a song without scrolling the whole list.';

  @override
  String get nuevoMasEscuchadasTitulo => 'Your most played';

  @override
  String get nuevoMasEscuchadasTexto =>
      'A top list on Home with how many times you played each one, worked out on your device.';

  @override
  String get nuevoPcTitulo => 'On the computer';

  @override
  String get nuevoPcTexto =>
      'Kiji can stay in the system tray, has global shortcuts and responds to the media keys.';

  @override
  String get traduccionNoDisponibleAhora =>
      'Couldn\'t translate right now. Try again in a moment.';

  @override
  String get sesionVencidaVuelveAConectar =>
      'YouTube no longer accepts this session. Connect the account again.';

  @override
  String get resultadoPrincipal => 'Top result';

  @override
  String get verTodo => 'See all';

  @override
  String get playlist => 'Playlist';

  @override
  String get youtubeNoDisponibleIncrustado =>
      'YouTube answers «This video is unavailable» to every video with this form, even ordinary ones.';

  @override
  String get eqNormal => 'Normal';

  @override
  String get eqBajos => 'Bass';

  @override
  String get eqVoz => 'Vocal';

  @override
  String get eqAcustico => 'Acoustic';

  @override
  String get eqNoche => 'Night';

  @override
  String get reverbApagado => 'Off';

  @override
  String get reverbSala => 'Room';

  @override
  String get reverbEstadio => 'Stadium';

  @override
  String get sonido => 'Sound';

  @override
  String get sonidoNota => 'Equalizer, bass, speed, pitch and crossfade.';

  @override
  String get efectos => 'Effects';

  @override
  String get efectosApagados => 'Off: music plays as it is.';

  @override
  String efectosEncendidos(String profile) {
    return 'On: $profile';
  }

  @override
  String ecualizadorBandas(int count) {
    return 'Equalizer · $count bands';
  }

  @override
  String get guardarComoPreset => 'Save as preset';

  @override
  String get nombreDelPreset => 'Preset name';

  @override
  String get renombrarPreset => 'Rename';

  @override
  String borrarPresetPregunta(String name) {
    return 'Delete the “$name” preset?';
  }

  @override
  String get borrarPresetNota =>
      'What\'s playing now doesn\'t change: it stays as Custom.';

  @override
  String get presetsPropiosNota =>
      'Long-press (or right-click) one of your presets to rename or delete it.';

  @override
  String get refuerzoDeBajos => 'Bass boost';

  @override
  String get velocidad => 'Speed';

  @override
  String get tono => 'Pitch';

  @override
  String get volverALoNormal => 'Back to normal';

  @override
  String get mantenerEntreCanciones => 'Keep between songs';

  @override
  String get mantenerEntreCancionesNota =>
      'When off, speed and pitch go back to normal with every song.';

  @override
  String get reverb => 'Reverb';

  @override
  String get mezclaEntreCanciones => 'Crossfade';

  @override
  String semitonos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semitones',
      one: '1 semitone',
    );
    return '$_temp0';
  }

  @override
  String get enLaPcLasBandasSon => 'On PC, the equalizer has 10 bands.';

  @override
  String elTelefonoTieneBandas(int count) {
    return 'Your phone has $count bands; presets adapt on their own.';
  }

  @override
  String get pantallaCompleta => 'Full screen';

  @override
  String get salirDePantallaCompleta => 'Exit full screen';

  @override
  String get bajarLaLetraConLasDescargas => 'Download lyrics with songs';

  @override
  String get bajarLaLetraConLasDescargasNota =>
      'Saved with the song so you can see it offline. Searched in the lyrics sources you have turned on; with “Download on Wi-Fi only” or data saver, it waits for Wi-Fi.';

  @override
  String get acentoPropio => 'Your color';

  @override
  String get acentoDelEstilo => 'The style\'s own';

  @override
  String colorNumero(int n) {
    return 'Color $n';
  }

  @override
  String get colorMatiz => 'Hue';

  @override
  String get colorLuz => 'Lightness';

  @override
  String get colorHex => 'Code (hex)';

  @override
  String get asiSeVera => 'How it will look';

  @override
  String get acentoAjustadoNota =>
      'Kiji lightens or darkens it just enough so it\'s always readable.';

  @override
  String get fondoDescripcion =>
      'An image, GIF or video of your own behind Kiji';

  @override
  String get fondoDescripcionPc => 'An image or GIF of your own behind Kiji';

  @override
  String get fondoNinguno => 'The style\'s own';

  @override
  String get fondoImagen => 'Image';

  @override
  String get fondoVideo => 'Video';

  @override
  String get elegirImagen => 'Choose an image or GIF';

  @override
  String get elegirVideo => 'Choose a video';

  @override
  String get quitarFondo => 'Remove background';

  @override
  String get desenfoque => 'Blur';

  @override
  String get opacidad => 'Opacity';

  @override
  String get fondoPrivadoNota =>
      'It\'s copied inside Kiji and never leaves this device. Videos play muted and on a loop, and stay still when Kiji isn\'t visible or with battery saver on.';

  @override
  String get fondoPrivadoNotaPc =>
      'It\'s copied inside Kiji and never leaves this device.';

  @override
  String get fondoNoSePudo => 'That file couldn\'t be used. Try another one.';

  @override
  String get saltar => 'Skip';

  @override
  String get atras => 'Back';

  @override
  String pasoDe(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get personalizaKiji => 'Personalize Kiji';

  @override
  String get personalizaKijiDescripcion =>
      'Style, color, font and background, with a live preview';

  @override
  String get modoCompacto => 'Compact mode';

  @override
  String get modoCompactoNota =>
      'Everything in less space (great for a small window)';

  @override
  String get pantallaCompletaNota =>
      'Big cover, and the bars hide on their own';

  @override
  String get estiloDeEstaCancion => 'This song\'s style';

  @override
  String get estiloDeEstaCancionNota =>
      'Background, color and lyrics view just for this song';

  @override
  String get volverAlEstiloGeneral => 'Back to the general style';

  @override
  String get elGeneral => 'The general one';

  @override
  String get vistaDeLaLetra => 'Lyrics view';

  @override
  String get temas => 'Themes';

  @override
  String get temasDescripcion => 'Share your style as a .kiji file or use one';

  @override
  String get exportarTema => 'Export my style';

  @override
  String get importarTema => 'Import a theme';

  @override
  String get temaGuardado => 'Theme saved';

  @override
  String get temaAplicado => 'Theme applied';

  @override
  String get esoNoEsUnTemaDeKiji => 'That file isn\'t a Kiji theme.';

  @override
  String get temasNota =>
      'A theme keeps the style, color, font, blur, opacity and background image (not videos). It is only data: nothing runs.';

  @override
  String get mostrarNombresDeLosBotones => 'Show button names';

  @override
  String get mostrarNombresDeLosBotonesNota =>
      'Lyrics, Queue, Sound, Timer and Moment, with their name below. Off leaves only the icons (the name shows when you press and hold or hover).';

  @override
  String get verEnLista => 'List view';

  @override
  String get verEnCuadricula => 'Grid view';

  @override
  String get noHayCancionesConEsteFiltro => 'No songs match this filter.';

  @override
  String get duracion => 'Length';

  @override
  String get ordenRecientes => 'Recent';

  @override
  String get enEsteEquipo => 'On this device';

  @override
  String get ordenar => 'Sort';

  @override
  String descargasYCache(String downloads, String cache) {
    return 'DOWNLOADS $downloads · CACHE $cache';
  }

  @override
  String bajandoNDeM(int done, int total) {
    return 'Downloading: $done of $total';
  }

  @override
  String get conElAhorroDeDatosEsperanAlWifi =>
      'With data saver on, they wait for WiFi.';

  @override
  String nNoSePudieron(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count couldn\'t be downloaded',
      one: '1 couldn\'t be downloaded',
    );
    return '$_temp0';
  }

  @override
  String get volverAEscanear => 'Scan again';

  @override
  String nAlbumes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String bibliotecaEscaneada(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Done: $count songs',
      one: 'Done: 1 song',
      zero: 'No music found',
    );
    return '$_temp0';
  }

  @override
  String get elegirPortada => 'Choose cover';

  @override
  String get elegirOtraPortada => 'Choose another cover';

  @override
  String get quitarLaPortadaElegida => 'Remove the chosen cover';

  @override
  String get noSePudoLeerEseEnlace =>
      'That playlist couldn\'t be read. Check that the link is public and that you\'re online.';

  @override
  String get eseEnlaceNoEsDeUnaPlaylist =>
      'That link isn\'t a playlist Kiji can read (YouTube Music, Spotify, Apple Music or SoundCloud).';

  @override
  String get importarDesdeUnEnlace => 'IMPORT FROM A LINK';

  @override
  String importarPuedeFaltar(String source, int count) {
    return 'Some songs may be missing: $source\'s public page only shows the first $count. To bring the whole list, use the file $source exports.';
  }

  @override
  String get importarDesdeUnEnlaceNota =>
      'Paste the public link to a YouTube Music, Spotify, Apple Music or SoundCloud playlist. Kiji only opens that link (no sign-in) and looks for each song on YouTube Music.';

  @override
  String get pegaElEnlaceDeLaPlaylist => 'Paste the playlist link';

  @override
  String get importarEnlace => 'Import link';

  @override
  String sinEncontrarElegirAMano(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not found: choose them yourself',
      one: '1 not found: choose it yourself',
    );
    return '$_temp0';
  }

  @override
  String get elegir => 'Choose';

  @override
  String get eligeLaCancion => 'Choose the song';

  @override
  String get exportarAUnArchivo => 'Export to a file';

  @override
  String get copiaExportada =>
      'Backup saved. Open it from \"Restore from a file\" on another phone or on your PC.';

  @override
  String get sincronizarConYoutube => 'Sync with YouTube Music';

  @override
  String get sincronizarConYoutubeNota =>
      'Shows your YouTube Music likes and playlists in Kiji. What you add to or remove from those playlists is sent to your account only when you tap “Sync”. What it reads stays only on this device; turning it off deletes it.';

  @override
  String get todaviaNoSeLeyoLaCuenta => 'The account hasn\'t been read yet';

  @override
  String deTuCuentaMeGustaYPlaylists(int liked, int playlists) {
    String _temp0 = intl.Intl.pluralLogic(
      liked,
      locale: localeName,
      other: '$liked likes',
      one: '1 like',
    );
    String _temp1 = intl.Intl.pluralLogic(
      playlists,
      locale: localeName,
      other: '$playlists playlists',
      one: '1 playlist',
    );
    return 'From your account: $_temp0 and $_temp1';
  }

  @override
  String get leerAhora => 'Read now';

  @override
  String get deTuCuentaDeYoutube => 'FROM YOUR YOUTUBE ACCOUNT';

  @override
  String get meGustaDeYoutube => 'YouTube likes';

  @override
  String get tirarUnTomate => 'Throw a tomato';

  @override
  String get tirarUnaRosa => 'Throw a rose';

  @override
  String abucheadaNoVuelveARecomendarse(String title) {
    return '“$title” was booed off: it won\'t be recommended again.';
  }

  @override
  String get tuTeatro => 'Your Theater';

  @override
  String get tuTeatroVacio =>
      'No show yet. Throw tomatoes 🍅 or roses 🌹 from the player (or shake your phone for a tomato).';

  @override
  String get compartirEstaTarjeta => 'Share this card';

  @override
  String get topTomateadas => 'Most Tomatoed';

  @override
  String get topAplaudidas => 'Most Applauded';

  @override
  String get nadaPorAhora => 'Nothing yet.';

  @override
  String get datosDelTeatro => 'Theater facts';

  @override
  String get tomatesEnTotal => 'tomatoes in total';

  @override
  String get rosasEnTotal => 'roses in total';

  @override
  String elMasAbucheado(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the most booed artist ($count tomatoes)',
      one: 'the most booed artist (1 tomato)',
    );
    return '$_temp0';
  }

  @override
  String peorDiaDeTomates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the worst tomato day ($count)',
      one: 'the worst tomato day (1)',
    );
    return '$_temp0';
  }

  @override
  String get reaccionesDeTeatro => 'Theater reactions';

  @override
  String get reaccionesDeTeatroNota =>
      '🍅 and 🌹 in the player (and shake your phone for a tomato). With 3 tomatoes a song is skipped and never recommended again; a rose counts as a like. Everything stays on your device.';

  @override
  String get verTuTeatro => 'Your Theater 🎭';

  @override
  String perdonadaVuelveARecomendarse(String title) {
    return '“$title” was forgiven: it can be recommended again.';
  }

  @override
  String get carpetasExcluidas => 'Excluded folders';

  @override
  String get carpetasExcluidasDescripcion =>
      'Voice notes and audio from WhatsApp, Telegram and recorders don\'t show up as music. You can remove or add folders.';

  @override
  String get carpetasExcluidasNota =>
      'A name (for example \"WhatsApp\") leaves out any folder with that name and everything inside it. Files named like WhatsApp voice notes are never music.';

  @override
  String get agregarCarpetaPorNombre => 'Add by name';

  @override
  String get nombreDeLaCarpeta => 'Folder name';

  @override
  String get agregar => 'Add';

  @override
  String get volverALasDeFabrica => 'Restore defaults';

  @override
  String get ningunaCarpetaExcluida =>
      'No excluded folders: all music on the device is read.';

  @override
  String copiaExportadaPesa(String size) {
    return 'This backup is $size because it includes your backgrounds (videos too). Save it?';
  }

  @override
  String get vibracionDelTeatro => 'Vibrate with reactions';

  @override
  String get vibracionDelTeatroNota =>
      'A tap with each tomato and a long one with a standing ovation.';

  @override
  String tomateBuuu(int count) {
    return 'x$count BOOO!';
  }

  @override
  String tomateFuera(int count) {
    return 'x$count OFF STAGE!';
  }

  @override
  String get bravo => 'BRAVO!';

  @override
  String get teatroEnCartelera => 'Now showing';

  @override
  String get teatroEstrella => 'Star of the season';

  @override
  String get teatroMasAbucheadas => 'The season\'s most booed';

  @override
  String get teatroPremios => 'The audience awards';

  @override
  String get teatroPremioOdiadaMes => 'Most hated song of the month';

  @override
  String get teatroPremioOvacion => 'Standing ovation of the season';

  @override
  String get teatroPremioArtista => 'Most booed artist';

  @override
  String get teatroPremioNoche => 'The worst night';

  @override
  String get teatroPremioTelon => 'Booed off stage';

  @override
  String teatroFunciones(int tomatoes, int roses) {
    String _temp0 = intl.Intl.pluralLogic(
      tomatoes,
      locale: localeName,
      other: '$tomatoes tomatoes',
      one: '1 tomato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roses,
      locale: localeName,
      other: '$roses roses',
      one: '1 rose',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get teatroSinFuncion =>
      'No show yet: throw a 🍅 or a 🌹 from the player.';

  @override
  String teatroCanciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get siguienteActo => 'Next act!';

  @override
  String get fuera => 'OFF STAGE!';

  @override
  String get conectaTuYoutubeMusic => 'Connect your YouTube Music (optional)';

  @override
  String get conectaTuYoutubeMusicNota =>
      'Your likes and the playlists in your library, right in Kiji. Only on this device; Kiji works the same without an account.';

  @override
  String get iniciarSesionBoton => 'Sign in';

  @override
  String get cerrarSesionBoton => 'Sign out';

  @override
  String get noMostrarMas => 'Don\'t show again';

  @override
  String get prefieresIniciarSesion => 'Rather sign in to YouTube Music?';

  @override
  String get prefieresIniciarSesionNota =>
      'Brings your likes and playlists without pasting links (optional).';

  @override
  String get seccionCuenta => 'Account';

  @override
  String get seccionCuentaDescripcion =>
      'Optional YouTube Music: sign in and sync';

  @override
  String get cuentaYoutubeMusic => 'YouTube Music account';

  @override
  String get cuentaOpcionalNota =>
      'Optional: your likes and playlists in Kiji. Kiji works the same without an account.';

  @override
  String get sesionSoloEnEsteDispositivo =>
      'Stored encrypted, only on this device.';

  @override
  String get iniciaSesionParaSincronizar => 'Sign in to use it.';

  @override
  String ultimaSincronizacion(String when) {
    return 'Last synced: $when';
  }

  @override
  String get todaviaNoSeSincronizo => 'Not synced yet.';

  @override
  String get sincronizarAhora => 'Sync now';

  @override
  String get activarSincronizacionTitulo => 'Sync with YouTube Music?';

  @override
  String get activarSincronizacionNota =>
      'Kiji can read your likes and the playlists in your library to show them here, at most every 12 hours, stored only on this device. Your account only changes when you tap “Sync”. You can change it anytime in Settings → Account.';

  @override
  String get activarSincronizacion => 'Turn on';

  @override
  String get conSesionActivaSincronizar =>
      'You\'re signed in: turn on «Sync» in Settings → Account.';

  @override
  String get ecualizadorNoDisponibleAhora =>
      'The equalizer isn\'t available right now. Music plays the same, without it; try again in a while.';

  @override
  String get iconoAJuegoConElEstilo => 'Icon to match your style';

  @override
  String get iconoAJuegoConElEstiloNota =>
      'Kiji\'s icon takes the colors of your style and accent.';

  @override
  String get iconoAvisoTitulo => 'Change Kiji\'s icon?';

  @override
  String get iconoAviso =>
      'On some phones the app closes for a moment and the home screen shortcut may need to be added again. The change happens when you leave Kiji, never in the middle of a song.';

  @override
  String get iconoActivar => 'Change the icon';

  @override
  String get fondoVistaPrevia => 'Preview of Kiji with this background';

  @override
  String get fondoVistaPreviaSaludo => 'Good evening';

  @override
  String get fondoVistaPreviaTarjeta => 'Your playlists';

  @override
  String get fondoVistaPreviaTarjetaNota => 'This is how cards look';

  @override
  String get fondoVistaPreviaTexto =>
      'Text is always readable: Kiji adjusts the layer on top to your photo.';

  @override
  String get fondoVistaPreviaCancion => 'A song';

  @override
  String get fondoVistaPreviaArtista => 'An artist';

  @override
  String get geminiEnPausa =>
      'Gemini isn\'t responding right now. You can translate on your device in the meantime.';

  @override
  String actualizarConTamano(String size) {
    return 'Update ($size)';
  }

  @override
  String get descargarDesdeLaPagina => 'Download from the page';

  @override
  String get actualizarComoFunciona =>
      'Kiji downloads the official file only when you tap Update, and checks it\'s the published one (checksum and signature) before installing it.';

  @override
  String bajandoDe(String received, String total) {
    return 'Downloading: $received of $total';
  }

  @override
  String get comprobandoElArchivo =>
      'Checking that the file is the official one…';

  @override
  String get noEstasConWifi => 'You\'re not on Wi-Fi';

  @override
  String bajarConDatosMoviles(String size) {
    return 'You have \"Wi-Fi only\" or data saver on. Download the update ($size) using mobile data?';
  }

  @override
  String get usarDatosMoviles => 'Use mobile data';

  @override
  String get esperarAlWifi => 'Wait for Wi-Fi';

  @override
  String get unPermisoParaInstalar => 'One permission to install';

  @override
  String get permisoInstalarExplicacion =>
      'To install an update, Android asks you to allow Kiji to install apps. Kiji only uses it to install official Kiji versions it has already checked (the same signature and checksum as the published ones), and only when you tap Update. You can turn it off anytime in your phone\'s settings.';

  @override
  String get irALosAjustes => 'Open settings';

  @override
  String get yaLoPermiti => 'I\'ve allowed it';

  @override
  String get seAbrioElInstalador =>
      'Android\'s installer is open. If you closed it by mistake, you can open it again.';

  @override
  String get abrirElInstalador => 'Open the installer';

  @override
  String get listoParaInstalarEnPc =>
      'Ready and checked. Kiji will close to install the new version and open again. Your music, playlists and settings stay as they are.';

  @override
  String get instalarYVolverAAbrir => 'Install and reopen Kiji';

  @override
  String get actualizacionSinArchivo =>
      'This version has no file for this device.';

  @override
  String get actualizacionNoSeBajo =>
      'Couldn\'t download the update. Check your connection or download it from the page.';

  @override
  String get actualizacionSinSuma =>
      'This version doesn\'t publish a checksum to check the file, so it wasn\'t installed.';

  @override
  String get actualizacionSumaDistinta =>
      'The downloaded file doesn\'t match the published one: it was deleted and not installed.';

  @override
  String get actualizacionFirmaDistinta =>
      'The file isn\'t signed like Kiji: it was deleted and not installed.';

  @override
  String get actualizacionNoSeInstalo => 'Couldn\'t open the installer.';

  @override
  String get kijiDevNoSeActualiza =>
      'Kiji Dev doesn\'t update to the public version.';

  @override
  String get tuSesionDeYoutubeVencio =>
      'Your YouTube session expired. Sign in again.';

  @override
  String get volverAIniciarSesion => 'Sign in again';

  @override
  String get agregadasATuBiblioteca => 'Added to your library';

  @override
  String leidoDeTuCuenta(int liked, int recent, int playlists) {
    String _temp0 = intl.Intl.pluralLogic(
      playlists,
      locale: localeName,
      other: '$playlists playlists',
      one: '1 playlist',
    );
    return 'Read: $liked liked, $recent in your library and $_temp0';
  }

  @override
  String get noSePudoLeerTuCuenta =>
      'Couldn\'t read your account: check your connection and try again.';

  @override
  String get yaInicieSesion => 'I\'ve signed in';

  @override
  String get comprobandoTuSesion => 'Checking your session…';

  @override
  String get todaviaNoApareceTuSesion =>
      'Your Google session doesn\'t show up yet. Finish signing in on the page (with your password and the second step, if you have one) and tap \"I\'ve signed in\" again.';

  @override
  String get youtubeNoAceptoLaSesion =>
      'Google signed you in, but YouTube Music didn\'t accept the session. Try again; if it keeps happening, open music.youtube.com in a browser and check that the account can use YouTube Music.';

  @override
  String get sesionIniciadaCorto => 'Signed in';

  @override
  String get cartelKijiTeatro => 'KIJI  ·  THEATER';

  @override
  String get letraMenosMedioSegundo => '−0.5 s';

  @override
  String get letraMasMedioSegundo => '+0.5 s';

  @override
  String get efectosApagadosPresetElegido =>
      'Effects are off: the chosen preset will play when you turn them on.';

  @override
  String get prenderEfectos => 'Turn on';

  @override
  String get guardarBusquedasRecientes => 'Save recent searches';

  @override
  String get guardarBusquedasRecientesNota =>
      'They show up at the top when you search and stay on this device only. Turning it off deletes them.';

  @override
  String get noGuardarBusquedas => 'Don\'t save searches';

  @override
  String get carpetasDeMusica => 'Music folders';

  @override
  String get carpetasDeMusicaDescripcion =>
      'Choose which phone folders show up in the Library';

  @override
  String get carpetasDeMusicaNota =>
      'Hiding a folder doesn\'t delete anything: it just stops showing in the Library, and you can show it again anytime. Folders with mostly untagged audio (recordings, loose files) start hidden.';

  @override
  String get carpetasDeMusicaVacio =>
      'There are no music folders on this phone (or the permission is missing).';

  @override
  String nAudios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios',
      one: '1 audio',
    );
    return '$_temp0';
  }

  @override
  String get paginaOficial => 'Official page';

  @override
  String get paginaOficialDescripcion =>
      'Kiji\'s downloads and news, in your browser';

  @override
  String get verQueHayDeNuevo => 'See what\'s new';

  @override
  String get verTusMomentos => 'See your moments';

  @override
  String get politicaDePrivacidad => 'Privacy policy';

  @override
  String get politicaDePrivacidadDescripcion =>
      'What Kiji stores and which services it connects to. Opens in your browser.';

  @override
  String get buscarEnEstaLista => 'Search this list';

  @override
  String get buscarEnTuBiblioteca => 'Search your library';

  @override
  String get tuMusica => 'YOUR MUSIC';

  @override
  String get queVerEnLaBiblioteca => 'What to show in your Library';

  @override
  String get queVerEnLaBibliotecaNota =>
      'Choose what shows up. Hiding something doesn\'t delete it.';

  @override
  String get musicaDelDispositivo => 'Music on this device';

  @override
  String get musicaDelDispositivoNota =>
      'Songs saved on your phone or PC show up in your Library, next to your downloads.';

  @override
  String get musicaDelDispositivoPregunta => 'Show the music on this device?';

  @override
  String get musicaDelDispositivoPreguntaNota =>
      'Kiji can show the songs you already have saved, next to the ones you download. If you\'d rather see only Kiji\'s, choose “No”: you can change it in Settings.';

  @override
  String get siMostrarla => 'Yes, show it';

  @override
  String get noSoloKiji => 'No, only Kiji\'s';

  @override
  String get nadaEnTuBiblioteca => 'Nothing by that name in your Library.';

  @override
  String get necesitaMusicaDelDispositivo => 'With the music on this device';

  @override
  String get quitarDescarga => 'Remove download';

  @override
  String get listasInteligentes => 'Smart lists';

  @override
  String get calculadasEnTuTelefono => 'Calculated on your device';

  @override
  String get skipSinMusica => 'Non-music parts';

  @override
  String get skipIntro => 'Intro';

  @override
  String get skipOutro => 'Outro';

  @override
  String get skipAvance => 'Preview';

  @override
  String get skipAutopromocion => 'Self-promotion';

  @override
  String get skipPatrocinio => 'Sponsor';

  @override
  String get skipSuscribete => '“Subscribe”';

  @override
  String get saltarSinMusica => 'Skip non-music parts';

  @override
  String get saltarSinMusicaNota =>
      'In music videos, skips intros, outros and dialogue using the public SponsorBlock database. Off by default. To find the parts, SponsorBlock receives a piece of the video\'s code (the first 4 characters of its hash), nothing else.';

  @override
  String get queSaltar => 'What to skip';

  @override
  String saltadoCategoria(String category) {
    return 'Skipped: $category';
  }

  @override
  String get editarEtiquetas => 'Edit tags';

  @override
  String get editarEtiquetasNota =>
      'Changes the title, artist, album and cover in the file. Kiji writes to a copy first and checks it: if anything fails, the file stays as it was.';

  @override
  String get etiquetasGuardadas => 'Tags saved to the file.';

  @override
  String get etiquetasFormatoNoSoportado =>
      'Kiji can\'t write tags in this format yet (it can in MP3, M4A, FLAC and WAV).';

  @override
  String get etiquetasNoPermitido =>
      'The system doesn\'t let Kiji change this file. You can change how it looks just in Kiji.';

  @override
  String get etiquetasNoSePudo =>
      'The tags couldn\'t be saved. The file stayed as it was.';

  @override
  String get portadaElegida => 'Cover chosen';

  @override
  String get scrobblingListenBrainz => 'Scrobbling to ListenBrainz';

  @override
  String get scrobblingListenBrainzNota =>
      'Optional: saves what you listen to in your ListenBrainz account. Off.';

  @override
  String get listenBrainzExplicacion =>
      'Every song you listen to (more than half, or 4 minutes) is sent to your ListenBrainz account: artist, title, album and the time. It goes straight from this device to ListenBrainz. Your token is stored encrypted only here, and you can disconnect anytime.';

  @override
  String get tuTokenDeListenBrainz => 'Your ListenBrainz token';

  @override
  String get dondeEstaMiToken => 'Where\'s my token?';

  @override
  String get tokenNoValido => 'ListenBrainz didn\'t accept that token.';

  @override
  String get conectar => 'Connect';

  @override
  String get desconectar => 'Disconnect';

  @override
  String conectadoComo(String user) {
    return 'Connected as $user';
  }

  @override
  String rachaDias(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row listening',
      one: '1 day in a row listening',
    );
    return '$_temp0';
  }

  @override
  String get iniciarConLaPc => 'Start Kiji when the PC turns on';

  @override
  String get iniciarConLaPcNota =>
      'Kiji starts in the tray, without opening the window or playing. Off by default.';

  @override
  String get iniciarConLaPcNoSePudo =>
      'Windows didn\'t let Kiji change its startup. Try again.';

  @override
  String get seguirDondeLoDeje => 'Continue where I left off';

  @override
  String get seguirDondeLoDejeNota => 'Has the last song ready, paused.';

  @override
  String get tarjetaSonandoAhora => 'Now playing';

  @override
  String get tarjetaVinilo => 'Vinyl';

  @override
  String get tarjetaPoster => 'Poster';

  @override
  String get sonandoAhoraEnKiji => 'Playing on Kiji';

  @override
  String get compartirTarjeta => 'Share card';

  @override
  String get compartirTarjetaNota =>
      'An image with the cover, title and artist';

  @override
  String get fraseDelDia => 'Quote of the day';

  @override
  String get compartirFrase => 'Share the quote';

  @override
  String get vidrioReal => 'Refraction at the glass edge';

  @override
  String get vidrioRealNota =>
      'True refraction and a hint of rainbow at the glass edges. If you turn it off or your device can\'t do it, the usual glass stays.';

  @override
  String get misPlaylists => 'MY PLAYLISTS';

  @override
  String get seccionYoutubeMusic => 'YOUTUBE MUSIC';

  @override
  String get sincronizar => 'Sync';

  @override
  String sincronizadoListo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes sent to YouTube Music',
      one: '1 change sent to YouTube Music',
      zero: 'everything was up to date',
    );
    return 'Done: $_temp0.';
  }

  @override
  String sincronizadoJuntos(String names) {
    return '“$names” changed in Kiji and in YouTube Music: both sets of changes were kept.';
  }

  @override
  String get noSePudoSincronizar => 'Couldn\'t sync. Try again in a while.';

  @override
  String get playlistAjenaNota =>
      'Saved from someone else on YouTube Music: what you change here stays only in Kiji.';

  @override
  String get youtubeMusicNombre => 'YouTube Music';

  @override
  String get rachaTitulo => 'Your streak';

  @override
  String rachaDiasSeguidos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String rachaMejor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Best streak: $_temp0';
  }

  @override
  String get rachaMejorTitulo => 'best streak';

  @override
  String get rachaEmpezar => 'Listen to something today and start your streak';

  @override
  String rachaSemana(int count) {
    return 'This week: $count of 7 days';
  }

  @override
  String get rachaOcultar => 'Hide the streak card';

  @override
  String get rachaOcultada =>
      'Streak card hidden. Show it again in Settings → Appearance.';

  @override
  String get rachaTarjetaAjuste => 'Streak card on Home';

  @override
  String get rachaTarjetaAjusteNota =>
      'Days in a row listening, your best streak and the week. Everything stays on this device.';

  @override
  String get rachaLogros => 'Achievements';

  @override
  String rachaLogroDias(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String rachaLogroGanado(String date) {
    return 'Earned $date';
  }

  @override
  String rachaLogroFalta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to go',
      one: '1 day to go',
    );
    return '$_temp0';
  }

  @override
  String rachaLogroNuevo(int count) {
    return 'New achievement: $count days in a row!';
  }

  @override
  String get rachaCompartir => 'Share your streak';

  @override
  String get rachaDiaEscuchado => 'you listened to music';

  @override
  String get mesAnterior => 'Previous month';

  @override
  String get mesSiguiente => 'Next month';

  @override
  String get ytSincronizada => 'Synced with YouTube Music';

  @override
  String get ytCambiosSinSubir => 'Changes not sent to YouTube Music yet';

  @override
  String get ytSincronizando => 'Syncing…';

  @override
  String get liquidGlassReal => 'Real Liquid Glass';

  @override
  String get liquidGlassRealNota =>
      'Clear glass with refraction and water-like animations on the tab bar, the mini player and the buttons. Made for high-end phones. It may use more battery and feel less smooth on other phones.';

  @override
  String get liquidGlassRealSinShaders =>
      'This phone can\'t: its graphics engine lacks the effects it needs. The usual glass stays.';

  @override
  String get liquidGlassReal32Bits =>
      'This phone can\'t: it\'s 32-bit. The usual glass stays.';

  @override
  String get cambiosSinSubirTitulo =>
      'There are changes not sent to YouTube Music';

  @override
  String cambiosSinSubirTexto(String names) {
    return 'In “$names” you added or removed songs that aren\'t in your account yet. If you delete the copies without syncing, those changes are lost.';
  }

  @override
  String get borrarIgual => 'Delete anyway';

  @override
  String get noSePudoPrepararLaImagen =>
      'The image couldn\'t be prepared. Try again.';

  @override
  String get noSePudoCompartir => 'Couldn\'t share. Try again.';

  @override
  String imagenGuardadaEn(String path) {
    return 'Image saved in $path';
  }

  @override
  String get abrirCarpeta => 'Open folder';

  @override
  String get rachaCompartirLogro => 'Share the achievement';

  @override
  String get rachaLogroTitulo => 'Streak achievement on Kiji';

  @override
  String get frasesDelDia => 'Quote of the day on Home';

  @override
  String get frasesDelDiaNota =>
      'Public-domain quotes from writers, musicians and poets, picked by the time and what you listen to. All on your device.';

  @override
  String get ruletaSinCanciones =>
      'Add some music or go online to spin the wheel.';

  @override
  String get deTuBiblioteca => 'from your library';

  @override
  String get nuevaEnYoutube => 'new on YouTube';

  @override
  String get girarLaRuleta => 'Spin the wheel';

  @override
  String get constelacionDeArtistas => 'Your artists';

  @override
  String get nuevoParaTi => 'New for you';

  @override
  String get mezclar => 'Shuffle';

  @override
  String get ecualizador => 'Equalizer';

  @override
  String get estadisticas => 'Stats';

  @override
  String get descargas => 'Downloads';

  @override
  String get red => 'Network';

  @override
  String get tuSemana => 'Your week';

  @override
  String minutosEscuchados(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String get artistaTop => 'top artist';

  @override
  String diasDeRacha(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'day streak',
      one: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String get soloEnEsteDispositivo =>
      'Calculated only on this device. Kiji doesn\'t send anything anywhere.';

  @override
  String minutosDelDia(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String minutosEnSieteDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutes',
      one: '1 minute',
    );
    return '$_temp0 in the last 7 days';
  }

  @override
  String minutosEnTreintaDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutes',
      one: '1 minute',
    );
    return '$_temp0 in the last 30 days';
  }

  @override
  String get artistasDelMes => 'Artists of the month';

  @override
  String get todaviaNoHayDatos =>
      'No data yet: it shows up as you listen to music.';

  @override
  String nMinutos(Object? p0) {
    return '$p0 min';
  }

  @override
  String get posicionDeLaCancion => 'Song position';

  @override
  String get meGustaBoton => 'Like';

  @override
  String get reproductorInmersivo => 'Immersive player';

  @override
  String get reproductorInmersivoNota =>
      'The cover with a progress arc, big lyrics and the buttons on the side.';

  @override
  String get noSePudoMedirElEspacio => 'Couldn\'t measure the space.';

  @override
  String kijiOcupa(Object? p0) {
    return 'Kiji uses $p0';
  }

  @override
  String get descargasNotaAlmacenamiento =>
      'Your music for listening offline. It\'s only deleted from Downloads, and it always asks first.';

  @override
  String get cacheDeAudio => 'Audio cache';

  @override
  String get cacheDeAudioNota =>
      'What played from YouTube recently, so it isn\'t downloaded again. It rebuilds itself.';

  @override
  String get portadasGuardadas => 'Saved covers';

  @override
  String get portadasGuardadasNota =>
      'Covers of what you imported and of your music. They aren\'t cleared: your local music would lose its covers.';

  @override
  String get archivosTemporales => 'Temporary files';

  @override
  String get archivosTemporalesNota =>
      'Leftovers from unfinished downloads and in-between files.';

  @override
  String get limpiar => 'Clear';

  @override
  String get limpiarEstoPregunta => 'Clear this?';

  @override
  String get limpiarEstoNota =>
      'Your music and downloads aren\'t deleted. What gets cleared is created again when needed.';

  @override
  String seLibero(Object? p0) {
    return '$p0 freed.';
  }

  @override
  String get almacenamientoNota =>
      'How much space Kiji uses and what can be cleared.';

  @override
  String get sonando => 'Now playing';

  @override
  String get densidad => 'Density';

  @override
  String get densidadComoda => 'Comfortable';

  @override
  String get densidadCompacta => 'Compact';

  @override
  String get densidadNota => 'How much room there is between rows and buttons.';

  @override
  String get mostrarLaLetraAqui => 'Show the lyrics here';

  @override
  String get mostrarLaLetraAquiNota => 'Kiji only looks for it when you ask.';

  @override
  String get sinLetraParaEsta => 'There are no synced lyrics for this song.';

  @override
  String get volumenParejo => 'Even volume';

  @override
  String get volumenParejoNota =>
      'Turns down louder songs so they all sound alike, YouTube ones too (using the loudness value YouTube already sends).';

  @override
  String get sinSilenciosEntreCanciones => 'No gaps between songs';

  @override
  String get sinSilenciosEntreCancionesNota =>
      'The next song starts with no gap, like a live album. Only when mixing between songs is off.';

  @override
  String get tipoDeReproductor => 'Player style';

  @override
  String get tipoDeReproductorNota =>
      'Classic, compact or immersive. You can go back to classic anytime.';

  @override
  String get reproductorClasico => 'Classic';

  @override
  String get reproductorCompacto => 'Compact';

  @override
  String get reproductorInmersivoCorto => 'Immersive';

  @override
  String get fichaDeLaPista => 'Track details';

  @override
  String get fichaCalidad => 'Quality';

  @override
  String get fichaFuente => 'Source';

  @override
  String get fichaFuenteLocal => 'File on this device';

  @override
  String get fichaFuenteDescarga => 'YouTube Music (downloaded)';

  @override
  String get fichaFuenteYoutube => 'YouTube Music';

  @override
  String get fichaBitrate => 'Bitrate';

  @override
  String get fichaFrecuencia => 'Sample rate';

  @override
  String get fichaBits => 'Bit depth';

  @override
  String get fichaCanales => 'Channels';

  @override
  String get fichaTamano => 'Size';

  @override
  String get fichaUbicacion => 'Location';

  @override
  String get fichaSinDatos => 'Not known yet: play it once and it shows up.';

  @override
  String get fichaCalculadoAqui => 'Everything is worked out on this device.';

  @override
  String get rayosX => 'X-ray';

  @override
  String get rayosXNota =>
      'Shows how high the treble goes. A FLAC made from an MP3 cuts off earlier.';

  @override
  String get verRayosX => 'Run X-ray';

  @override
  String get rayosXAnalizando => 'Analyzing 30 seconds of the song…';

  @override
  String get rayosXSinArchivo =>
      'X-ray needs the file: download it or play it through once.';

  @override
  String get rayosXNoSePudo => 'Couldn\'t read the audio of this file.';

  @override
  String rayosXLlegaHasta(Object? p0) {
    return 'Goes up to $p0';
  }

  @override
  String get rayosXGenuino =>
      'Probably truly lossless: the treble goes all the way up.';

  @override
  String rayosXFalso(Object? p0) {
    return 'Probably made from an MP3 or AAC: the treble cuts off at $p0.';
  }

  @override
  String rayosXConPerdida(Object? p0) {
    return 'Lossy file: cutting off at $p0 is normal.';
  }

  @override
  String rayosXDudoso(Object? p0) {
    return 'Can\'t tell for sure: it cuts off at $p0, it may be the recording.';
  }

  @override
  String get canalMono => 'Mono';

  @override
  String get canalEstereo => 'Stereo';

  @override
  String nCanales(Object? p0) {
    return '$p0 channels';
  }

  @override
  String get rayosXEstimacion =>
      'This is an estimate: a heavily clipped recording or a filtered master can fool it.';

  @override
  String get iniciarSesionNoEnLinux =>
      'Signing in isn\'t available in the Linux beta yet. Music, lyrics and downloads work without an account.';

  @override
  String get traduccionNoEnLinux =>
      'On-device translation isn\'t available in the Linux beta yet.';

  @override
  String get bitPerfectTitulo => 'USB DAC (experimental)';

  @override
  String get bitPerfectInterruptor => 'Bit-perfect output';

  @override
  String get bitPerfectNota =>
      'Music goes to the DAC without Android mixing or converting it. While active, the equalizer, 8D, Even volume, crossfade and speed do nothing. Careful: start with the DAC volume low; the phone volume may have no effect. 24-bit songs come out at 16.';

  @override
  String get bitPerfectSinDac => 'No compatible USB DAC connected.';

  @override
  String bitPerfectActiva(String khz, String dac) {
    return 'Active: $khz on $dac.';
  }

  @override
  String bitPerfectNoAcepta(String khz) {
    return 'The DAC doesn\'t take $khz unchanged: this song plays as usual.';
  }

  @override
  String get sonido8d => '8D sound';

  @override
  String get sonido8dNota =>
      'The music slowly circles around your head. Best with headphones.';

  @override
  String get tuResumen => 'Your recap';

  @override
  String get resumenHistorial => 'Past recaps';

  @override
  String get resumenSemana => 'This week';

  @override
  String get resumenMes => 'This month';

  @override
  String get resumenAno => 'This year';

  @override
  String minutosCorto(Object? p0) {
    return '$p0 min';
  }

  @override
  String get compartirPoster => 'Share poster';

  @override
  String resumenTexto(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 minutes',
      one: '1 minute',
    );
    return 'My Kiji recap ($p0): $_temp0 of music';
  }

  @override
  String get resumenVacio =>
      'No music in this period yet. Listen to something and come back.';

  @override
  String get resumenEscuchaste => 'You listened to';

  @override
  String resumenMinutos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String resumenDiasYArtistas(int p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 different artists',
      one: '1 artist',
    );
    return 'Across $_temp0 with music, with $_temp1.';
  }

  @override
  String get resumenTuArtista => 'Your artist';

  @override
  String get resumenTusCanciones => 'Your songs';

  @override
  String resumenTopDe(Object? p0) {
    return 'Your top: $p0';
  }

  @override
  String get resumenEscucharTop => 'Play your top';

  @override
  String get resumenTuMomento => 'Your moment';

  @override
  String get resumenMadrugada => 'Late at night';

  @override
  String get resumenManana => 'In the morning';

  @override
  String get resumenTarde => 'In the afternoon';

  @override
  String get resumenNoche => 'At night';

  @override
  String resumenHoraPico(Object? p0) {
    return 'Your peak hour: $p0';
  }

  @override
  String resumenMejorDia(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 minutes',
      one: '1 minute',
    );
    return 'Your best day: $p0, $_temp0';
  }

  @override
  String resumenPosterTitulo(Object? p0) {
    return 'My recap · $p0';
  }

  @override
  String get nadaSonando => 'Nothing playing';

  @override
  String get ampliar => 'Expand';

  @override
  String get modoMini => 'Mini mode';

  @override
  String get islaDeMusica => 'Music island';

  @override
  String get islaDeMusicaNota =>
      'When the song changes, a pill at the top shows what is playing. Tap it for the controls.';

  @override
  String islaSonando(Object? p0, Object? p1) {
    return 'Playing: $p0, by $p1';
  }

  @override
  String get salir => 'Exit';

  @override
  String get modoAuto => 'Car mode';

  @override
  String get modoAutoNota =>
      'Giant buttons and a big title, usable at a glance.';

  @override
  String get djKiji => 'DJ Kiji';

  @override
  String get djTusFavoritas => 'your favorites lately';

  @override
  String get djParaRedescubrir => 'something to rediscover';

  @override
  String djMasDe(Object? p0) {
    return 'more from $p0';
  }

  @override
  String get djAlgoDistinto => 'something different from your library';

  @override
  String get djSinMusica =>
      'DJ Kiji needs some music: listen to a few songs or add your library.';

  @override
  String logroHoras(Object? p0) {
    return '$p0 h of music';
  }

  @override
  String logroArtistas(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 artists',
      one: '1 artist',
    );
    return '$_temp0';
  }

  @override
  String logroDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 days',
      one: '1 day',
    );
    return '$_temp0 with music';
  }

  @override
  String get logroGanado => 'Earned';

  @override
  String logroAvance(Object? p0, Object? p1) {
    return '$p0 of $p1';
  }

  @override
  String logroCompartirTexto(Object? p0) {
    return 'Kiji achievement: $p0';
  }

  @override
  String get logroNuevo => 'Kiji achievement';

  @override
  String logroHorasDeMusica(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours of music',
      one: 'hour of music',
    );
    return '$_temp0';
  }

  @override
  String get logroArtistasDistintos => 'different artists';

  @override
  String get logroDiasConMusica => 'days with music';

  @override
  String get logrosDeEscucha => 'Listening achievements';

  @override
  String get agregadosHacePoco => 'Recently added';

  @override
  String get agregarServidor => 'Add server';

  @override
  String get buscarDiscosLibres => 'Search free albums';

  @override
  String get buscarEnElServidor => 'Search the server';

  @override
  String get carpetaNoEncontrada => 'That folder wasn\'t found on the server.';

  @override
  String get carpetaSinMusica => 'No music here.';

  @override
  String get carpetaSmb => 'Shared folder (SMB)';

  @override
  String get contrasena => 'Password';

  @override
  String get contrasenaCifradaNota => 'Stored encrypted, only on this device.';

  @override
  String get contrasenaSinCifrar =>
      'Server saved. The password couldn\'t be stored encrypted: it lasts until you close Kiji.';

  @override
  String get contrasenaVaciaSeConserva =>
      'Leave it empty to keep the saved one.';

  @override
  String get descargarFlac => 'Download FLAC';

  @override
  String get descargarLasQueFaltan => 'Download the rest';

  @override
  String get direccion => 'Address';

  @override
  String get direccionNoValida => 'That address isn\'t valid.';

  @override
  String get discoSinFlacLibre =>
      'This album no longer has FLAC files under a free license.';

  @override
  String get dominioPublico => 'Public domain';

  @override
  String get editarServidor => 'Edit server';

  @override
  String get laDescargaSeCorto =>
      'The download stopped. What was already downloaded is kept.';

  @override
  String get losMasEscuchados => 'MOST PLAYED';

  @override
  String get musicaLibreFlac => 'Free music in FLAC';

  @override
  String get musicaLibreNota =>
      'Albums from the Internet Archive under a Creative Commons or public domain license, in FLAC. Kiji only contacts the Internet Archive when you open this section, with no account and nothing about you. Each album shows its license: please respect it.';

  @override
  String get musicaLibreSubtitulo => 'Internet Archive · free licenses';

  @override
  String get noEsUnServidorSubsonic =>
      'The server answered, but not like Subsonic or Navidrome.';

  @override
  String get nombreOpcional => 'Name (optional)';

  @override
  String get noSePudoConectarAlServidor =>
      'Couldn\'t reach the server. Check the address and the network.';

  @override
  String get noSePudoConsultarElArchivo =>
      'Couldn\'t reach the Internet Archive. Check your connection.';

  @override
  String get probarYGuardar => 'Test and save';

  @override
  String get resultados => 'RESULTS';

  @override
  String get servidoresNota =>
      'Your own music on your own server: Navidrome or another Subsonic-compatible server, a WebDAV folder (Nextcloud, a NAS) or an SMB shared folder. Kiji only connects to the ones you add here.';

  @override
  String get servidoresSubtitulo => 'Navidrome, Subsonic, WebDAV, SMB';

  @override
  String get servidoresYCarpetasEnRed => 'Servers and network folders';

  @override
  String get servidorGuardado => 'Server saved.';

  @override
  String get servidorSubsonic => 'Subsonic / Navidrome';

  @override
  String get sinDiscosLibres => 'No free albums for that search.';

  @override
  String get sinServidores => 'You haven\'t added any yet.';

  @override
  String get tipo => 'Type';

  @override
  String get usuario => 'Username';

  @override
  String get usuarioOContrasenaIncorrectos => 'Wrong username or password.';

  @override
  String get verEnInternetArchive => 'View on the Internet Archive';

  @override
  String get verLicencia => 'View license';

  @override
  String discoDescargado(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs downloaded',
      one: '1 song downloaded',
    );
    return '$_temp0';
  }

  @override
  String licenciaDelDisco(String license) {
    return 'License: $license';
  }

  @override
  String get autorizarEnLastFm => 'Authorize on Last.fm';

  @override
  String get cambiarMiClaveDeApi => 'Change my API key';

  @override
  String get claveDeApi => 'API key';

  @override
  String get crearUnaClave => 'Create a key';

  @override
  String get lastFmAunSinAutorizar =>
      'Last.fm hasn\'t received your authorization yet. Authorize on the page and tap again.';

  @override
  String get lastFmClavePropiaNota =>
      'Your key is stored encrypted, only on this device, and is only used to talk to Last.fm.';

  @override
  String get lastFmExplicacion =>
      'Off by default. If you connect it, every song you listen to halfway (or for 4 minutes) is sent to your Last.fm account: artist, title, album, duration and time. Nothing else. It goes straight from your device to Last.fm, an external service with its own privacy policy; Kiji keeps nothing outside your device. You can disconnect it anytime.';

  @override
  String get lastFmNoRespondio =>
      'Last.fm didn\'t respond. Check your connection and try again.';

  @override
  String get lastFmSinClave =>
      'Last.fm connects with your own API key (Kiji doesn\'t include one). It\'s free: 1) tap “Create a key” and sign in to Last.fm; 2) fill in the form (application name: Kiji; the rest can stay empty); 3) paste the “API key” and “Shared secret” here; 4) tap “Authorize on Last.fm”.';

  @override
  String get lastFmVuelveCuandoAutorices =>
      'Last.fm opened in your browser. Authorize Kiji there, then come back and tap the button.';

  @override
  String get scrobblingLastFm => 'Scrobbling to Last.fm';

  @override
  String get scrobblingLastFmNota =>
      'Off. Optional: what you listen to, on your Last.fm account';

  @override
  String get secretoCompartido => 'Shared secret';

  @override
  String get usarMiPropiaClaveDeApi => 'API key';

  @override
  String get yaAutoriceEnLastFm => 'I\'ve authorized Kiji';

  @override
  String get temaEnVivo => 'Live theme';

  @override
  String get temaEnVivoNota =>
      'The background pulses with the music that\'s playing. With songs on the device it follows their real volume; with online songs it breathes at a calm pace. Uses a bit more battery.';

  @override
  String get temaEnVivoSoloAurora =>
      'Only in styles with an aurora: Nocturne, Tide and Turntable.';

  @override
  String get aplicar => 'Apply';

  @override
  String get tiendaDeEstilos => 'Style store';

  @override
  String get tiendaNota =>
      'Community themes, free. They only bring colors, one of the included fonts and, optionally, a background: never code. Kiji checks each one (including that text is readable) before applying it, and you can always undo it.';

  @override
  String get tiendaCatalogo => 'Catalog';

  @override
  String get tiendaDesdeArchivo => 'Install from a file (.kijitheme)';

  @override
  String get tiendaNoDisponible =>
      'The catalog isn\'t available right now (offline or no themes yet). You can install one from a file.';

  @override
  String get tiendaVacia => 'There are no themes in the catalog yet.';

  @override
  String get tiendaNoSePudoInstalar =>
      'That theme couldn\'t be installed. Try again later.';

  @override
  String get tiendaConFondo => 'With a background image';

  @override
  String get tiendaEnUso => 'In use';

  @override
  String get tiendaCompartir =>
      'Made one? Export your style as .kijitheme and propose it in the themes folder of Kiji\'s repository: it\'s reviewed before it enters the catalog.';

  @override
  String get temaNoSeLee =>
      'That theme wasn\'t applied: with its colors the text wouldn\'t be readable.';

  @override
  String tiendaTemaActivo(String name) {
    return 'Community theme: $name';
  }

  @override
  String tiendaPor(String author) {
    return 'by $author';
  }

  @override
  String get iconoDeLaApp => 'App icon';

  @override
  String get iconoDeLaAppDescripcion =>
      'The usual one, matching the style or one from the packs';

  @override
  String get iconoDeLaAppNota =>
      'Changes the window and taskbar icon right away.';

  @override
  String get iconoDeLaAppNotaAndroid =>
      'The icon changes when you leave Kiji and no music is playing (on some phones the launcher takes a moment).';

  @override
  String get iconoDeSiempre => 'The usual one';

  @override
  String get paqueteIconosKiji => 'Kiji';

  @override
  String get paqueteIconosEstilos => 'Styles';

  @override
  String get paqueteIconosNeon => 'Neon';

  @override
  String get paqueteIconosMinimal => 'Minimal';

  @override
  String get paqueteIconosPastel => 'Pastel';

  @override
  String get telefonoSincronizado => 'Phone synced';

  @override
  String get sincTituloPc => 'Sync with your phone';

  @override
  String get sincTituloTelefono => 'Sync with your PC';

  @override
  String get sincResumen =>
      'Playlists, likes, streaks and stats over your Wi‑Fi, no cloud';

  @override
  String get sincNota =>
      'Kiji on your phone and Kiji on your PC talk directly over your home network, over an encrypted connection. No servers, no accounts: nothing leaves your network.';

  @override
  String get sincPrenderPc => 'Let your phone connect';

  @override
  String get sincPrenderPcNota =>
      'Only while Kiji is open. If Windows asks, allow private networks.';

  @override
  String get sincAutomatica => 'Sync when Kiji opens';

  @override
  String get sincAutomaticaNota => 'If your PC is on and on the same network.';

  @override
  String get sincEmparejar => 'Pair';

  @override
  String get sincEmparejarTitulo => 'Pair with this PC?';

  @override
  String sincEmparejarCon(String name) {
    return 'Kiji will sync your playlists, likes, streaks and stats with “$name”. Accept only if you just scanned the code on your own PC.';
  }

  @override
  String get sincEmparejado => 'Done: your phone and PC are paired.';

  @override
  String get sincNoSePudoEmparejar =>
      'Couldn’t connect to the PC. Check that both are on the same network and Kiji is open on the PC.';

  @override
  String get sincCodeInvalido => 'That isn’t a Kiji code. Check it on the PC.';

  @override
  String get sincNoSePudo =>
      'Couldn’t sync. Check that the PC is on, with Kiji open, on the same network.';

  @override
  String sincListo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced: $count updates',
      one: 'Synced: 1 update',
      zero: 'Everything was up to date',
    );
    return '$_temp0';
  }

  @override
  String get sincDesemparejar => 'Unpair';

  @override
  String get sincDesemparejarNota =>
      'They stop syncing and the key is deleted. Anything already synced stays on both. Pairing again needs a new code.';

  @override
  String sincEmparejadoCon(String name) {
    return 'Paired with $name';
  }

  @override
  String get sincTodaviaNo => 'Not synced yet';

  @override
  String sincUltima(String ago, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates',
      one: '1 update',
      zero: 'no updates',
    );
    return '$ago · $_temp0';
  }

  @override
  String get sincAhora => 'Sync now';

  @override
  String get sincVerCodigo => 'Show the code';

  @override
  String get sincOcultarCodigo => 'Hide the code';

  @override
  String get sincSinRed =>
      'This PC isn’t connected to a network. Connect it by Wi‑Fi or cable and open this screen again.';

  @override
  String get sincComoEmparejarTelefono =>
      'On your PC, open Kiji → Settings → Sync with your phone. Scan the QR code with your phone’s camera, or type the code shown below it here.';

  @override
  String get sincCodigo => 'PC code';

  @override
  String get sincComoEmparejarPc =>
      'Scan this code with your phone’s camera, on the same network. Don’t share it: anyone on your network could pair with it.';

  @override
  String get sincOCodigo =>
      'Or type it in Kiji on your phone (Settings → Sync with your PC):';

  @override
  String get sincQueSeSincroniza => 'What gets synced';

  @override
  String get sincSiempre =>
      'Always: playlists, likes, streaks and stats. Settings only if you choose them, on both devices.';

  @override
  String get sincGrupoApariencia => 'Appearance';

  @override
  String get sincGrupoAparienciaNota => 'Style, theme, colors and font';

  @override
  String get sincGrupoReproduccion => 'Playback';

  @override
  String get sincGrupoReproduccionNota => 'Crossfade, gapless and even volume';

  @override
  String get sincNuncaBorra =>
      'Syncing adds, it never deletes. If you changed the same playlist on both devices, the most recent version stays. Songs stored as files play if the other device has them too.';

  @override
  String get bienvenidaPrueba => 'To get started';

  @override
  String get bienvenidaPruebaNota => 'Three things worth trying first.';

  @override
  String get bienvenidaPrueba1Titulo => 'Spin the wheel';

  @override
  String get bienvenidaPrueba1Texto =>
      'Not sure what to play? “Shuffle”, on Home, picks for you. And DJ Kiji builds a mix from what you listen to.';

  @override
  String get bienvenidaPrueba2Titulo => 'Your recap, any time';

  @override
  String get bienvenidaPrueba2Texto =>
      'Your artists, songs and hours for the week, month or year. Worked out here, and it never leaves your device.';

  @override
  String get bienvenidaPrueba3Titulo => 'Make it yours';

  @override
  String get bienvenidaPrueba3Texto =>
      'Seven styles, plus community themes. You’ll pick yours in the next step.';

  @override
  String get novedades10Subtitulo =>
      'Kiji 1.0 is here. These are the highlights:';

  @override
  String get novedades10RuletaTitulo => 'Spin the wheel';

  @override
  String get novedades10RuletaTexto =>
      'The new Home starts with “Shuffle”: spin it and Kiji picks for you. Below, your artists and your week.';

  @override
  String get novedades10InmersivoTitulo => 'Immersive player';

  @override
  String get novedades10InmersivoTexto =>
      'The screen takes on the cover’s colors. Turn it on in Settings → Player; until then, yours stays.';

  @override
  String get novedades10ResumenTitulo => 'Your recap and DJ Kiji';

  @override
  String get novedades10ResumenTexto =>
      'Your artists, songs and hours by week, month or year, and a mix built from what you listen to. All worked out here.';

  @override
  String get novedades10SincTitulo => 'Phone and PC, in sync';

  @override
  String get novedades10SincTexto =>
      'Playlists, likes and streaks over your Wi‑Fi, encrypted, no cloud. Pair them with a code, in Settings.';

  @override
  String get novedades10EstilosTitulo => 'Seven styles';

  @override
  String get novedades10EstilosTexto =>
      'Meet Tide, Cutout, Console and Turntable, plus community themes to install.';

  @override
  String get novedades10SonidoTitulo => 'Better sound';

  @override
  String get novedades10SonidoTexto =>
      'No gaps between songs, even volume, and X-ray to see a file’s real quality.';

  @override
  String get novedades10FuentesTitulo => 'More places to listen from';

  @override
  String get novedades10FuentesTexto =>
      'Free music in FLAC from the Internet Archive, and your own Navidrome or WebDAV server. In Library → More.';

  @override
  String get novedades10AndroidTitulo => 'Island, car mode and widgets';

  @override
  String get novedades10AndroidTexto =>
      'A notice with controls when the song changes, giant buttons for the car, and new widgets and icons.';

  @override
  String get novedades10PcTitulo => 'On your PC';

  @override
  String get novedades10PcTexto =>
      'An always-on-top mini mode, the music island, a panel with lyrics and queue, and lists in columns.';

  @override
  String get formatoHistoria => 'Story';

  @override
  String get formatoPublicacion => 'Post';

  @override
  String get formatoCuadrado => 'Square';

  @override
  String get recientesTitulo => 'Recent';

  @override
  String nBusquedas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count searches',
      one: '1 search',
      zero: 'No searches',
    );
    return '$_temp0';
  }

  @override
  String get ocultar => 'Hide';

  @override
  String get mostrar => 'Show';

  @override
  String get busquedasSinGuardar => 'Kiji isn\'t saving your searches.';

  @override
  String get volverAGuardarlas => 'Turn on';

  @override
  String quitarBusqueda(String query) {
    return 'Remove “$query”';
  }

  @override
  String get etiquetaPlaylist => 'PLAYLIST';

  @override
  String get etiquetaListaInteligente => 'SMART LIST';

  @override
  String minutosEnTotal(int minutes) {
    return '$minutes min';
  }

  @override
  String horasYMinutosEnTotal(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get filtroRecientes => 'Recent';

  @override
  String get filtrarCanciones => 'Filter';

  @override
  String get ordenDeLaPlaylist => 'Playlist order';

  @override
  String get ordenMasRecientes => 'Newest first';

  @override
  String get nadaRecienteEnLaPlaylist =>
      'You haven\'t listened to anything from this list yet.';

  @override
  String get personalizarCabecera => 'Customize header';

  @override
  String get personalizarCabeceraNota =>
      'Image, size and blur. Only on this device.';

  @override
  String get cabeceraImagen => 'Image';

  @override
  String get cabeceraPortada => 'Cover';

  @override
  String get cabeceraFoto => 'A photo';

  @override
  String get cabeceraNinguna => 'None';

  @override
  String get elegirOtraFoto => 'Choose another photo';

  @override
  String get cabeceraTamano => 'Size';

  @override
  String get cabeceraGrande => 'Large';

  @override
  String get cabeceraCompacta => 'Compact';

  @override
  String get cabeceraDifuminar => 'Blur the image';

  @override
  String get cabeceraIntensidad => 'Strength';

  @override
  String get reordenarCanciones => 'Reorder songs';

  @override
  String get reordenarNota => 'Drag each song to its place.';

  @override
  String descargadasDeTotal(int done, int total) {
    return '$done of $total downloaded';
  }

  @override
  String get agregarAMeGusta => 'Add to liked';

  @override
  String opcionesDe(String title) {
    return 'Options for “$title”';
  }

  @override
  String get sonandoAhora2 => 'Now playing';

  @override
  String get quitarFiltro => 'Clear filter';

  @override
  String get playlistVacia =>
      'This playlist is empty. Add songs from the “…” menu of any song.';

  @override
  String get sorprendemePregunta => 'Not sure what to play?';

  @override
  String get sorprendeme => 'Surprise me';

  @override
  String get sorprendemeDetalle => 'Discover something new for your moment';

  @override
  String get sorprendemeBoton => 'Hit play!';

  @override
  String get sorprendemeGenero => 'Genre';

  @override
  String get sorprendemeDecada => 'Decade';

  @override
  String get sorprendemeAnimo => 'Mood';

  @override
  String get sorprendemePais => 'Country or language';

  @override
  String get sorprendemeNunca => 'Never played';

  @override
  String get alAzar => 'Pick for me';

  @override
  String get sorprendemeSinRed =>
      'You’re offline: here’s a surprise from your music';

  @override
  String get sorprendemeSinMusica =>
      'There’s no music to surprise you with yet. Go online or add some songs.';

  @override
  String get sorprendemeTodoEscuchado =>
      'You’ve played all your music: here’s something new';

  @override
  String sorprendemeDesde(String p0) {
    return 'Surprise me · $p0';
  }

  @override
  String anosDecada(String p0) {
    return '${p0}s';
  }

  @override
  String buscaExitosDecada(String p0) {
    return '${p0}s greatest hits';
  }

  @override
  String buscaMusicaDe(String p0) {
    return 'best $p0 music';
  }

  @override
  String get accesosPorAnimo => 'Quick picks by mood';

  @override
  String get animoFeliz => 'Happy';

  @override
  String get animoTranquilo => 'Calm';

  @override
  String get animoConEnergia => 'Energetic';

  @override
  String get animoMelancolico => 'Melancholic';

  @override
  String get animoConcentrado => 'Focused';

  @override
  String get animoRomantico => 'Romantic';

  @override
  String get exploraPorGenero => 'Browse by genre';

  @override
  String get animosYGeneros => 'Moods and genres';

  @override
  String get sugerenciasMientrasEscribes => 'Suggestions as you type';

  @override
  String get tendencia => 'Trending';

  @override
  String completarCon(String p0) {
    return 'Fill in “$p0”';
  }

  @override
  String get busqueda => 'Search';

  @override
  String get cancion1 => 'Song';

  @override
  String tipoConDetalle(String p0, String p1) {
    return '$p0 · $p1';
  }

  @override
  String get enTuPc => 'On your computer';

  @override
  String get enMiTelefono => 'On my phone';

  @override
  String get enMiPc => 'On my computer';

  @override
  String get queBuscar => 'What to search';

  @override
  String get borrarTexto => 'Clear text';

  @override
  String get paisLatino => 'Latin';

  @override
  String get paisEspana => 'Spanish';

  @override
  String get paisMexico => 'Mexican';

  @override
  String get paisColombia => 'Colombian';

  @override
  String get paisArgentina => 'Argentine';

  @override
  String get paisBrasil => 'Brazilian';

  @override
  String get paisEstadosUnidos => 'American';

  @override
  String get paisReinoUnido => 'British';

  @override
  String get paisFrancia => 'French';

  @override
  String get paisItalia => 'Italian';

  @override
  String get paisAlemania => 'German';

  @override
  String get paisJapon => 'Japanese';

  @override
  String get paisCorea => 'Korean';

  @override
  String get paisIndia => 'Indian';

  @override
  String get paisArabe => 'Arabic';

  @override
  String get paisAfrica => 'African';

  @override
  String get sugerenciaTelefono => 'On your phone';

  @override
  String get tusPlaylistsTitulo => 'Your playlists';

  @override
  String get todasLasPlaylists => 'All playlists';

  @override
  String get playlistsRecientes => 'Recent playlists';

  @override
  String get playlistsDeYoutubeMusic => 'YouTube Music playlists';

  @override
  String get filtroMias => 'Mine';

  @override
  String get filtroYt => 'YT';

  @override
  String get filtroFijadas => 'Pinned';

  @override
  String get filtrarPlaylists => 'Filter playlists';

  @override
  String get comoSeVeLaBiblioteca => 'How the Library looks';

  @override
  String get vistaCarrusel => 'Carousel and list';

  @override
  String get vistaEstanteria => 'Shelves';

  @override
  String get probarEstanteria => 'Try the Shelves?';

  @override
  String probarEstanteriaNota(int n) {
    return 'You have $n playlists. The Shelves show them side by side: recent, yours and from YouTube Music. Switch any time with the view button.';
  }

  @override
  String get ordenCantidadDeCanciones => 'Number of songs';

  @override
  String get ningunaPlaylistConEsteFiltro => 'No playlists match this filter.';

  @override
  String get todaviaSinPlaylists =>
      'You don\'t have any playlists yet. Create one with “New”, or press and hold a song → “Add to playlist”.';

  @override
  String get moverALaIzquierda => 'Show previous';

  @override
  String get moverALaDerecha => 'Show next';

  @override
  String get novedades10BibliotecaTitulo => 'Library, playlists and Search';

  @override
  String get novedades10BibliotecaTexto =>
      'Pick carousel or shelves, personalize each playlist’s header and, in Search, tap the die and let Kiji surprise you.';

  @override
  String get aquiTusBusquedas => 'Your searches will show up here.';

  @override
  String get dejarDeGuardarlas => 'Turn off';

  @override
  String get canalDeActualizaciones => 'Update channel';

  @override
  String get canalEstable => 'Stable';

  @override
  String get canalBeta => 'Beta';

  @override
  String get canalNota =>
      'Stable: final versions only. Beta: test versions too, which arrive sooner and may have bugs. Kiji only reads the list of versions on GitHub; it sends no data.';

  @override
  String get filtros => 'Filters';

  @override
  String get filtrosDeSorprendeme => 'Surprise me filters';

  @override
  String filtrosActivos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Filters, $n active',
      one: 'Filters, 1 active',
    );
    return '$_temp0';
  }

  @override
  String get filtrosNota =>
      'They’re saved and apply every time you tap Surprise me.';

  @override
  String get filtroCualquiera => 'Any';

  @override
  String get filtroNunca => 'Only what I’ve never played';

  @override
  String get filtroDescargadas => 'Downloaded only';

  @override
  String get filtroDescargadasNota =>
      'Your downloads and the music on this device. Genre and decade are read from each file; mood and country can’t be known.';

  @override
  String get filtroSinGeneros => 'Genres and moods show up when you’re online.';

  @override
  String get quitarFiltros => 'Clear filters';

  @override
  String get sorprendemeSinResultados =>
      'Nothing matches all your filters. Remove one and try again.';

  @override
  String get sorprendemeSinRedFiltros =>
      'You’re offline: here’s your music, without the mood or country';

  @override
  String get islaDeMusicaNotaTelefono =>
      'A pill at the top, always in view while there’s music. Tap it for the controls; tap outside to close it. Only inside Kiji.';

  @override
  String islaEnPausa(Object? p0, Object? p1) {
    return 'Paused: $p0, by $p1';
  }
}
