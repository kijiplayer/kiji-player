// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsSearchHint => 'Buscar una opción…';

  @override
  String get errorReportTitle => 'Algo falló en Kiji';

  @override
  String errorReportBody(String summary) {
    return '$summary.\n\n¿Quieres avisarle al desarrollador? Se abre GitHub con un informe ya escrito, sin tu nombre, tus archivos ni tus cuentas. Lo puedes leer antes de enviarlo.';
  }

  @override
  String get errorReportSend => 'Enviar al desarrollador';

  @override
  String get errorReportDownload => 'Descargar informe (.txt)';

  @override
  String get errorReportNoThanks => 'No, gracias';

  @override
  String get estable => 'Estable';

  @override
  String get youtubePuedeLimitarOSuspenderCuentas =>
      'YouTube puede limitar o suspender cuentas que se usan en apps que no son oficiales. Te recomendamos usar una cuenta secundaria, no la principal.';

  @override
  String get tuSesionSeGuardaCifradaSolo =>
      'Tu sesión se guarda cifrada solo en este dispositivo y solo se envía a YouTube. No se escribe en el registro de Kiji. Al cerrar sesión se borra todo. Kiji no recopila ningún dato tuyo, con o sin sesión.';

  @override
  String get cuenta => 'Cuenta';

  @override
  String sesionIniciada(Object? p0) {
    return 'Sesión iniciada$p0';
  }

  @override
  String get lasCancionesConRestriccionDeEdad =>
      'Las canciones con restricción de edad se piden con tu cuenta.';

  @override
  String get iniciarSesionConGoogle => 'Iniciar sesión con Google';

  @override
  String get cerrarSesionYBorrarla => 'Cerrar sesión y borrarla';

  @override
  String get sesionCerradaYBorrada => 'Sesión cerrada y borrada.';

  @override
  String get ofrecerIniciarSesionCuandoUnaCancion =>
      'Ofrecer iniciar sesión cuando una canción lo necesite';

  @override
  String get comoMuchoUnaVezPorCancion => 'Como mucho una vez por canción.';

  @override
  String get noSePudoCompletarElInicio =>
      'No se pudo completar el inicio de sesión. Prueba de nuevo.';

  @override
  String get estaCancionNecesitaUnaCuenta => 'Esta canción necesita una cuenta';

  @override
  String youtubeMarcoConRestriccionDeEdad(Object? p0, Object? p1) {
    return 'YouTube marcó «$p0» con restricción de edad y solo la entrega a cuentas que iniciaron sesión. Si quieres, puedes iniciar sesión con Google para reproducirla. Es opcional.\n\n$p1';
  }

  @override
  String get noVolverAPreguntar => 'No volver a preguntar';

  @override
  String get iniciarSesion => 'Iniciar sesión';

  @override
  String get esaEsLaCarpetaDeKiji =>
      'Esa es la carpeta de Kiji. Kiji Dev guarda sus copias aparte: elige otra.';

  @override
  String get kijiNoPuedeGuardarEnEsa =>
      'Kiji no puede guardar en esa carpeta. Elige otra.';

  @override
  String noSePudoHacerLaCopia(Object? p0) {
    return 'No se pudo hacer la copia en $p0.';
  }

  @override
  String get elArchivoNoEsUnaCopia =>
      'El archivo no es una copia de Kiji (o es de una versión más nueva).';

  @override
  String get elArchivoEstaDanadoONo =>
      'El archivo está dañado o no es una copia de Kiji.';

  @override
  String get copiaDeSeguridad => 'Copia de seguridad';

  @override
  String get unaCopiaDeTusPlaylistsMe =>
      'Una copia de tus playlists, me gusta, historial, ajustes, carátulas personalizadas y la lista de tus descargas (sin el audio). Es un archivo tuyo, en tu dispositivo: no va a ningún servidor. Se guardan las últimas 7.';

  @override
  String get copiaAutomaticaDiaria => 'Copia automática diaria';

  @override
  String ultimaCopia(Object? p0) {
    return 'Última copia: $p0';
  }

  @override
  String get carpeta => 'Carpeta';

  @override
  String get buscando => 'Buscando…';

  @override
  String get cambiar => 'Cambiar';

  @override
  String get volverALaCarpetaDeFabrica => 'Volver a la carpeta de fábrica';

  @override
  String get noSePudoHacerLaCopia2 => 'No se pudo hacer la copia';

  @override
  String get hacerUnaCopiaAhora => 'Hacer una copia ahora';

  @override
  String get copias => 'COPIAS';

  @override
  String get noHayCopiasEnEstaCarpeta => 'No hay copias en esta carpeta.';

  @override
  String get restaurar => 'Restaurar…';

  @override
  String get restaurarDesdeUnArchivo => 'Restaurar desde un archivo…';

  @override
  String get porEjemploUnaCopiaDeOtro =>
      'Por ejemplo, una copia de otro teléfono o de la PC.';

  @override
  String get carpetaParaLasCopiasDeKiji => 'Carpeta para las copias de Kiji';

  @override
  String lasCopiasSeVanAGuardar(Object? p0) {
    return 'Las copias se van a guardar en $p0';
  }

  @override
  String get eligeUnaCopiaDeKiji => 'Elige una copia de Kiji';

  @override
  String get restaurarEstaCopia => '¿Restaurar esta copia?';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get restaurar2 => 'Restaurar';

  @override
  String noSePudoRestaurar(Object? p0) {
    return 'No se pudo restaurar: $p0';
  }

  @override
  String get listoLoQueTeniasAntesQuedo =>
      'Listo. Lo que tenías antes quedó en una copia \"antes de restaurar\".';

  @override
  String get volverABajarTusDescargas => '¿Volver a bajar tus descargas?';

  @override
  String get cancionesDescargadas => 'canciones descargadas';

  @override
  String laCopiaTieneElAudioNo(Object? p0) {
    return 'La copia tiene $p0. El audio no va en la copia: se puede volver a bajar de YouTube (respeta \"solo con WiFi\").';
  }

  @override
  String get ahoraNo => 'Ahora no';

  @override
  String get volverABajar => 'Volver a bajar';

  @override
  String bajandoLasDemasNo(Object? p0, Object? p1) {
    return 'Bajando $p0. Las demás no: $p1';
  }

  @override
  String get deUnCelularAndroid => ' (de un celular Android)';

  @override
  String get deUnaPcConWindows => ' (de una PC con Windows)';

  @override
  String get meGusta => 'me gusta';

  @override
  String get cancion => 'canción';

  @override
  String get cancionDescargada => 'canción descargada';

  @override
  String get caratulaPersonalizada => 'carátula personalizada';

  @override
  String get caratulasPersonalizadas => 'carátulas personalizadas';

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
    return 'Copia $p0$p1$p2:\n• $p3\n• $p4\n• $p5 en el historial\n• $p6 (el audio se vuelve a bajar)\n$p7\nReemplaza tus playlists, me gusta, historial y ajustes actuales. Antes, Kiji guarda una copia de lo que tienes ahora, así que se puede volver atrás.';
  }

  @override
  String get noSePudoUsarEsaImagen => 'No se pudo usar esa imagen.';

  @override
  String get personalizarCancion => 'Personalizar canción';

  @override
  String get soloCambiaComoSeVeEn =>
      'Solo cambia cómo se ve en Kiji. El archivo de música no se toca.';

  @override
  String get cambiarFoto => 'Cambiar foto';

  @override
  String get titulo => 'Título';

  @override
  String original(Object? p0) {
    return 'Original: $p0';
  }

  @override
  String get artista => 'Artista';

  @override
  String get listo => 'Listo';

  @override
  String get guardar => 'Guardar';

  @override
  String get volvioAComoEra => 'Volvió a como era';

  @override
  String get restaurarOriginal => 'Restaurar original';

  @override
  String get personalizarPlaylist => 'Personalizar playlist';

  @override
  String get nombre => 'Nombre';

  @override
  String get descripcionOpcional => 'Descripción (opcional)';

  @override
  String get color => 'COLOR';

  @override
  String restaurarOriginalSinFotoNiColor(Object? p0) {
    return 'Restaurar original («$p0», sin foto ni color)';
  }

  @override
  String get eligeUnaFoto => 'Elige una foto';

  @override
  String get noSePudoAbrirEsaImagen => 'No se pudo abrir esa imagen.';

  @override
  String get recortar => 'Recortar';

  @override
  String get noSePudoRecortarEsaImagen => 'No se pudo recortar esa imagen.';

  @override
  String kijiBuscoOtraVersionEnYoutube(Object? p0) {
    return '$p0 Kiji buscó otra versión en YouTube Music y no hay.';
  }

  @override
  String get seCortoLaConexionAlReintentar =>
      'Se cortó la conexión. Al reintentar sigue desde donde quedó.';

  @override
  String get youtubeNoEntregoElAudioCon =>
      'YouTube no entregó el audio con ninguna de las formas que probó Kiji. Suele arreglarse solo: reintenta en un rato o busca otra versión.';

  @override
  String get youtubeCortoLaDescargaAMitad =>
      'YouTube cortó la descarga a mitad de camino. Al reintentar se prueba otra forma.';

  @override
  String get noQuedaEspacioEnElDispositivo =>
      'No queda espacio en el dispositivo.';

  @override
  String get noSePudoDescargarReintentaEn =>
      'No se pudo descargar. Reintenta en un rato.';

  @override
  String get tieneRestriccionDeEdadYoutubeNo =>
      'Tiene restricción de edad: YouTube no deja bajarla sin iniciar sesión. Puedes buscar otra versión.';

  @override
  String get youtubeMusicYaNoLaOfrece =>
      'YouTube Music ya no la ofrece (la quitaron o no está en tu país).';

  @override
  String get elVideoEsPrivado => 'El video es privado.';

  @override
  String get elVideoFueBorradoDeYoutube => 'El video fue borrado de YouTube.';

  @override
  String get noEstaDisponibleEnTuPais => 'No está disponible en tu país.';

  @override
  String get descargadas => 'Descargadas';

  @override
  String get borrarTodas => 'Borrar todas';

  @override
  String conErrorVerCuales(Object? p0) {
    return '$p0 con error: ver cuáles';
  }

  @override
  String get descargando => 'Descargando';

  @override
  String get buscaUnaCancionYTocaEl =>
      'Busca una canción y toca el ícono de descarga para escucharla sin conexión.';

  @override
  String get borrarDescarga => 'Borrar descarga';

  @override
  String get borrarTodasLasDescargas => 'Borrar todas las descargas';

  @override
  String get borrarTodasLasDescargas2 => '¿Borrar todas las descargas?';

  @override
  String get descargarSoloConWifi => 'Descargar solo con WiFi';

  @override
  String get noUsaTusDatosMoviles => 'No usa tus datos móviles';

  @override
  String get limiteDeEspacio => 'Límite de espacio';

  @override
  String usadoDe(Object? p0, Object? p1) {
    return 'Usado $p0 de $p1';
  }

  @override
  String get descargada => 'Descargada';

  @override
  String get descargar => 'Descargar';

  @override
  String get noSePudoDescargarVerPor => 'No se pudo descargar: ver por qué';

  @override
  String get cancelarDescarga => 'Cancelar descarga';

  @override
  String get noSePudoDescargar => 'No se pudo descargar.';

  @override
  String get descargarCancion => 'Descargar canción';

  @override
  String teQuedanLibres(Object? p0) {
    return 'Te quedan $p0 libres.';
  }

  @override
  String vaAOcuparSeGuardaDentro(Object? p0, Object? p1, Object? p2) {
    return '«$p0»\n\nVa a ocupar $p1.\n$p2\n\nSe guarda dentro de Kiji, no en tu carpeta de música.';
  }

  @override
  String get cancelarLaDescarga => '¿Cancelar la descarga?';

  @override
  String get seBorraLoQueSeHabia =>
      'Se borra lo que se había bajado de esta canción.';

  @override
  String get seguir => 'Seguir';

  @override
  String get borrarLaDescarga => '¿Borrar la descarga?';

  @override
  String dejaDeOcuparEspacioSiEsta(Object? p0) {
    return '«$p0» deja de ocupar espacio. Si está en tu cola, no se quita: vuelve a sonar desde internet.';
  }

  @override
  String get borrar => 'Borrar';

  @override
  String get enEsperaParaDescargar => 'En espera para descargar';

  @override
  String get laDescargaFallo => 'La descarga falló';

  @override
  String porCiento(Object? p0) {
    return ' $p0 por ciento';
  }

  @override
  String descargando2(Object? p0) {
    return 'Descargando$p0';
  }

  @override
  String get descargandoOtraVez => 'Descargando otra vez…';

  @override
  String get buscarOtraVersion => 'Buscar otra versión';

  @override
  String get noHayOtraVersionDeEsta =>
      'No hay otra versión de esta canción en YouTube Music.';

  @override
  String get iniciarSesionParaBajarla => 'Iniciar sesión para bajarla';

  @override
  String get reintentarPruebaOtrasFormas => 'Reintentar (prueba otras formas)';

  @override
  String get quitarDeLaLista => 'Quitar de la lista';

  @override
  String noSePudieronDescargar(Object? p0) {
    return '$p0 no se pudieron descargar';
  }

  @override
  String get reintentarTodas => 'Reintentar todas';

  @override
  String reintentando(Object? p0) {
    return 'Reintentando $p0';
  }

  @override
  String get parlante => 'Parlante';

  @override
  String get auricularesConCable => 'Auriculares con cable';

  @override
  String get electronica => 'Electrónica';

  @override
  String get ecualizador2 => 'Ecualizador';

  @override
  String get unPerfilPorDispositivo => 'Un perfil por dispositivo';

  @override
  String elParlanteLosAuricularesConCable(Object? p0) {
    return 'El parlante, los auriculares con cable y el Bluetooth recuerdan cada uno su perfil y cambia solo al conectarlos. Ahora suena: $p0.';
  }

  @override
  String get perfil => 'PERFIL';

  @override
  String get personalizado => 'Personalizado';

  @override
  String get bandas => 'BANDAS';

  @override
  String get sinAlternativa => 'sin alternativa';

  @override
  String get sinConexion => 'Sin conexión';

  @override
  String get ningunaFormaEstaPudiendoBajarCanciones =>
      'Ninguna forma está pudiendo bajar canciones de YouTube ahora. Revisa la Salud del Extractor.';

  @override
  String get falloLaPruebaDiaria => 'Falló la prueba diaria';

  @override
  String elMotorAFallo(Object? p0) {
    return 'El motor A falló ($p0)';
  }

  @override
  String get actualizarElDescifrador => 'Actualizar el descifrador de YouTube';

  @override
  String get actualizarElDescifradorNota =>
      'Si YouTube cambia, Kiji baja un descifrador nuevo del repositorio oficial y solo lo usa si su firma es válida. No envía nada tuyo.';

  @override
  String laFormaFallo(Object? p0) {
    return 'La forma falló ($p0)';
  }

  @override
  String get elMotorANoRespondio => 'El motor A no respondió';

  @override
  String get tieneRestriccionDeEdad => 'Tiene restricción de edad';

  @override
  String get youtubeDiceQueNoEstaDisponible =>
      'YouTube dice que no está disponible';

  @override
  String innertubexNoLaReproduce(Object? p0) {
    return 'InnerTubeX no la reproduce ($p0)';
  }

  @override
  String motorA(Object? p0) {
    return 'Motor A: $p0';
  }

  @override
  String get elMotorANoDioUrl => 'El motor A no dio URL';

  @override
  String laListaHlsNoRespondeHttp(Object? p0) {
    return 'La lista HLS no responde (HTTP $p0)';
  }

  @override
  String youtubeNoDijoElTamanoDel(Object? p0) {
    return 'YouTube no dijo el tamaño del audio (HTTP $p0)';
  }

  @override
  String elUltimoByteNoLlegoHttp(Object? p0) {
    return 'El último byte no llegó (HTTP $p0)';
  }

  @override
  String noSePudoPedirElUltimo(Object? p0) {
    return 'No se pudo pedir el último byte ($p0)';
  }

  @override
  String get falloLaPrueba => 'Falló la prueba';

  @override
  String get sinAudio => 'Sin audio';

  @override
  String get todaviaNoSeProbo => 'Todavía no se probó.';

  @override
  String get cancionesNormalesNingunaFormaFuncionaAho =>
      'Canciones normales: ✗ ninguna forma funciona ahora';

  @override
  String get conRestriccionDeEdadNecesitanCuenta =>
      'Con restricción de edad: necesitan cuenta (no cuentan como falla)';

  @override
  String get fallo => 'falló';

  @override
  String get youtubeCortoElAudioAMitad =>
      'YouTube cortó el audio a mitad de la canción';

  @override
  String get youtubePidioConfirmarQueNoEs =>
      'YouTube pidió confirmar que no es un bot';

  @override
  String get elVideoEsPrivado2 => 'El video es privado';

  @override
  String get elVideoFueBorrado => 'El video fue borrado';

  @override
  String get estaBloqueadoEnTuPais => 'Está bloqueado en tu país';

  @override
  String get sinConexion2 => 'sin conexión';

  @override
  String get requiereCuentaRestriccionDeEdad =>
      '🔞 Requiere cuenta (restricción de edad)';

  @override
  String get noEstaDisponibleEnYoutube => 'No está disponible en YouTube';

  @override
  String get bloqueadaEnTuPais => 'Bloqueada en tu país';

  @override
  String get motorAInnertubex => 'Motor A · InnerTubeX';

  @override
  String get motorBKiji => 'Motor B · Kiji';

  @override
  String get motorCYtDlp => 'Motor C · yt-dlp';

  @override
  String resolvedstreamKbps(Object? p0, Object? p1, Object? p2) {
    return 'ResolvedStream($p0, $p1 kbps$p2)';
  }

  @override
  String noReconozcoElFormatoDeKiji(Object? p0) {
    return 'No reconozco el formato de «$p0». Kiji lee .backup, .m3u, .m3u8 y .csv.';
  }

  @override
  String get elArchivoDeCopiaDeSeguridad =>
      'El archivo de copia de seguridad está dañado.';

  @override
  String get estaCopiaDeSeguridadNoTiene =>
      'Esta copia de seguridad no tiene la base de canciones (song.db).';

  @override
  String get noSePudoLeerLaBase =>
      'No se pudo leer la base de canciones de la copia de seguridad.';

  @override
  String get laBaseNoTieneElFormato =>
      'La base no tiene el formato de Echo / Metrolist.';

  @override
  String laListaNoTieneCanciones(Object? p0) {
    return 'La lista «$p0» no tiene canciones.';
  }

  @override
  String noTieneCanciones(Object? p0) {
    return '«$p0» no tiene canciones.';
  }

  @override
  String noEncontreColumnasDeCancionesEn(Object? p0) {
    return 'No encontré columnas de canciones en «$p0» (busqué \"Track Name\", \"Title\" o \"Video ID\").';
  }

  @override
  String seVanACrear(Object? p0) {
    return 'Se van a crear $p0';
  }

  @override
  String sinEncontrar(Object? p0) {
    return '$p0 sin encontrar';
  }

  @override
  String enElHistorial(Object? p0) {
    return '$p0 en el historial';
  }

  @override
  String tambien(Object? p0) {
    return '. También: $p0';
  }

  @override
  String get artistaDesconocido => 'Artista desconocido';

  @override
  String cancionDeYoutube(Object? p0) {
    return 'Canción de YouTube ($p0)';
  }

  @override
  String get eligeElArchivoDeLaOtra => 'Elige el archivo de la otra app';

  @override
  String get elArchivoNoTieneCancionesPara =>
      'El archivo no tiene canciones para importar.';

  @override
  String get noSePudoLeerElArchivo => 'No se pudo leer el archivo.';

  @override
  String get importacionDeshechaSeQuitoTodoLo =>
      'Importación deshecha: se quitó todo lo que había agregado.';

  @override
  String get importarYExportar => 'Importar y exportar';

  @override
  String get traeTusPlaylistsMeGustaE =>
      'Trae tus playlists, me gusta e historial desde Echo Music, Metrolist, InnerTune u OuterTune (.backup), listas .m3u/.m3u8, «Descargar tus datos» de Spotify (el .zip o Playlist1.json), Apple Music (.xml o .txt de «Exportar playlist»), Google Takeout de YouTube Music (.zip o .csv) o CSV de Exportify. Antes de importar vas a ver qué se agrega; nada de lo que ya tienes se borra ni se cambia.';

  @override
  String get importacionesAnteriores => 'IMPORTACIONES ANTERIORES';

  @override
  String playlistsSinEncontrar(Object? p0, int p1, Object? p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 playlists',
      one: '1 playlist',
    );
    return '$p0 · $_temp0 · $p2 sin encontrar';
  }

  @override
  String get deshacer => 'Deshacer';

  @override
  String get elegirArchivo => 'Elegir archivo';

  @override
  String leyendo(Object? p0) {
    return 'Leyendo «$p0»…';
  }

  @override
  String buscandoLasCancionesEnKijiDe(Object? p0, Object? p1) {
    return 'Buscando las canciones en Kiji: $p0 de $p1';
  }

  @override
  String vistaPrevia(Object? p0) {
    return 'VISTA PREVIA · $p0';
  }

  @override
  String yMas(Object? p0) {
    return '• y $p0 más';
  }

  @override
  String get siYaTienesUnaPlaylistCon =>
      'Si ya tienes una playlist con el mismo nombre, la nueva se llama \"(importada)\".';

  @override
  String get importar2 => 'Importar';

  @override
  String playlistsCreadasMeGustaYCanciones(int p0, int p1, int p2) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 playlists creadas',
      one: '1 playlist creada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      p2,
      locale: localeName,
      other: '$p2 canciones nuevas',
      one: '1 canción nueva',
    );
    return '$_temp0, $p1 me gusta y $_temp1 en el historial.';
  }

  @override
  String get deshacerLaImportacion => 'Deshacer la importación';

  @override
  String get deshacerLaImportacion2 => '¿Deshacer la importación?';

  @override
  String get seQuitanLasPlaylistsMeGusta =>
      'Se quitan las playlists, me gusta e historial que agregó esa importación. Lo que ya tenías no se toca.';

  @override
  String get exportarTusPlaylists => 'EXPORTAR TUS PLAYLISTS';

  @override
  String get todaviaNoTienesPlaylists => 'Todavía no tienes playlists.';

  @override
  String get eligeUnaCarpetaConMusica => 'Elige una carpeta con música';

  @override
  String get canciones => 'Canciones';

  @override
  String get playlists => 'Playlists';

  @override
  String get carpetas => 'Carpetas';

  @override
  String get eligeLaCarpetaDondeGuardasTu =>
      'Elige la carpeta donde guardas tu música. Kiji solo lee las carpetas que tú elijas.';

  @override
  String get elegirCarpeta => 'Elegir carpeta';

  @override
  String get kijiNecesitaPermisoParaLeerTu =>
      'Kiji necesita permiso para leer tu música local.';

  @override
  String get concederPermiso => 'Conceder permiso';

  @override
  String get noSePudoLeerLaBiblioteca => 'No se pudo leer la biblioteca local.';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get noSeEncontroMusicaEnEste =>
      'No se encontró música en este dispositivo.';

  @override
  String get carpetasQueLeeKiji => 'Carpetas que lee Kiji';

  @override
  String get quitarUnaCarpetaNoBorraNingun =>
      'Quitar una carpeta no borra ningún archivo.';

  @override
  String get dejarDeLeerEstaCarpeta => 'Dejar de leer esta carpeta';

  @override
  String get agregarCarpeta => 'Agregar carpeta';

  @override
  String get espacio => 'ESPACIO';

  @override
  String usadosPorKiji(Object? p0) {
    return '$p0 usados por Kiji';
  }

  @override
  String libresCanciones(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 canciones',
      one: '1 canción',
    );
    return '$p0 libres · $_temp0';
  }

  @override
  String get todo => 'Todo';

  @override
  String get local => 'LOCAL';

  @override
  String get elServicioDeLetrasNoRespondio =>
      'el servicio de letras no respondió';

  @override
  String noRespondio(Object? p0) {
    return '$p0 no respondió';
  }

  @override
  String get youlyplusNoRespondio => 'YouLyPlus no respondió';

  @override
  String get youtubeNoRespondio => 'YouTube no respondió';

  @override
  String get incluidaEnElArchivo => 'Incluida en el archivo';

  @override
  String get importadaPorTi => 'Importada por ti';

  @override
  String get subtitulosDeYoutube => 'Subtítulos de YouTube';

  @override
  String get eligeUnaCancion => 'Elige una canción';

  @override
  String get noSePudoBuscarLaLetra => 'No se pudo buscar la letra.';

  @override
  String get instrumental => 'Instrumental ♪';

  @override
  String get noEncontramosLaLetraDeEsta =>
      'No encontramos la letra de esta canción en ninguna fuente.';

  @override
  String get buscarAMano => 'Buscar a mano';

  @override
  String get buscarLaLetraAMano => 'Buscar la letra a mano';

  @override
  String get buscandoEnTodasLasFuentes => 'Buscando en todas las fuentes…';

  @override
  String get tampocoSeEncontroConEsosDatos =>
      'Tampoco se encontró con esos datos.';

  @override
  String get unaFuente => 'una fuente';

  @override
  String encontradaEn(Object? p0) {
    return 'Encontrada en $p0.';
  }

  @override
  String noSePudoBuscar(Object? p0) {
    return 'No se pudo buscar ($p0).';
  }

  @override
  String get eligeUnArchivoLrc => 'Elige un archivo .lrc';

  @override
  String get letraImportada => 'Letra importada.';

  @override
  String get eseArchivoNoTieneUnaLetra =>
      'Ese archivo no tiene una letra que Kiji entienda.';

  @override
  String get cerrarLaLetra => 'Cerrar la letra';

  @override
  String get opcionesDeLaLetra => 'Opciones de la letra';

  @override
  String get traducir => 'Traducir';

  @override
  String get sincronizarAdelantarOAtrasar =>
      'Sincronizar (adelantar o atrasar)';

  @override
  String get compartirLineas => 'Compartir líneas';

  @override
  String fuente(Object? p0) {
    return 'Fuente: $p0';
  }

  @override
  String get laLetraVaDespues => 'La letra va después';

  @override
  String get laLetraVaAntes => 'La letra va antes';

  @override
  String get volverALaCancion => 'Volver a la canción';

  @override
  String get comoTexto => 'Como texto';

  @override
  String get comoImagen => 'Como imagen';

  @override
  String get letraSinSincronizar => 'LETRA SIN SINCRONIZAR';

  @override
  String get historia916 => 'Historia 9:16';

  @override
  String get cuadrado11 => 'Cuadrado 1:1';

  @override
  String get vertical45 => 'Vertical 4:5';

  @override
  String get horizontal169 => 'Horizontal 16:9';

  @override
  String get soloTexto => 'Solo texto';

  @override
  String get portadaDifuminada => 'Portada difuminada';

  @override
  String get colorDeLaCancion => 'Color de la canción';

  @override
  String get oscuro => 'Oscuro';

  @override
  String get traduccion => 'Traducción';

  @override
  String get ambas => 'Ambas';

  @override
  String get compartirComoImagen => 'Compartir como imagen';

  @override
  String get formato => 'Formato';

  @override
  String get fondo => 'Fondo';

  @override
  String get texto => 'Texto';

  @override
  String get logoDeKiji => 'Logo de Kiji';

  @override
  String get compartirImagen => 'Compartir imagen';

  @override
  String get fuenteDeLaLetra => 'Fuente de la letra';

  @override
  String get tocaUnaFuenteQueTengaLa =>
      'Toca una fuente que tenga la letra para usarla en esta canción.';

  @override
  String get buscarConOtroTituloOArtista => 'Buscar con otro título o artista';

  @override
  String get importarUnArchivoLrc => 'Importar un archivo .lrc';

  @override
  String get cambiarElOrdenDeLasFuentes => 'Cambiar el orden de las fuentes';

  @override
  String get sincronizada => 'Sincronizada';

  @override
  String get sinSincronizar => 'Sin sincronizar';

  @override
  String get noLaTiene => 'No la tiene';

  @override
  String get noRespondio2 => 'No respondió';

  @override
  String get apagada => 'Apagada';

  @override
  String get esLaQueVesAhora => 'Es la que ves ahora';

  @override
  String deDeA(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '«$p0» de $p1, de $p2 a $p3';
  }

  @override
  String momentoGuardadoEn(Object? p0) {
    return 'Momento guardado en $p0';
  }

  @override
  String get ver => 'Ver';

  @override
  String get momentos2 => 'Momentos';

  @override
  String get guardaElSegundoExactoDeUna =>
      'Guarda el segundo exacto de una canción (el solo, el estribillo) con el botón \"Momento\" del reproductor. Aparecen aquí para volver a ellos con un toque.';

  @override
  String get repetirEsteTramo => 'Repetir este tramo';

  @override
  String get compartir => 'Compartir';

  @override
  String get seBorroElMomento => 'Se borró el Momento';

  @override
  String tramoDeA(Object? p0, Object? p1) {
    return 'Tramo de $p0 a $p1';
  }

  @override
  String momentoEn(Object? p0) {
    return 'Momento en $p0';
  }

  @override
  String repitiendo(Object? p0, Object? p1) {
    return 'Repitiendo $p0–$p1';
  }

  @override
  String get dejarDeRepetir => 'Dejar de repetir';

  @override
  String repitiendoDeA(Object? p0, Object? p1) {
    return 'Repitiendo de $p0 a $p1';
  }

  @override
  String get guardarUnMomento => 'Guardar un momento';

  @override
  String esteSegundo(Object? p0) {
    return 'Este segundo ($p0)';
  }

  @override
  String get unTramo => 'Un tramo';

  @override
  String deA(Object? p0, Object? p1) {
    return 'De $p0 a $p1';
  }

  @override
  String get vuelveAlPrincipioDelTramoAl =>
      'Vuelve al principio del tramo al llegar al final.';

  @override
  String get meGusta2 => 'Me gusta';

  @override
  String get lasCancionesQueMarcasteCon => 'Las canciones que marcaste con ♥.';

  @override
  String get masEscuchadas => 'Más escuchadas';

  @override
  String get las25QueMasVecesEscuchaste =>
      'Las 25 que más veces escuchaste en Kiji.';

  @override
  String get escuchadasHacePoco => 'Escuchadas hace poco';

  @override
  String get lasUltimas25QueEscuchaste => 'Las últimas 25 que escuchaste.';

  @override
  String get favoritasOlvidadas => 'Favoritas olvidadas';

  @override
  String get conQueNoEscuchasHaceMas =>
      'Con ♥, que no escuchas hace más de un mes.';

  @override
  String get todoLoQueGuardasteParaEscuchar =>
      'Todo lo que guardaste para escuchar sin conexión.';

  @override
  String get nuncaEscuchadas => 'Nunca escuchadas';

  @override
  String get deTuMusicaDelDispositivoLas =>
      'De tu música del dispositivo, las que todavía no escuchaste en Kiji.';

  @override
  String canciones2(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 canciones',
      one: '1 canción',
    );
    return '«$p0» ($_temp0)\n';
  }

  @override
  String get reproducir => 'Reproducir';

  @override
  String get aleatorio => 'Aleatorio';

  @override
  String get editar => 'Editar';

  @override
  String get nombreDescripcionYColor => 'Nombre, descripción y color';

  @override
  String get fijarArriba => 'Fijar arriba';

  @override
  String get descargarTodaLaPlaylist => 'Descargar toda la playlist';

  @override
  String get laListaDeCancionesComoTexto => 'La lista de canciones como texto';

  @override
  String get exportar => 'Exportar';

  @override
  String get m3u8OtrasAppsOCsvPlanillas =>
      '.m3u8 (otras apps) o .csv (planillas)';

  @override
  String get borrarLaPlaylist => 'Borrar la playlist';

  @override
  String get sePuedeDeshacer => 'Se puede deshacer';

  @override
  String get exportarComo => 'Exportar como';

  @override
  String get m3u8ParaOtrasAppsDeMusica => '.m3u8 — para otras apps de música';

  @override
  String get csvParaPlanillas => '.csv — para planillas';

  @override
  String get estaPlaylistNoTieneCancionesDe =>
      'Esta playlist no tiene canciones de YouTube para descargar.';

  @override
  String cancionesParaBajar(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 canciones',
      one: '1 canción',
    );
    return '$_temp0 para bajar.';
  }

  @override
  String yaEstabanDescargadasSeSaltean(Object? p0) {
    return '$p0 ya estaban descargadas: se saltean.';
  }

  @override
  String sonArchivosTuyosNoHaceFalta(Object? p0) {
    return '$p0 son archivos tuyos: no hace falta bajarlas.';
  }

  @override
  String ocupanUnosEstimadoPorLaDuracion(Object? p0) {
    return 'Ocupan unos $p0 (estimado por la duración).';
  }

  @override
  String espacioLibre(Object? p0) {
    return 'Espacio libre: $p0.';
  }

  @override
  String get tienesSoloConWifiSiNo =>
      'Tienes \"solo con WiFi\": si no hay WiFi, la descarga espera en pausa.';

  @override
  String get noEntraEnElEspacioLibre =>
      'No entra en el espacio libre del dispositivo.';

  @override
  String de(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0: $p1 de $p2$p3';
  }

  @override
  String get cerrar => 'Cerrar';

  @override
  String get pausar => 'Pausar';

  @override
  String get verCuales => 'Ver cuáles';

  @override
  String get reintentarLasFallidas => 'Reintentar las fallidas';

  @override
  String get nuevaPlaylist => 'Nueva playlist';

  @override
  String get nombreDeLaPlaylist => 'Nombre de la playlist';

  @override
  String get agregarAPlaylist => 'Agregar a playlist';

  @override
  String seCreo(Object? p0) {
    return 'Se creó «$p0»';
  }

  @override
  String seAgregoA(Object? p0) {
    return 'Se agregó a «$p0»';
  }

  @override
  String get tusPlaylists => 'TUS PLAYLISTS';

  @override
  String get nueva => 'Nueva';

  @override
  String get todaviaNoCreasteNingunaMantenPresionada =>
      'Todavía no creaste ninguna. Mantén presionada una canción → \"Agregar a playlist\".';

  @override
  String get fijada => 'Fijada';

  @override
  String segundosGuardadosDeTusCanciones(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 segundos guardados',
      one: '1 segundo guardado',
    );
    return '$_temp0 de tus canciones';
  }

  @override
  String get listasInteligentesCalculadasEnTuTelefono =>
      'LISTAS INTELIGENTES · CALCULADAS EN TU DISPOSITIVO';

  @override
  String get masOpciones => 'Más opciones';

  @override
  String get estaPlaylistYaNoExiste => 'Esta playlist ya no existe.';

  @override
  String seBorro(Object? p0) {
    return 'Se borró «$p0»';
  }

  @override
  String get noSePudoDescargar2 => 'No se pudo descargar';

  @override
  String get porQueNoSeDescargo => 'Por qué no se descargó';

  @override
  String get quitarDeLaPlaylist => 'Quitar de la playlist';

  @override
  String seQuito(Object? p0) {
    return 'Se quitó «$p0»';
  }

  @override
  String get arrastrarParaMover => 'Arrastrar para mover';

  @override
  String importadaDe(Object? p0, Object? p1) {
    return '$p0 · importada de $p1';
  }

  @override
  String get ningunaCancionConEsteFiltro => 'Ninguna canción con este filtro.';

  @override
  String deDescargadas(Object? p0, Object? p1) {
    return '$p0 de $p1 descargadas';
  }

  @override
  String conError(Object? p0) {
    return '· $p0 con error';
  }

  @override
  String get todas => 'Todas';

  @override
  String get sinDescargar => 'Sin descargar';

  @override
  String get conError2 => 'Con error';

  @override
  String regla(Object? p0) {
    return 'Regla: $p0';
  }

  @override
  String get porAhoraNoHayCancionesQue =>
      'Por ahora no hay canciones que cumplan la regla.';

  @override
  String get cola => 'Cola';

  @override
  String get eligeUnaCancionParaEmpezar => 'Elige una canción para empezar.';

  @override
  String seQuitoDeLaCola(Object? p0) {
    return 'Se quitó «$p0» de la cola';
  }

  @override
  String get pausarAlTerminarEsta => 'Pausar al terminar esta';

  @override
  String get quitarDeLaCola => 'Quitar de la cola';

  @override
  String get reproducirAContinuacion => 'Reproducir a continuación';

  @override
  String suenaDespuesDeEsta(Object? p0) {
    return '«$p0» suena después de esta';
  }

  @override
  String get agregarALaCola => 'Agregar a la cola';

  @override
  String seAgregoAlFinalDeLa(Object? p0) {
    return '«$p0» se agregó al final de la cola';
  }

  @override
  String get personalizar2 => 'Personalizar';

  @override
  String get fotoTituloYArtistaSoloEn =>
      'Foto, título y artista (solo en Kiji)';

  @override
  String get elTituloYElArtistaEs =>
      'El título y el artista (es un archivo de este dispositivo)';

  @override
  String get elTemporizadorParaCuandoTermineEsta =>
      'El temporizador para cuando termine esta canción';

  @override
  String laMusicaSeVaAPausar(Object? p0) {
    return 'La música se va a pausar al terminar «$p0»';
  }

  @override
  String get reproducirTodo => 'Reproducir todo';

  @override
  String get buscandoMusicaParaTi => 'Buscando música para ti…';

  @override
  String porqueEscuchaste(Object? p0) {
    return 'Porque escuchaste $p0';
  }

  @override
  String get mezclaParaTi => 'Mezcla para ti';

  @override
  String get tusFavoritasNuevas => 'tus favoritas + nuevas';

  @override
  String get descubre => 'Descubre';

  @override
  String get relacionadasDeYoutubeMusic => 'relacionadas de YouTube Music';

  @override
  String get paraEmpezar => 'Para empezar';

  @override
  String get eligeUnEstilo => 'elige un estilo';

  @override
  String get sinConexionLosGenerosAparecenCuando =>
      'Sin conexión: los géneros aparecen cuando vuelva internet.';

  @override
  String get estadosDeAnimo => 'ESTADOS DE ÁNIMO';

  @override
  String get generos => 'GÉNEROS';

  @override
  String get noSePudoCargarRevisaTu => 'No se pudo cargar. Revisa tu conexión.';

  @override
  String seGuardoEnTusPlaylists(Object? p0) {
    return 'Se guardó «$p0» en tus playlists';
  }

  @override
  String get guardarEnKiji => 'Guardar en Kiji';

  @override
  String algoFalloEn(Object? p0) {
    return 'Algo falló en $p0';
  }

  @override
  String get unaCancionNoSePudoReproducir =>
      'Una canción no se pudo reproducir con ninguna forma';

  @override
  String get reproduccion => 'reproducción';

  @override
  String videoCaminosAgotados(Object? p0) {
    return 'video $p0: caminos agotados';
  }

  @override
  String get noSePudoAbrirElNavegador => 'No se pudo abrir el navegador.';

  @override
  String get guardarInforme => 'Guardar informe';

  @override
  String get borrarElRegistro => '¿Borrar el registro?';

  @override
  String get seBorraTodoLoGuardadoSi =>
      'Se borra todo lo guardado. Si el registro está prendido, sigue anotando desde ahora.';

  @override
  String get registrosEInformes => 'Registros e informes';

  @override
  String get elRegistroGuardadoEstaApagadoSolo =>
      'El registro guardado está apagado: solo se usa lo de esta sesión, que se borra al cerrar Kiji.';

  @override
  String get borrarElRegistro2 => 'Borrar el registro';

  @override
  String get erroresDeEstaSesion => 'ERRORES DE ESTA SESIÓN';

  @override
  String get ninguno => 'Ninguno. 🎉';

  @override
  String get elRegistroLoUltimoTalComo =>
      'EL REGISTRO (LO ÚLTIMO, TAL COMO SE MANDA)';

  @override
  String get creditos => 'Créditos';

  @override
  String get noSePudieronLeerLosCreditos => 'No se pudieron leer los créditos.';

  @override
  String get reproductorYAudio => 'Reproductor y audio';

  @override
  String get contenido => 'Contenido';

  @override
  String get letras2 => 'Letras';

  @override
  String get apariencia => 'Apariencia';

  @override
  String get almacenamiento => 'Almacenamiento';

  @override
  String get privacidad => 'Privacidad';

  @override
  String get actualizaciones => 'Actualizaciones';

  @override
  String get acercaDe => 'Acerca de';

  @override
  String get kijiDev => 'Kiji Dev';

  @override
  String get borrarLaBusqueda => 'Borrar la búsqueda';

  @override
  String get noHayNingunaOpcionConEse =>
      'No hay ninguna opción con ese nombre.';

  @override
  String get recordarLaColaAlCerrar => 'Recordar la cola al cerrar';

  @override
  String get alAbrirKijiVolverALa =>
      'Al abrir Kiji, volver a la canción y al segundo donde quedó (en pausa).';

  @override
  String get guardarCola => 'guardar cola';

  @override
  String get alAbrirKijiVuelveALa =>
      'Al abrir Kiji, vuelve a la canción y al segundo donde quedó, en pausa.';

  @override
  String get apagado => 'Apagado';

  @override
  String get transicionSuaveEntreCanciones =>
      'Transición suave entre canciones';

  @override
  String get elFinalDeUnaCancionY =>
      'El final de una canción y el principio de la siguiente suenan a la vez.';

  @override
  String sElFinalDeUnaCancion(Object? p0) {
    return '$p0 s: el final de una canción y el principio de la siguiente suenan a la vez.';
  }

  @override
  String get transicionSuave => 'Transición suave';

  @override
  String get pausarAlSilenciar => 'Pausar al silenciar';

  @override
  String get siBajasElVolumenACero =>
      'Si bajas el volumen a cero, la música se pausa; al subirlo, sigue.';

  @override
  String get volumenCero => 'volumen cero';

  @override
  String get siBajasElVolumenDelTelefono =>
      'Si bajas el volumen del teléfono a cero, la música se pausa; al subirlo, sigue. Solo en Android.';

  @override
  String get retomarAlConectarElBluetooth => 'Retomar al conectar el Bluetooth';

  @override
  String get alConectarAuricularesOUnParlante =>
      'Al conectar auriculares o un parlante Bluetooth, la canción en pausa sigue sola.';

  @override
  String get alConectarAuricularesOUnParlante2 =>
      'Al conectar auriculares o un parlante Bluetooth, la canción que estaba en pausa sigue sola (como en Echo).';

  @override
  String get ocultarAudiosCortos => 'Ocultar audios cortos';

  @override
  String get noMostrarEnLaBibliotecaLos =>
      'No mostrar en la Biblioteca los audios de menos de 30 segundos.';

  @override
  String get noMuestraEnLaBibliotecaLos =>
      'No muestra en la Biblioteca los audios de menos de 30 segundos (avisos, sonidos de juegos). No borra nada.';

  @override
  String get fuentesDeLetras => 'Fuentes de letras';

  @override
  String get dondeBuscaKijiLasLetrasCada =>
      'Dónde busca Kiji las letras; cada fuente se puede apagar.';

  @override
  String get traduccionDeLetras => 'Traducción de letras';

  @override
  String get enTuTelefonoAnonimaOCon =>
      'En tu dispositivo (privada) o con IA (Beta).';

  @override
  String get enTuTelefono => 'en tu dispositivo';

  @override
  String al(Object? p0, Object? p1) {
    return 'Al $p0 · $p1';
  }

  @override
  String get reducirAnimaciones => 'Reducir animaciones';

  @override
  String get sinAnimacionesDecorativasComoElAnillo =>
      'Sin animaciones decorativas, como el anillo que respira del botón play.';

  @override
  String get sinAnimacionesDecorativasPorEjemploEl =>
      'Sin animaciones decorativas (por ejemplo, el anillo que respira del botón play).';

  @override
  String get noUsaLosDatosMovilesPara =>
      'No usa los datos móviles para descargar.';

  @override
  String get limiteDeEspacioParaDescargas => 'Límite de espacio para descargas';

  @override
  String usado(Object? p0) {
    return 'Usado: $p0';
  }

  @override
  String get limiteDeLaCache => 'Límite de la caché';

  @override
  String get loQueYaEscuchasteSeGuarda =>
      'Lo que ya escuchaste se guarda para no bajarlo otra vez.';

  @override
  String get loYaEscuchadoSeGuardaPara =>
      'Lo ya escuchado se guarda para no bajarlo otra vez. Lo más viejo se borra solo.';

  @override
  String get vaciarLaCache => 'Vaciar la caché';

  @override
  String get liberaEspacioLasDescargasNoSe =>
      'Libera espacio. Las descargas no se tocan.';

  @override
  String get vaciarLaCache2 => '¿Vaciar la caché?';

  @override
  String get lasCancionesQueYaEscuchasteSe =>
      'Las canciones que ya escuchaste se van a volver a bajar la próxima vez. Las descargas no se tocan.';

  @override
  String get vaciar => 'Vaciar';

  @override
  String get cacheVaciada => 'Caché vaciada';

  @override
  String get ahorroDeDatos => 'Ahorro de datos';

  @override
  String get conDatosMovilesYoutubeSuenaEn =>
      'Con datos móviles, YouTube suena en calidad baja. Con WiFi, en la mejor.';

  @override
  String get conDatosMovilesYoutubeSuenaEn2 =>
      'Con datos móviles, YouTube suena en la calidad más baja (gasta unas 4 veces menos). Con WiFi, siempre en la mejor.';

  @override
  String get verYBorrarDescargas => 'Ver y borrar descargas';

  @override
  String get sinConexion3 => 'sin conexion';

  @override
  String get queGuardaKiji => 'Qué guarda Kiji';

  @override
  String get sinCuentasSinAnunciosYSin =>
      'Sin cuentas, sin anuncios y sin telemetría.';

  @override
  String get sinCuentasSinAnunciosYSin2 =>
      'Sin cuentas, sin anuncios y sin telemetría. Tu cola, tus descargas, tu historial y tus me gusta se guardan solo en este dispositivo.';

  @override
  String get letrasYTraduccion => 'Letras y traducción';

  @override
  String get queSeEnviaAlBuscarO =>
      'Qué se envía al buscar o traducir una letra.';

  @override
  String get alAbrirUnaLetraCadaFuente =>
      'Al abrir una letra, cada fuente recibe solo título, artista, álbum, duración o el id del video. La traducción en el dispositivo no envía nada (solo se baja el modelo del idioma, una vez). Gemini es opcional y está apagado: si lo activas, las líneas de la letra van a Google con tu clave, que queda cifrada solo en este dispositivo.';

  @override
  String get actualizacionesYGithub => 'Actualizaciones y GitHub';

  @override
  String get queVeGithubCuandoKijiBusca =>
      'Qué ve GitHub cuando Kiji busca una versión nueva.';

  @override
  String get recomendacionesDeInicio => 'Recomendaciones de Inicio';

  @override
  String get queSeLePideAYoutube =>
      'Qué se le pide a YouTube Music para \"Porque escuchaste\", \"Mezcla\" y \"Descubre\".';

  @override
  String get tuGustoSeCalculaEnEste =>
      'Tu gusto se calcula en este dispositivo. A YouTube Music solo se le piden, sin cuenta, las canciones relacionadas con hasta 5 que escuchaste (solo su id). Tu historial no sale de aquí.';

  @override
  String get borrarLasBusquedasRecientes => 'Borrar las búsquedas recientes';

  @override
  String get lasQueAparecenEnBuscarAntes =>
      'Las que aparecen en Buscar antes de escribir.';

  @override
  String guardadasEnEsteDispositivo(Object? p0) {
    return '$p0 guardadas en este dispositivo';
  }

  @override
  String get busquedasBorradas => 'Búsquedas borradas';

  @override
  String get borrarElHistorialDeEscucha => 'Borrar el historial de escucha';

  @override
  String get vaciaEscuchadoRecientementeYParaTi =>
      'Vacía \"Escuchado recientemente\" y \"Para ti\".';

  @override
  String cancionesRecordadas(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 canciones recordadas',
      one: '1 canción recordada',
    );
    return '$_temp0';
  }

  @override
  String get borrarElHistorial => '¿Borrar el historial?';

  @override
  String get inicioDejaDeMostrarEscuchadoRecientement =>
      'Inicio deja de mostrar \"Escuchado recientemente\" y \"Para ti\" hasta que vuelvas a escuchar música. No borra canciones ni descargas.';

  @override
  String get historialBorrado => 'Historial borrado';

  @override
  String get datosDelReproductorDeYoutubeGithub =>
      'Datos del reproductor de YouTube (GitHub)';

  @override
  String get queSeConsultaParaPoderDescifrar =>
      'Qué se consulta para poder descifrar el audio.';

  @override
  String get youtubeCambiaSuReproductorCadaPocos =>
      'YouTube cambia su reproductor cada pocos días. Para seguir descifrando el audio, Kiji baja como mucho cada 6 horas una tabla pública (player_configs.json del proyecto libre zemer-cipher, en GitHub), igual que Echo y Metrolist. GitHub ve esa consulta como una visita a una página; no se manda nada tuyo.';

  @override
  String get pruebasAutomaticasDelExtractor =>
      'Pruebas automáticas del extractor';

  @override
  String get cada12HPruebaLasFormas =>
      'Cada 12 h prueba las formas con canciones de control; solo avisa si fallan todas.';

  @override
  String get alAbrirKijiSiPasaron12 =>
      'Al abrir Kiji (si pasaron 12 h), cada 12 h en la PC y una vez por día en Android (solo con WiFi y batería no baja). Usa 3 canciones de control, nunca tus datos. Solo avisa si no funciona ninguna forma.';

  @override
  String get saludDelExtractor => 'Salud del Extractor';

  @override
  String get comoEstaFuncionandoYoutubeHoy =>
      'Cómo está funcionando YouTube hoy.';

  @override
  String get cuentaDeGoogleOpcional => 'Cuenta de Google (opcional)';

  @override
  String get soloParaCancionesQueYoutubeEntrega =>
      'Solo para canciones que YouTube entrega únicamente a cuentas.';

  @override
  String get iniciarSesion2 => 'iniciar sesion';

  @override
  String get cerrarSesion => 'cerrar sesion';

  @override
  String get sesionIniciada2 => 'Sesión iniciada';

  @override
  String get tocaParaVerOCerrarLa => 'Toca para ver o cerrar la sesión.';

  @override
  String get guardarUnRegistroEnEsteDispositivo =>
      'Guardar un registro en este dispositivo';

  @override
  String get ayudaAEntenderUnaFallaSin =>
      'Ayuda a entender una falla. Sin datos personales, ocupa como mucho 1 MB y nunca sale del dispositivo si tú no lo mandas.';

  @override
  String get ofrecerUnInformeCuandoAlgoFalla =>
      'Ofrecer un informe cuando algo falla';

  @override
  String get kijiPreguntaSiQuieresAvisarAl =>
      'Kiji pregunta si quieres avisar al desarrollador. Nunca manda nada solo.';

  @override
  String get verElRegistroYLosInformes => 'Ver el registro y los informes';

  @override
  String get leerElRegistroDescargarUnInforme =>
      'Leer el registro, descargar un informe (.txt) o mandarlo al desarrollador.';

  @override
  String get herramientasDeDesarrollo => 'Herramientas de desarrollo';

  @override
  String get registroEnVivoExtractorCacheY =>
      'Registro en vivo, extractor, caché y descargas.';

  @override
  String get buscarActualizaciones => 'Buscar actualizaciones';

  @override
  String get unaVezPorDiaPreguntaA =>
      'Una vez por día pregunta a GitHub si hay una versión nueva. Solo la baja si tocas Actualizar.';

  @override
  String get unaVezPorDiaPreguntaA2 =>
      'Una vez por día pregunta a GitHub si hay una versión nueva y te muestra sus novedades. Nunca baja ni instala nada por su cuenta: solo si tocas Actualizar, y después de comprobar el archivo.';

  @override
  String get versionDeKiji => 'Versión de Kiji';

  @override
  String get buscarAhoraYVerLasNovedades => 'Buscar ahora y ver las novedades.';

  @override
  String get buscarAhora => 'buscar ahora';

  @override
  String get importarDesdeOtraApp => 'Importar desde otra app';

  @override
  String get echoMetrolistInnertuneOutertuneM3uExport =>
      'Echo, Metrolist, InnerTune, OuterTune, .m3u, Spotify, Apple Music, Google Takeout y Exportify.';

  @override
  String get playlistsMeGustaEHistorialDe =>
      'Playlists, me gusta e historial de Echo, Metrolist, InnerTune u OuterTune (.backup), .m3u, y los archivos que exportan Spotify, Apple Music, Google Takeout o Exportify. También exportar tus playlists.';

  @override
  String get copiaDeSeguridadDeKiji => 'Copia de seguridad de Kiji';

  @override
  String get copiaDiariaAutomaticaEnDocumentosKiji =>
      'Copia diaria automática en Documentos/Kiji; restaurar con vista previa.';

  @override
  String get copiaAutomaticaApagada => 'Copia automática apagada';

  @override
  String ultima(Object? p0) {
    return 'última: $p0';
  }

  @override
  String get softwareLibreGpl30 => 'Software libre (GPL-3.0).';

  @override
  String canalCompiladaElSoftwareLibreGpl(Object? p0, Object? p1) {
    return 'Canal $p0 · compilada el $p1\nSoftware libre (GPL-3.0). Sin pagos, sin anuncios y sin telemetría.';
  }

  @override
  String get losProyectosLibresEnLosQue =>
      'Los proyectos libres en los que se basa Kiji.';

  @override
  String get temporizadorLaMusicaQuedoEnPausa =>
      'Temporizador: la música quedó en pausa. Que descanses.';

  @override
  String get enUnosMinutos => 'En unos minutos';

  @override
  String get minutos => 'Minutos';

  @override
  String get alTerminarEstaCancion => 'Al terminar esta canción';

  @override
  String get estaCancion => 'Esta canción';

  @override
  String get alTerminarLaCola => 'Al terminar la cola';

  @override
  String get finDeLaCola => 'Fin de la cola';

  @override
  String get hastaUnaCancionDeLaCola => 'Hasta una canción de la cola';

  @override
  String get hastaCancion => 'Hasta canción';

  @override
  String get enUnMomentoExacto => 'En un momento exacto';

  @override
  String get momentoExacto => 'Momento exacto';

  @override
  String get laCancion => 'la canción';

  @override
  String seQuitoDeLaColaEl(Object? p0) {
    return 'Se quitó «$p0» de la cola: el temporizador se apagó.';
  }

  @override
  String get cambioLaCancionElTemporizadorDe =>
      'Cambió la canción: el temporizador de momento exacto se apagó.';

  @override
  String get temporizador => 'Temporizador';

  @override
  String get laMusicaBajaDeAPoco =>
      'La música baja de a poco durante los últimos 30 segundos (o menos, si falta poco) y queda en pausa.';

  @override
  String alTerminar(Object? p0) {
    return 'Al terminar «$p0»';
  }

  @override
  String enElDe(Object? p0, Object? p1) {
    return 'En el $p0 de «$p1»';
  }

  @override
  String get activo => 'ACTIVO';

  @override
  String faltan(Object? p0) {
    return 'Faltan $p0';
  }

  @override
  String get apagarElTemporizador => 'Apagar el temporizador';

  @override
  String get enUnosMinutos2 => 'EN UNOS MINUTOS';

  @override
  String get otroNumeroDeMinutos => 'Otro número de minutos';

  @override
  String get de1A600 => 'De 1 a 600';

  @override
  String get iniciar => 'Iniciar';

  @override
  String get paraHastaUnaCancionEligelaEn =>
      'Para \"hasta una canción\", elígela en la Cola (menú ⋮ → luna).';

  @override
  String get eligeElSegundoDeLaCancion =>
      'Elige el segundo de la canción que suena';

  @override
  String get marcarEnLaOnda => 'Marcar en la onda';

  @override
  String get tocaLaOndaDelReproductorDonde =>
      'Toca la onda del reproductor donde quieres que se pause';

  @override
  String get pausarEnEsteMomento => 'Pausar en este momento';

  @override
  String get eseMomentoYaPasoLaMusica =>
      'Ese momento ya pasó: la música se pausa cuando vuelva ahí (si vuelves atrás o la canción se repite).';

  @override
  String laMusicaSeVaAPausar2(Object? p0, Object? p1) {
    return 'La música se va a pausar en el $p0$p1.';
  }

  @override
  String get tocaLaOndaDondeQuieresQue =>
      'Toca la onda donde quieres que se pause';

  @override
  String get youtubeNoDijoElTamanoDel2 => 'YouTube no dijo el tamaño del audio';

  @override
  String youtubeRechazoElAudioHttpY(Object? p0) {
    return 'YouTube rechazó el audio (HTTP $p0) y no hubo otra URL';
  }

  @override
  String youtubeRechazoElAudioHttp(Object? p0) {
    return 'YouTube rechazó el audio (HTTP $p0)';
  }

  @override
  String get reproduccion2 => 'Reproducción';

  @override
  String get controlesDeLaMusicaQueEsta =>
      'Controles de la música que está sonando';

  @override
  String get sinConexionAInternet => 'Sin conexión a internet.';

  @override
  String get llegasteAlLimiteGratuitoDeGemini =>
      'Llegaste al límite gratuito de Gemini por hoy. Prueba mañana.';

  @override
  String get laClaveNoEsValidaRevisala => 'La clave no es válida. Revisala.';

  @override
  String get googleRechazoLaClaveOEl =>
      'Google rechazó la clave (o el nivel gratuito no está disponible en tu país).';

  @override
  String geminiNoRespondioHttp(Object? p0) {
    return 'Gemini no respondió (HTTP $p0).';
  }

  @override
  String get geminiRespondioAlgoQueKijiNo =>
      'Gemini respondió algo que Kiji no entiende.';

  @override
  String get geminiDevolvioOtraCantidadDeLineas =>
      'Gemini devolvió otra cantidad de líneas. Prueba de nuevo.';

  @override
  String get noSePudoSaberEnQue =>
      'No se pudo saber en qué idioma está la letra.';

  @override
  String laLetraYaEstaEn(Object? p0) {
    return 'La letra ya está en $p0.';
  }

  @override
  String get noSePudoConsultarLaLista =>
      'No se pudo consultar la lista de idiomas (¿sin conexión?).';

  @override
  String todaviaNoHayTraduccionDeA(Object? p0, Object? p1) {
    return 'Todavía no hay traducción de $p0 a $p1.';
  }

  @override
  String get faltaLaClaveDeGeminiConfiguracion =>
      'Falta la clave de Gemini (Configuración → Letras → Traducción).';

  @override
  String get espanol => 'Español';

  @override
  String get ingles => 'Inglés';

  @override
  String get portugues => 'Portugués';

  @override
  String get frances => 'Francés';

  @override
  String get italiano => 'Italiano';

  @override
  String get aleman => 'Alemán';

  @override
  String get neerlandes => 'Neerlandés';

  @override
  String get catalan => 'Catalán';

  @override
  String get polaco => 'Polaco';

  @override
  String get ruso => 'Ruso';

  @override
  String get ucraniano => 'Ucraniano';

  @override
  String get turco => 'Turco';

  @override
  String get arabe => 'Árabe';

  @override
  String get hebreo => 'Hebreo';

  @override
  String get hindi => 'Hindi';

  @override
  String get japones => 'Japonés';

  @override
  String get coreano => 'Coreano';

  @override
  String get chinoSimplificado => 'Chino (simplificado)';

  @override
  String get chinoTradicional => 'Chino (tradicional)';

  @override
  String get indonesio => 'Indonesio';

  @override
  String get vietnamita => 'Vietnamita';

  @override
  String get tailandes => 'Tailandés';

  @override
  String get sueco => 'Sueco';

  @override
  String get danes => 'Danés';

  @override
  String get noruego => 'Noruego';

  @override
  String get fines => 'Finés';

  @override
  String get griego => 'Griego';

  @override
  String get checo => 'Checo';

  @override
  String get rumano => 'Rumano';

  @override
  String get hungaro => 'Húngaro';

  @override
  String get laLetraSeTraduceDentroDe =>
      'La letra se traduce dentro de tu dispositivo. No se envía a nadie y no pierdes anonimato. Solo una vez por idioma se descarga el modelo de traducción (el servidor solo sabe que alguien bajó ese idioma, no qué canción). Es buena para entender la letra, aunque a veces suena literal.';

  @override
  String get tituloArtistaAlbumYDuracion => 'título, artista, álbum y duración';

  @override
  String get tituloArtistaAlbumDuracionEId =>
      'título, artista, álbum, duración e id del video';

  @override
  String get tituloYArtista => 'título y artista';

  @override
  String get idDelVideoOTituloArtista =>
      'id del video, o título, artista y duración';

  @override
  String get tituloArtistaYDuracion => 'título, artista y duración';

  @override
  String get idDelVideoAYoutube => 'id del video (a YouTube)';

  @override
  String get idDelVideoAYoutubeMusic => 'id del video (a YouTube Music)';

  @override
  String get kijiBuscaLaLetraPrimeroEn =>
      'Kiji busca la letra primero en el archivo (sin internet) y después en estas fuentes, en este orden, hasta que una la tenga. Arrastra para cambiar el orden. Solo se busca cuando abres la letra, y cada fuente recibe únicamente lo que dice abajo; nada tuyo.';

  @override
  String get arrastrarParaCambiarElOrden => 'Arrastrar para cambiar el orden';

  @override
  String recibe(Object? p0) {
    return 'Recibe: $p0';
  }

  @override
  String get originalYTraduccionSeVenLinea =>
      'Original y traducción se ven línea por línea (en la letra: ⋮ → Traducir la letra). Cada traducción se guarda para no repetirla.';

  @override
  String get traducirAl => 'Traducir al';

  @override
  String get n1EnTuTelefonoAnonimo => '1 · En tu dispositivo (anónimo)';

  @override
  String get idiomasBajados => 'IDIOMAS BAJADOS';

  @override
  String get ningunoTodaviaSeBajanSolosAvisando =>
      'Ninguno todavía: se bajan solos (avisando el tamaño) la primera vez que traduces.';

  @override
  String get n2ConIaGemini => '2 · Con IA (Gemini)';

  @override
  String get traducirConGemini => 'Traducir con Gemini';

  @override
  String get apagadoAntesDeActivarloVasA =>
      'Apagado. Antes de activarlo vas a ver qué implica.';

  @override
  String get usarGeminiParaTraducir => 'Usar Gemini para traducir';

  @override
  String get siLoApagasSeTraduceEn =>
      'Si lo apagas, se traduce en el dispositivo.';

  @override
  String get pierdesParteDelAnonimatoLasLineas =>
      'Pierdes parte del anonimato: las líneas de la letra se envían a Google, asociadas a tu cuenta de Google (por la clave).';

  @override
  String get enElNivelGratuitoGoogleUsa =>
      'En el nivel gratuito, Google usa ese contenido para mejorar sus productos y personas de Google pueden leerlo (Google dice que lo separa de tu cuenta antes).';

  @override
  String get kijiNoEnviaTuNombreTu =>
      'Kiji NO envía tu nombre, tu historial ni tu biblioteca: solo las líneas de la letra y el idioma de destino.';

  @override
  String get requisitosDeGoogleTener18Anos =>
      'Requisitos de Google: tener 18 años o más. En Europa, Reino Unido y Suiza el nivel gratuito no está permitido para esto.';

  @override
  String get antesDeUsarGemini => 'Antes de usar Gemini';

  @override
  String get queCambiaSiActivasLaTraduccion =>
      'Qué cambia si activas la traducción con Gemini';

  @override
  String get siNoQuieresNadaDeEsto =>
      'Si no quieres nada de esto, la traducción en tu dispositivo sigue disponible y es anónima.';

  @override
  String get entiendoActivar => 'Entiendo, activar';

  @override
  String get mejorNo => 'Mejor no';

  @override
  String get pegaLaClavePrimero => 'Pega la clave primero.';

  @override
  String get noSePudoGuardarLaClave =>
      'No se pudo guardar la clave cifrada en este dispositivo.';

  @override
  String get laClaveAndaGuardadaCifrada => 'La clave anda. Guardada cifrada.';

  @override
  String mientrasTantoPuedesTraducirEnEl(Object? p0) {
    return '$p0 Mientras tanto puedes traducir en el dispositivo.';
  }

  @override
  String get comoConseguirTuClave => 'CÓMO CONSEGUIR TU CLAVE';

  @override
  String get n1EntraAAistudioGoogleCom =>
      '1. Entra a aistudio.google.com con tu cuenta de Google.';

  @override
  String get abrir => 'Abrir';

  @override
  String get n2TocaGetApiKeyCreate =>
      '2. Toca \"Get API key\" → \"Create API key\" (no pide tarjeta).';

  @override
  String get n3CopiaLaClaveYPegala => '3. Copia la clave y pégala aquí abajo.';

  @override
  String get n4TocaProbar => '4. Toca \"Probar\".';

  @override
  String get n5EligeElModeloKijiRecomienda =>
      '5. Elige el modelo (Kiji recomienda el más liviano, Flash-Lite).';

  @override
  String get claveDeGemini => 'Clave de Gemini';

  @override
  String get pegar => 'Pegar';

  @override
  String get probar => 'Probar';

  @override
  String get borrarClave => 'Borrar clave';

  @override
  String get claveBorradaDeEsteDispositivo =>
      'Clave borrada de este dispositivo.';

  @override
  String get modelo => 'Modelo';

  @override
  String modelo2(Object? p0) {
    return 'Modelo: $p0';
  }

  @override
  String noSePudoTraducir(Object? p0) {
    return 'No se pudo traducir: $p0';
  }

  @override
  String paraTraducirDelEnTuTelefono(Object? p0, Object? p1) {
    return 'Para traducir del $p0 en tu dispositivo hace falta bajar $p1 (una sola vez). El servidor solo sabe que alguien bajó ese idioma, no qué canción.';
  }

  @override
  String bajar(Object? p0) {
    return 'Bajar $p0';
  }

  @override
  String get traducirEnElTelefono => 'Traducir en el dispositivo';

  @override
  String get nunca => 'nunca';

  @override
  String get recien => 'recién';

  @override
  String haceMin(Object? p0) {
    return 'hace $p0 min';
  }

  @override
  String kiji(Object? p0) {
    return 'Kiji $p0';
  }

  @override
  String get abrirLaPaginaOficial => 'Abrir la página oficial';

  @override
  String hayUnaVersionNueva(Object? p0) {
    return 'Hay una versión nueva: $p0';
  }

  @override
  String ultimaConsulta(Object? p0) {
    return 'Última consulta: $p0.';
  }

  @override
  String get buscarAhora2 => 'Buscar ahora';

  @override
  String get todaviaNoHayVersionesPublicadas =>
      'Todavía no hay versiones publicadas.';

  @override
  String tienesLaUltimaVersion(Object? p0) {
    return 'Tienes la última versión ($p0).';
  }

  @override
  String get noSePudoConsultarRevisaTu =>
      'No se pudo consultar. Revisa tu conexión.';

  @override
  String get sinTitulo => 'Sin título';

  @override
  String get obtenidoOk => 'obtenido OK';

  @override
  String get enLaPcTodaviaNoSe =>
      'En la PC todavía no se pueden reproducir listas HLS';

  @override
  String get noSePudoLeerLaPagina =>
      'No se pudo leer la página del reproductor incrustado';

  @override
  String get enEsteDispositivoNoSePuede =>
      'En este dispositivo no se puede descifrar (no hay WebView)';

  @override
  String get noSePudoUbicarElReproductor =>
      'No se pudo ubicar el reproductor de YouTube';

  @override
  String youtubeRechazoElPedido(Object? p0) {
    return 'YouTube rechazó el pedido ($p0)';
  }

  @override
  String get youtubeRespondioVacio => 'YouTube respondió vacío';

  @override
  String get sinEstado => 'Sin estado';

  @override
  String get sinFormatosDeAudio => 'sin formatos de audio';

  @override
  String get elFormatoNoTraeUrlNi => 'El formato no trae URL ni firma';

  @override
  String get laFirmaCifradaVinoIncompleta => 'La firma cifrada vino incompleta';

  @override
  String get formatoCifradoEnUnaFormaQue =>
      'Formato cifrado en una forma que no descifra';

  @override
  String get sinRespuesta => 'sin respuesta';

  @override
  String noSePudoDescifrarLaFirma(Object? p0) {
    return 'No se pudo descifrar la firma: $p0';
  }

  @override
  String noSePudoTransformarElParametro(Object? p0) {
    return 'No se pudo transformar el parámetro \"n\": $p0';
  }

  @override
  String get youtubeNoEntregoLaListaHls => 'YouTube no entregó la lista HLS';

  @override
  String get laListaHlsNoTraeAudio => 'La lista HLS no trae audio solo';

  @override
  String get laListaDeAudioHlsVino => 'La lista de audio HLS vino vacía';

  @override
  String unSegmentoHlsNoBajaHttp(Object? p0) {
    return 'Un segmento HLS no baja (HTTP $p0)';
  }

  @override
  String laListaHlsFallo(Object? p0) {
    return 'La lista HLS falló: $p0';
  }

  @override
  String get youtubeSoloDejaBajarElPrimer =>
      'YouTube solo deja bajar el primer minuto (HTTP 403 al final del archivo)';

  @override
  String elAudioNoRespondeHttp(Object? p0) {
    return 'El audio no responde (HTTP $p0)';
  }

  @override
  String elAudioNoResponde(Object? p0) {
    return 'El audio no responde ($p0)';
  }

  @override
  String get audioDirectoSinDescifrar => 'Audio directo, sin descifrar.';

  @override
  String get listaHlsDeSegmentosChicosOtro =>
      'Lista HLS de segmentos chicos (otro servidor que VISIONOS directo). No se guarda en la caché.';

  @override
  String get televisorSimpleDescifraConElSolver =>
      'Televisor simple; descifra con el solver y manda un PO token.';

  @override
  String get comoTvhtml5SimplyPeroPidiendoA =>
      'Como TVHTML5_SIMPLY, pero pidiendo a music.youtube.com.';

  @override
  String get entregaSoloElPrimerMibMedido =>
      'Entrega solo el primer MiB (medido con InnerTubeX, 18/10/2026).';

  @override
  String get youtubeRespondeVolverACargarLa =>
      'YouTube responde \"volver a cargar la página\" (InnerTubeX: solo de prueba).';

  @override
  String get televisorDescifraConElSolver =>
      'Televisor; descifra con el solver.';

  @override
  String get youtubeYaNoLeDaFormatos =>
      'YouTube ya no le da formatos de audio (InnerTubeX: NO_PLAYABLE_STREAM).';

  @override
  String get versionViejaDeAndroidVrDe =>
      'Versión vieja de ANDROID_VR, de control.';

  @override
  String get youtubeYaNoLeDaFormatos2 =>
      'YouTube ya no le da formatos de audio (InnerTubeX: rota).';

  @override
  String get sueleDarSoloElPrimerMinuto => 'Suele dar solo el primer minuto.';

  @override
  String get laWebDeYoutubeMusicDescifra =>
      'La web de YouTube Music; descifra con el solver y manda un PO token.';

  @override
  String get elReproductorIncrustadoUsaElVisitor =>
      'El reproductor incrustado; usa el visitor de la página embed (como InnerTubeX 0.8.4).';

  @override
  String get necesitaUnPoTokenLigadoA =>
      'Necesita un PO token ligado a la página, que Kiji no genera (medido el 18/10/2026).';

  @override
  String get laWebParaCelularesDescifraCon =>
      'La web para celulares; descifra con el solver y manda un PO token.';

  @override
  String get enEsteDispositivoNoHayWebview =>
      'En este dispositivo no hay WebView para descifrar';

  @override
  String get aPlaylist => 'A playlist';

  @override
  String get noSePudoAbrirRevisaTu => 'No se pudo abrir. Revisa tu conexión.';

  @override
  String get canciones3 => 'CANCIONES';

  @override
  String get albumesYSingles => 'ÁLBUMES Y SINGLES';

  @override
  String haceH(Object? p0) {
    return 'hace $p0 h';
  }

  @override
  String ultimaPruebaAutomaticaSePruebaCon(Object? p0, Object? p1) {
    return 'Última prueba automática: $p0. Se prueba con $p1 canciones de control, nunca con tu historial; la prueba pide el último byte del audio para descubrir las formas que cortan al minuto.';
  }

  @override
  String get probarTodasLasFormasAhora => 'Probar todas las formas ahora';

  @override
  String formasRetiradasYoutubeYaNoLas(Object? p0) {
    return 'Formas retiradas (YouTube ya no las permite) · $p0';
  }

  @override
  String falloCon(Object? p0, Object? p1) {
    return 'Falló con $p0: $p1';
  }

  @override
  String get sinProbarTodavia => 'Sin probar todavía';

  @override
  String ultimaVezQueAnduvo(Object? p0) {
    return 'Última vez que anduvo: $p0';
  }

  @override
  String ultimoProblema(Object? p0) {
    return 'Último problema: $p0';
  }

  @override
  String noSePudoInstalar(Object? p0) {
    return 'No se pudo instalar: $p0';
  }

  @override
  String get opcionalYSoloEnLaPc =>
      'Opcional y solo en la PC. Si los motores A y B no pueden con una canción, Kiji puede usar yt-dlp, un programa libre muy conocido. Se baja de su página oficial en GitHub (unos 18 MB), se verifica su huella y se actualiza solo una vez por semana. Nada se baja si no lo pides.';

  @override
  String get instalado => 'Instalado';

  @override
  String get quitarYtDlp => 'Quitar yt-dlp';

  @override
  String get bajarYUsarYtDlp18 => 'Bajar y usar yt-dlp (≈18 MB)';

  @override
  String get artistas => 'Artistas';

  @override
  String get albumes => 'Álbumes';

  @override
  String get misArchivos => 'Mis archivos';

  @override
  String get idiomasDeTraduccion => 'Idiomas para traducir';

  @override
  String get idiomasDeTraduccionNota =>
      'Los que bajaste para traducir letras sin internet.';

  @override
  String get busquedaFrenada =>
      'YouTube no está respondiendo a las búsquedas ahora. Prueba de nuevo en un rato.';

  @override
  String get noSePudoBuscarRevisaTu =>
      'No se pudo buscar. Revisa tu conexión a Internet.';

  @override
  String get recientes => 'RECIENTES';

  @override
  String get quitar => 'Quitar';

  @override
  String get tePuedeGustar => 'Te puede gustar';

  @override
  String get segunLoQueEscuchas => 'según lo que escuchas';

  @override
  String get exploraPorEstilo => 'Explora por estilo';

  @override
  String get generosYAnimosDeYoutubeMusic =>
      'géneros y ánimos de YouTube Music';

  @override
  String get noSePudoReproducirEstaCancion =>
      'No se pudo reproducir esta canción.';

  @override
  String get buscarCancionesArtistas => 'Buscar canciones, artistas...';

  @override
  String get sinResultados => 'Sin resultados';

  @override
  String get buscaEntreTuMusicaGuardadaY =>
      'Busca entre tu música guardada y tus descargas';

  @override
  String get noHayCoincidenciasEnTusArchivos =>
      'No hay coincidencias en tus archivos';

  @override
  String get soloSePuedenDescargarCancionesDe =>
      'Solo se pueden descargar canciones de YouTube.';

  @override
  String get estasSinWifiYElegisteDescargar =>
      'Estás sin WiFi y elegiste descargar solo con WiFi. Puedes cambiarlo en Biblioteca → Descargadas.';

  @override
  String get noHayEspacioSuficienteEnEl =>
      'No hay espacio suficiente en el dispositivo.';

  @override
  String get superariaElLimiteDeEspacioPara =>
      'Superaría el límite de espacio para descargas que elegiste. Puedes cambiarlo o borrar descargas en Biblioteca → Descargadas.';

  @override
  String get enPausa => 'En pausa';

  @override
  String terminoAntesDeTiempoEnS(Object? p0, Object? p1) {
    return 'terminó antes de tiempo en $p0 s de $p1 s';
  }

  @override
  String get caminosAgotados => 'caminos agotados';

  @override
  String elVideoTieneRestriccionOEsta(Object? p0) {
    return '«$p0»: el video tiene restricción o está bloqueado; suena su versión «Canción».';
  }

  @override
  String get elAudioNoSePudoAbrir => 'El audio no se pudo abrir';

  @override
  String sinConexionSeguimosConQueEsta(Object? p0) {
    return 'Sin conexión. Seguimos con «$p0», que está guardada en el dispositivo.';
  }

  @override
  String get sinConexionLaMusicaQuedoEn =>
      'Sin conexión: la música quedó en pausa. Cuando vuelva internet, toca play.';

  @override
  String get pasamosALaSiguiente => 'Pasamos a la siguiente.';

  @override
  String get youtubeNoEstaDejandoReproducirAhora =>
      'YouTube no está dejando reproducir ahora. Prueba en un rato o escucha tu música guardada.';

  @override
  String get cargando => 'Cargando';

  @override
  String get noSePudoReproducirTocaPlay =>
      'No se pudo reproducir. Toca play para probar otra vez.';

  @override
  String descargaDanadaSuenaPorInternet(Object? p0) {
    return 'La descarga de «$p0» está dañada: suena por internet. Puedes descargarla otra vez.';
  }

  @override
  String noSePudoReproducirPasamosA(Object? p0) {
    return 'No se pudo reproducir «$p0». Pasamos a la siguiente.';
  }

  @override
  String get seCortoDuranteLaReproduccion => 'Se cortó durante la reproducción';

  @override
  String get lasCancionesDeEstaColaYa =>
      'Las canciones de esta cola ya no están en el dispositivo.';

  @override
  String yaNoEstaEnElDispositivo(Object? p0) {
    return '«$p0» ya no está en el dispositivo. Pasamos a la siguiente.';
  }

  @override
  String get lasCancionesDeTuUltimaCola =>
      'Las canciones de tu última cola ya no están en el dispositivo.';

  @override
  String get verDescargadas => 'Ver descargadas';

  @override
  String hayUnaVersionNuevaDeKiji(Object? p0) {
    return 'Hay una versión nueva de Kiji ($p0).';
  }

  @override
  String get buenosDias => 'Buenos días';

  @override
  String get buenasTardes => 'Buenas tardes';

  @override
  String get buenasNoches => 'Buenas noches';

  @override
  String get escuchadoRecientemente => 'Escuchado recientemente';

  @override
  String get tusMasEscuchadas => 'Tus más escuchadas';

  @override
  String get calculadoEnTuTelefono => 'calculado en tu dispositivo';

  @override
  String get sinInternet => 'sin internet';

  @override
  String get sigueDondeQuedaste => 'SIGUE DONDE QUEDASTE';

  @override
  String get loQueEscuchesApareceAquiTodo =>
      'Lo que escuches aparece aquí. Todo se calcula en tu dispositivo; nada sale de él.';

  @override
  String get buscarMusica => 'Buscar música';

  @override
  String get tusPlaylists2 => 'Tus playlists';

  @override
  String get nueva2 => '+ Nueva';

  @override
  String get tuBiblioteca => 'TU BIBLIOTECA';

  @override
  String get descargadas2 => 'DESCARGADAS';

  @override
  String get minimizar => 'Minimizar';

  @override
  String get reproduciendoDesde => 'REPRODUCIENDO DESDE';

  @override
  String get escucharSinConexion => 'Escuchar sin conexión';

  @override
  String get descargarDentroDeKiji => 'Descargar dentro de Kiji';

  @override
  String get cancionGuardadaEnElDispositivo =>
      'Canción guardada en el dispositivo';

  @override
  String get yaSuenaSinConexion => 'Ya suena sin conexión';

  @override
  String get comoEstaFuncionandoYoutubeHoy2 =>
      'Cómo está funcionando YouTube hoy';

  @override
  String get descargadaSuenaSinConexion => 'Descargada: suena sin conexión';

  @override
  String get repetirApagado => 'Repetir: apagado';

  @override
  String get repetirTodaLaCola => 'Repetir: toda la cola';

  @override
  String get repetirEstaCancion => 'Repetir: esta canción';

  @override
  String get aleatorioApagado => 'Aleatorio: apagado';

  @override
  String get anterior => 'Anterior';

  @override
  String get siguiente => 'Siguiente';

  @override
  String get letra => 'Letra';

  @override
  String temporizadorActivo(Object? p0) {
    return 'Temporizador activo: $p0';
  }

  @override
  String get momento => 'Momento';

  @override
  String get guardarEsteMomento => 'Guardar este momento';

  @override
  String get tusListas => 'TUS LISTAS';

  @override
  String get tusPlaylistsVanAAparecerAqui =>
      'Tus playlists van a aparecer aquí.';

  @override
  String get sinUsarTodavia => 'Sin usar todavía';

  @override
  String get saludDelExtractor2 => 'SALUD DEL EXTRACTOR';

  @override
  String get buscarCancionesArtistas2 => 'Buscar canciones, artistas…';

  @override
  String get aContinuacion => 'A continuación';

  @override
  String volumen(Object? p0) {
    return 'Volumen $p0 %';
  }

  @override
  String get temporizadorActivo2 => 'Temporizador activo';

  @override
  String get mostrarLaCola => 'Mostrar la cola';

  @override
  String get guardarPlaylist => 'Guardar playlist';

  @override
  String seGuardo(Object? p0) {
    return 'Se guardó «$p0»';
  }

  @override
  String get noSePudoGuardarElArchivo => 'No se pudo guardar el archivo.';

  @override
  String get progresoDeLaCancion => 'Progreso de la canción';

  @override
  String get pausaDelTemporizador => 'Pausa del temporizador';

  @override
  String get sinSesion => 'Sin sesión';

  @override
  String get kijiFuncionaSinCuenta =>
      'Kiji funciona entero sin cuenta. Iniciar sesión es opcional y solo sirve para las canciones que YouTube entrega únicamente a cuentas (por ejemplo, con restricción de edad).';

  @override
  String get todaviaNoHayCopias => 'Todavía no hay copias.';

  @override
  String get copiaHecha => 'Copia hecha';

  @override
  String nCancionesDescargadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones descargadas',
      one: '1 canción descargada',
    );
    return '$_temp0';
  }

  @override
  String bajandoNCanciones(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bajando $count canciones',
      one: 'Bajando 1 canción',
    );
    return '$_temp0';
  }

  @override
  String hoyA(Object? time) {
    return 'hoy $time';
  }

  @override
  String ayerA(Object? time) {
    return 'ayer $time';
  }

  @override
  String get noEsUnaImagenQueKijiPuedaLeer =>
      'No es una imagen que Kiji pueda leer';

  @override
  String get elArchivoNoTieneUnaLetra =>
      'El archivo no tiene una letra que Kiji entienda';

  @override
  String get puedesBuscarOtraVersionSufijo => ' Puedes buscar otra versión.';

  @override
  String get oBuscaOtraVersionSufijo => ' o busca otra versión';

  @override
  String get unTamanoDesconocido => 'un tamaño desconocido';

  @override
  String get noSePudoSaberElEspacioLibre =>
      'No se pudo saber cuánto espacio libre queda.';

  @override
  String get listoYaEstaDescargada => '¡Listo! Ya está descargada.';

  @override
  String get reintentarIgual => 'Reintentar igual';

  @override
  String get noQuedaNingunaConError => 'No queda ninguna con error. 🎉';

  @override
  String get falloLaDescarga => 'Falló la descarga';

  @override
  String get enCola => 'En cola';

  @override
  String bytesDe(Object? done, Object? total) {
    return '$done de $total';
  }

  @override
  String get todaviaNoDescargasteNada => 'Todavía no descargaste nada';

  @override
  String nCanciones(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get sinLimite => 'Sin límite';

  @override
  String get lasBandasAparecenCuandoSuena =>
      'Las bandas aparecen cuando empieza a sonar algo.';

  @override
  String get cortaAntesDelFinal =>
      'Corta antes del final (HTTP 403 en el último byte)';

  @override
  String cancionesNormalesFormas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Canciones normales: ✓ $count formas funcionando',
      one: 'Canciones normales: ✓ 1 forma funcionando',
    );
    return '$_temp0';
  }

  @override
  String haceNDias(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String anduvoCon(Object? song, Object? ms) {
    return 'Anduvo con $song ($ms ms)';
  }

  @override
  String get ytDlpListo =>
      'yt-dlp listo y verificado. Se usa solo si los motores A y B fallan.';

  @override
  String haceNHoras(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String get sinConexionMinuscula => 'sin conexión';

  @override
  String get ytDlpTardoDemasiado => 'yt-dlp tardó demasiado';

  @override
  String ytDlpFallo(Object? error) {
    return 'yt-dlp falló ($error)';
  }

  @override
  String get ytDlpRespondioAlgoRaro => 'yt-dlp respondió algo raro';

  @override
  String get ytDlpNoDioUrl => 'yt-dlp no dio URL';

  @override
  String get falloEstaForma => 'Falló esta forma';

  @override
  String get googleTakeoutCsv => 'Google Takeout de YouTube Music (.csv)';

  @override
  String noSePudoBuscarLaLetraPorque(Object? reason) {
    return 'No se pudo buscar la letra ($reason). Prueba de nuevo en un rato.';
  }

  @override
  String get quitarLaTraduccion => 'Quitar la traducción';

  @override
  String get elegirLaFuente => 'Elegir la fuente';

  @override
  String get sinDesfase => 'Sin desfase';

  @override
  String get tocaLasLineasQueQuieresCompartir =>
      'Toca las líneas que quieres compartir';

  @override
  String nLineasElegidas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas elegidas',
      one: '1 línea elegida',
    );
    return '$_temp0';
  }

  @override
  String preguntandoALasFuentes(Object? pending) {
    return 'Preguntando a las fuentes… ($pending)';
  }

  @override
  String get enUso => 'En uso';

  @override
  String momentoDesde(Object? title, Object? artist, Object? at) {
    return '«$title» de $artist, desde el $at';
  }

  @override
  String tramoGuardado(Object? from, Object? to) {
    return 'Tramo guardado: $from–$to';
  }

  @override
  String get playlistSinNombre => 'Playlist sin nombre';

  @override
  String get yaEstanTodasDescargadas => 'Ya están todas descargadas.';

  @override
  String get espacioLibreDesconocido => 'Espacio libre: desconocido.';

  @override
  String nDescargadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargadas',
      one: '1 descargada',
    );
    return '$_temp0';
  }

  @override
  String nFallaron(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fallaron',
      one: '1 falló',
    );
    return '$_temp0';
  }

  @override
  String conErrorSufijo(Object? count) {
    return ' ($count con error)';
  }

  @override
  String yaEstabaEn(Object? name) {
    return 'Ya estaba en «$name»';
  }

  @override
  String get laColaEstaVacia => 'La cola está vacía';

  @override
  String get esLaUltimaCancionDeLaCola => 'Es la última canción de la cola';

  @override
  String despuesDeEstaN(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones después de esta',
      one: '1 canción después de esta',
    );
    return '$_temp0';
  }

  @override
  String get quitarLaPausaProgramada => 'Quitar la pausa programada';

  @override
  String get conUnEnlaceDeSongLink =>
      'Con un enlace de song.link que abre en cualquier app de música';

  @override
  String elRegistroGuardadoOcupa(Object? size) {
    return 'El registro guardado ocupa $size. No tiene tu nombre, tus cuentas, claves ni direcciones de internet. Solo sale del dispositivo si tú lo mandas.';
  }

  @override
  String nSegundos(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get todasPrendidas => 'Todas prendidas.';

  @override
  String nApagadas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apagadas.',
      one: '1 apagada.',
    );
    return '$_temp0';
  }

  @override
  String get conGemini => 'con IA (Beta)';

  @override
  String get privacidadActualizaciones =>
      'Si \"Buscar actualizaciones\" está prendido, una vez por día Kiji le pide a GitHub cuál es la última versión publicada. GitHub ve esa consulta como una visita a una página (tu IP y que es Kiji); no se manda nada tuyo. Si tocas Actualizar, el archivo se baja de GitHub igual que desde la página. Se apaga en Configuración → Actualizaciones.';

  @override
  String get soloParaCancionesConCuenta =>
      'Solo para canciones que YouTube entrega únicamente a cuentas.';

  @override
  String get todaviaSinCopias => 'todavía sin copias';

  @override
  String get yaPasoPausaCuandoVuelva => 'Ya pasó: pausa cuando vuelva ahí';

  @override
  String get esperandoEsaCancion => 'Esperando esa canción';

  @override
  String deDuracion(Object? duration) {
    return 'de $duration';
  }

  @override
  String get cuandoVuelvaAhiSufijo => ' (cuando vuelva ahí)';

  @override
  String get motorYModelosDeFirefox =>
      'Motor y modelos de Firefox Translations (Mozilla, licencia MPL-2.0).';

  @override
  String get activadoPierdesAnonimato =>
      'Activado. Pierdes parte del anonimato al usarlo.';

  @override
  String get laClaveAndaSinModelos =>
      'La clave anda, pero no hay modelos de texto.';

  @override
  String get claveGuardadaPegaOtra =>
      'Clave guardada (pega otra para cambiarla)';

  @override
  String get estaVersionNoTraeNotas => 'Esta versión no trae notas.';

  @override
  String get todaviaNoSeConsulto => 'Todavía no se consultó.';

  @override
  String get noSePuedeReproducir => 'no se puede reproducir';

  @override
  String get youtubeNoDejaProbarMotorC =>
      'YouTube no está dejando reproducir ahora. Puedes probar el motor C (yt-dlp) en Configuración → Salud del Extractor.';

  @override
  String get quitarDeMeGusta => 'Quitar de me gusta';

  @override
  String get aleatorioActivado => 'Aleatorio: activado';

  @override
  String youtubeFuncionaNFormas(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'YouTube funciona ($count formas)',
      one: 'YouTube funciona (1 forma)',
    );
    return '$_temp0';
  }

  @override
  String get youtubeConProblemas => 'YouTube con problemas';

  @override
  String get ocultarLaCola => 'Ocultar la cola';

  @override
  String hayVersionNuevaPunto(Object? version) {
    return 'Hay una versión nueva: $version.';
  }

  @override
  String get informeDeKijiPlayer => 'Informe de Kiji Player';

  @override
  String informeVersion(Object? version) {
    return 'Versión: $version';
  }

  @override
  String informeSistema(Object? system) {
    return 'Sistema: $system';
  }

  @override
  String informeFecha(Object? date) {
    return 'Fecha: $date';
  }

  @override
  String informeQuePaso(Object? summary) {
    return 'Qué pasó: $summary';
  }

  @override
  String informeDonde(Object? where) {
    return 'Dónde: $where';
  }

  @override
  String informeDetalle(Object? detail) {
    return 'Detalle: $detail';
  }

  @override
  String get informePila => 'Pila:';

  @override
  String informeRegistro(Object? count) {
    return 'Registro (últimas $count líneas, sin datos personales):';
  }

  @override
  String get informeDeKiji => 'Informe de Kiji';

  @override
  String informeError(Object? summary) {
    return 'Error: $summary';
  }

  @override
  String get laPantalla => 'la pantalla';

  @override
  String seBorranNDelDispositivo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se borran $count canciones del dispositivo. No se quitan de tu cola: vuelven a sonar desde internet.',
      one: 'Se borra 1 canción del dispositivo. No se quita de tu cola: vuelve a sonar desde internet.',
    );
    return '$_temp0';
  }

  @override
  String get cable => 'Cable';

  @override
  String perfilDe(Object? profile) {
    return 'PERFIL: $profile';
  }

  @override
  String ahoraLinea(Object? line) {
    return 'Ahora: $line';
  }

  @override
  String get desfijar => 'Desfijar';

  @override
  String get vacio => 'Vacío.';

  @override
  String get no => 'No';

  @override
  String nMin(Object? minutes) {
    return '$minutes min';
  }

  @override
  String get recomendadoSufijo => ' (recomendado)';

  @override
  String get album => 'Álbum';

  @override
  String get probando => 'Probando…';

  @override
  String get idioma => 'Idioma';

  @override
  String get idiomaDescripcion =>
      'Sistema, español o inglés. Cambia al instante.';

  @override
  String get idiomaDelSistema => 'Sistema';

  @override
  String get bienvenidaSaltar => 'Saltar';

  @override
  String get bienvenidaSiguiente => 'Siguiente';

  @override
  String get bienvenidaEmpezar => 'Empezar';

  @override
  String get bienvenidaSilenciar => 'Silenciar';

  @override
  String get bienvenidaActivarSonido => 'Activar el sonido';

  @override
  String get bienvenidaHola => 'Hola';

  @override
  String get bienvenidaSoyKiji => 'Esto es Kiji, tu reproductor de música.';

  @override
  String get bienvenidaEligeTuIdioma => 'Elige tu idioma';

  @override
  String get bienvenidaQueEsKiji => 'Qué es Kiji';

  @override
  String get bienvenidaQueEsKijiNota =>
      'Un reproductor libre, para Android y Windows.';

  @override
  String get bienvenidaTarjeta1Titulo =>
      'Sin anuncios, sin pagos y sin rastreo';

  @override
  String get bienvenidaTarjeta1Texto =>
      'Nada que comprar, nada que te siga. Solo música.';

  @override
  String get bienvenidaTarjeta2Titulo => 'YouTube Music y tu música';

  @override
  String get bienvenidaTarjeta2Texto =>
      'Busca en YouTube Music sin cuenta y escucha también los archivos de tu dispositivo, todo en un solo lugar.';

  @override
  String get bienvenidaTarjeta3Titulo => 'Letras, descargas y temporizador';

  @override
  String get bienvenidaTarjeta3Texto =>
      'Letras sincronizadas (y traducidas), canciones para escuchar sin conexión y un temporizador para dormir.';

  @override
  String get bienvenidaHistoriaTitulo => 'La historia';

  @override
  String get bienvenidaHistoria1 =>
      'Kiji es un proyecto independiente. Nació de algo simple: querer escuchar música tranquilo, sin anuncios que interrumpan y sin tener que pagar ni crear una cuenta.';

  @override
  String get bienvenidaHistoria2 =>
      'Es software libre, con licencia GPL-3.0: el código está abierto para que cualquiera lo lea, lo mejore o aprenda de él.';

  @override
  String get bienvenidaHistoria3 =>
      'Kiji se programa con ayuda de inteligencia artificial, y cada cambio lo revisa y aprueba una persona antes de llegar a ti.';

  @override
  String get bienvenidaHistoria4 =>
      'Gracias a Echo Music y a Metrolist: Kiji aprende mucho de su trabajo libre.';

  @override
  String get bienvenidaAjustaATuGusto => 'A tu gusto';

  @override
  String get bienvenidaOpcionalNota =>
      'Todo esto es opcional. Si no tocas nada, Kiji funciona igual de bien.';

  @override
  String get bienvenidaTraducirLetrasAl => 'Traducir las letras al';

  @override
  String get bienvenidaCalidad => 'Mejor calidad con datos móviles';

  @override
  String get bienvenidaCalidadMejor => 'Siempre la mejor calidad disponible.';

  @override
  String get bienvenidaCalidadAhorro =>
      'Con datos móviles, calidad baja (unas 4 veces menos datos). Con WiFi, la mejor.';

  @override
  String get bienvenidaAhorroDeDatos => 'Descargar solo con WiFi';

  @override
  String get bienvenidaAhorroDeDatosTexto =>
      'Las descargas no usan tus datos móviles.';

  @override
  String get bienvenidaSeCambiaEnConfiguracion =>
      'Se puede cambiar después en Configuración.';

  @override
  String get bienvenidaKijiNoRecopilaNada => 'Kiji no recopila nada';

  @override
  String get bienvenidaPrivacidadTexto =>
      'Sin estadísticas de uso, sin anuncios y sin cuentas obligatorias. Tu música, tu historial y tus ajustes se quedan en este dispositivo.';

  @override
  String bienvenidaPaginaDe(Object? page, Object? total) {
    return 'Página $page de $total';
  }

  @override
  String get verBienvenidaOtraVez => 'Ver bienvenida otra vez';

  @override
  String get verBienvenidaOtraVezTexto => 'Las pantallas del primer inicio.';

  @override
  String get traducirLaLetra => 'Traducir la letra';

  @override
  String get traduccionEnElTelefono => 'Traducción en el dispositivo';

  @override
  String get traduccionEnElTelefonoTexto =>
      'Privada: se hace en tu dispositivo y, después de bajar el idioma, sin internet.';

  @override
  String get traduccionConIa => 'Traducción con IA';

  @override
  String get traduccionConIaTexto =>
      'Usa Gemini de Google y tu clave. Las líneas de la letra salen del dispositivo.';

  @override
  String get traduccionConIaPreparar =>
      'Primero hay que activarla y poner tu clave.';

  @override
  String get beta => 'Beta';

  @override
  String get ajustesDeTraduccion => 'Ajustes de traducción';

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
      other: '$count me gusta',
      one: '1 me gusta',
    );
    return '$_temp0';
  }

  @override
  String unoYOtro(String a, String b) {
    return '$a y $b';
  }

  @override
  String get copiaArticuloDiaRelativo => 'de ';

  @override
  String get copiaArticuloFecha => 'del ';

  @override
  String get formatoDeHora => 'Formato de hora';

  @override
  String get formatoDeHoraDescripcion =>
      '12 o 24 horas; de fábrica, el del sistema';

  @override
  String horaDelSistema(String ejemplo) {
    return 'Según el sistema ($ejemplo)';
  }

  @override
  String hora12(String ejemplo) {
    return '12 horas ($ejemplo)';
  }

  @override
  String hora24(String ejemplo) {
    return '24 horas ($ejemplo)';
  }

  @override
  String get descargarLoQueMeGusta => 'Descargar lo que me gusta';

  @override
  String get descargarLoQueMeGustaDescripcion =>
      'Al dar me gusta a una canción de YouTube, se baja sola para escucharla sin conexión. Respeta \"solo con WiFi\".';

  @override
  String nEsperandoParaBajarse(int n, String motivo) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones esperan para bajarse: $motivo',
      one: '1 canción espera para bajarse: $motivo',
    );
    return '$_temp0';
  }

  @override
  String nBajandoseSolas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones por bajarse',
      one: '1 canción por bajarse',
    );
    return '$_temp0';
  }

  @override
  String get tambienLasQueYaTeGustan => '¿También las que ya te gustan?';

  @override
  String tambienLasQueYaTeGustanTexto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Hay $n canciones de YouTube con me gusta que todavía no están descargadas.',
      one: 'Hay 1 canción de YouTube con me gusta que todavía no está descargada.',
    );
    return '$_temp0';
  }

  @override
  String get soloLasNuevas => 'Solo las nuevas';

  @override
  String tambienEsasN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bajar también esas $n',
      one: 'Bajar también esa',
    );
    return '$_temp0';
  }

  @override
  String get novedadesDeEstaVersion => 'Novedades de esta versión';

  @override
  String novedadesDeEstaVersionDescripcion(String version) {
    return 'Lo que cambió en Kiji $version';
  }

  @override
  String get estaVersionNoTraeNovedades =>
      'Esta versión no trae una lista de novedades.';

  @override
  String get menuLetraLeer => 'Leer';

  @override
  String get menuLetraAjustar => 'Ajustar y compartir';

  @override
  String get menuLetraSincronizar => 'Sincronizar';

  @override
  String get menuLetraBuscarOtra => 'Buscar otra';

  @override
  String get menuLetraImportar => 'Importar .lrc';

  @override
  String get menuLetraElegirFuente => 'Elegir fuente';

  @override
  String get tamanoDeLasLetras => 'Tamaño de las letras';

  @override
  String get tamanoDeLasLetrasDescripcion =>
      'Qué tan grande se ve la letra de las canciones';

  @override
  String get tamanoChico => 'Chico';

  @override
  String get tamanoNormal => 'Normal';

  @override
  String get tamanoGrande => 'Grande';

  @override
  String nSeleccionadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seleccionadas',
      one: '1 seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get seleccionarTodas => 'Seleccionar todas';

  @override
  String get quitarSeleccion => 'Quitar la selección';

  @override
  String get seleccionAPlaylist => 'A playlist';

  @override
  String get seleccionDescargar => 'Descargar';

  @override
  String get seleccionAContinuacion => 'A continuación';

  @override
  String get seleccionAlFinal => 'Al final';

  @override
  String get seleccionMas => 'Más';

  @override
  String get seleccionQuitar => 'Quitar';

  @override
  String get seleccionBorrarDescargas => 'Borrar descargas';

  @override
  String nSuenanDespues(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones suenan después de esta',
      one: '1 canción suena después de esta',
    );
    return '$_temp0';
  }

  @override
  String nAlFinalDeLaCola(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se agregaron $n canciones al final de la cola',
      one: 'Se agregó 1 canción al final de la cola',
    );
    return '$_temp0';
  }

  @override
  String descargarNCanciones(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Descargar $n canciones?',
      one: '¿Descargar 1 canción?',
    );
    return '$_temp0';
  }

  @override
  String get descargarNCancionesTexto =>
      'Se bajan de a dos, en segundo plano. Si falta el WiFi (con \"solo con WiFi\") o el espacio, esperan y siguen solas.';

  @override
  String nSeSaltean(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ya estaban descargadas o no son de YouTube: se saltean.',
      one: '1 ya estaba descargada o no es de YouTube: se saltea.',
    );
    return '$_temp0';
  }

  @override
  String get nadaParaDescargar => 'Ya están descargadas o no son de YouTube.';

  @override
  String nPorBajarse(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n canciones en camino',
      one: '1 canción en camino',
    );
    return '$_temp0';
  }

  @override
  String nQuitadasDeLaPlaylist(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se quitaron $n canciones',
      one: 'Se quitó 1 canción',
    );
    return '$_temp0';
  }

  @override
  String borrarNDescargas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¿Borrar $n descargas?',
      one: '¿Borrar 1 descarga?',
    );
    return '$_temp0';
  }

  @override
  String get borrarNDescargasTexto =>
      'Se borra solo el audio guardado en Kiji; las canciones siguen en tus playlists y se pueden volver a bajar. Tus archivos de música no se tocan.';

  @override
  String nDescargasBorradas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se borraron $n descargas',
      one: 'Se borró 1 descarga',
    );
    return '$_temp0';
  }

  @override
  String get tema => 'Tema';

  @override
  String get temaDescripcion => 'Oscuro, más oscuro (negro puro) o claro';

  @override
  String get temaOscuro => 'Oscuro';

  @override
  String get temaMasOscuro => 'Más oscuro (negro puro)';

  @override
  String get temaClaro => 'Claro';

  @override
  String get colorDeAcento => 'Color de acento';

  @override
  String get colorDeAcentoDescripcion =>
      'El degradado de los botones, la onda y lo elegido';

  @override
  String get acentoNocturne => 'Nocturne (violeta y cian)';

  @override
  String get acentoAurora => 'Aurora (verde y violeta)';

  @override
  String get acentoEmber => 'Brasa (naranja y rosa)';

  @override
  String get acentoMint => 'Menta (verde y celeste)';

  @override
  String get acentoOcean => 'Océano (azul y cian)';

  @override
  String get tipografia => 'Tipografía';

  @override
  String get tipografiaDescripcion =>
      'La del estilo (Space Grotesk en Nocturne, Inter en Grafito, Newsreader e Inter en Papel), una de las incluidas en Kiji o la del sistema';

  @override
  String get tipografiaKiji => 'La del estilo';

  @override
  String get tipografiaSistema => 'La del sistema';

  @override
  String nEmpiezanASonar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'No sonaba nada: empiezan a sonar $n canciones',
      one: 'No sonaba nada: empieza a sonar 1 canción',
    );
    return '$_temp0';
  }

  @override
  String get seccionPc => 'En la PC';

  @override
  String get alCerrarLaVentana => 'Al cerrar la ventana';

  @override
  String get alCerrarDescripcion =>
      'Seguir sonando en la bandeja del sistema o cerrar Kiji del todo';

  @override
  String get alCerrarPreguntar => 'Preguntar';

  @override
  String get alCerrarBandeja => 'Minimizar a la bandeja';

  @override
  String get alCerrarSalir => 'Salir de Kiji';

  @override
  String get cerrarDialogoTitulo => '¿Qué hace la ✕?';

  @override
  String get cerrarDialogoTexto =>
      'Kiji puede seguir sonando en la bandeja del sistema, junto al reloj, o cerrarse del todo. Puedes cambiarlo en Configuración → En la PC.';

  @override
  String get bandejaAbrir => 'Abrir Kiji';

  @override
  String get bandejaSalir => 'Salir';

  @override
  String get atajosGlobales => 'Atajos globales';

  @override
  String get atajosGlobalesDescripcion =>
      'Controlan la música aunque Kiji no esté al frente o esté en la bandeja';

  @override
  String get atajoPlayPausa => 'Reproducir o pausar';

  @override
  String get atajoSiguiente => 'Canción siguiente';

  @override
  String get atajoAnterior => 'Canción anterior';

  @override
  String get atajoSinAsignar => 'Sin asignar';

  @override
  String get atajoGrabar =>
      'Presiona la combinación, con Ctrl, Alt, Shift o Win';

  @override
  String get atajoNecesitaModificador =>
      'Tiene que llevar Ctrl, Alt, Shift o Win (o ser una tecla F)';

  @override
  String get atajoEnUso => 'Ese atajo ya lo usa otra acción';

  @override
  String get atajosDeFabrica => 'Volver a los de fábrica';

  @override
  String get atajosAviso =>
      'Si otro programa ya usa la misma combinación, en Kiji no va a funcionar: elige otra.';

  @override
  String get controlesDeWindows => 'Controles multimedia de Windows';

  @override
  String get controlesDeWindowsDescripcion =>
      'La canción aparece en el control de volumen y la pantalla de bloqueo; las teclas multimedia funcionan siempre';

  @override
  String get teclaEspacio => 'Espacio';

  @override
  String get atajoOcupado => 'Otro programa ya usa este atajo: elige otro';

  @override
  String get modoAltoRendimiento => 'Modo alto rendimiento';

  @override
  String get modoAltoRendimientoDescripcion =>
      'Animaciones a la máxima frecuencia de la pantalla, más partículas, desenfoques reales y colores más intensos. Gasta más batería.';

  @override
  String get modoAltoRendimientoGamaBaja =>
      'Este equipo es de gama baja: te conviene dejarlo apagado.';

  @override
  String modoAltoRendimientoPantalla(int hz) {
    return 'Tu pantalla llega a $hz Hz.';
  }

  @override
  String get modoAltoRendimientoConfirmar => '¿Prenderlo igual?';

  @override
  String get modoAltoRendimientoConfirmarTexto =>
      'En este equipo puede ir más lento y gastar más batería. Puedes apagarlo cuando quieras.';

  @override
  String get prenderIgual => 'Prender igual';

  @override
  String get bateriaTitulo => 'Música sin cortes en segundo plano';

  @override
  String get bateriaExplicacion =>
      'Con la pantalla apagada, Android puede frenar a Kiji para ahorrar batería y la música se corta (pasa mucho en Motorola, Xiaomi y Samsung). Si lo permites, Android deja a Kiji seguir sonando. Puedes cambiarlo cuando quieras en Configuración → Reproductor y audio.';

  @override
  String get bateriaPermitir => 'Permitir';

  @override
  String get bateriaActiva =>
      'Listo: Android no frena a Kiji en segundo plano.';

  @override
  String get bateriaPendiente =>
      'Android puede frenar a Kiji con la pantalla apagada. Toca para permitir que siga sonando.';

  @override
  String get buscarEnLaPlaylist => 'Buscar en la playlist';

  @override
  String get borrarBusqueda => 'Borrar la búsqueda';

  @override
  String get estilo => 'Estilo';

  @override
  String get estiloDescripcion => 'Las mismas funciones con otro aspecto';

  @override
  String get estiloPregunta => '¿Cómo quieres que se vea Kiji?';

  @override
  String get estiloPreguntaTexto =>
      'Las funciones son las mismas; solo cambia el aspecto. Puedes cambiarlo cuando quieras en Configuración → Apariencia.';

  @override
  String get estiloNocturne => 'Nocturne';

  @override
  String get estiloNocturneFrase =>
      'Oscuro, con vidrio, brillos y la aurora del color de cada canción.';

  @override
  String get estiloGrafito => 'Grafito';

  @override
  String get estiloGrafitoFrase =>
      'Vidrio de museo: blanco y negro, grises y transparencias.';

  @override
  String get estiloPapel => 'Papel';

  @override
  String get estiloPapelFrase => 'Claro y tranquilo, como leer un libro.';

  @override
  String get estiloMarea => 'Marea';

  @override
  String get estiloMareaFrase =>
      'Mar de noche: azul profundo, turquesa y vidrio.';

  @override
  String get estiloRecorte => 'Recorte';

  @override
  String get estiloRecorteFrase =>
      'Collage de papel: crema, tinta negra y un rojo vivo.';

  @override
  String get estiloConsola => 'Consola';

  @override
  String get estiloConsolaFrase =>
      'Una terminal: negro, verde fósforo y letra de máquina.';

  @override
  String get estiloTocadiscos => 'Tocadiscos';

  @override
  String get estiloTocadiscosFrase =>
      'Madera, ámbar y la portada girando como un vinilo.';

  @override
  String continuarConEstilo(String estilo) {
    return 'Continuar con $estilo';
  }

  @override
  String get soloEnNocturne => 'Solo en el estilo Nocturne';

  @override
  String get alineacionDeLaLetra => 'Alineación';

  @override
  String get alinearIzquierda => 'Izquierda';

  @override
  String get alinearCentro => 'Centrada';

  @override
  String get sincroniaDeLaLetra => 'Sincronía';

  @override
  String get ajustesDeLaLetra => 'AJUSTES DE LA LETRA';

  @override
  String get calculadoEnEstaPc => 'calculado en esta PC';

  @override
  String vecesEscuchada(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: '1 vez',
    );
    return '$_temp0';
  }

  @override
  String puestoN(int n) {
    return 'Puesto $n';
  }

  @override
  String get disenoDeLaLetra => 'Diseño';

  @override
  String get disenoAutomatico => 'Automático';

  @override
  String get disenoUnaColumna => 'Una columna';

  @override
  String get disenoDosColumnas => 'Dos columnas';

  @override
  String get modoDelPanel => 'Vista';

  @override
  String get panelCompleto => 'Completo';

  @override
  String get panelSimple => 'Simple';

  @override
  String get panelEscaparate => 'Escaparate';

  @override
  String cambiarVistaDeLaLetra(String modo) {
    return 'Cambiar la vista: $modo';
  }

  @override
  String get mostrarMarcaKiji => 'Mostrar marca Kiji';

  @override
  String get mostrarMarcaKijiDescripcion =>
      'Un logo chico en una esquina del escaparate';

  @override
  String get descargasYAlmacenamiento => 'Descargas y almacenamiento';

  @override
  String get privacidadYDatos => 'Privacidad y datos';

  @override
  String get seccionAparienciaDescripcion =>
      'Estilo, tema, colores, letra, idioma y animaciones';

  @override
  String get seccionReproductorDescripcion =>
      'Ecualizador, transición, Bluetooth y batería';

  @override
  String get seccionLetrasDescripcion =>
      'Tamaño, fuentes y traducción de las letras';

  @override
  String get seccionDescargasDescripcion =>
      'Descargas, caché, espacio, datos móviles y música local';

  @override
  String get seccionPcDescripcion =>
      'Bandeja, atajos globales y controles de Windows';

  @override
  String get seccionPrivacidadDescripcion =>
      'Qué guarda Kiji, historial, copias, registros y cuenta';

  @override
  String get seccionAcercaDescripcion =>
      'Versión, novedades, actualizaciones y créditos';

  @override
  String get seccionDevDescripcion => 'Herramientas de Kiji Dev';

  @override
  String get disenoDeLaLetraDescripcion =>
      'Una o dos columnas (automático: dos en la PC y en horizontal)';

  @override
  String get modoDelPanelDescripcion =>
      'Completo, Simple o Escaparate (para grabar y compartir)';

  @override
  String get queHayDeNuevo => 'Qué hay de nuevo';

  @override
  String get queHayDeNuevoSubtitulo =>
      'Lo que trae Kiji 0.7, en pocas palabras.';

  @override
  String get queHayDeNuevoDescripcion =>
      'Lo nuevo de esta versión, en tarjetas';

  @override
  String get empezar => 'Empezar';

  @override
  String get nuevoEstilosTitulo => 'Tres estilos';

  @override
  String get nuevoEstilosTexto =>
      'Nocturne, Grafito y Papel: las mismas funciones con otro aspecto. Se cambia en Configuración → Apariencia.';

  @override
  String get nuevoOndaTitulo => 'La onda en vivo';

  @override
  String get nuevoOndaTexto =>
      'Con el alto rendimiento, la onda del reproductor salta con el volumen real de la canción, sin usar el micrófono.';

  @override
  String get nuevoLetrasTitulo => 'Letras a tu manera';

  @override
  String get nuevoLetrasTexto =>
      'Tres vistas (Completo, Simple y Escaparate) y dos columnas en la PC y con el teléfono en horizontal.';

  @override
  String get nuevoBluetoothTitulo => 'La música sigue con el Bluetooth';

  @override
  String get nuevoBluetoothTexto =>
      'Si los auriculares se desconectan un momento, Kiji espera y retoma sola. Nunca suena por el parlante sin que lo pidas.';

  @override
  String get nuevoAleatorioTitulo => 'Aleatorio de verdad';

  @override
  String get nuevoAleatorioTexto =>
      'La cola muestra el orden real en que van a sonar las canciones.';

  @override
  String get nuevoBuscarPlaylistTitulo => 'Buscar dentro de una playlist';

  @override
  String get nuevoBuscarPlaylistTexto =>
      'Cada playlist tiene su buscador, para encontrar una canción sin bajar toda la lista.';

  @override
  String get nuevoMasEscuchadasTitulo => 'Tus más escuchadas';

  @override
  String get nuevoMasEscuchadasTexto =>
      'Un top en Inicio con cuántas veces escuchaste cada una, calculado en tu equipo.';

  @override
  String get nuevoPcTitulo => 'En la PC';

  @override
  String get nuevoPcTexto =>
      'Kiji puede quedar en la bandeja del sistema, tiene atajos globales y responde a las teclas multimedia.';

  @override
  String get traduccionNoDisponibleAhora =>
      'Ahora no se pudo traducir. Vuelve a intentarlo en un momento.';

  @override
  String get sesionVencidaVuelveAConectar =>
      'YouTube ya no acepta esta sesión. Vuelve a conectar la cuenta.';

  @override
  String get resultadoPrincipal => 'Resultado principal';

  @override
  String get verTodo => 'Ver todo';

  @override
  String get playlist => 'Playlist';

  @override
  String get youtubeNoDisponibleIncrustado =>
      'YouTube responde «Este vídeo no está disponible» a todos los videos con esta forma, incluso a los comunes.';

  @override
  String get eqNormal => 'Normal';

  @override
  String get eqBajos => 'Bajos';

  @override
  String get eqVoz => 'Voz';

  @override
  String get eqAcustico => 'Acústico';

  @override
  String get eqNoche => 'Noche';

  @override
  String get reverbApagado => 'Apagado';

  @override
  String get reverbSala => 'Sala';

  @override
  String get reverbEstadio => 'Estadio';

  @override
  String get sonido => 'Sonido';

  @override
  String get sonidoNota =>
      'Ecualizador, bajos, velocidad, tono y mezcla entre canciones.';

  @override
  String get efectos => 'Efectos';

  @override
  String get efectosApagados => 'Apagados: la música suena tal cual.';

  @override
  String efectosEncendidos(String profile) {
    return 'Encendidos: $profile';
  }

  @override
  String ecualizadorBandas(int count) {
    return 'Ecualizador · $count bandas';
  }

  @override
  String get guardarComoPreset => 'Guardar como preset';

  @override
  String get nombreDelPreset => 'Nombre del preset';

  @override
  String get renombrarPreset => 'Renombrar';

  @override
  String borrarPresetPregunta(String name) {
    return '¿Borrar el preset «$name»?';
  }

  @override
  String get borrarPresetNota =>
      'Lo que suena ahora no cambia: queda como Personalizado.';

  @override
  String get presetsPropiosNota =>
      'Mantén presionado (o clic derecho) un preset propio para renombrarlo o borrarlo.';

  @override
  String get refuerzoDeBajos => 'Refuerzo de bajos';

  @override
  String get velocidad => 'Velocidad';

  @override
  String get tono => 'Tono';

  @override
  String get volverALoNormal => 'Volver a lo normal';

  @override
  String get mantenerEntreCanciones => 'Mantener entre canciones';

  @override
  String get mantenerEntreCancionesNota =>
      'Apagado, la velocidad y el tono vuelven a lo normal con cada canción.';

  @override
  String get reverb => 'Reverb';

  @override
  String get mezclaEntreCanciones => 'Mezcla entre canciones';

  @override
  String semitonos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semitonos',
      one: '1 semitono',
    );
    return '$_temp0';
  }

  @override
  String get enLaPcLasBandasSon => 'En la PC, el ecualizador tiene 10 bandas.';

  @override
  String elTelefonoTieneBandas(int count) {
    return 'Tu teléfono tiene $count bandas; los presets se adaptan solos.';
  }

  @override
  String get pantallaCompleta => 'Pantalla completa';

  @override
  String get salirDePantallaCompleta => 'Salir de pantalla completa';

  @override
  String get bajarLaLetraConLasDescargas => 'Bajar la letra con las descargas';

  @override
  String get bajarLaLetraConLasDescargasNota =>
      'Se guarda junto a la canción para verla sin internet. Se busca en las fuentes de letras que tengas prendidas; con «Descargar solo con WiFi» o el ahorro de datos, espera al WiFi.';

  @override
  String get acentoPropio => 'Tu color';

  @override
  String get acentoDelEstilo => 'El del estilo';

  @override
  String colorNumero(int n) {
    return 'Color $n';
  }

  @override
  String get colorMatiz => 'Tono';

  @override
  String get colorLuz => 'Luz';

  @override
  String get colorHex => 'Código (hex)';

  @override
  String get asiSeVera => 'Así se verá';

  @override
  String get acentoAjustadoNota =>
      'Kiji lo aclara u oscurece lo justo para que siempre se lea.';

  @override
  String get fondoDescripcion =>
      'Una imagen, un GIF o un video tuyo detrás de Kiji';

  @override
  String get fondoDescripcionPc => 'Una imagen o un GIF tuyo detrás de Kiji';

  @override
  String get fondoNinguno => 'El del estilo';

  @override
  String get fondoImagen => 'Imagen';

  @override
  String get fondoVideo => 'Video';

  @override
  String get elegirImagen => 'Elegir una imagen o un GIF';

  @override
  String get elegirVideo => 'Elegir un video';

  @override
  String get quitarFondo => 'Quitar fondo';

  @override
  String get desenfoque => 'Desenfoque';

  @override
  String get opacidad => 'Opacidad';

  @override
  String get fondoPrivadoNota =>
      'Se copia dentro de Kiji y nunca sale de este dispositivo. El video va sin sonido y en bucle, y se queda quieto cuando Kiji no está a la vista o con el ahorro de batería.';

  @override
  String get fondoPrivadoNotaPc =>
      'Se copia dentro de Kiji y nunca sale de este dispositivo.';

  @override
  String get fondoNoSePudo => 'No se pudo usar ese archivo. Prueba con otro.';

  @override
  String get saltar => 'Saltar';

  @override
  String get atras => 'Atrás';

  @override
  String pasoDe(int n, int total) {
    return 'Paso $n de $total';
  }

  @override
  String get personalizaKiji => 'Personaliza Kiji';

  @override
  String get personalizaKijiDescripcion =>
      'Estilo, color, fuente y fondo, con la vista previa en vivo';

  @override
  String get modoCompacto => 'Modo compacto';

  @override
  String get modoCompactoNota =>
      'Todo en menos espacio (ideal para una ventana chica)';

  @override
  String get pantallaCompletaNota =>
      'Portada grande y las barras se esconden solas';

  @override
  String get estiloDeEstaCancion => 'Estilo de esta canción';

  @override
  String get estiloDeEstaCancionNota =>
      'Fondo, color y vista de la letra solo para esta canción';

  @override
  String get volverAlEstiloGeneral => 'Volver al estilo general';

  @override
  String get elGeneral => 'El general';

  @override
  String get vistaDeLaLetra => 'Vista de la letra';

  @override
  String get temas => 'Temas';

  @override
  String get temasDescripcion =>
      'Comparte tu estilo como archivo .kiji o usa uno';

  @override
  String get exportarTema => 'Exportar mi estilo';

  @override
  String get importarTema => 'Importar un tema';

  @override
  String get temaGuardado => 'Tema guardado';

  @override
  String get temaAplicado => 'Tema aplicado';

  @override
  String get esoNoEsUnTemaDeKiji => 'Ese archivo no es un tema de Kiji.';

  @override
  String get temasNota =>
      'Un tema guarda el estilo, el color, la fuente, el desenfoque, la opacidad y la imagen de fondo (los videos no). Es solo datos: nada se ejecuta.';

  @override
  String get mostrarNombresDeLosBotones => 'Mostrar nombres de los botones';

  @override
  String get mostrarNombresDeLosBotonesNota =>
      'Letra, Cola, Sonido, Temporizador y Momento, con su nombre debajo. Apagado quedan solo los íconos (el nombre aparece al mantenerlos presionados o al pasar el mouse).';

  @override
  String get verEnLista => 'Ver en lista';

  @override
  String get verEnCuadricula => 'Ver en cuadrícula';

  @override
  String get noHayCancionesConEsteFiltro => 'No hay canciones con este filtro.';

  @override
  String get duracion => 'Duración';

  @override
  String get ordenRecientes => 'Recientes';

  @override
  String get enEsteEquipo => 'En el equipo';

  @override
  String get ordenar => 'Ordenar';

  @override
  String descargasYCache(String downloads, String cache) {
    return 'DESCARGAS $downloads · CACHÉ $cache';
  }

  @override
  String bajandoNDeM(int done, int total) {
    return 'Bajando: $done de $total';
  }

  @override
  String get conElAhorroDeDatosEsperanAlWifi =>
      'Con el ahorro de datos, esperan al WiFi.';

  @override
  String nNoSePudieron(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no se pudieron bajar',
      one: '1 no se pudo bajar',
    );
    return '$_temp0';
  }

  @override
  String get volverAEscanear => 'Volver a escanear';

  @override
  String nAlbumes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count álbumes',
      one: '1 álbum',
    );
    return '$_temp0';
  }

  @override
  String bibliotecaEscaneada(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listo: $count canciones',
      one: 'Listo: 1 canción',
      zero: 'No se encontró música',
    );
    return '$_temp0';
  }

  @override
  String get elegirPortada => 'Elegir portada';

  @override
  String get elegirOtraPortada => 'Elegir otra portada';

  @override
  String get quitarLaPortadaElegida => 'Quitar la portada elegida';

  @override
  String get noSePudoLeerEseEnlace =>
      'No se pudo leer esa playlist. Revisa que el enlace sea público y que tengas conexión.';

  @override
  String get eseEnlaceNoEsDeUnaPlaylist =>
      'Ese enlace no es de una playlist que Kiji sepa leer (YouTube Music, Spotify, Apple Music o SoundCloud).';

  @override
  String get importarDesdeUnEnlace => 'IMPORTAR DESDE UN ENLACE';

  @override
  String importarPuedeFaltar(String source, int count) {
    return 'Puede que falten canciones: la página pública de $source solo deja leer las primeras $count. Para traer la lista entera, usa el archivo que exporta $source.';
  }

  @override
  String get importarDesdeUnEnlaceNota =>
      'Pega el enlace público de una playlist de YouTube Music, Spotify, Apple Music o SoundCloud. Kiji solo abre ese enlace (sin iniciar sesión) y busca cada canción en YouTube Music.';

  @override
  String get pegaElEnlaceDeLaPlaylist => 'Pega el enlace de la playlist';

  @override
  String get importarEnlace => 'Importar enlace';

  @override
  String sinEncontrarElegirAMano(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin encontrar: elígelas a mano',
      one: '1 sin encontrar: elígela a mano',
    );
    return '$_temp0';
  }

  @override
  String get elegir => 'Elegir';

  @override
  String get eligeLaCancion => 'Elige la canción';

  @override
  String get exportarAUnArchivo => 'Exportar a un archivo';

  @override
  String get copiaExportada =>
      'Copia guardada. Ábrela desde \"Restaurar desde un archivo\" en otro teléfono o en la PC.';

  @override
  String get sincronizarConYoutube => 'Sincronizar con YouTube Music';

  @override
  String get sincronizarConYoutubeNota =>
      'Muestra en Kiji tus «Me gusta» y tus playlists de YouTube Music. Lo que agregues o quites en esas playlists se manda a tu cuenta solo cuando tocas «Sincronizar». Lo leído queda solo en este dispositivo; al apagarlo se borra.';

  @override
  String get todaviaNoSeLeyoLaCuenta => 'Todavía no se leyó la cuenta';

  @override
  String deTuCuentaMeGustaYPlaylists(int liked, int playlists) {
    String _temp0 = intl.Intl.pluralLogic(
      playlists,
      locale: localeName,
      other: '$playlists playlists',
      one: '1 playlist',
    );
    return 'De tu cuenta: $liked me gusta y $_temp0';
  }

  @override
  String get leerAhora => 'Leer ahora';

  @override
  String get deTuCuentaDeYoutube => 'DE TU CUENTA DE YOUTUBE';

  @override
  String get meGustaDeYoutube => 'Me gusta de YouTube';

  @override
  String get tirarUnTomate => 'Tirar un tomate';

  @override
  String get tirarUnaRosa => 'Tirar una rosa';

  @override
  String abucheadaNoVuelveARecomendarse(String title) {
    return '«$title» se fue abucheada: no vuelve a recomendarse.';
  }

  @override
  String get tuTeatro => 'Tu Teatro';

  @override
  String get tuTeatroVacio =>
      'Todavía no hubo función. Tira tomates 🍅 o rosas 🌹 desde el reproductor (o sacude el teléfono para un tomate).';

  @override
  String get compartirEstaTarjeta => 'Compartir esta tarjeta';

  @override
  String get topTomateadas => 'Top Tomateadas';

  @override
  String get topAplaudidas => 'Top Aplaudidas';

  @override
  String get nadaPorAhora => 'Nada por ahora.';

  @override
  String get datosDelTeatro => 'Datos del teatro';

  @override
  String get tomatesEnTotal => 'tomates en total';

  @override
  String get rosasEnTotal => 'rosas en total';

  @override
  String elMasAbucheado(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'el artista más abucheado ($count tomates)',
      one: 'el artista más abucheado (1 tomate)',
    );
    return '$_temp0';
  }

  @override
  String peorDiaDeTomates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'el peor día de tomates ($count)',
      one: 'el peor día de tomates (1)',
    );
    return '$_temp0';
  }

  @override
  String get reaccionesDeTeatro => 'Reacciones de teatro';

  @override
  String get reaccionesDeTeatroNota =>
      '🍅 y 🌹 en el reproductor (y sacudir el teléfono para un tomate). Con 3 tomates una canción se va y no vuelve a recomendarse; una rosa cuenta como \"me gusta\". Todo queda solo en tu dispositivo.';

  @override
  String get verTuTeatro => 'Tu Teatro 🎭';

  @override
  String perdonadaVuelveARecomendarse(String title) {
    return '«$title» fue perdonada: vuelve a recomendarse.';
  }

  @override
  String get carpetasExcluidas => 'Carpetas excluidas';

  @override
  String get carpetasExcluidasDescripcion =>
      'Las notas de voz y los audios de WhatsApp, Telegram y las grabadoras no aparecen como música. Puedes quitar o agregar carpetas.';

  @override
  String get carpetasExcluidasNota =>
      'Un nombre (por ejemplo «WhatsApp») deja afuera cualquier carpeta que se llame así, con todo lo que tenga adentro. Los archivos con nombre de nota de voz de WhatsApp nunca son música.';

  @override
  String get agregarCarpetaPorNombre => 'Agregar por nombre';

  @override
  String get nombreDeLaCarpeta => 'Nombre de la carpeta';

  @override
  String get agregar => 'Agregar';

  @override
  String get volverALasDeFabrica => 'Volver a las de fábrica';

  @override
  String get ningunaCarpetaExcluida =>
      'Ninguna carpeta excluida: se lee toda la música del dispositivo.';

  @override
  String copiaExportadaPesa(String size) {
    return 'Esta copia pesa $size porque incluye tus fondos (también los videos). ¿Guardarla?';
  }

  @override
  String get vibracionDelTeatro => 'Vibrar con las reacciones';

  @override
  String get vibracionDelTeatroNota =>
      'Un golpe con cada tomate y uno largo con la ovación.';

  @override
  String tomateBuuu(int count) {
    return 'x$count ¡BUUU!';
  }

  @override
  String tomateFuera(int count) {
    return 'x$count ¡FUERA!';
  }

  @override
  String get bravo => '¡BRAVO!';

  @override
  String get teatroEnCartelera => 'En cartelera';

  @override
  String get teatroEstrella => 'La estrella de la temporada';

  @override
  String get teatroMasAbucheadas => 'Las más abucheadas de la temporada';

  @override
  String get teatroPremios => 'Los premios del público';

  @override
  String get teatroPremioOdiadaMes => 'Canción más odiada del mes';

  @override
  String get teatroPremioOvacion => 'Ovación de la temporada';

  @override
  String get teatroPremioArtista => 'Artista más abucheado';

  @override
  String get teatroPremioNoche => 'La peor función';

  @override
  String get teatroPremioTelon => 'Salieron de escena';

  @override
  String teatroFunciones(int tomatoes, int roses) {
    String _temp0 = intl.Intl.pluralLogic(
      tomatoes,
      locale: localeName,
      other: '$tomatoes tomates',
      one: '1 tomate',
    );
    String _temp1 = intl.Intl.pluralLogic(
      roses,
      locale: localeName,
      other: '$roses rosas',
      one: '1 rosa',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get teatroSinFuncion =>
      'Todavía no hubo función: tira un 🍅 o una 🌹 desde el reproductor.';

  @override
  String teatroCanciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
    );
    return '$_temp0';
  }

  @override
  String get siguienteActo => '¡Siguiente acto!';

  @override
  String get fuera => '¡FUERA!';

  @override
  String get conectaTuYoutubeMusic => 'Conecta tu YouTube Music (opcional)';

  @override
  String get conectaTuYoutubeMusicNota =>
      'Tus Me gusta y las playlists de tu biblioteca, en Kiji. Solo en este dispositivo; Kiji funciona igual sin cuenta.';

  @override
  String get iniciarSesionBoton => 'Iniciar sesión';

  @override
  String get cerrarSesionBoton => 'Cerrar sesión';

  @override
  String get noMostrarMas => 'No mostrar más';

  @override
  String get prefieresIniciarSesion =>
      '¿Prefieres iniciar sesión en YouTube Music?';

  @override
  String get prefieresIniciarSesionNota =>
      'Trae tus Me gusta y tus playlists sin pegar enlaces (opcional).';

  @override
  String get seccionCuenta => 'Cuenta';

  @override
  String get seccionCuentaDescripcion =>
      'YouTube Music opcional: iniciar sesión y sincronizar';

  @override
  String get cuentaYoutubeMusic => 'Cuenta de YouTube Music';

  @override
  String get cuentaOpcionalNota =>
      'Opcional: tus Me gusta y playlists en Kiji. Kiji funciona igual sin cuenta.';

  @override
  String get sesionSoloEnEsteDispositivo =>
      'Guardada cifrada, solo en este dispositivo.';

  @override
  String get iniciaSesionParaSincronizar => 'Inicia sesión para usarla.';

  @override
  String ultimaSincronizacion(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String get todaviaNoSeSincronizo => 'Todavía no se sincronizó.';

  @override
  String get sincronizarAhora => 'Sincronizar ahora';

  @override
  String get activarSincronizacionTitulo => '¿Sincronizar con YouTube Music?';

  @override
  String get activarSincronizacionNota =>
      'Kiji puede leer tus Me gusta y las playlists de tu biblioteca para mostrarlos aquí, como mucho cada 12 horas, guardados solo en este dispositivo. Tu cuenta solo cambia cuando tocas «Sincronizar». Lo puedes cambiar cuando quieras en Configuración → Cuenta.';

  @override
  String get activarSincronizacion => 'Activar';

  @override
  String get conSesionActivaSincronizar =>
      'Ya tienes la sesión: activa «Sincronizar» en Configuración → Cuenta.';

  @override
  String get ecualizadorNoDisponibleAhora =>
      'El ecualizador no está disponible ahora. La música suena igual, sin él; vuelve a intentarlo en un rato.';

  @override
  String get iconoAJuegoConElEstilo => 'Ícono a juego con el estilo';

  @override
  String get iconoAJuegoConElEstiloNota =>
      'El ícono de Kiji toma los colores de tu estilo y de tu acento.';

  @override
  String get iconoAvisoTitulo => '¿Cambiar el ícono de Kiji?';

  @override
  String get iconoAviso =>
      'En algunos teléfonos la app se cierra un momento y el acceso directo de la pantalla de inicio puede tener que volver a ponerse. El cambio se hace al salir de Kiji, nunca en medio de la música.';

  @override
  String get iconoActivar => 'Cambiar el ícono';

  @override
  String get fondoVistaPrevia => 'Vista previa de Kiji con este fondo';

  @override
  String get fondoVistaPreviaSaludo => 'Buenas noches';

  @override
  String get fondoVistaPreviaTarjeta => 'Tus playlists';

  @override
  String get fondoVistaPreviaTarjetaNota => 'Así se ven las tarjetas';

  @override
  String get fondoVistaPreviaTexto =>
      'El texto siempre se lee: Kiji ajusta la capa de encima a tu foto.';

  @override
  String get fondoVistaPreviaCancion => 'Una canción';

  @override
  String get fondoVistaPreviaArtista => 'Un artista';

  @override
  String get geminiEnPausa =>
      'Gemini no está respondiendo ahora. Puedes traducir en el dispositivo mientras tanto.';

  @override
  String actualizarConTamano(String size) {
    return 'Actualizar ($size)';
  }

  @override
  String get descargarDesdeLaPagina => 'Descargar desde la página';

  @override
  String get actualizarComoFunciona =>
      'Kiji baja el archivo oficial solo cuando tocas Actualizar, y comprueba que sea el publicado (suma y firma) antes de instalarlo.';

  @override
  String bajandoDe(String received, String total) {
    return 'Bajando: $received de $total';
  }

  @override
  String get comprobandoElArchivo =>
      'Comprobando que el archivo sea el oficial…';

  @override
  String get noEstasConWifi => 'No estás con Wi-Fi';

  @override
  String bajarConDatosMoviles(String size) {
    return 'Tienes «solo con Wi-Fi» o el ahorro de datos. ¿Bajar la actualización ($size) con datos móviles?';
  }

  @override
  String get usarDatosMoviles => 'Usar datos móviles';

  @override
  String get esperarAlWifi => 'Esperar al Wi-Fi';

  @override
  String get unPermisoParaInstalar => 'Un permiso para instalar';

  @override
  String get permisoInstalarExplicacion =>
      'Para instalar una actualización, Android pide que permitas a Kiji instalar apps. Kiji solo lo usa para instalar versiones oficiales de Kiji, ya comprobadas (la misma firma y la misma suma que las publicadas), y solo cuando tocas Actualizar. Lo puedes quitar cuando quieras en los ajustes del teléfono.';

  @override
  String get irALosAjustes => 'Ir a los ajustes';

  @override
  String get yaLoPermiti => 'Ya lo permití';

  @override
  String get seAbrioElInstalador =>
      'Se abrió el instalador de Android. Si lo cerraste sin querer, puedes abrirlo de nuevo.';

  @override
  String get abrirElInstalador => 'Abrir el instalador';

  @override
  String get listoParaInstalarEnPc =>
      'Listo y comprobado. Kiji se cerrará para instalar la versión nueva y volverá a abrirse. Tu música, tus playlists y tus ajustes no se tocan.';

  @override
  String get instalarYVolverAAbrir => 'Instalar y volver a abrir Kiji';

  @override
  String get actualizacionSinArchivo =>
      'Esta versión no trae un archivo para este equipo.';

  @override
  String get actualizacionNoSeBajo =>
      'No se pudo bajar la actualización. Revisa tu conexión o bájala desde la página.';

  @override
  String get actualizacionSinSuma =>
      'Esta versión no publica una suma para comprobar el archivo, así que no se instaló.';

  @override
  String get actualizacionSumaDistinta =>
      'El archivo bajado no coincide con el publicado: se borró y no se instaló.';

  @override
  String get actualizacionFirmaDistinta =>
      'El archivo no está firmado como Kiji: se borró y no se instaló.';

  @override
  String get actualizacionNoSeInstalo => 'No se pudo abrir el instalador.';

  @override
  String get kijiDevNoSeActualiza =>
      'Kiji Dev no se actualiza a la versión pública.';

  @override
  String get tuSesionDeYoutubeVencio =>
      'Tu sesión de YouTube venció. Vuelve a iniciarla.';

  @override
  String get volverAIniciarSesion => 'Volver a iniciar sesión';

  @override
  String get agregadasATuBiblioteca => 'Agregadas a tu biblioteca';

  @override
  String leidoDeTuCuenta(int liked, int recent, int playlists) {
    String _temp0 = intl.Intl.pluralLogic(
      playlists,
      locale: localeName,
      other: '$playlists playlists',
      one: '1 playlist',
    );
    return 'Leído: $liked me gusta, $recent en tu biblioteca y $_temp0';
  }

  @override
  String get noSePudoLeerTuCuenta =>
      'No se pudo leer tu cuenta: revisa la conexión y vuelve a probar.';

  @override
  String get yaInicieSesion => 'Ya inicié sesión';

  @override
  String get comprobandoTuSesion => 'Comprobando tu sesión…';

  @override
  String get todaviaNoApareceTuSesion =>
      'Todavía no aparece tu sesión de Google. Termina de iniciar sesión en la página (con tu contraseña y el segundo paso, si lo tienes) y vuelve a tocar «Ya inicié sesión».';

  @override
  String get youtubeNoAceptoLaSesion =>
      'Google inició la sesión, pero YouTube Music no la aceptó. Vuelve a intentarlo; si sigue igual, abre music.youtube.com en un navegador y revisa que la cuenta pueda usar YouTube Music.';

  @override
  String get sesionIniciadaCorto => 'Sesión iniciada';

  @override
  String get cartelKijiTeatro => 'KIJI  ·  TEATRO';

  @override
  String get letraMenosMedioSegundo => '−0,5 s';

  @override
  String get letraMasMedioSegundo => '+0,5 s';

  @override
  String get efectosApagadosPresetElegido =>
      'Los efectos están apagados: el preset elegido va a sonar cuando los prendas.';

  @override
  String get prenderEfectos => 'Prender';

  @override
  String get guardarBusquedasRecientes => 'Guardar búsquedas recientes';

  @override
  String get guardarBusquedasRecientesNota =>
      'Se muestran arriba al buscar y quedan solo en este dispositivo. Apagarlo borra las que hay.';

  @override
  String get noGuardarBusquedas => 'No guardar búsquedas';

  @override
  String get carpetasDeMusica => 'Carpetas de música';

  @override
  String get carpetasDeMusicaDescripcion =>
      'Elige qué carpetas del teléfono se ven en la Biblioteca';

  @override
  String get carpetasDeMusicaNota =>
      'Ocultar una carpeta no borra nada: solo deja de verse en la Biblioteca, y la puedes volver a mostrar cuando quieras. Las que tienen sobre todo audios sin artista (grabaciones, audios sueltos) empiezan ocultas.';

  @override
  String get carpetasDeMusicaVacio =>
      'No hay carpetas con música en este teléfono (o falta el permiso).';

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
  String get paginaOficial => 'Página oficial';

  @override
  String get paginaOficialDescripcion =>
      'Descargas y novedades de Kiji, en el navegador';

  @override
  String get verQueHayDeNuevo => 'Ver qué hay de nuevo';

  @override
  String get verTusMomentos => 'Ver tus momentos';

  @override
  String get politicaDePrivacidad => 'Política de privacidad';

  @override
  String get politicaDePrivacidadDescripcion =>
      'Qué guarda Kiji y a qué servicios se conecta. Se abre en el navegador.';

  @override
  String get buscarEnEstaLista => 'Buscar en esta lista';

  @override
  String get buscarEnTuBiblioteca => 'Buscar en tu biblioteca';

  @override
  String get tuMusica => 'TU MÚSICA';

  @override
  String get queVerEnLaBiblioteca => 'Qué ver en la Biblioteca';

  @override
  String get queVerEnLaBibliotecaNota =>
      'Elige qué aparece. Lo que ocultes no se borra.';

  @override
  String get musicaDelDispositivo => 'Música de este dispositivo';

  @override
  String get musicaDelDispositivoNota =>
      'Las canciones guardadas en el teléfono o la PC aparecen en la Biblioteca, junto a las descargadas.';

  @override
  String get musicaDelDispositivoPregunta =>
      '¿Quieres ver la música de este dispositivo?';

  @override
  String get musicaDelDispositivoPreguntaNota =>
      'Kiji puede mostrar las canciones que ya tienes guardadas, junto a las que bajes. Si prefieres solo lo de Kiji, elige «No»: se puede cambiar en Configuración.';

  @override
  String get siMostrarla => 'Sí, mostrarla';

  @override
  String get noSoloKiji => 'No, solo lo de Kiji';

  @override
  String get nadaEnTuBiblioteca => 'Nada con ese nombre en tu biblioteca.';

  @override
  String get necesitaMusicaDelDispositivo =>
      'Con la música de este dispositivo';

  @override
  String get quitarDescarga => 'Quitar descarga';

  @override
  String get listasInteligentes => 'Listas inteligentes';

  @override
  String get calculadasEnTuTelefono => 'Calculadas en tu dispositivo';

  @override
  String get skipSinMusica => 'Partes sin música';

  @override
  String get skipIntro => 'Intro';

  @override
  String get skipOutro => 'Final';

  @override
  String get skipAvance => 'Avance';

  @override
  String get skipAutopromocion => 'Autopromoción';

  @override
  String get skipPatrocinio => 'Patrocinio';

  @override
  String get skipSuscribete => '«Suscríbete»';

  @override
  String get saltarSinMusica => 'Saltar las partes sin música';

  @override
  String get saltarSinMusicaNota =>
      'En los videos musicales salta intros, finales y diálogos con la base pública de SponsorBlock. Apagado de fábrica. Para buscar los tramos se manda a SponsorBlock un trozo del código del video (los primeros 4 caracteres de su hash), nada más.';

  @override
  String get queSaltar => 'Qué saltar';

  @override
  String saltadoCategoria(String category) {
    return 'Saltado: $category';
  }

  @override
  String get editarEtiquetas => 'Editar etiquetas';

  @override
  String get editarEtiquetasNota =>
      'Cambia el título, el artista, el álbum y la portada en el archivo. Kiji escribe primero en una copia y la comprueba: si algo falla, el archivo queda como estaba.';

  @override
  String get etiquetasGuardadas => 'Etiquetas guardadas en el archivo.';

  @override
  String get etiquetasFormatoNoSoportado =>
      'Kiji todavía no puede escribir etiquetas en este formato (sí en MP3, M4A, FLAC y WAV).';

  @override
  String get etiquetasNoPermitido =>
      'El sistema no deja a Kiji cambiar este archivo. Puedes cambiar cómo se ve solo en Kiji.';

  @override
  String get etiquetasNoSePudo =>
      'No se pudieron guardar las etiquetas. El archivo quedó como estaba.';

  @override
  String get portadaElegida => 'Portada elegida';

  @override
  String get scrobblingListenBrainz => 'Scrobbling a ListenBrainz';

  @override
  String get scrobblingListenBrainzNota =>
      'Opcional: guarda lo que escuchas en tu cuenta de ListenBrainz. Apagado.';

  @override
  String get listenBrainzExplicacion =>
      'Cada canción que escuches (más de la mitad, o 4 minutos) se manda a tu cuenta de ListenBrainz: artista, título, álbum y la hora. Va directo de este dispositivo a ListenBrainz. Tu token se guarda cifrado solo aquí, y lo puedes desconectar cuando quieras.';

  @override
  String get tuTokenDeListenBrainz => 'Tu token de ListenBrainz';

  @override
  String get dondeEstaMiToken => '¿Dónde está mi token?';

  @override
  String get tokenNoValido => 'ListenBrainz no aceptó ese token.';

  @override
  String get conectar => 'Conectar';

  @override
  String get desconectar => 'Desconectar';

  @override
  String conectadoComo(String user) {
    return 'Conectado como $user';
  }

  @override
  String rachaDias(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos escuchando',
      one: '1 día seguido escuchando',
    );
    return '$_temp0';
  }

  @override
  String get iniciarConLaPc => 'Iniciar Kiji al encender la PC';

  @override
  String get iniciarConLaPcNota =>
      'Kiji arranca en la bandeja, sin abrir la ventana y sin sonar. Apagado de fábrica.';

  @override
  String get iniciarConLaPcNoSePudo =>
      'Windows no dejó cambiar el inicio de Kiji. Prueba otra vez.';

  @override
  String get seguirDondeLoDeje => 'Seguir donde lo dejé';

  @override
  String get seguirDondeLoDejeNota => 'Deja lista la última canción, en pausa.';

  @override
  String get tarjetaSonandoAhora => 'Sonando ahora';

  @override
  String get tarjetaVinilo => 'Vinilo';

  @override
  String get tarjetaPoster => 'Póster';

  @override
  String get sonandoAhoraEnKiji => 'Sonando en Kiji';

  @override
  String get compartirTarjeta => 'Compartir tarjeta';

  @override
  String get compartirTarjetaNota =>
      'Una imagen con la portada, el título y el artista';

  @override
  String get fraseDelDia => 'Frase del día';

  @override
  String get compartirFrase => 'Compartir la frase';

  @override
  String get vidrioReal => 'Refracción en el borde del vidrio';

  @override
  String get vidrioRealNota =>
      'Refracción de verdad y un poco de arcoíris en el borde del vidrio. Si lo apagas o tu equipo no puede, queda el vidrio de siempre.';

  @override
  String get misPlaylists => 'MIS PLAYLISTS';

  @override
  String get seccionYoutubeMusic => 'YOUTUBE MUSIC';

  @override
  String get sincronizar => 'Sincronizar';

  @override
  String sincronizadoListo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios enviados a YouTube Music',
      one: '1 cambio enviado a YouTube Music',
      zero: 'todo estaba al día',
    );
    return 'Listo: $_temp0.';
  }

  @override
  String sincronizadoJuntos(String names) {
    return 'En «$names» había cambios en Kiji y en YouTube Music: se juntaron los dos.';
  }

  @override
  String get noSePudoSincronizar =>
      'No se pudo sincronizar. Prueba de nuevo en un rato.';

  @override
  String get playlistAjenaNota =>
      'Guardada de otra persona en YouTube Music: lo que cambies aquí queda solo en Kiji.';

  @override
  String get youtubeMusicNombre => 'YouTube Music';

  @override
  String get rachaTitulo => 'Tu racha';

  @override
  String rachaDiasSeguidos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días seguidos',
      one: 'día seguido',
    );
    return '$_temp0';
  }

  @override
  String rachaMejor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return 'Mejor racha: $_temp0';
  }

  @override
  String get rachaMejorTitulo => 'mejor racha';

  @override
  String get rachaEmpezar => 'Escucha algo hoy y empieza tu racha';

  @override
  String rachaSemana(int count) {
    return 'Esta semana: $count de 7 días';
  }

  @override
  String get rachaOcultar => 'Ocultar la tarjeta de racha';

  @override
  String get rachaOcultada =>
      'Tarjeta de racha oculta. La vuelves a mostrar en Configuración → Apariencia.';

  @override
  String get rachaTarjetaAjuste => 'Tarjeta de racha en Inicio';

  @override
  String get rachaTarjetaAjusteNota =>
      'Días seguidos escuchando, tu mejor racha y la semana. Todo queda en este dispositivo.';

  @override
  String get rachaLogros => 'Logros';

  @override
  String rachaLogroDias(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String rachaLogroGanado(String date) {
    return 'Ganado el $date';
  }

  @override
  String rachaLogroFalta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te faltan $count días',
      one: 'Te falta 1 día',
    );
    return '$_temp0';
  }

  @override
  String rachaLogroNuevo(int count) {
    return '¡Logro nuevo: $count días seguidos!';
  }

  @override
  String get rachaCompartir => 'Compartir tu racha';

  @override
  String get rachaDiaEscuchado => 'escuchaste música';

  @override
  String get mesAnterior => 'Mes anterior';

  @override
  String get mesSiguiente => 'Mes siguiente';

  @override
  String get ytSincronizada => 'Sincronizada con YouTube Music';

  @override
  String get ytCambiosSinSubir => 'Cambios sin subir a YouTube Music';

  @override
  String get ytSincronizando => 'Sincronizando…';

  @override
  String get liquidGlassReal => 'Liquid Glass real';

  @override
  String get liquidGlassRealNota =>
      'Vidrio transparente con refracción y animaciones tipo agua en la barra, el mini-reproductor y los botones. Pensado para teléfonos de gama alta. Puede gastar más batería y verse menos fluido en otros teléfonos.';

  @override
  String get liquidGlassRealSinShaders =>
      'Este teléfono no puede: su motor de dibujo no tiene los efectos que hacen falta. Queda el vidrio de siempre.';

  @override
  String get liquidGlassReal32Bits =>
      'Este teléfono no puede: es de 32 bits. Queda el vidrio de siempre.';

  @override
  String get cambiosSinSubirTitulo => 'Hay cambios sin subir a YouTube Music';

  @override
  String cambiosSinSubirTexto(String names) {
    return 'En «$names» agregaste o quitaste canciones que todavía no están en tu cuenta. Si borras las copias sin sincronizar, esos cambios se pierden.';
  }

  @override
  String get borrarIgual => 'Borrar igual';

  @override
  String get noSePudoPrepararLaImagen =>
      'No se pudo preparar la imagen. Prueba de nuevo.';

  @override
  String get noSePudoCompartir => 'No se pudo compartir. Prueba de nuevo.';

  @override
  String imagenGuardadaEn(String path) {
    return 'Imagen guardada en $path';
  }

  @override
  String get abrirCarpeta => 'Abrir carpeta';

  @override
  String get rachaCompartirLogro => 'Compartir el logro';

  @override
  String get rachaLogroTitulo => 'Logro de racha en Kiji';

  @override
  String get frasesDelDia => 'Frase del día en Inicio';

  @override
  String get frasesDelDiaNota =>
      'Frases de escritores, músicos y poetas de dominio público, elegidas según la hora y lo que escuchas. Todo en el dispositivo.';

  @override
  String get ruletaSinCanciones =>
      'Agrega música o conéctate a internet para girar la ruleta.';

  @override
  String get deTuBiblioteca => 'de tu biblioteca';

  @override
  String get nuevaEnYoutube => 'nueva en YouTube';

  @override
  String get girarLaRuleta => 'Girar la ruleta';

  @override
  String get constelacionDeArtistas => 'Tus artistas';

  @override
  String get nuevoParaTi => 'Nuevo para ti';

  @override
  String get mezclar => 'Mezclar';

  @override
  String get ecualizador => 'Ecualizador';

  @override
  String get estadisticas => 'Estadísticas';

  @override
  String get descargas => 'Descargas';

  @override
  String get red => 'Red';

  @override
  String get tuSemana => 'Tu semana';

  @override
  String minutosEscuchados(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos',
      one: 'minuto',
    );
    return '$_temp0';
  }

  @override
  String get artistaTop => 'artista top';

  @override
  String diasDeRacha(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días de racha',
      one: 'día de racha',
    );
    return '$_temp0';
  }

  @override
  String get soloEnEsteDispositivo =>
      'Se calcula solo en este dispositivo. Kiji no manda nada a ningún lado.';

  @override
  String minutosDelDia(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String minutosEnSieteDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutos',
      one: '1 minuto',
    );
    return '$_temp0 en los últimos 7 días';
  }

  @override
  String minutosEnTreintaDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 minutos',
      one: '1 minuto',
    );
    return '$_temp0 en los últimos 30 días';
  }

  @override
  String get artistasDelMes => 'Artistas del mes';

  @override
  String get todaviaNoHayDatos =>
      'Todavía no hay datos: aparecen cuando escuchas música.';

  @override
  String nMinutos(Object? p0) {
    return '$p0 min';
  }

  @override
  String get posicionDeLaCancion => 'Posición de la canción';

  @override
  String get meGustaBoton => 'Me gusta';

  @override
  String get reproductorInmersivo => 'Reproductor inmersivo';

  @override
  String get reproductorInmersivoNota =>
      'La portada con un arco de progreso, la letra grande y los botones al costado.';

  @override
  String get noSePudoMedirElEspacio => 'No se pudo medir el espacio.';

  @override
  String kijiOcupa(Object? p0) {
    return 'Kiji ocupa $p0';
  }

  @override
  String get descargasNotaAlmacenamiento =>
      'Tu música para escuchar sin conexión. Solo se borra desde Descargas, y siempre te pregunta.';

  @override
  String get cacheDeAudio => 'Caché de audio';

  @override
  String get cacheDeAudioNota =>
      'Lo que sonó de YouTube hace poco, para no bajarlo otra vez. Se rehace solo.';

  @override
  String get portadasGuardadas => 'Portadas guardadas';

  @override
  String get portadasGuardadasNota =>
      'Las portadas de lo importado y de tu música. No se limpian: tu música local se quedaría sin portada.';

  @override
  String get archivosTemporales => 'Archivos temporales';

  @override
  String get archivosTemporalesNota =>
      'Restos de descargas a medias y archivos de paso.';

  @override
  String get limpiar => 'Limpiar';

  @override
  String get limpiarEstoPregunta => '¿Limpiar esto?';

  @override
  String get limpiarEstoNota =>
      'No se borra tu música ni tus descargas. Lo que se limpie se vuelve a crear cuando haga falta.';

  @override
  String seLibero(Object? p0) {
    return 'Se liberó $p0.';
  }

  @override
  String get almacenamientoNota => 'Cuánto ocupa Kiji y qué se puede limpiar.';

  @override
  String get sonando => 'Sonando';

  @override
  String get densidad => 'Densidad';

  @override
  String get densidadComoda => 'Cómoda';

  @override
  String get densidadCompacta => 'Compacta';

  @override
  String get densidadNota => 'Cuánto aire hay entre filas y botones.';

  @override
  String get mostrarLaLetraAqui => 'Mostrar la letra aquí';

  @override
  String get mostrarLaLetraAquiNota => 'Kiji la busca solo cuando la pides.';

  @override
  String get sinLetraParaEsta => 'No hay letra sincronizada para esta canción.';

  @override
  String get volumenParejo => 'Volumen parejo';

  @override
  String get volumenParejoNota =>
      'Baja las canciones más fuertes para que todas suenen parecido, también las de YouTube (con el dato de volumen que ya manda YouTube).';

  @override
  String get sinSilenciosEntreCanciones => 'Sin silencios entre canciones';

  @override
  String get sinSilenciosEntreCancionesNota =>
      'La siguiente entra sin corte, como en un disco en vivo. Solo con la mezcla entre canciones apagada.';

  @override
  String get tipoDeReproductor => 'Tipo de reproductor';

  @override
  String get tipoDeReproductorNota =>
      'Clásico, compacto o inmersivo. Puedes volver al clásico cuando quieras.';

  @override
  String get reproductorClasico => 'Clásico';

  @override
  String get reproductorCompacto => 'Compacto';

  @override
  String get reproductorInmersivoCorto => 'Inmersivo';

  @override
  String get fichaDeLaPista => 'Ficha de la pista';

  @override
  String get fichaCalidad => 'Calidad';

  @override
  String get fichaFuente => 'Fuente';

  @override
  String get fichaFuenteLocal => 'Archivo del dispositivo';

  @override
  String get fichaFuenteDescarga => 'YouTube Music (descargada)';

  @override
  String get fichaFuenteYoutube => 'YouTube Music';

  @override
  String get fichaBitrate => 'Bitrate';

  @override
  String get fichaFrecuencia => 'Frecuencia de muestreo';

  @override
  String get fichaBits => 'Profundidad';

  @override
  String get fichaCanales => 'Canales';

  @override
  String get fichaTamano => 'Tamaño';

  @override
  String get fichaUbicacion => 'Ubicación';

  @override
  String get fichaSinDatos => 'Todavía no se sabe: suena una vez y aparece.';

  @override
  String get fichaCalculadoAqui => 'Todo se calcula en este dispositivo.';

  @override
  String get rayosX => 'Rayos X';

  @override
  String get rayosXNota =>
      'Muestra hasta dónde llegan los agudos. Un FLAC hecho desde un MP3 corta antes.';

  @override
  String get verRayosX => 'Ver Rayos X';

  @override
  String get rayosXAnalizando => 'Analizando 30 segundos de la canción…';

  @override
  String get rayosXSinArchivo =>
      'Rayos X necesita el archivo: descárgala o escúchala entera una vez.';

  @override
  String get rayosXNoSePudo => 'No se pudo leer el audio de este archivo.';

  @override
  String rayosXLlegaHasta(Object? p0) {
    return 'Llega hasta $p0';
  }

  @override
  String get rayosXGenuino =>
      'Probablemente sin pérdida de verdad: tiene agudos hasta arriba.';

  @override
  String rayosXFalso(Object? p0) {
    return 'Probablemente viene de un MP3 o AAC: corta los agudos en $p0.';
  }

  @override
  String rayosXConPerdida(Object? p0) {
    return 'Archivo con pérdida: es normal que corte en $p0.';
  }

  @override
  String rayosXDudoso(Object? p0) {
    return 'No se puede asegurar: corta en $p0, puede ser la grabación.';
  }

  @override
  String get canalMono => 'Mono';

  @override
  String get canalEstereo => 'Estéreo';

  @override
  String nCanales(Object? p0) {
    return '$p0 canales';
  }

  @override
  String get rayosXEstimacion =>
      'Es una estimación: una grabación muy saturada o un máster con filtro puede engañarla.';

  @override
  String get iniciarSesionNoEnLinux =>
      'Iniciar sesión todavía no está en la beta de Linux. La música, las letras y las descargas funcionan sin cuenta.';

  @override
  String get traduccionNoEnLinux =>
      'La traducción en el dispositivo todavía no está en la beta de Linux.';

  @override
  String get bitPerfectTitulo => 'DAC USB (experimental)';

  @override
  String get bitPerfectInterruptor => 'Salida bit-perfect';

  @override
  String get bitPerfectNota =>
      'La música va al DAC sin que Android la mezcle ni la convierta. Mientras está activa no actúan el ecualizador, el 8D, Volumen parejo, la mezcla ni la velocidad. Atención: empieza con el volumen del DAC bajo; el del teléfono puede no tener efecto. Las canciones de 24 bits salen en 16.';

  @override
  String get bitPerfectSinDac => 'No hay un DAC USB compatible conectado.';

  @override
  String bitPerfectActiva(String khz, String dac) {
    return 'Activa: $khz en $dac.';
  }

  @override
  String bitPerfectNoAcepta(String khz) {
    return 'El DAC no acepta $khz sin cambios: esta canción suena como siempre.';
  }

  @override
  String get sonido8d => 'Sonido 8D';

  @override
  String get sonido8dNota =>
      'La música gira despacio alrededor de tu cabeza. Mejor con auriculares.';

  @override
  String get tuResumen => 'Tu resumen';

  @override
  String get resumenHistorial => 'Resúmenes anteriores';

  @override
  String get resumenSemana => 'Esta semana';

  @override
  String get resumenMes => 'Este mes';

  @override
  String get resumenAno => 'Este año';

  @override
  String minutosCorto(Object? p0) {
    return '$p0 min';
  }

  @override
  String get compartirPoster => 'Compartir póster';

  @override
  String resumenTexto(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 minutos',
      one: '1 minuto',
    );
    return 'Mi resumen en Kiji ($p0): $_temp0 de música';
  }

  @override
  String get resumenVacio =>
      'Todavía no hay música en este periodo. Escucha algo y vuelve.';

  @override
  String get resumenEscuchaste => 'Escuchaste';

  @override
  String resumenMinutos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos',
      one: 'minuto',
    );
    return '$_temp0';
  }

  @override
  String resumenDiasYArtistas(int p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 días',
      one: '1 día',
    );
    String _temp1 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 artistas distintos',
      one: '1 artista distinto',
    );
    return 'En $_temp0 con música, con $_temp1.';
  }

  @override
  String get resumenTuArtista => 'Tu artista';

  @override
  String get resumenTusCanciones => 'Tus canciones';

  @override
  String resumenTopDe(Object? p0) {
    return 'Tu top: $p0';
  }

  @override
  String get resumenEscucharTop => 'Escuchar tu top';

  @override
  String get resumenTuMomento => 'Tu momento';

  @override
  String get resumenMadrugada => 'De madrugada';

  @override
  String get resumenManana => 'Por la mañana';

  @override
  String get resumenTarde => 'Por la tarde';

  @override
  String get resumenNoche => 'De noche';

  @override
  String resumenHoraPico(Object? p0) {
    return 'Tu hora con más música: $p0';
  }

  @override
  String resumenMejorDia(Object? p0, int p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p1,
      locale: localeName,
      other: '$p1 minutos',
      one: '1 minuto',
    );
    return 'Tu mejor día: $p0, $_temp0';
  }

  @override
  String resumenPosterTitulo(Object? p0) {
    return 'Mi resumen · $p0';
  }

  @override
  String get nadaSonando => 'Nada sonando';

  @override
  String get ampliar => 'Ampliar';

  @override
  String get modoMini => 'Modo mini';

  @override
  String get islaDeMusica => 'Isla de música';

  @override
  String get islaDeMusicaNota =>
      'Al cambiar de canción, una cápsula arriba muestra cuál suena. Tócala para ver los controles.';

  @override
  String islaSonando(Object? p0, Object? p1) {
    return 'Sonando: $p0, de $p1';
  }

  @override
  String get salir => 'Salir';

  @override
  String get modoAuto => 'Modo auto';

  @override
  String get modoAutoNota =>
      'Botones gigantes y el título grande, para usar de un vistazo.';

  @override
  String get djKiji => 'DJ Kiji';

  @override
  String get djTusFavoritas => 'tus favoritas de estos días';

  @override
  String get djParaRedescubrir => 'algo para redescubrir';

  @override
  String djMasDe(Object? p0) {
    return 'más de $p0';
  }

  @override
  String get djAlgoDistinto => 'algo distinto de tu biblioteca';

  @override
  String get djSinMusica =>
      'DJ Kiji necesita algo de música: escucha unas canciones o agrega tu biblioteca.';

  @override
  String logroHoras(Object? p0) {
    return '$p0 h de música';
  }

  @override
  String logroArtistas(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 artistas',
      one: '1 artista',
    );
    return '$_temp0';
  }

  @override
  String logroDias(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 días',
      one: '1 día',
    );
    return '$_temp0 con música';
  }

  @override
  String get logroGanado => 'Ganado';

  @override
  String logroAvance(Object? p0, Object? p1) {
    return '$p0 de $p1';
  }

  @override
  String logroCompartirTexto(Object? p0) {
    return 'Logro en Kiji: $p0';
  }

  @override
  String get logroNuevo => 'Logro en Kiji';

  @override
  String logroHorasDeMusica(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'horas de música',
      one: 'hora de música',
    );
    return '$_temp0';
  }

  @override
  String get logroArtistasDistintos => 'artistas distintos';

  @override
  String get logroDiasConMusica => 'días con música';

  @override
  String get logrosDeEscucha => 'Logros de escucha';

  @override
  String get agregadosHacePoco => 'Agregados hace poco';

  @override
  String get agregarServidor => 'Agregar servidor';

  @override
  String get buscarDiscosLibres => 'Buscar discos libres';

  @override
  String get buscarEnElServidor => 'Buscar en el servidor';

  @override
  String get carpetaNoEncontrada =>
      'No se encontró esa carpeta en el servidor.';

  @override
  String get carpetaSinMusica => 'No hay música aquí.';

  @override
  String get carpetaSmb => 'Carpeta compartida (SMB)';

  @override
  String get contrasena => 'Contraseña';

  @override
  String get contrasenaCifradaNota =>
      'Se guarda cifrada, solo en este dispositivo.';

  @override
  String get contrasenaSinCifrar =>
      'Servidor guardado. La contraseña no se pudo guardar cifrada: vale hasta cerrar Kiji.';

  @override
  String get contrasenaVaciaSeConserva =>
      'Déjala vacía para conservar la guardada.';

  @override
  String get descargarFlac => 'Descargar FLAC';

  @override
  String get descargarLasQueFaltan => 'Descargar las que faltan';

  @override
  String get direccion => 'Dirección';

  @override
  String get direccionNoValida => 'Esa dirección no es válida.';

  @override
  String get discoSinFlacLibre =>
      'Este disco ya no tiene FLAC con una licencia libre.';

  @override
  String get dominioPublico => 'Dominio público';

  @override
  String get editarServidor => 'Editar servidor';

  @override
  String get laDescargaSeCorto =>
      'La descarga se cortó. Lo que ya bajó queda guardado.';

  @override
  String get losMasEscuchados => 'LOS MÁS ESCUCHADOS';

  @override
  String get musicaLibreFlac => 'Música libre en FLAC';

  @override
  String get musicaLibreNota =>
      'Discos del Internet Archive con licencia Creative Commons o de dominio público, en FLAC. Kiji solo consulta el Internet Archive cuando abres esta sección, sin cuenta ni datos tuyos. Cada disco muestra su licencia: respétala.';

  @override
  String get musicaLibreSubtitulo => 'Internet Archive · licencias libres';

  @override
  String get noEsUnServidorSubsonic =>
      'El servidor respondió, pero no como Subsonic o Navidrome.';

  @override
  String get nombreOpcional => 'Nombre (opcional)';

  @override
  String get noSePudoConectarAlServidor =>
      'No se pudo conectar con el servidor. Revisa la dirección y la red.';

  @override
  String get noSePudoConsultarElArchivo =>
      'No se pudo consultar el Internet Archive. Revisa la conexión.';

  @override
  String get probarYGuardar => 'Probar y guardar';

  @override
  String get resultados => 'RESULTADOS';

  @override
  String get servidoresNota =>
      'Tu propia música en tu servidor: Navidrome u otro compatible con Subsonic, una carpeta WebDAV (Nextcloud, un NAS) o una carpeta compartida SMB. Kiji solo se conecta con los que agregas aquí.';

  @override
  String get servidoresSubtitulo => 'Navidrome, Subsonic, WebDAV, SMB';

  @override
  String get servidoresYCarpetasEnRed => 'Servidores y carpetas en red';

  @override
  String get servidorGuardado => 'Servidor guardado.';

  @override
  String get servidorSubsonic => 'Subsonic / Navidrome';

  @override
  String get sinDiscosLibres => 'No hay discos libres con esa búsqueda.';

  @override
  String get sinServidores => 'Todavía no agregaste ninguno.';

  @override
  String get tipo => 'Tipo';

  @override
  String get usuario => 'Usuario';

  @override
  String get usuarioOContrasenaIncorrectos =>
      'Usuario o contraseña incorrectos.';

  @override
  String get verEnInternetArchive => 'Ver en el Internet Archive';

  @override
  String get verLicencia => 'Ver licencia';

  @override
  String discoDescargado(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones descargadas',
      one: '1 canción descargada',
    );
    return '$_temp0';
  }

  @override
  String licenciaDelDisco(String license) {
    return 'Licencia: $license';
  }

  @override
  String get autorizarEnLastFm => 'Autorizar en Last.fm';

  @override
  String get cambiarMiClaveDeApi => 'Cambiar mi clave de API';

  @override
  String get claveDeApi => 'Clave de API (API key)';

  @override
  String get crearUnaClave => 'Crear una clave';

  @override
  String get lastFmAunSinAutorizar =>
      'Last.fm todavía no recibió tu autorización. Autoriza en la página y vuelve a tocar.';

  @override
  String get lastFmClavePropiaNota =>
      'Tu clave se guarda cifrada, solo en este dispositivo, y solo se usa para hablar con Last.fm.';

  @override
  String get lastFmExplicacion =>
      'Apagado de fábrica. Si lo conectas, cada canción que escuches hasta la mitad (o 4 minutos) se manda a tu cuenta de Last.fm: artista, título, álbum, duración y hora. Nada más. Va directo de tu dispositivo a Last.fm, un servicio externo con su propia política de privacidad; Kiji no guarda nada fuera de tu dispositivo. Puedes desconectarlo cuando quieras.';

  @override
  String get lastFmNoRespondio =>
      'Last.fm no respondió. Revisa la conexión y prueba otra vez.';

  @override
  String get lastFmSinClave =>
      'Last.fm se conecta con tu propia clave de API (Kiji no trae una). Es gratis: 1) toca «Crear una clave» e inicia sesión en Last.fm; 2) completa el formulario (nombre de la aplicación: Kiji; lo demás puede quedar vacío); 3) copia aquí la «API key» y el «Shared secret»; 4) toca «Autorizar en Last.fm».';

  @override
  String get lastFmVuelveCuandoAutorices =>
      'Se abrió Last.fm en el navegador. Autoriza a Kiji allí y después vuelve y toca el botón.';

  @override
  String get scrobblingLastFm => 'Scrobbling a Last.fm';

  @override
  String get scrobblingLastFmNota =>
      'Apagado. Opcional: lo que escuchas, en tu cuenta de Last.fm';

  @override
  String get secretoCompartido => 'Secreto compartido (shared secret)';

  @override
  String get usarMiPropiaClaveDeApi => 'Clave de API';

  @override
  String get yaAutoriceEnLastFm => 'Ya autoricé a Kiji';

  @override
  String get temaEnVivo => 'Tema en vivo';

  @override
  String get temaEnVivoNota =>
      'El fondo late con la música que suena. Con canciones en el dispositivo sigue su volumen real; con las de internet, respira a un ritmo tranquilo. Gasta un poco más de batería.';

  @override
  String get temaEnVivoSoloAurora =>
      'Solo en los estilos con aurora: Nocturne, Marea y Tocadiscos.';

  @override
  String get aplicar => 'Aplicar';

  @override
  String get tiendaDeEstilos => 'Tienda de estilos';

  @override
  String get tiendaNota =>
      'Temas de la comunidad, gratis. Solo traen colores, una de las fuentes incluidas y, si quieren, un fondo: nunca código. Kiji revisa cada uno (también que el texto se lea) antes de aplicarlo, y siempre puedes deshacerlo.';

  @override
  String get tiendaCatalogo => 'Catálogo';

  @override
  String get tiendaDesdeArchivo => 'Instalar desde un archivo (.kijitheme)';

  @override
  String get tiendaNoDisponible =>
      'El catálogo no está disponible ahora (sin conexión o todavía sin temas). Puedes instalar uno desde un archivo.';

  @override
  String get tiendaVacia => 'Todavía no hay temas en el catálogo.';

  @override
  String get tiendaNoSePudoInstalar =>
      'No se pudo instalar ese tema. Prueba más tarde.';

  @override
  String get tiendaConFondo => 'Con imagen de fondo';

  @override
  String get tiendaEnUso => 'En uso';

  @override
  String get tiendaCompartir =>
      '¿Hiciste uno? Exporta tu estilo como .kijitheme y proponlo en la carpeta themes del repositorio de Kiji: se revisa antes de entrar al catálogo.';

  @override
  String get temaNoSeLee =>
      'Ese tema no se aplicó: con sus colores el texto no se leería bien.';

  @override
  String tiendaTemaActivo(String name) {
    return 'Tema de la comunidad: $name';
  }

  @override
  String tiendaPor(String author) {
    return 'por $author';
  }

  @override
  String get iconoDeLaApp => 'Ícono de la app';

  @override
  String get iconoDeLaAppDescripcion =>
      'El de siempre, a juego con el estilo o uno de los paquetes';

  @override
  String get iconoDeLaAppNota =>
      'Cambia el ícono de la ventana y de la barra de tareas al momento.';

  @override
  String get iconoDeLaAppNotaAndroid =>
      'El ícono cambia cuando sales de Kiji y no suena música (en algunos teléfonos el lanzador tarda un poco).';

  @override
  String get iconoDeSiempre => 'El de siempre';

  @override
  String get paqueteIconosKiji => 'Kiji';

  @override
  String get paqueteIconosEstilos => 'Estilos';

  @override
  String get paqueteIconosNeon => 'Neón';

  @override
  String get paqueteIconosMinimal => 'Minimal';

  @override
  String get paqueteIconosPastel => 'Pastel';

  @override
  String get telefonoSincronizado => 'Teléfono sincronizado';

  @override
  String get sincTituloPc => 'Sincronizar con el teléfono';

  @override
  String get sincTituloTelefono => 'Sincronizar con la PC';

  @override
  String get sincResumen =>
      'Playlists, «Me gusta», rachas y estadísticas por tu Wi‑Fi, sin nube';

  @override
  String get sincNota =>
      'Kiji del teléfono y Kiji de la PC se hablan directo por la red de tu casa, con la conexión cifrada. Sin servidores ni cuentas: nada sale de tu red.';

  @override
  String get sincPrenderPc => 'Permitir que el teléfono se conecte';

  @override
  String get sincPrenderPcNota =>
      'Solo mientras Kiji está abierto. Si Windows pregunta, permite las redes privadas.';

  @override
  String get sincAutomatica => 'Sincronizar al abrir Kiji';

  @override
  String get sincAutomaticaNota => 'Si la PC está encendida y en la misma red.';

  @override
  String get sincEmparejar => 'Emparejar';

  @override
  String get sincEmparejarTitulo => '¿Emparejar con esta PC?';

  @override
  String sincEmparejarCon(String name) {
    return 'Kiji va a sincronizar tus playlists, «Me gusta», rachas y estadísticas con «$name». Acepta solo si acabas de leer el código en tu propia PC.';
  }

  @override
  String get sincEmparejado => 'Listo: el teléfono y la PC están emparejados.';

  @override
  String get sincNoSePudoEmparejar =>
      'No se pudo conectar con la PC. Revisa que los dos estén en la misma red y que Kiji esté abierto en la PC.';

  @override
  String get sincCodeInvalido => 'Ese código no es de Kiji. Revísalo en la PC.';

  @override
  String get sincNoSePudo =>
      'No se pudo sincronizar. Revisa que la PC esté encendida, con Kiji abierto y en la misma red.';

  @override
  String sincListo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sincronizado: $count novedades',
      one: 'Sincronizado: 1 novedad',
      zero: 'Todo estaba al día',
    );
    return '$_temp0';
  }

  @override
  String get sincDesemparejar => 'Desemparejar';

  @override
  String get sincDesemparejarNota =>
      'Dejan de sincronizarse y se borra la clave. Lo que ya se sincronizó se queda en los dos. Para volver a emparejar hace falta un código nuevo.';

  @override
  String sincEmparejadoCon(String name) {
    return 'Emparejado con $name';
  }

  @override
  String get sincTodaviaNo => 'Todavía no se sincronizó';

  @override
  String sincUltima(String ago, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novedades',
      one: '1 novedad',
      zero: 'sin novedades',
    );
    return '$ago · $_temp0';
  }

  @override
  String get sincAhora => 'Sincronizar ahora';

  @override
  String get sincVerCodigo => 'Ver el código';

  @override
  String get sincOcultarCodigo => 'Ocultar el código';

  @override
  String get sincSinRed =>
      'Esta PC no está conectada a una red. Conéctala al Wi‑Fi o por cable y vuelve a abrir esta pantalla.';

  @override
  String get sincComoEmparejarTelefono =>
      'En la PC, abre Kiji → Configuración → Sincronizar con el teléfono. Lee el código QR con la cámara de tu teléfono, o escribe aquí el código que aparece debajo.';

  @override
  String get sincCodigo => 'Código de la PC';

  @override
  String get sincComoEmparejarPc =>
      'Lee este código con la cámara del teléfono, conectado a la misma red. No lo compartas: con él, cualquiera en tu red podría emparejarse.';

  @override
  String get sincOCodigo =>
      'O escríbelo en Kiji del teléfono (Configuración → Sincronizar con la PC):';

  @override
  String get sincQueSeSincroniza => 'Qué se sincroniza';

  @override
  String get sincSiempre =>
      'Siempre: playlists, «Me gusta», rachas y estadísticas. Los ajustes, solo si los eliges; se activan en los dos equipos.';

  @override
  String get sincGrupoApariencia => 'Apariencia';

  @override
  String get sincGrupoAparienciaNota => 'Estilo, tema, colores y tipografía';

  @override
  String get sincGrupoReproduccion => 'Reproducción';

  @override
  String get sincGrupoReproduccionNota =>
      'Mezcla entre canciones, sin silencios y Volumen parejo';

  @override
  String get sincNuncaBorra =>
      'Sincronizar suma, no borra. Si cambiaste la misma playlist en los dos equipos, queda la versión más reciente. Las canciones guardadas como archivo suenan si el otro equipo también las tiene.';

  @override
  String get bienvenidaPrueba => 'Para empezar';

  @override
  String get bienvenidaPruebaNota =>
      'Tres cosas que vale la pena probar primero.';

  @override
  String get bienvenidaPrueba1Titulo => 'Gira la ruleta';

  @override
  String get bienvenidaPrueba1Texto =>
      '¿No sabes qué poner? «Aleatorio», en Inicio, elige por ti. Y DJ Kiji arma una mezcla con lo que escuchas.';

  @override
  String get bienvenidaPrueba2Titulo => 'Tu resumen, cuando quieras';

  @override
  String get bienvenidaPrueba2Texto =>
      'Tus artistas, tus canciones y tus horas de la semana, el mes o el año. Se calcula aquí y no sale de tu dispositivo.';

  @override
  String get bienvenidaPrueba3Titulo => 'Hazlo tuyo';

  @override
  String get bienvenidaPrueba3Texto =>
      'Siete estilos y temas de la comunidad. En el siguiente paso eliges el tuyo.';

  @override
  String get novedades10Subtitulo => 'Kiji 1.0 ya está aquí. Esto es lo mejor:';

  @override
  String get novedades10RuletaTitulo => 'Gira la ruleta';

  @override
  String get novedades10RuletaTexto =>
      'El Inicio nuevo empieza con «Aleatorio»: gíralo y Kiji elige por ti. Debajo, tus artistas y tu semana.';

  @override
  String get novedades10InmersivoTitulo => 'Reproductor inmersivo';

  @override
  String get novedades10InmersivoTexto =>
      'La pantalla toma los colores de la portada. Actívalo en Configuración → Reproductor; mientras tanto, sigue el tuyo.';

  @override
  String get novedades10ResumenTitulo => 'Tu resumen y DJ Kiji';

  @override
  String get novedades10ResumenTexto =>
      'Tus artistas, canciones y horas por semana, mes o año, y una mezcla hecha con lo que escuchas. Todo se calcula aquí.';

  @override
  String get novedades10SincTitulo => 'Teléfono y PC, en sincronía';

  @override
  String get novedades10SincTexto =>
      'Playlists, «Me gusta» y rachas por tu Wi‑Fi, cifradas y sin nube. Se empareja con un código, en Configuración.';

  @override
  String get novedades10EstilosTitulo => 'Siete estilos';

  @override
  String get novedades10EstilosTexto =>
      'Llegan Marea, Recorte, Consola y Tocadiscos, y temas de la comunidad para instalar.';

  @override
  String get novedades10SonidoTitulo => 'Mejor sonido';

  @override
  String get novedades10SonidoTexto =>
      'Sin silencios entre canciones, Volumen parejo, y Rayos X para ver la calidad real de un archivo.';

  @override
  String get novedades10FuentesTitulo => 'Más de dónde escuchar';

  @override
  String get novedades10FuentesTexto =>
      'Música libre en FLAC del Internet Archive, y tu propio servidor Navidrome o WebDAV. En Biblioteca → Más.';

  @override
  String get novedades10AndroidTitulo => 'Isla, modo auto y widgets';

  @override
  String get novedades10AndroidTexto =>
      'Un aviso con controles al cambiar de canción, botones gigantes para el auto, y widgets e íconos nuevos.';

  @override
  String get novedades10PcTitulo => 'En la PC';

  @override
  String get novedades10PcTexto =>
      'Modo mini siempre encima, isla de música, panel con la letra y la cola, y listas en columnas.';

  @override
  String get formatoHistoria => 'Historia';

  @override
  String get formatoPublicacion => 'Publicación';

  @override
  String get formatoCuadrado => 'Cuadrado';

  @override
  String get recientesTitulo => 'Recientes';

  @override
  String nBusquedas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count búsquedas',
      one: '1 búsqueda',
      zero: 'Sin búsquedas',
    );
    return '$_temp0';
  }

  @override
  String get ocultar => 'Ocultar';

  @override
  String get mostrar => 'Mostrar';

  @override
  String get busquedasSinGuardar => 'Kiji no guarda tus búsquedas.';

  @override
  String get volverAGuardarlas => 'Activar';

  @override
  String quitarBusqueda(String query) {
    return 'Quitar «$query»';
  }

  @override
  String get etiquetaPlaylist => 'PLAYLIST';

  @override
  String get etiquetaListaInteligente => 'LISTA INTELIGENTE';

  @override
  String minutosEnTotal(int minutes) {
    return '$minutes min';
  }

  @override
  String horasYMinutosEnTotal(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get filtroRecientes => 'Recientes';

  @override
  String get filtrarCanciones => 'Filtrar';

  @override
  String get ordenDeLaPlaylist => 'Orden de la playlist';

  @override
  String get ordenMasRecientes => 'Más recientes';

  @override
  String get nadaRecienteEnLaPlaylist =>
      'Todavía no has escuchado nada de esta lista.';

  @override
  String get personalizarCabecera => 'Personalizar cabecera';

  @override
  String get personalizarCabeceraNota =>
      'Imagen, tamaño y difuminado. Solo en este dispositivo.';

  @override
  String get cabeceraImagen => 'Imagen';

  @override
  String get cabeceraPortada => 'Portada';

  @override
  String get cabeceraFoto => 'Una foto';

  @override
  String get cabeceraNinguna => 'Ninguna';

  @override
  String get elegirOtraFoto => 'Elegir otra foto';

  @override
  String get cabeceraTamano => 'Tamaño';

  @override
  String get cabeceraGrande => 'Grande';

  @override
  String get cabeceraCompacta => 'Compacta';

  @override
  String get cabeceraDifuminar => 'Difuminar la imagen';

  @override
  String get cabeceraIntensidad => 'Intensidad';

  @override
  String get reordenarCanciones => 'Reordenar canciones';

  @override
  String get reordenarNota => 'Arrastra cada canción a su lugar.';

  @override
  String descargadasDeTotal(int done, int total) {
    return '$done de $total descargadas';
  }

  @override
  String get agregarAMeGusta => 'Agregar a me gusta';

  @override
  String opcionesDe(String title) {
    return 'Opciones de «$title»';
  }

  @override
  String get sonandoAhora2 => 'Sonando ahora';

  @override
  String get quitarFiltro => 'Quitar filtro';

  @override
  String get playlistVacia =>
      'Esta playlist está vacía. Agrega canciones desde el menú «…» de cualquier canción.';

  @override
  String get sorprendemePregunta => '¿No sabes qué escuchar?';

  @override
  String get sorprendeme => 'Sorpréndeme';

  @override
  String get sorprendemeDetalle => 'Descubre algo nuevo según tu momento';

  @override
  String get sorprendemeBoton => '¡Ponle play!';

  @override
  String get sorprendemeGenero => 'Género';

  @override
  String get sorprendemeDecada => 'Década';

  @override
  String get sorprendemeAnimo => 'Ánimo';

  @override
  String get sorprendemePais => 'País o idioma';

  @override
  String get sorprendemeNunca => 'Nunca escuché';

  @override
  String get alAzar => 'Al azar';

  @override
  String get sorprendemeSinRed => 'Sin conexión: te sorprendo con tu música';

  @override
  String get sorprendemeSinMusica =>
      'Todavía no hay música para sorprenderte. Conéctate o agrega canciones.';

  @override
  String get sorprendemeTodoEscuchado =>
      'Ya escuchaste toda tu música: va algo nuevo';

  @override
  String sorprendemeDesde(String p0) {
    return 'Sorpréndeme · $p0';
  }

  @override
  String anosDecada(String p0) {
    return 'Años $p0';
  }

  @override
  String buscaExitosDecada(String p0) {
    return 'éxitos de los años $p0';
  }

  @override
  String buscaMusicaDe(String p0) {
    return 'lo mejor de la música $p0';
  }

  @override
  String get accesosPorAnimo => 'Accesos rápidos por ánimo';

  @override
  String get animoFeliz => 'Feliz';

  @override
  String get animoTranquilo => 'Tranquilo';

  @override
  String get animoConEnergia => 'Con energía';

  @override
  String get animoMelancolico => 'Melancólico';

  @override
  String get animoConcentrado => 'Concentrado';

  @override
  String get animoRomantico => 'Romántico';

  @override
  String get exploraPorGenero => 'Explora por género';

  @override
  String get animosYGeneros => 'Ánimos y géneros';

  @override
  String get sugerenciasMientrasEscribes => 'Sugerencias mientras escribes';

  @override
  String get tendencia => 'Tendencia';

  @override
  String completarCon(String p0) {
    return 'Completar con «$p0»';
  }

  @override
  String get busqueda => 'Búsqueda';

  @override
  String get cancion1 => 'Canción';

  @override
  String tipoConDetalle(String p0, String p1) {
    return '$p0 · $p1';
  }

  @override
  String get enTuPc => 'En tu computadora';

  @override
  String get enMiTelefono => 'En mi teléfono';

  @override
  String get enMiPc => 'En mi computadora';

  @override
  String get queBuscar => 'Qué buscar';

  @override
  String get borrarTexto => 'Borrar lo escrito';

  @override
  String get paisLatino => 'Latina';

  @override
  String get paisEspana => 'Española';

  @override
  String get paisMexico => 'Mexicana';

  @override
  String get paisColombia => 'Colombiana';

  @override
  String get paisArgentina => 'Argentina';

  @override
  String get paisBrasil => 'Brasileña';

  @override
  String get paisEstadosUnidos => 'Estadounidense';

  @override
  String get paisReinoUnido => 'Británica';

  @override
  String get paisFrancia => 'Francesa';

  @override
  String get paisItalia => 'Italiana';

  @override
  String get paisAlemania => 'Alemana';

  @override
  String get paisJapon => 'Japonesa';

  @override
  String get paisCorea => 'Coreana';

  @override
  String get paisIndia => 'India';

  @override
  String get paisArabe => 'Árabe';

  @override
  String get paisAfrica => 'Africana';

  @override
  String get sugerenciaTelefono => 'En tu teléfono';

  @override
  String get tusPlaylistsTitulo => 'Tus playlists';

  @override
  String get todasLasPlaylists => 'Todas las playlists';

  @override
  String get playlistsRecientes => 'Playlists recientes';

  @override
  String get playlistsDeYoutubeMusic => 'Playlists de YouTube Music';

  @override
  String get filtroMias => 'Mías';

  @override
  String get filtroYt => 'YT';

  @override
  String get filtroFijadas => 'Fijadas';

  @override
  String get filtrarPlaylists => 'Filtrar playlists';

  @override
  String get comoSeVeLaBiblioteca => 'Cómo se ve la Biblioteca';

  @override
  String get vistaCarrusel => 'Carrusel y lista';

  @override
  String get vistaEstanteria => 'Estantería';

  @override
  String get probarEstanteria => '¿Probar la Estantería?';

  @override
  String probarEstanteriaNota(int n) {
    return 'Tienes $n playlists. En la Estantería se ven en repisas: recientes, tuyas y de YouTube Music. Se cambia cuando quieras con el botón de vista.';
  }

  @override
  String get ordenCantidadDeCanciones => 'Cantidad de canciones';

  @override
  String get ningunaPlaylistConEsteFiltro =>
      'Ninguna playlist con este filtro.';

  @override
  String get todaviaSinPlaylists =>
      'Todavía no tienes playlists. Crea una con «Nueva» o mantén presionada una canción → «Agregar a playlist».';

  @override
  String get moverALaIzquierda => 'Ver las anteriores';

  @override
  String get moverALaDerecha => 'Ver las siguientes';

  @override
  String get novedades10BibliotecaTitulo => 'Biblioteca, playlists y Buscar';

  @override
  String get novedades10BibliotecaTexto =>
      'Elige entre carrusel y estantería, personaliza la cabecera de cada playlist y, en Buscar, toca el dado para que Kiji te sorprenda.';

  @override
  String get aquiTusBusquedas => 'Aquí aparecerán tus búsquedas.';

  @override
  String get dejarDeGuardarlas => 'Desactivar';

  @override
  String get canalDeActualizaciones => 'Canal de actualizaciones';

  @override
  String get canalEstable => 'Estable';

  @override
  String get canalBeta => 'Beta';

  @override
  String get canalNota =>
      'Estable: solo versiones finales. Beta: también las de prueba, que llegan antes y pueden fallar. Kiji solo lee la lista de versiones de GitHub; no envía ningún dato.';

  @override
  String get filtros => 'Filtros';

  @override
  String get filtrosDeSorprendeme => 'Filtros de Sorpréndeme';

  @override
  String filtrosActivos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Filtros, $n activos',
      one: 'Filtros, 1 activo',
    );
    return '$_temp0';
  }

  @override
  String get filtrosNota =>
      'Se guardan y valen cada vez que tocas Sorpréndeme.';

  @override
  String get filtroCualquiera => 'Cualquiera';

  @override
  String get filtroNunca => 'Solo lo que nunca escuché';

  @override
  String get filtroDescargadas => 'Solo descargadas';

  @override
  String get filtroDescargadasNota =>
      'Tus descargas y la música del dispositivo. El género y la década se leen de cada archivo; el ánimo y el país no se pueden saber.';

  @override
  String get filtroSinGeneros =>
      'Los géneros y ánimos aparecen cuando hay conexión.';

  @override
  String get quitarFiltros => 'Quitar filtros';

  @override
  String get sorprendemeSinResultados =>
      'Nada cumple con todos tus filtros. Quita alguno y prueba otra vez.';

  @override
  String get sorprendemeSinRedFiltros =>
      'Sin conexión: va tu música, sin el ánimo ni el país';

  @override
  String get islaDeMusicaNotaTelefono =>
      'Una cápsula arriba, siempre a la vista mientras haya música. Tócala para ver los controles; toca fuera para cerrarla. Solo dentro de Kiji.';

  @override
  String islaEnPausa(Object? p0, Object? p1) {
    return 'En pausa: $p0, de $p1';
  }
}
