import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Pestaña principal de la navegación
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// Pestaña de búsqueda
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get navSearch;

  /// Pestaña de la biblioteca (música guardada, playlists y descargas)
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get navLibrary;

  /// Título de la pantalla de ajustes
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settingsTitle;

  /// Texto de ayuda del buscador de Configuración
  ///
  /// In es, this message translates to:
  /// **'Buscar una opción…'**
  String get settingsSearchHint;

  /// Título del aviso cuando ocurre un error
  ///
  /// In es, this message translates to:
  /// **'Algo falló en Kiji'**
  String get errorReportTitle;

  /// Texto del aviso de error; summary explica qué falló
  ///
  /// In es, this message translates to:
  /// **'{summary}.\n\n¿Quieres avisarle al desarrollador? Se abre GitHub con un informe ya escrito, sin tu nombre, tus archivos ni tus cuentas. Lo puedes leer antes de enviarlo.'**
  String errorReportBody(String summary);

  /// Botón que abre GitHub con el informe
  ///
  /// In es, this message translates to:
  /// **'Enviar al desarrollador'**
  String get errorReportSend;

  /// Botón que guarda el informe en un archivo
  ///
  /// In es, this message translates to:
  /// **'Descargar informe (.txt)'**
  String get errorReportDownload;

  /// Botón para cerrar el aviso sin hacer nada
  ///
  /// In es, this message translates to:
  /// **'No, gracias'**
  String get errorReportNoThanks;

  /// No description provided for @estable.
  ///
  /// In es, this message translates to:
  /// **'Estable'**
  String get estable;

  /// No description provided for @youtubePuedeLimitarOSuspenderCuentas.
  ///
  /// In es, this message translates to:
  /// **'YouTube puede limitar o suspender cuentas que se usan en apps que no son oficiales. Te recomendamos usar una cuenta secundaria, no la principal.'**
  String get youtubePuedeLimitarOSuspenderCuentas;

  /// No description provided for @tuSesionSeGuardaCifradaSolo.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión se guarda cifrada solo en este dispositivo y solo se envía a YouTube. No se escribe en el registro de Kiji. Al cerrar sesión se borra todo. Kiji no recopila ningún dato tuyo, con o sin sesión.'**
  String get tuSesionSeGuardaCifradaSolo;

  /// No description provided for @cuenta.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get cuenta;

  /// No description provided for @sesionIniciada.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada{p0}'**
  String sesionIniciada(Object? p0);

  /// No description provided for @lasCancionesConRestriccionDeEdad.
  ///
  /// In es, this message translates to:
  /// **'Las canciones con restricción de edad se piden con tu cuenta.'**
  String get lasCancionesConRestriccionDeEdad;

  /// No description provided for @iniciarSesionConGoogle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión con Google'**
  String get iniciarSesionConGoogle;

  /// No description provided for @cerrarSesionYBorrarla.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión y borrarla'**
  String get cerrarSesionYBorrarla;

  /// No description provided for @sesionCerradaYBorrada.
  ///
  /// In es, this message translates to:
  /// **'Sesión cerrada y borrada.'**
  String get sesionCerradaYBorrada;

  /// No description provided for @ofrecerIniciarSesionCuandoUnaCancion.
  ///
  /// In es, this message translates to:
  /// **'Ofrecer iniciar sesión cuando una canción lo necesite'**
  String get ofrecerIniciarSesionCuandoUnaCancion;

  /// No description provided for @comoMuchoUnaVezPorCancion.
  ///
  /// In es, this message translates to:
  /// **'Como mucho una vez por canción.'**
  String get comoMuchoUnaVezPorCancion;

  /// No description provided for @noSePudoCompletarElInicio.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar el inicio de sesión. Prueba de nuevo.'**
  String get noSePudoCompletarElInicio;

  /// No description provided for @estaCancionNecesitaUnaCuenta.
  ///
  /// In es, this message translates to:
  /// **'Esta canción necesita una cuenta'**
  String get estaCancionNecesitaUnaCuenta;

  /// No description provided for @youtubeMarcoConRestriccionDeEdad.
  ///
  /// In es, this message translates to:
  /// **'YouTube marcó «{p0}» con restricción de edad y solo la entrega a cuentas que iniciaron sesión. Si quieres, puedes iniciar sesión con Google para reproducirla. Es opcional.\n\n{p1}'**
  String youtubeMarcoConRestriccionDeEdad(Object? p0, Object? p1);

  /// No description provided for @noVolverAPreguntar.
  ///
  /// In es, this message translates to:
  /// **'No volver a preguntar'**
  String get noVolverAPreguntar;

  /// No description provided for @iniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get iniciarSesion;

  /// No description provided for @esaEsLaCarpetaDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Esa es la carpeta de Kiji. Kiji Dev guarda sus copias aparte: elige otra.'**
  String get esaEsLaCarpetaDeKiji;

  /// No description provided for @kijiNoPuedeGuardarEnEsa.
  ///
  /// In es, this message translates to:
  /// **'Kiji no puede guardar en esa carpeta. Elige otra.'**
  String get kijiNoPuedeGuardarEnEsa;

  /// No description provided for @noSePudoHacerLaCopia.
  ///
  /// In es, this message translates to:
  /// **'No se pudo hacer la copia en {p0}.'**
  String noSePudoHacerLaCopia(Object? p0);

  /// No description provided for @elArchivoNoEsUnaCopia.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es una copia de Kiji (o es de una versión más nueva).'**
  String get elArchivoNoEsUnaCopia;

  /// No description provided for @elArchivoEstaDanadoONo.
  ///
  /// In es, this message translates to:
  /// **'El archivo está dañado o no es una copia de Kiji.'**
  String get elArchivoEstaDanadoONo;

  /// No description provided for @copiaDeSeguridad.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad'**
  String get copiaDeSeguridad;

  /// No description provided for @unaCopiaDeTusPlaylistsMe.
  ///
  /// In es, this message translates to:
  /// **'Una copia de tus playlists, me gusta, historial, ajustes, carátulas personalizadas y la lista de tus descargas (sin el audio). Es un archivo tuyo, en tu dispositivo: no va a ningún servidor. Se guardan las últimas 7.'**
  String get unaCopiaDeTusPlaylistsMe;

  /// No description provided for @copiaAutomaticaDiaria.
  ///
  /// In es, this message translates to:
  /// **'Copia automática diaria'**
  String get copiaAutomaticaDiaria;

  /// No description provided for @ultimaCopia.
  ///
  /// In es, this message translates to:
  /// **'Última copia: {p0}'**
  String ultimaCopia(Object? p0);

  /// No description provided for @carpeta.
  ///
  /// In es, this message translates to:
  /// **'Carpeta'**
  String get carpeta;

  /// No description provided for @buscando.
  ///
  /// In es, this message translates to:
  /// **'Buscando…'**
  String get buscando;

  /// No description provided for @cambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get cambiar;

  /// No description provided for @volverALaCarpetaDeFabrica.
  ///
  /// In es, this message translates to:
  /// **'Volver a la carpeta de fábrica'**
  String get volverALaCarpetaDeFabrica;

  /// No description provided for @noSePudoHacerLaCopia2.
  ///
  /// In es, this message translates to:
  /// **'No se pudo hacer la copia'**
  String get noSePudoHacerLaCopia2;

  /// No description provided for @hacerUnaCopiaAhora.
  ///
  /// In es, this message translates to:
  /// **'Hacer una copia ahora'**
  String get hacerUnaCopiaAhora;

  /// No description provided for @copias.
  ///
  /// In es, this message translates to:
  /// **'COPIAS'**
  String get copias;

  /// No description provided for @noHayCopiasEnEstaCarpeta.
  ///
  /// In es, this message translates to:
  /// **'No hay copias en esta carpeta.'**
  String get noHayCopiasEnEstaCarpeta;

  /// No description provided for @restaurar.
  ///
  /// In es, this message translates to:
  /// **'Restaurar…'**
  String get restaurar;

  /// No description provided for @restaurarDesdeUnArchivo.
  ///
  /// In es, this message translates to:
  /// **'Restaurar desde un archivo…'**
  String get restaurarDesdeUnArchivo;

  /// No description provided for @porEjemploUnaCopiaDeOtro.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, una copia de otro teléfono o de la PC.'**
  String get porEjemploUnaCopiaDeOtro;

  /// No description provided for @carpetaParaLasCopiasDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Carpeta para las copias de Kiji'**
  String get carpetaParaLasCopiasDeKiji;

  /// No description provided for @lasCopiasSeVanAGuardar.
  ///
  /// In es, this message translates to:
  /// **'Las copias se van a guardar en {p0}'**
  String lasCopiasSeVanAGuardar(Object? p0);

  /// No description provided for @eligeUnaCopiaDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Elige una copia de Kiji'**
  String get eligeUnaCopiaDeKiji;

  /// No description provided for @restaurarEstaCopia.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar esta copia?'**
  String get restaurarEstaCopia;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// No description provided for @restaurar2.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get restaurar2;

  /// No description provided for @noSePudoRestaurar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo restaurar: {p0}'**
  String noSePudoRestaurar(Object? p0);

  /// No description provided for @listoLoQueTeniasAntesQuedo.
  ///
  /// In es, this message translates to:
  /// **'Listo. Lo que tenías antes quedó en una copia \"antes de restaurar\".'**
  String get listoLoQueTeniasAntesQuedo;

  /// No description provided for @volverABajarTusDescargas.
  ///
  /// In es, this message translates to:
  /// **'¿Volver a bajar tus descargas?'**
  String get volverABajarTusDescargas;

  /// No description provided for @cancionesDescargadas.
  ///
  /// In es, this message translates to:
  /// **'canciones descargadas'**
  String get cancionesDescargadas;

  /// No description provided for @laCopiaTieneElAudioNo.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene {p0}. El audio no va en la copia: se puede volver a bajar de YouTube (respeta \"solo con WiFi\").'**
  String laCopiaTieneElAudioNo(Object? p0);

  /// No description provided for @ahoraNo.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get ahoraNo;

  /// No description provided for @volverABajar.
  ///
  /// In es, this message translates to:
  /// **'Volver a bajar'**
  String get volverABajar;

  /// No description provided for @bajandoLasDemasNo.
  ///
  /// In es, this message translates to:
  /// **'Bajando {p0}. Las demás no: {p1}'**
  String bajandoLasDemasNo(Object? p0, Object? p1);

  /// No description provided for @deUnCelularAndroid.
  ///
  /// In es, this message translates to:
  /// **' (de un celular Android)'**
  String get deUnCelularAndroid;

  /// No description provided for @deUnaPcConWindows.
  ///
  /// In es, this message translates to:
  /// **' (de una PC con Windows)'**
  String get deUnaPcConWindows;

  /// No description provided for @meGusta.
  ///
  /// In es, this message translates to:
  /// **'me gusta'**
  String get meGusta;

  /// No description provided for @cancion.
  ///
  /// In es, this message translates to:
  /// **'canción'**
  String get cancion;

  /// No description provided for @cancionDescargada.
  ///
  /// In es, this message translates to:
  /// **'canción descargada'**
  String get cancionDescargada;

  /// No description provided for @caratulaPersonalizada.
  ///
  /// In es, this message translates to:
  /// **'carátula personalizada'**
  String get caratulaPersonalizada;

  /// No description provided for @caratulasPersonalizadas.
  ///
  /// In es, this message translates to:
  /// **'carátulas personalizadas'**
  String get caratulasPersonalizadas;

  /// No description provided for @copiaEnElHistorialElAudio.
  ///
  /// In es, this message translates to:
  /// **'Copia {p0}{p1}{p2}:\n• {p3}\n• {p4}\n• {p5} en el historial\n• {p6} (el audio se vuelve a bajar)\n{p7}\nReemplaza tus playlists, me gusta, historial y ajustes actuales. Antes, Kiji guarda una copia de lo que tienes ahora, así que se puede volver atrás.'**
  String copiaEnElHistorialElAudio(
    Object? p0,
    Object? p1,
    Object? p2,
    Object? p3,
    Object? p4,
    Object? p5,
    Object? p6,
    Object? p7,
  );

  /// No description provided for @noSePudoUsarEsaImagen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar esa imagen.'**
  String get noSePudoUsarEsaImagen;

  /// No description provided for @personalizarCancion.
  ///
  /// In es, this message translates to:
  /// **'Personalizar canción'**
  String get personalizarCancion;

  /// No description provided for @soloCambiaComoSeVeEn.
  ///
  /// In es, this message translates to:
  /// **'Solo cambia cómo se ve en Kiji. El archivo de música no se toca.'**
  String get soloCambiaComoSeVeEn;

  /// No description provided for @cambiarFoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get cambiarFoto;

  /// No description provided for @titulo.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get titulo;

  /// No description provided for @original.
  ///
  /// In es, this message translates to:
  /// **'Original: {p0}'**
  String original(Object? p0);

  /// No description provided for @artista.
  ///
  /// In es, this message translates to:
  /// **'Artista'**
  String get artista;

  /// No description provided for @listo.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get listo;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @volvioAComoEra.
  ///
  /// In es, this message translates to:
  /// **'Volvió a como era'**
  String get volvioAComoEra;

  /// No description provided for @restaurarOriginal.
  ///
  /// In es, this message translates to:
  /// **'Restaurar original'**
  String get restaurarOriginal;

  /// No description provided for @personalizarPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Personalizar playlist'**
  String get personalizarPlaylist;

  /// No description provided for @nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombre;

  /// No description provided for @descripcionOpcional.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get descripcionOpcional;

  /// No description provided for @color.
  ///
  /// In es, this message translates to:
  /// **'COLOR'**
  String get color;

  /// No description provided for @restaurarOriginalSinFotoNiColor.
  ///
  /// In es, this message translates to:
  /// **'Restaurar original («{p0}», sin foto ni color)'**
  String restaurarOriginalSinFotoNiColor(Object? p0);

  /// No description provided for @eligeUnaFoto.
  ///
  /// In es, this message translates to:
  /// **'Elige una foto'**
  String get eligeUnaFoto;

  /// No description provided for @noSePudoAbrirEsaImagen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir esa imagen.'**
  String get noSePudoAbrirEsaImagen;

  /// No description provided for @recortar.
  ///
  /// In es, this message translates to:
  /// **'Recortar'**
  String get recortar;

  /// No description provided for @noSePudoRecortarEsaImagen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo recortar esa imagen.'**
  String get noSePudoRecortarEsaImagen;

  /// No description provided for @kijiBuscoOtraVersionEnYoutube.
  ///
  /// In es, this message translates to:
  /// **'{p0} Kiji buscó otra versión en YouTube Music y no hay.'**
  String kijiBuscoOtraVersionEnYoutube(Object? p0);

  /// No description provided for @seCortoLaConexionAlReintentar.
  ///
  /// In es, this message translates to:
  /// **'Se cortó la conexión. Al reintentar sigue desde donde quedó.'**
  String get seCortoLaConexionAlReintentar;

  /// No description provided for @youtubeNoEntregoElAudioCon.
  ///
  /// In es, this message translates to:
  /// **'YouTube no entregó el audio con ninguna de las formas que probó Kiji. Suele arreglarse solo: reintenta en un rato o busca otra versión.'**
  String get youtubeNoEntregoElAudioCon;

  /// No description provided for @youtubeCortoLaDescargaAMitad.
  ///
  /// In es, this message translates to:
  /// **'YouTube cortó la descarga a mitad de camino. Al reintentar se prueba otra forma.'**
  String get youtubeCortoLaDescargaAMitad;

  /// No description provided for @noQuedaEspacioEnElDispositivo.
  ///
  /// In es, this message translates to:
  /// **'No queda espacio en el dispositivo.'**
  String get noQuedaEspacioEnElDispositivo;

  /// No description provided for @noSePudoDescargarReintentaEn.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar. Reintenta en un rato.'**
  String get noSePudoDescargarReintentaEn;

  /// No description provided for @tieneRestriccionDeEdadYoutubeNo.
  ///
  /// In es, this message translates to:
  /// **'Tiene restricción de edad: YouTube no deja bajarla sin iniciar sesión. Puedes buscar otra versión.'**
  String get tieneRestriccionDeEdadYoutubeNo;

  /// No description provided for @youtubeMusicYaNoLaOfrece.
  ///
  /// In es, this message translates to:
  /// **'YouTube Music ya no la ofrece (la quitaron o no está en tu país).'**
  String get youtubeMusicYaNoLaOfrece;

  /// No description provided for @elVideoEsPrivado.
  ///
  /// In es, this message translates to:
  /// **'El video es privado.'**
  String get elVideoEsPrivado;

  /// No description provided for @elVideoFueBorradoDeYoutube.
  ///
  /// In es, this message translates to:
  /// **'El video fue borrado de YouTube.'**
  String get elVideoFueBorradoDeYoutube;

  /// No description provided for @noEstaDisponibleEnTuPais.
  ///
  /// In es, this message translates to:
  /// **'No está disponible en tu país.'**
  String get noEstaDisponibleEnTuPais;

  /// No description provided for @descargadas.
  ///
  /// In es, this message translates to:
  /// **'Descargadas'**
  String get descargadas;

  /// No description provided for @borrarTodas.
  ///
  /// In es, this message translates to:
  /// **'Borrar todas'**
  String get borrarTodas;

  /// No description provided for @conErrorVerCuales.
  ///
  /// In es, this message translates to:
  /// **'{p0} con error: ver cuáles'**
  String conErrorVerCuales(Object? p0);

  /// No description provided for @descargando.
  ///
  /// In es, this message translates to:
  /// **'Descargando'**
  String get descargando;

  /// No description provided for @buscaUnaCancionYTocaEl.
  ///
  /// In es, this message translates to:
  /// **'Busca una canción y toca el ícono de descarga para escucharla sin conexión.'**
  String get buscaUnaCancionYTocaEl;

  /// No description provided for @borrarDescarga.
  ///
  /// In es, this message translates to:
  /// **'Borrar descarga'**
  String get borrarDescarga;

  /// No description provided for @borrarTodasLasDescargas.
  ///
  /// In es, this message translates to:
  /// **'Borrar todas las descargas'**
  String get borrarTodasLasDescargas;

  /// No description provided for @borrarTodasLasDescargas2.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar todas las descargas?'**
  String get borrarTodasLasDescargas2;

  /// No description provided for @descargarSoloConWifi.
  ///
  /// In es, this message translates to:
  /// **'Descargar solo con WiFi'**
  String get descargarSoloConWifi;

  /// No description provided for @noUsaTusDatosMoviles.
  ///
  /// In es, this message translates to:
  /// **'No usa tus datos móviles'**
  String get noUsaTusDatosMoviles;

  /// No description provided for @limiteDeEspacio.
  ///
  /// In es, this message translates to:
  /// **'Límite de espacio'**
  String get limiteDeEspacio;

  /// No description provided for @usadoDe.
  ///
  /// In es, this message translates to:
  /// **'Usado {p0} de {p1}'**
  String usadoDe(Object? p0, Object? p1);

  /// No description provided for @descargada.
  ///
  /// In es, this message translates to:
  /// **'Descargada'**
  String get descargada;

  /// No description provided for @descargar.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get descargar;

  /// No description provided for @noSePudoDescargarVerPor.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar: ver por qué'**
  String get noSePudoDescargarVerPor;

  /// No description provided for @cancelarDescarga.
  ///
  /// In es, this message translates to:
  /// **'Cancelar descarga'**
  String get cancelarDescarga;

  /// No description provided for @noSePudoDescargar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar.'**
  String get noSePudoDescargar;

  /// No description provided for @descargarCancion.
  ///
  /// In es, this message translates to:
  /// **'Descargar canción'**
  String get descargarCancion;

  /// No description provided for @teQuedanLibres.
  ///
  /// In es, this message translates to:
  /// **'Te quedan {p0} libres.'**
  String teQuedanLibres(Object? p0);

  /// No description provided for @vaAOcuparSeGuardaDentro.
  ///
  /// In es, this message translates to:
  /// **'«{p0}»\n\nVa a ocupar {p1}.\n{p2}\n\nSe guarda dentro de Kiji, no en tu carpeta de música.'**
  String vaAOcuparSeGuardaDentro(Object? p0, Object? p1, Object? p2);

  /// No description provided for @cancelarLaDescarga.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar la descarga?'**
  String get cancelarLaDescarga;

  /// No description provided for @seBorraLoQueSeHabia.
  ///
  /// In es, this message translates to:
  /// **'Se borra lo que se había bajado de esta canción.'**
  String get seBorraLoQueSeHabia;

  /// No description provided for @seguir.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get seguir;

  /// No description provided for @borrarLaDescarga.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la descarga?'**
  String get borrarLaDescarga;

  /// No description provided for @dejaDeOcuparEspacioSiEsta.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» deja de ocupar espacio. Si está en tu cola, no se quita: vuelve a sonar desde internet.'**
  String dejaDeOcuparEspacioSiEsta(Object? p0);

  /// No description provided for @borrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get borrar;

  /// No description provided for @enEsperaParaDescargar.
  ///
  /// In es, this message translates to:
  /// **'En espera para descargar'**
  String get enEsperaParaDescargar;

  /// No description provided for @laDescargaFallo.
  ///
  /// In es, this message translates to:
  /// **'La descarga falló'**
  String get laDescargaFallo;

  /// No description provided for @porCiento.
  ///
  /// In es, this message translates to:
  /// **' {p0} por ciento'**
  String porCiento(Object? p0);

  /// No description provided for @descargando2.
  ///
  /// In es, this message translates to:
  /// **'Descargando{p0}'**
  String descargando2(Object? p0);

  /// No description provided for @descargandoOtraVez.
  ///
  /// In es, this message translates to:
  /// **'Descargando otra vez…'**
  String get descargandoOtraVez;

  /// No description provided for @buscarOtraVersion.
  ///
  /// In es, this message translates to:
  /// **'Buscar otra versión'**
  String get buscarOtraVersion;

  /// No description provided for @noHayOtraVersionDeEsta.
  ///
  /// In es, this message translates to:
  /// **'No hay otra versión de esta canción en YouTube Music.'**
  String get noHayOtraVersionDeEsta;

  /// No description provided for @iniciarSesionParaBajarla.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión para bajarla'**
  String get iniciarSesionParaBajarla;

  /// No description provided for @reintentarPruebaOtrasFormas.
  ///
  /// In es, this message translates to:
  /// **'Reintentar (prueba otras formas)'**
  String get reintentarPruebaOtrasFormas;

  /// No description provided for @quitarDeLaLista.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la lista'**
  String get quitarDeLaLista;

  /// No description provided for @noSePudieronDescargar.
  ///
  /// In es, this message translates to:
  /// **'{p0} no se pudieron descargar'**
  String noSePudieronDescargar(Object? p0);

  /// No description provided for @reintentarTodas.
  ///
  /// In es, this message translates to:
  /// **'Reintentar todas'**
  String get reintentarTodas;

  /// No description provided for @reintentando.
  ///
  /// In es, this message translates to:
  /// **'Reintentando {p0}'**
  String reintentando(Object? p0);

  /// No description provided for @parlante.
  ///
  /// In es, this message translates to:
  /// **'Parlante'**
  String get parlante;

  /// No description provided for @auricularesConCable.
  ///
  /// In es, this message translates to:
  /// **'Auriculares con cable'**
  String get auricularesConCable;

  /// No description provided for @electronica.
  ///
  /// In es, this message translates to:
  /// **'Electrónica'**
  String get electronica;

  /// No description provided for @ecualizador2.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador'**
  String get ecualizador2;

  /// No description provided for @unPerfilPorDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Un perfil por dispositivo'**
  String get unPerfilPorDispositivo;

  /// No description provided for @elParlanteLosAuricularesConCable.
  ///
  /// In es, this message translates to:
  /// **'El parlante, los auriculares con cable y el Bluetooth recuerdan cada uno su perfil y cambia solo al conectarlos. Ahora suena: {p0}.'**
  String elParlanteLosAuricularesConCable(Object? p0);

  /// No description provided for @perfil.
  ///
  /// In es, this message translates to:
  /// **'PERFIL'**
  String get perfil;

  /// No description provided for @personalizado.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get personalizado;

  /// No description provided for @bandas.
  ///
  /// In es, this message translates to:
  /// **'BANDAS'**
  String get bandas;

  /// No description provided for @sinAlternativa.
  ///
  /// In es, this message translates to:
  /// **'sin alternativa'**
  String get sinAlternativa;

  /// No description provided for @sinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get sinConexion;

  /// No description provided for @ningunaFormaEstaPudiendoBajarCanciones.
  ///
  /// In es, this message translates to:
  /// **'Ninguna forma está pudiendo bajar canciones de YouTube ahora. Revisa la Salud del Extractor.'**
  String get ningunaFormaEstaPudiendoBajarCanciones;

  /// No description provided for @falloLaPruebaDiaria.
  ///
  /// In es, this message translates to:
  /// **'Falló la prueba diaria'**
  String get falloLaPruebaDiaria;

  /// No description provided for @elMotorAFallo.
  ///
  /// In es, this message translates to:
  /// **'El motor A falló ({p0})'**
  String elMotorAFallo(Object? p0);

  /// Ajuste de Privacidad: bajar del repo oficial un solver nuevo y firmado.
  ///
  /// In es, this message translates to:
  /// **'Actualizar el descifrador de YouTube'**
  String get actualizarElDescifrador;

  /// Explicación del ajuste, en una línea.
  ///
  /// In es, this message translates to:
  /// **'Si YouTube cambia, Kiji baja un descifrador nuevo del repositorio oficial y solo lo usa si su firma es válida. No envía nada tuyo.'**
  String get actualizarElDescifradorNota;

  /// Salud del Extractor: una forma dio un error inesperado; la cadena sigue con la siguiente.
  ///
  /// In es, this message translates to:
  /// **'La forma falló ({p0})'**
  String laFormaFallo(Object? p0);

  /// No description provided for @elMotorANoRespondio.
  ///
  /// In es, this message translates to:
  /// **'El motor A no respondió'**
  String get elMotorANoRespondio;

  /// No description provided for @tieneRestriccionDeEdad.
  ///
  /// In es, this message translates to:
  /// **'Tiene restricción de edad'**
  String get tieneRestriccionDeEdad;

  /// No description provided for @youtubeDiceQueNoEstaDisponible.
  ///
  /// In es, this message translates to:
  /// **'YouTube dice que no está disponible'**
  String get youtubeDiceQueNoEstaDisponible;

  /// No description provided for @innertubexNoLaReproduce.
  ///
  /// In es, this message translates to:
  /// **'InnerTubeX no la reproduce ({p0})'**
  String innertubexNoLaReproduce(Object? p0);

  /// No description provided for @motorA.
  ///
  /// In es, this message translates to:
  /// **'Motor A: {p0}'**
  String motorA(Object? p0);

  /// No description provided for @elMotorANoDioUrl.
  ///
  /// In es, this message translates to:
  /// **'El motor A no dio URL'**
  String get elMotorANoDioUrl;

  /// No description provided for @laListaHlsNoRespondeHttp.
  ///
  /// In es, this message translates to:
  /// **'La lista HLS no responde (HTTP {p0})'**
  String laListaHlsNoRespondeHttp(Object? p0);

  /// No description provided for @youtubeNoDijoElTamanoDel.
  ///
  /// In es, this message translates to:
  /// **'YouTube no dijo el tamaño del audio (HTTP {p0})'**
  String youtubeNoDijoElTamanoDel(Object? p0);

  /// No description provided for @elUltimoByteNoLlegoHttp.
  ///
  /// In es, this message translates to:
  /// **'El último byte no llegó (HTTP {p0})'**
  String elUltimoByteNoLlegoHttp(Object? p0);

  /// No description provided for @noSePudoPedirElUltimo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo pedir el último byte ({p0})'**
  String noSePudoPedirElUltimo(Object? p0);

  /// No description provided for @falloLaPrueba.
  ///
  /// In es, this message translates to:
  /// **'Falló la prueba'**
  String get falloLaPrueba;

  /// No description provided for @sinAudio.
  ///
  /// In es, this message translates to:
  /// **'Sin audio'**
  String get sinAudio;

  /// No description provided for @todaviaNoSeProbo.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se probó.'**
  String get todaviaNoSeProbo;

  /// No description provided for @cancionesNormalesNingunaFormaFuncionaAho.
  ///
  /// In es, this message translates to:
  /// **'Canciones normales: ✗ ninguna forma funciona ahora'**
  String get cancionesNormalesNingunaFormaFuncionaAho;

  /// No description provided for @conRestriccionDeEdadNecesitanCuenta.
  ///
  /// In es, this message translates to:
  /// **'Con restricción de edad: necesitan cuenta (no cuentan como falla)'**
  String get conRestriccionDeEdadNecesitanCuenta;

  /// No description provided for @fallo.
  ///
  /// In es, this message translates to:
  /// **'falló'**
  String get fallo;

  /// No description provided for @youtubeCortoElAudioAMitad.
  ///
  /// In es, this message translates to:
  /// **'YouTube cortó el audio a mitad de la canción'**
  String get youtubeCortoElAudioAMitad;

  /// No description provided for @youtubePidioConfirmarQueNoEs.
  ///
  /// In es, this message translates to:
  /// **'YouTube pidió confirmar que no es un bot'**
  String get youtubePidioConfirmarQueNoEs;

  /// No description provided for @elVideoEsPrivado2.
  ///
  /// In es, this message translates to:
  /// **'El video es privado'**
  String get elVideoEsPrivado2;

  /// No description provided for @elVideoFueBorrado.
  ///
  /// In es, this message translates to:
  /// **'El video fue borrado'**
  String get elVideoFueBorrado;

  /// No description provided for @estaBloqueadoEnTuPais.
  ///
  /// In es, this message translates to:
  /// **'Está bloqueado en tu país'**
  String get estaBloqueadoEnTuPais;

  /// No description provided for @sinConexion2.
  ///
  /// In es, this message translates to:
  /// **'sin conexión'**
  String get sinConexion2;

  /// No description provided for @requiereCuentaRestriccionDeEdad.
  ///
  /// In es, this message translates to:
  /// **'🔞 Requiere cuenta (restricción de edad)'**
  String get requiereCuentaRestriccionDeEdad;

  /// No description provided for @noEstaDisponibleEnYoutube.
  ///
  /// In es, this message translates to:
  /// **'No está disponible en YouTube'**
  String get noEstaDisponibleEnYoutube;

  /// No description provided for @bloqueadaEnTuPais.
  ///
  /// In es, this message translates to:
  /// **'Bloqueada en tu país'**
  String get bloqueadaEnTuPais;

  /// No description provided for @motorAInnertubex.
  ///
  /// In es, this message translates to:
  /// **'Motor A · InnerTubeX'**
  String get motorAInnertubex;

  /// No description provided for @motorBKiji.
  ///
  /// In es, this message translates to:
  /// **'Motor B · Kiji'**
  String get motorBKiji;

  /// No description provided for @motorCYtDlp.
  ///
  /// In es, this message translates to:
  /// **'Motor C · yt-dlp'**
  String get motorCYtDlp;

  /// No description provided for @resolvedstreamKbps.
  ///
  /// In es, this message translates to:
  /// **'ResolvedStream({p0}, {p1} kbps{p2})'**
  String resolvedstreamKbps(Object? p0, Object? p1, Object? p2);

  /// No description provided for @noReconozcoElFormatoDeKiji.
  ///
  /// In es, this message translates to:
  /// **'No reconozco el formato de «{p0}». Kiji lee .backup, .m3u, .m3u8 y .csv.'**
  String noReconozcoElFormatoDeKiji(Object? p0);

  /// No description provided for @elArchivoDeCopiaDeSeguridad.
  ///
  /// In es, this message translates to:
  /// **'El archivo de copia de seguridad está dañado.'**
  String get elArchivoDeCopiaDeSeguridad;

  /// No description provided for @estaCopiaDeSeguridadNoTiene.
  ///
  /// In es, this message translates to:
  /// **'Esta copia de seguridad no tiene la base de canciones (song.db).'**
  String get estaCopiaDeSeguridadNoTiene;

  /// No description provided for @noSePudoLeerLaBase.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la base de canciones de la copia de seguridad.'**
  String get noSePudoLeerLaBase;

  /// No description provided for @laBaseNoTieneElFormato.
  ///
  /// In es, this message translates to:
  /// **'La base no tiene el formato de Echo / Metrolist.'**
  String get laBaseNoTieneElFormato;

  /// No description provided for @laListaNoTieneCanciones.
  ///
  /// In es, this message translates to:
  /// **'La lista «{p0}» no tiene canciones.'**
  String laListaNoTieneCanciones(Object? p0);

  /// No description provided for @noTieneCanciones.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» no tiene canciones.'**
  String noTieneCanciones(Object? p0);

  /// No description provided for @noEncontreColumnasDeCancionesEn.
  ///
  /// In es, this message translates to:
  /// **'No encontré columnas de canciones en «{p0}» (busqué \"Track Name\", \"Title\" o \"Video ID\").'**
  String noEncontreColumnasDeCancionesEn(Object? p0);

  /// No description provided for @seVanACrear.
  ///
  /// In es, this message translates to:
  /// **'Se van a crear {p0}'**
  String seVanACrear(Object? p0);

  /// No description provided for @sinEncontrar.
  ///
  /// In es, this message translates to:
  /// **'{p0} sin encontrar'**
  String sinEncontrar(Object? p0);

  /// No description provided for @enElHistorial.
  ///
  /// In es, this message translates to:
  /// **'{p0} en el historial'**
  String enElHistorial(Object? p0);

  /// No description provided for @tambien.
  ///
  /// In es, this message translates to:
  /// **'. También: {p0}'**
  String tambien(Object? p0);

  /// No description provided for @artistaDesconocido.
  ///
  /// In es, this message translates to:
  /// **'Artista desconocido'**
  String get artistaDesconocido;

  /// No description provided for @cancionDeYoutube.
  ///
  /// In es, this message translates to:
  /// **'Canción de YouTube ({p0})'**
  String cancionDeYoutube(Object? p0);

  /// No description provided for @eligeElArchivoDeLaOtra.
  ///
  /// In es, this message translates to:
  /// **'Elige el archivo de la otra app'**
  String get eligeElArchivoDeLaOtra;

  /// No description provided for @elArchivoNoTieneCancionesPara.
  ///
  /// In es, this message translates to:
  /// **'El archivo no tiene canciones para importar.'**
  String get elArchivoNoTieneCancionesPara;

  /// No description provided for @noSePudoLeerElArchivo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el archivo.'**
  String get noSePudoLeerElArchivo;

  /// No description provided for @importacionDeshechaSeQuitoTodoLo.
  ///
  /// In es, this message translates to:
  /// **'Importación deshecha: se quitó todo lo que había agregado.'**
  String get importacionDeshechaSeQuitoTodoLo;

  /// No description provided for @importarYExportar.
  ///
  /// In es, this message translates to:
  /// **'Importar y exportar'**
  String get importarYExportar;

  /// No description provided for @traeTusPlaylistsMeGustaE.
  ///
  /// In es, this message translates to:
  /// **'Trae tus playlists, me gusta e historial desde Echo Music, Metrolist, InnerTune u OuterTune (.backup), listas .m3u/.m3u8, «Descargar tus datos» de Spotify (el .zip o Playlist1.json), Apple Music (.xml o .txt de «Exportar playlist»), Google Takeout de YouTube Music (.zip o .csv) o CSV de Exportify. Antes de importar vas a ver qué se agrega; nada de lo que ya tienes se borra ni se cambia.'**
  String get traeTusPlaylistsMeGustaE;

  /// No description provided for @importacionesAnteriores.
  ///
  /// In es, this message translates to:
  /// **'IMPORTACIONES ANTERIORES'**
  String get importacionesAnteriores;

  /// No description provided for @playlistsSinEncontrar.
  ///
  /// In es, this message translates to:
  /// **'{p0} · {p1, plural, =1{1 playlist} other{{p1} playlists}} · {p2} sin encontrar'**
  String playlistsSinEncontrar(Object? p0, int p1, Object? p2);

  /// No description provided for @deshacer.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get deshacer;

  /// No description provided for @elegirArchivo.
  ///
  /// In es, this message translates to:
  /// **'Elegir archivo'**
  String get elegirArchivo;

  /// No description provided for @leyendo.
  ///
  /// In es, this message translates to:
  /// **'Leyendo «{p0}»…'**
  String leyendo(Object? p0);

  /// No description provided for @buscandoLasCancionesEnKijiDe.
  ///
  /// In es, this message translates to:
  /// **'Buscando las canciones en Kiji: {p0} de {p1}'**
  String buscandoLasCancionesEnKijiDe(Object? p0, Object? p1);

  /// No description provided for @vistaPrevia.
  ///
  /// In es, this message translates to:
  /// **'VISTA PREVIA · {p0}'**
  String vistaPrevia(Object? p0);

  /// No description provided for @yMas.
  ///
  /// In es, this message translates to:
  /// **'• y {p0} más'**
  String yMas(Object? p0);

  /// No description provided for @siYaTienesUnaPlaylistCon.
  ///
  /// In es, this message translates to:
  /// **'Si ya tienes una playlist con el mismo nombre, la nueva se llama \"(importada)\".'**
  String get siYaTienesUnaPlaylistCon;

  /// No description provided for @importar2.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importar2;

  /// No description provided for @playlistsCreadasMeGustaYCanciones.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 playlist creada} other{{p0} playlists creadas}}, {p1} me gusta y {p2, plural, =1{1 canción nueva} other{{p2} canciones nuevas}} en el historial.'**
  String playlistsCreadasMeGustaYCanciones(int p0, int p1, int p2);

  /// No description provided for @deshacerLaImportacion.
  ///
  /// In es, this message translates to:
  /// **'Deshacer la importación'**
  String get deshacerLaImportacion;

  /// No description provided for @deshacerLaImportacion2.
  ///
  /// In es, this message translates to:
  /// **'¿Deshacer la importación?'**
  String get deshacerLaImportacion2;

  /// No description provided for @seQuitanLasPlaylistsMeGusta.
  ///
  /// In es, this message translates to:
  /// **'Se quitan las playlists, me gusta e historial que agregó esa importación. Lo que ya tenías no se toca.'**
  String get seQuitanLasPlaylistsMeGusta;

  /// No description provided for @exportarTusPlaylists.
  ///
  /// In es, this message translates to:
  /// **'EXPORTAR TUS PLAYLISTS'**
  String get exportarTusPlaylists;

  /// No description provided for @todaviaNoTienesPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes playlists.'**
  String get todaviaNoTienesPlaylists;

  /// No description provided for @eligeUnaCarpetaConMusica.
  ///
  /// In es, this message translates to:
  /// **'Elige una carpeta con música'**
  String get eligeUnaCarpetaConMusica;

  /// No description provided for @canciones.
  ///
  /// In es, this message translates to:
  /// **'Canciones'**
  String get canciones;

  /// No description provided for @playlists.
  ///
  /// In es, this message translates to:
  /// **'Playlists'**
  String get playlists;

  /// No description provided for @carpetas.
  ///
  /// In es, this message translates to:
  /// **'Carpetas'**
  String get carpetas;

  /// No description provided for @eligeLaCarpetaDondeGuardasTu.
  ///
  /// In es, this message translates to:
  /// **'Elige la carpeta donde guardas tu música. Kiji solo lee las carpetas que tú elijas.'**
  String get eligeLaCarpetaDondeGuardasTu;

  /// No description provided for @elegirCarpeta.
  ///
  /// In es, this message translates to:
  /// **'Elegir carpeta'**
  String get elegirCarpeta;

  /// No description provided for @kijiNecesitaPermisoParaLeerTu.
  ///
  /// In es, this message translates to:
  /// **'Kiji necesita permiso para leer tu música local.'**
  String get kijiNecesitaPermisoParaLeerTu;

  /// No description provided for @concederPermiso.
  ///
  /// In es, this message translates to:
  /// **'Conceder permiso'**
  String get concederPermiso;

  /// No description provided for @noSePudoLeerLaBiblioteca.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la biblioteca local.'**
  String get noSePudoLeerLaBiblioteca;

  /// No description provided for @reintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// No description provided for @noSeEncontroMusicaEnEste.
  ///
  /// In es, this message translates to:
  /// **'No se encontró música en este dispositivo.'**
  String get noSeEncontroMusicaEnEste;

  /// No description provided for @carpetasQueLeeKiji.
  ///
  /// In es, this message translates to:
  /// **'Carpetas que lee Kiji'**
  String get carpetasQueLeeKiji;

  /// No description provided for @quitarUnaCarpetaNoBorraNingun.
  ///
  /// In es, this message translates to:
  /// **'Quitar una carpeta no borra ningún archivo.'**
  String get quitarUnaCarpetaNoBorraNingun;

  /// No description provided for @dejarDeLeerEstaCarpeta.
  ///
  /// In es, this message translates to:
  /// **'Dejar de leer esta carpeta'**
  String get dejarDeLeerEstaCarpeta;

  /// No description provided for @agregarCarpeta.
  ///
  /// In es, this message translates to:
  /// **'Agregar carpeta'**
  String get agregarCarpeta;

  /// No description provided for @espacio.
  ///
  /// In es, this message translates to:
  /// **'ESPACIO'**
  String get espacio;

  /// No description provided for @usadosPorKiji.
  ///
  /// In es, this message translates to:
  /// **'{p0} usados por Kiji'**
  String usadosPorKiji(Object? p0);

  /// No description provided for @libresCanciones.
  ///
  /// In es, this message translates to:
  /// **'{p0} libres · {p1, plural, =1{1 canción} other{{p1} canciones}}'**
  String libresCanciones(Object? p0, int p1);

  /// No description provided for @todo.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get todo;

  /// No description provided for @local.
  ///
  /// In es, this message translates to:
  /// **'LOCAL'**
  String get local;

  /// No description provided for @elServicioDeLetrasNoRespondio.
  ///
  /// In es, this message translates to:
  /// **'el servicio de letras no respondió'**
  String get elServicioDeLetrasNoRespondio;

  /// No description provided for @noRespondio.
  ///
  /// In es, this message translates to:
  /// **'{p0} no respondió'**
  String noRespondio(Object? p0);

  /// No description provided for @youlyplusNoRespondio.
  ///
  /// In es, this message translates to:
  /// **'YouLyPlus no respondió'**
  String get youlyplusNoRespondio;

  /// No description provided for @youtubeNoRespondio.
  ///
  /// In es, this message translates to:
  /// **'YouTube no respondió'**
  String get youtubeNoRespondio;

  /// No description provided for @incluidaEnElArchivo.
  ///
  /// In es, this message translates to:
  /// **'Incluida en el archivo'**
  String get incluidaEnElArchivo;

  /// No description provided for @importadaPorTi.
  ///
  /// In es, this message translates to:
  /// **'Importada por ti'**
  String get importadaPorTi;

  /// No description provided for @subtitulosDeYoutube.
  ///
  /// In es, this message translates to:
  /// **'Subtítulos de YouTube'**
  String get subtitulosDeYoutube;

  /// No description provided for @eligeUnaCancion.
  ///
  /// In es, this message translates to:
  /// **'Elige una canción'**
  String get eligeUnaCancion;

  /// No description provided for @noSePudoBuscarLaLetra.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar la letra.'**
  String get noSePudoBuscarLaLetra;

  /// No description provided for @instrumental.
  ///
  /// In es, this message translates to:
  /// **'Instrumental ♪'**
  String get instrumental;

  /// No description provided for @noEncontramosLaLetraDeEsta.
  ///
  /// In es, this message translates to:
  /// **'No encontramos la letra de esta canción en ninguna fuente.'**
  String get noEncontramosLaLetraDeEsta;

  /// No description provided for @buscarAMano.
  ///
  /// In es, this message translates to:
  /// **'Buscar a mano'**
  String get buscarAMano;

  /// No description provided for @buscarLaLetraAMano.
  ///
  /// In es, this message translates to:
  /// **'Buscar la letra a mano'**
  String get buscarLaLetraAMano;

  /// No description provided for @buscandoEnTodasLasFuentes.
  ///
  /// In es, this message translates to:
  /// **'Buscando en todas las fuentes…'**
  String get buscandoEnTodasLasFuentes;

  /// No description provided for @tampocoSeEncontroConEsosDatos.
  ///
  /// In es, this message translates to:
  /// **'Tampoco se encontró con esos datos.'**
  String get tampocoSeEncontroConEsosDatos;

  /// No description provided for @unaFuente.
  ///
  /// In es, this message translates to:
  /// **'una fuente'**
  String get unaFuente;

  /// No description provided for @encontradaEn.
  ///
  /// In es, this message translates to:
  /// **'Encontrada en {p0}.'**
  String encontradaEn(Object? p0);

  /// No description provided for @noSePudoBuscar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar ({p0}).'**
  String noSePudoBuscar(Object? p0);

  /// No description provided for @eligeUnArchivoLrc.
  ///
  /// In es, this message translates to:
  /// **'Elige un archivo .lrc'**
  String get eligeUnArchivoLrc;

  /// No description provided for @letraImportada.
  ///
  /// In es, this message translates to:
  /// **'Letra importada.'**
  String get letraImportada;

  /// No description provided for @eseArchivoNoTieneUnaLetra.
  ///
  /// In es, this message translates to:
  /// **'Ese archivo no tiene una letra que Kiji entienda.'**
  String get eseArchivoNoTieneUnaLetra;

  /// No description provided for @cerrarLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la letra'**
  String get cerrarLaLetra;

  /// No description provided for @opcionesDeLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la letra'**
  String get opcionesDeLaLetra;

  /// No description provided for @traducir.
  ///
  /// In es, this message translates to:
  /// **'Traducir'**
  String get traducir;

  /// No description provided for @sincronizarAdelantarOAtrasar.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar (adelantar o atrasar)'**
  String get sincronizarAdelantarOAtrasar;

  /// No description provided for @compartirLineas.
  ///
  /// In es, this message translates to:
  /// **'Compartir líneas'**
  String get compartirLineas;

  /// No description provided for @fuente.
  ///
  /// In es, this message translates to:
  /// **'Fuente: {p0}'**
  String fuente(Object? p0);

  /// No description provided for @laLetraVaDespues.
  ///
  /// In es, this message translates to:
  /// **'La letra va después'**
  String get laLetraVaDespues;

  /// No description provided for @laLetraVaAntes.
  ///
  /// In es, this message translates to:
  /// **'La letra va antes'**
  String get laLetraVaAntes;

  /// No description provided for @volverALaCancion.
  ///
  /// In es, this message translates to:
  /// **'Volver a la canción'**
  String get volverALaCancion;

  /// No description provided for @comoTexto.
  ///
  /// In es, this message translates to:
  /// **'Como texto'**
  String get comoTexto;

  /// No description provided for @comoImagen.
  ///
  /// In es, this message translates to:
  /// **'Como imagen'**
  String get comoImagen;

  /// No description provided for @letraSinSincronizar.
  ///
  /// In es, this message translates to:
  /// **'LETRA SIN SINCRONIZAR'**
  String get letraSinSincronizar;

  /// No description provided for @historia916.
  ///
  /// In es, this message translates to:
  /// **'Historia 9:16'**
  String get historia916;

  /// No description provided for @cuadrado11.
  ///
  /// In es, this message translates to:
  /// **'Cuadrado 1:1'**
  String get cuadrado11;

  /// No description provided for @vertical45.
  ///
  /// In es, this message translates to:
  /// **'Vertical 4:5'**
  String get vertical45;

  /// No description provided for @horizontal169.
  ///
  /// In es, this message translates to:
  /// **'Horizontal 16:9'**
  String get horizontal169;

  /// No description provided for @soloTexto.
  ///
  /// In es, this message translates to:
  /// **'Solo texto'**
  String get soloTexto;

  /// No description provided for @portadaDifuminada.
  ///
  /// In es, this message translates to:
  /// **'Portada difuminada'**
  String get portadaDifuminada;

  /// No description provided for @colorDeLaCancion.
  ///
  /// In es, this message translates to:
  /// **'Color de la canción'**
  String get colorDeLaCancion;

  /// No description provided for @oscuro.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get oscuro;

  /// No description provided for @traduccion.
  ///
  /// In es, this message translates to:
  /// **'Traducción'**
  String get traduccion;

  /// No description provided for @ambas.
  ///
  /// In es, this message translates to:
  /// **'Ambas'**
  String get ambas;

  /// No description provided for @compartirComoImagen.
  ///
  /// In es, this message translates to:
  /// **'Compartir como imagen'**
  String get compartirComoImagen;

  /// No description provided for @formato.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get formato;

  /// Apariencia: fondo propio de la app.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get fondo;

  /// No description provided for @texto.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get texto;

  /// No description provided for @logoDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Logo de Kiji'**
  String get logoDeKiji;

  /// No description provided for @compartirImagen.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen'**
  String get compartirImagen;

  /// No description provided for @fuenteDeLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Fuente de la letra'**
  String get fuenteDeLaLetra;

  /// No description provided for @tocaUnaFuenteQueTengaLa.
  ///
  /// In es, this message translates to:
  /// **'Toca una fuente que tenga la letra para usarla en esta canción.'**
  String get tocaUnaFuenteQueTengaLa;

  /// No description provided for @buscarConOtroTituloOArtista.
  ///
  /// In es, this message translates to:
  /// **'Buscar con otro título o artista'**
  String get buscarConOtroTituloOArtista;

  /// No description provided for @importarUnArchivoLrc.
  ///
  /// In es, this message translates to:
  /// **'Importar un archivo .lrc'**
  String get importarUnArchivoLrc;

  /// No description provided for @cambiarElOrdenDeLasFuentes.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el orden de las fuentes'**
  String get cambiarElOrdenDeLasFuentes;

  /// No description provided for @sincronizada.
  ///
  /// In es, this message translates to:
  /// **'Sincronizada'**
  String get sincronizada;

  /// No description provided for @sinSincronizar.
  ///
  /// In es, this message translates to:
  /// **'Sin sincronizar'**
  String get sinSincronizar;

  /// No description provided for @noLaTiene.
  ///
  /// In es, this message translates to:
  /// **'No la tiene'**
  String get noLaTiene;

  /// No description provided for @noRespondio2.
  ///
  /// In es, this message translates to:
  /// **'No respondió'**
  String get noRespondio2;

  /// No description provided for @apagada.
  ///
  /// In es, this message translates to:
  /// **'Apagada'**
  String get apagada;

  /// No description provided for @esLaQueVesAhora.
  ///
  /// In es, this message translates to:
  /// **'Es la que ves ahora'**
  String get esLaQueVesAhora;

  /// No description provided for @deDeA.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» de {p1}, de {p2} a {p3}'**
  String deDeA(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @momentoGuardadoEn.
  ///
  /// In es, this message translates to:
  /// **'Momento guardado en {p0}'**
  String momentoGuardadoEn(Object? p0);

  /// No description provided for @ver.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get ver;

  /// No description provided for @momentos2.
  ///
  /// In es, this message translates to:
  /// **'Momentos'**
  String get momentos2;

  /// No description provided for @guardaElSegundoExactoDeUna.
  ///
  /// In es, this message translates to:
  /// **'Guarda el segundo exacto de una canción (el solo, el estribillo) con el botón \"Momento\" del reproductor. Aparecen aquí para volver a ellos con un toque.'**
  String get guardaElSegundoExactoDeUna;

  /// No description provided for @repetirEsteTramo.
  ///
  /// In es, this message translates to:
  /// **'Repetir este tramo'**
  String get repetirEsteTramo;

  /// No description provided for @compartir.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get compartir;

  /// No description provided for @seBorroElMomento.
  ///
  /// In es, this message translates to:
  /// **'Se borró el Momento'**
  String get seBorroElMomento;

  /// No description provided for @tramoDeA.
  ///
  /// In es, this message translates to:
  /// **'Tramo de {p0} a {p1}'**
  String tramoDeA(Object? p0, Object? p1);

  /// No description provided for @momentoEn.
  ///
  /// In es, this message translates to:
  /// **'Momento en {p0}'**
  String momentoEn(Object? p0);

  /// No description provided for @repitiendo.
  ///
  /// In es, this message translates to:
  /// **'Repitiendo {p0}–{p1}'**
  String repitiendo(Object? p0, Object? p1);

  /// No description provided for @dejarDeRepetir.
  ///
  /// In es, this message translates to:
  /// **'Dejar de repetir'**
  String get dejarDeRepetir;

  /// No description provided for @repitiendoDeA.
  ///
  /// In es, this message translates to:
  /// **'Repitiendo de {p0} a {p1}'**
  String repitiendoDeA(Object? p0, Object? p1);

  /// No description provided for @guardarUnMomento.
  ///
  /// In es, this message translates to:
  /// **'Guardar un momento'**
  String get guardarUnMomento;

  /// No description provided for @esteSegundo.
  ///
  /// In es, this message translates to:
  /// **'Este segundo ({p0})'**
  String esteSegundo(Object? p0);

  /// No description provided for @unTramo.
  ///
  /// In es, this message translates to:
  /// **'Un tramo'**
  String get unTramo;

  /// No description provided for @deA.
  ///
  /// In es, this message translates to:
  /// **'De {p0} a {p1}'**
  String deA(Object? p0, Object? p1);

  /// No description provided for @vuelveAlPrincipioDelTramoAl.
  ///
  /// In es, this message translates to:
  /// **'Vuelve al principio del tramo al llegar al final.'**
  String get vuelveAlPrincipioDelTramoAl;

  /// No description provided for @meGusta2.
  ///
  /// In es, this message translates to:
  /// **'Me gusta'**
  String get meGusta2;

  /// No description provided for @lasCancionesQueMarcasteCon.
  ///
  /// In es, this message translates to:
  /// **'Las canciones que marcaste con ♥.'**
  String get lasCancionesQueMarcasteCon;

  /// No description provided for @masEscuchadas.
  ///
  /// In es, this message translates to:
  /// **'Más escuchadas'**
  String get masEscuchadas;

  /// No description provided for @las25QueMasVecesEscuchaste.
  ///
  /// In es, this message translates to:
  /// **'Las 25 que más veces escuchaste en Kiji.'**
  String get las25QueMasVecesEscuchaste;

  /// No description provided for @escuchadasHacePoco.
  ///
  /// In es, this message translates to:
  /// **'Escuchadas hace poco'**
  String get escuchadasHacePoco;

  /// No description provided for @lasUltimas25QueEscuchaste.
  ///
  /// In es, this message translates to:
  /// **'Las últimas 25 que escuchaste.'**
  String get lasUltimas25QueEscuchaste;

  /// No description provided for @favoritasOlvidadas.
  ///
  /// In es, this message translates to:
  /// **'Favoritas olvidadas'**
  String get favoritasOlvidadas;

  /// No description provided for @conQueNoEscuchasHaceMas.
  ///
  /// In es, this message translates to:
  /// **'Con ♥, que no escuchas hace más de un mes.'**
  String get conQueNoEscuchasHaceMas;

  /// No description provided for @todoLoQueGuardasteParaEscuchar.
  ///
  /// In es, this message translates to:
  /// **'Todo lo que guardaste para escuchar sin conexión.'**
  String get todoLoQueGuardasteParaEscuchar;

  /// No description provided for @nuncaEscuchadas.
  ///
  /// In es, this message translates to:
  /// **'Nunca escuchadas'**
  String get nuncaEscuchadas;

  /// No description provided for @deTuMusicaDelDispositivoLas.
  ///
  /// In es, this message translates to:
  /// **'De tu música del dispositivo, las que todavía no escuchaste en Kiji.'**
  String get deTuMusicaDelDispositivoLas;

  /// No description provided for @canciones2.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» ({p1, plural, =1{1 canción} other{{p1} canciones}})\n'**
  String canciones2(Object? p0, int p1);

  /// No description provided for @reproducir.
  ///
  /// In es, this message translates to:
  /// **'Reproducir'**
  String get reproducir;

  /// No description provided for @aleatorio.
  ///
  /// In es, this message translates to:
  /// **'Aleatorio'**
  String get aleatorio;

  /// No description provided for @editar.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editar;

  /// No description provided for @nombreDescripcionYColor.
  ///
  /// In es, this message translates to:
  /// **'Nombre, descripción y color'**
  String get nombreDescripcionYColor;

  /// No description provided for @fijarArriba.
  ///
  /// In es, this message translates to:
  /// **'Fijar arriba'**
  String get fijarArriba;

  /// No description provided for @descargarTodaLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Descargar toda la playlist'**
  String get descargarTodaLaPlaylist;

  /// No description provided for @laListaDeCancionesComoTexto.
  ///
  /// In es, this message translates to:
  /// **'La lista de canciones como texto'**
  String get laListaDeCancionesComoTexto;

  /// No description provided for @exportar.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get exportar;

  /// No description provided for @m3u8OtrasAppsOCsvPlanillas.
  ///
  /// In es, this message translates to:
  /// **'.m3u8 (otras apps) o .csv (planillas)'**
  String get m3u8OtrasAppsOCsvPlanillas;

  /// No description provided for @borrarLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Borrar la playlist'**
  String get borrarLaPlaylist;

  /// No description provided for @sePuedeDeshacer.
  ///
  /// In es, this message translates to:
  /// **'Se puede deshacer'**
  String get sePuedeDeshacer;

  /// No description provided for @exportarComo.
  ///
  /// In es, this message translates to:
  /// **'Exportar como'**
  String get exportarComo;

  /// No description provided for @m3u8ParaOtrasAppsDeMusica.
  ///
  /// In es, this message translates to:
  /// **'.m3u8 — para otras apps de música'**
  String get m3u8ParaOtrasAppsDeMusica;

  /// No description provided for @csvParaPlanillas.
  ///
  /// In es, this message translates to:
  /// **'.csv — para planillas'**
  String get csvParaPlanillas;

  /// No description provided for @estaPlaylistNoTieneCancionesDe.
  ///
  /// In es, this message translates to:
  /// **'Esta playlist no tiene canciones de YouTube para descargar.'**
  String get estaPlaylistNoTieneCancionesDe;

  /// No description provided for @cancionesParaBajar.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 canción} other{{p0} canciones}} para bajar.'**
  String cancionesParaBajar(int p0);

  /// No description provided for @yaEstabanDescargadasSeSaltean.
  ///
  /// In es, this message translates to:
  /// **'{p0} ya estaban descargadas: se saltean.'**
  String yaEstabanDescargadasSeSaltean(Object? p0);

  /// No description provided for @sonArchivosTuyosNoHaceFalta.
  ///
  /// In es, this message translates to:
  /// **'{p0} son archivos tuyos: no hace falta bajarlas.'**
  String sonArchivosTuyosNoHaceFalta(Object? p0);

  /// No description provided for @ocupanUnosEstimadoPorLaDuracion.
  ///
  /// In es, this message translates to:
  /// **'Ocupan unos {p0} (estimado por la duración).'**
  String ocupanUnosEstimadoPorLaDuracion(Object? p0);

  /// No description provided for @espacioLibre.
  ///
  /// In es, this message translates to:
  /// **'Espacio libre: {p0}.'**
  String espacioLibre(Object? p0);

  /// No description provided for @tienesSoloConWifiSiNo.
  ///
  /// In es, this message translates to:
  /// **'Tienes \"solo con WiFi\": si no hay WiFi, la descarga espera en pausa.'**
  String get tienesSoloConWifiSiNo;

  /// No description provided for @noEntraEnElEspacioLibre.
  ///
  /// In es, this message translates to:
  /// **'No entra en el espacio libre del dispositivo.'**
  String get noEntraEnElEspacioLibre;

  /// No description provided for @de.
  ///
  /// In es, this message translates to:
  /// **'{p0}: {p1} de {p2}{p3}'**
  String de(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @cerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get cerrar;

  /// No description provided for @pausar.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pausar;

  /// No description provided for @verCuales.
  ///
  /// In es, this message translates to:
  /// **'Ver cuáles'**
  String get verCuales;

  /// No description provided for @reintentarLasFallidas.
  ///
  /// In es, this message translates to:
  /// **'Reintentar las fallidas'**
  String get reintentarLasFallidas;

  /// No description provided for @nuevaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Nueva playlist'**
  String get nuevaPlaylist;

  /// No description provided for @nombreDeLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la playlist'**
  String get nombreDeLaPlaylist;

  /// No description provided for @agregarAPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Agregar a playlist'**
  String get agregarAPlaylist;

  /// No description provided for @seCreo.
  ///
  /// In es, this message translates to:
  /// **'Se creó «{p0}»'**
  String seCreo(Object? p0);

  /// No description provided for @seAgregoA.
  ///
  /// In es, this message translates to:
  /// **'Se agregó a «{p0}»'**
  String seAgregoA(Object? p0);

  /// No description provided for @tusPlaylists.
  ///
  /// In es, this message translates to:
  /// **'TUS PLAYLISTS'**
  String get tusPlaylists;

  /// No description provided for @nueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva'**
  String get nueva;

  /// No description provided for @todaviaNoCreasteNingunaMantenPresionada.
  ///
  /// In es, this message translates to:
  /// **'Todavía no creaste ninguna. Mantén presionada una canción → \"Agregar a playlist\".'**
  String get todaviaNoCreasteNingunaMantenPresionada;

  /// No description provided for @fijada.
  ///
  /// In es, this message translates to:
  /// **'Fijada'**
  String get fijada;

  /// No description provided for @segundosGuardadosDeTusCanciones.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 segundo guardado} other{{p0} segundos guardados}} de tus canciones'**
  String segundosGuardadosDeTusCanciones(int p0);

  /// No description provided for @listasInteligentesCalculadasEnTuTelefono.
  ///
  /// In es, this message translates to:
  /// **'LISTAS INTELIGENTES · CALCULADAS EN TU DISPOSITIVO'**
  String get listasInteligentesCalculadasEnTuTelefono;

  /// No description provided for @masOpciones.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get masOpciones;

  /// No description provided for @estaPlaylistYaNoExiste.
  ///
  /// In es, this message translates to:
  /// **'Esta playlist ya no existe.'**
  String get estaPlaylistYaNoExiste;

  /// No description provided for @seBorro.
  ///
  /// In es, this message translates to:
  /// **'Se borró «{p0}»'**
  String seBorro(Object? p0);

  /// No description provided for @noSePudoDescargar2.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar'**
  String get noSePudoDescargar2;

  /// No description provided for @porQueNoSeDescargo.
  ///
  /// In es, this message translates to:
  /// **'Por qué no se descargó'**
  String get porQueNoSeDescargo;

  /// No description provided for @quitarDeLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la playlist'**
  String get quitarDeLaPlaylist;

  /// No description provided for @seQuito.
  ///
  /// In es, this message translates to:
  /// **'Se quitó «{p0}»'**
  String seQuito(Object? p0);

  /// No description provided for @arrastrarParaMover.
  ///
  /// In es, this message translates to:
  /// **'Arrastrar para mover'**
  String get arrastrarParaMover;

  /// No description provided for @importadaDe.
  ///
  /// In es, this message translates to:
  /// **'{p0} · importada de {p1}'**
  String importadaDe(Object? p0, Object? p1);

  /// No description provided for @ningunaCancionConEsteFiltro.
  ///
  /// In es, this message translates to:
  /// **'Ninguna canción con este filtro.'**
  String get ningunaCancionConEsteFiltro;

  /// No description provided for @deDescargadas.
  ///
  /// In es, this message translates to:
  /// **'{p0} de {p1} descargadas'**
  String deDescargadas(Object? p0, Object? p1);

  /// No description provided for @conError.
  ///
  /// In es, this message translates to:
  /// **'· {p0} con error'**
  String conError(Object? p0);

  /// No description provided for @todas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get todas;

  /// No description provided for @sinDescargar.
  ///
  /// In es, this message translates to:
  /// **'Sin descargar'**
  String get sinDescargar;

  /// No description provided for @conError2.
  ///
  /// In es, this message translates to:
  /// **'Con error'**
  String get conError2;

  /// No description provided for @regla.
  ///
  /// In es, this message translates to:
  /// **'Regla: {p0}'**
  String regla(Object? p0);

  /// No description provided for @porAhoraNoHayCancionesQue.
  ///
  /// In es, this message translates to:
  /// **'Por ahora no hay canciones que cumplan la regla.'**
  String get porAhoraNoHayCancionesQue;

  /// No description provided for @cola.
  ///
  /// In es, this message translates to:
  /// **'Cola'**
  String get cola;

  /// No description provided for @eligeUnaCancionParaEmpezar.
  ///
  /// In es, this message translates to:
  /// **'Elige una canción para empezar.'**
  String get eligeUnaCancionParaEmpezar;

  /// No description provided for @seQuitoDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'Se quitó «{p0}» de la cola'**
  String seQuitoDeLaCola(Object? p0);

  /// No description provided for @pausarAlTerminarEsta.
  ///
  /// In es, this message translates to:
  /// **'Pausar al terminar esta'**
  String get pausarAlTerminarEsta;

  /// No description provided for @quitarDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la cola'**
  String get quitarDeLaCola;

  /// No description provided for @reproducirAContinuacion.
  ///
  /// In es, this message translates to:
  /// **'Reproducir a continuación'**
  String get reproducirAContinuacion;

  /// No description provided for @suenaDespuesDeEsta.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» suena después de esta'**
  String suenaDespuesDeEsta(Object? p0);

  /// No description provided for @agregarALaCola.
  ///
  /// In es, this message translates to:
  /// **'Agregar a la cola'**
  String get agregarALaCola;

  /// No description provided for @seAgregoAlFinalDeLa.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» se agregó al final de la cola'**
  String seAgregoAlFinalDeLa(Object? p0);

  /// No description provided for @personalizar2.
  ///
  /// In es, this message translates to:
  /// **'Personalizar'**
  String get personalizar2;

  /// No description provided for @fotoTituloYArtistaSoloEn.
  ///
  /// In es, this message translates to:
  /// **'Foto, título y artista (solo en Kiji)'**
  String get fotoTituloYArtistaSoloEn;

  /// No description provided for @elTituloYElArtistaEs.
  ///
  /// In es, this message translates to:
  /// **'El título y el artista (es un archivo de este dispositivo)'**
  String get elTituloYElArtistaEs;

  /// No description provided for @elTemporizadorParaCuandoTermineEsta.
  ///
  /// In es, this message translates to:
  /// **'El temporizador para cuando termine esta canción'**
  String get elTemporizadorParaCuandoTermineEsta;

  /// No description provided for @laMusicaSeVaAPausar.
  ///
  /// In es, this message translates to:
  /// **'La música se va a pausar al terminar «{p0}»'**
  String laMusicaSeVaAPausar(Object? p0);

  /// No description provided for @reproducirTodo.
  ///
  /// In es, this message translates to:
  /// **'Reproducir todo'**
  String get reproducirTodo;

  /// No description provided for @buscandoMusicaParaTi.
  ///
  /// In es, this message translates to:
  /// **'Buscando música para ti…'**
  String get buscandoMusicaParaTi;

  /// No description provided for @porqueEscuchaste.
  ///
  /// In es, this message translates to:
  /// **'Porque escuchaste {p0}'**
  String porqueEscuchaste(Object? p0);

  /// No description provided for @mezclaParaTi.
  ///
  /// In es, this message translates to:
  /// **'Mezcla para ti'**
  String get mezclaParaTi;

  /// No description provided for @tusFavoritasNuevas.
  ///
  /// In es, this message translates to:
  /// **'tus favoritas + nuevas'**
  String get tusFavoritasNuevas;

  /// No description provided for @descubre.
  ///
  /// In es, this message translates to:
  /// **'Descubre'**
  String get descubre;

  /// No description provided for @relacionadasDeYoutubeMusic.
  ///
  /// In es, this message translates to:
  /// **'relacionadas de YouTube Music'**
  String get relacionadasDeYoutubeMusic;

  /// No description provided for @paraEmpezar.
  ///
  /// In es, this message translates to:
  /// **'Para empezar'**
  String get paraEmpezar;

  /// No description provided for @eligeUnEstilo.
  ///
  /// In es, this message translates to:
  /// **'elige un estilo'**
  String get eligeUnEstilo;

  /// No description provided for @sinConexionLosGenerosAparecenCuando.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: los géneros aparecen cuando vuelva internet.'**
  String get sinConexionLosGenerosAparecenCuando;

  /// No description provided for @estadosDeAnimo.
  ///
  /// In es, this message translates to:
  /// **'ESTADOS DE ÁNIMO'**
  String get estadosDeAnimo;

  /// No description provided for @generos.
  ///
  /// In es, this message translates to:
  /// **'GÉNEROS'**
  String get generos;

  /// No description provided for @noSePudoCargarRevisaTu.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar. Revisa tu conexión.'**
  String get noSePudoCargarRevisaTu;

  /// No description provided for @seGuardoEnTusPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Se guardó «{p0}» en tus playlists'**
  String seGuardoEnTusPlaylists(Object? p0);

  /// No description provided for @guardarEnKiji.
  ///
  /// In es, this message translates to:
  /// **'Guardar en Kiji'**
  String get guardarEnKiji;

  /// No description provided for @algoFalloEn.
  ///
  /// In es, this message translates to:
  /// **'Algo falló en {p0}'**
  String algoFalloEn(Object? p0);

  /// No description provided for @unaCancionNoSePudoReproducir.
  ///
  /// In es, this message translates to:
  /// **'Una canción no se pudo reproducir con ninguna forma'**
  String get unaCancionNoSePudoReproducir;

  /// No description provided for @reproduccion.
  ///
  /// In es, this message translates to:
  /// **'reproducción'**
  String get reproduccion;

  /// No description provided for @videoCaminosAgotados.
  ///
  /// In es, this message translates to:
  /// **'video {p0}: caminos agotados'**
  String videoCaminosAgotados(Object? p0);

  /// No description provided for @noSePudoAbrirElNavegador.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el navegador.'**
  String get noSePudoAbrirElNavegador;

  /// No description provided for @guardarInforme.
  ///
  /// In es, this message translates to:
  /// **'Guardar informe'**
  String get guardarInforme;

  /// No description provided for @borrarElRegistro.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el registro?'**
  String get borrarElRegistro;

  /// No description provided for @seBorraTodoLoGuardadoSi.
  ///
  /// In es, this message translates to:
  /// **'Se borra todo lo guardado. Si el registro está prendido, sigue anotando desde ahora.'**
  String get seBorraTodoLoGuardadoSi;

  /// No description provided for @registrosEInformes.
  ///
  /// In es, this message translates to:
  /// **'Registros e informes'**
  String get registrosEInformes;

  /// No description provided for @elRegistroGuardadoEstaApagadoSolo.
  ///
  /// In es, this message translates to:
  /// **'El registro guardado está apagado: solo se usa lo de esta sesión, que se borra al cerrar Kiji.'**
  String get elRegistroGuardadoEstaApagadoSolo;

  /// No description provided for @borrarElRegistro2.
  ///
  /// In es, this message translates to:
  /// **'Borrar el registro'**
  String get borrarElRegistro2;

  /// No description provided for @erroresDeEstaSesion.
  ///
  /// In es, this message translates to:
  /// **'ERRORES DE ESTA SESIÓN'**
  String get erroresDeEstaSesion;

  /// No description provided for @ninguno.
  ///
  /// In es, this message translates to:
  /// **'Ninguno. 🎉'**
  String get ninguno;

  /// No description provided for @elRegistroLoUltimoTalComo.
  ///
  /// In es, this message translates to:
  /// **'EL REGISTRO (LO ÚLTIMO, TAL COMO SE MANDA)'**
  String get elRegistroLoUltimoTalComo;

  /// No description provided for @creditos.
  ///
  /// In es, this message translates to:
  /// **'Créditos'**
  String get creditos;

  /// No description provided for @noSePudieronLeerLosCreditos.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron leer los créditos.'**
  String get noSePudieronLeerLosCreditos;

  /// No description provided for @reproductorYAudio.
  ///
  /// In es, this message translates to:
  /// **'Reproductor y audio'**
  String get reproductorYAudio;

  /// No description provided for @contenido.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get contenido;

  /// No description provided for @letras2.
  ///
  /// In es, this message translates to:
  /// **'Letras'**
  String get letras2;

  /// No description provided for @apariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get apariencia;

  /// No description provided for @almacenamiento.
  ///
  /// In es, this message translates to:
  /// **'Almacenamiento'**
  String get almacenamiento;

  /// No description provided for @privacidad.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get privacidad;

  /// No description provided for @actualizaciones.
  ///
  /// In es, this message translates to:
  /// **'Actualizaciones'**
  String get actualizaciones;

  /// No description provided for @acercaDe.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get acercaDe;

  /// No description provided for @kijiDev.
  ///
  /// In es, this message translates to:
  /// **'Kiji Dev'**
  String get kijiDev;

  /// No description provided for @borrarLaBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get borrarLaBusqueda;

  /// No description provided for @noHayNingunaOpcionConEse.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna opción con ese nombre.'**
  String get noHayNingunaOpcionConEse;

  /// No description provided for @recordarLaColaAlCerrar.
  ///
  /// In es, this message translates to:
  /// **'Recordar la cola al cerrar'**
  String get recordarLaColaAlCerrar;

  /// No description provided for @alAbrirKijiVolverALa.
  ///
  /// In es, this message translates to:
  /// **'Al abrir Kiji, volver a la canción y al segundo donde quedó (en pausa).'**
  String get alAbrirKijiVolverALa;

  /// No description provided for @guardarCola.
  ///
  /// In es, this message translates to:
  /// **'guardar cola'**
  String get guardarCola;

  /// No description provided for @alAbrirKijiVuelveALa.
  ///
  /// In es, this message translates to:
  /// **'Al abrir Kiji, vuelve a la canción y al segundo donde quedó, en pausa.'**
  String get alAbrirKijiVuelveALa;

  /// No description provided for @apagado.
  ///
  /// In es, this message translates to:
  /// **'Apagado'**
  String get apagado;

  /// No description provided for @transicionSuaveEntreCanciones.
  ///
  /// In es, this message translates to:
  /// **'Transición suave entre canciones'**
  String get transicionSuaveEntreCanciones;

  /// No description provided for @elFinalDeUnaCancionY.
  ///
  /// In es, this message translates to:
  /// **'El final de una canción y el principio de la siguiente suenan a la vez.'**
  String get elFinalDeUnaCancionY;

  /// No description provided for @sElFinalDeUnaCancion.
  ///
  /// In es, this message translates to:
  /// **'{p0} s: el final de una canción y el principio de la siguiente suenan a la vez.'**
  String sElFinalDeUnaCancion(Object? p0);

  /// No description provided for @transicionSuave.
  ///
  /// In es, this message translates to:
  /// **'Transición suave'**
  String get transicionSuave;

  /// No description provided for @pausarAlSilenciar.
  ///
  /// In es, this message translates to:
  /// **'Pausar al silenciar'**
  String get pausarAlSilenciar;

  /// No description provided for @siBajasElVolumenACero.
  ///
  /// In es, this message translates to:
  /// **'Si bajas el volumen a cero, la música se pausa; al subirlo, sigue.'**
  String get siBajasElVolumenACero;

  /// No description provided for @volumenCero.
  ///
  /// In es, this message translates to:
  /// **'volumen cero'**
  String get volumenCero;

  /// No description provided for @siBajasElVolumenDelTelefono.
  ///
  /// In es, this message translates to:
  /// **'Si bajas el volumen del teléfono a cero, la música se pausa; al subirlo, sigue. Solo en Android.'**
  String get siBajasElVolumenDelTelefono;

  /// No description provided for @retomarAlConectarElBluetooth.
  ///
  /// In es, this message translates to:
  /// **'Retomar al conectar el Bluetooth'**
  String get retomarAlConectarElBluetooth;

  /// No description provided for @alConectarAuricularesOUnParlante.
  ///
  /// In es, this message translates to:
  /// **'Al conectar auriculares o un parlante Bluetooth, la canción en pausa sigue sola.'**
  String get alConectarAuricularesOUnParlante;

  /// No description provided for @alConectarAuricularesOUnParlante2.
  ///
  /// In es, this message translates to:
  /// **'Al conectar auriculares o un parlante Bluetooth, la canción que estaba en pausa sigue sola (como en Echo).'**
  String get alConectarAuricularesOUnParlante2;

  /// No description provided for @ocultarAudiosCortos.
  ///
  /// In es, this message translates to:
  /// **'Ocultar audios cortos'**
  String get ocultarAudiosCortos;

  /// No description provided for @noMostrarEnLaBibliotecaLos.
  ///
  /// In es, this message translates to:
  /// **'No mostrar en la Biblioteca los audios de menos de 30 segundos.'**
  String get noMostrarEnLaBibliotecaLos;

  /// No description provided for @noMuestraEnLaBibliotecaLos.
  ///
  /// In es, this message translates to:
  /// **'No muestra en la Biblioteca los audios de menos de 30 segundos (avisos, sonidos de juegos). No borra nada.'**
  String get noMuestraEnLaBibliotecaLos;

  /// No description provided for @fuentesDeLetras.
  ///
  /// In es, this message translates to:
  /// **'Fuentes de letras'**
  String get fuentesDeLetras;

  /// No description provided for @dondeBuscaKijiLasLetrasCada.
  ///
  /// In es, this message translates to:
  /// **'Dónde busca Kiji las letras; cada fuente se puede apagar.'**
  String get dondeBuscaKijiLasLetrasCada;

  /// No description provided for @traduccionDeLetras.
  ///
  /// In es, this message translates to:
  /// **'Traducción de letras'**
  String get traduccionDeLetras;

  /// No description provided for @enTuTelefonoAnonimaOCon.
  ///
  /// In es, this message translates to:
  /// **'En tu dispositivo (privada) o con IA (Beta).'**
  String get enTuTelefonoAnonimaOCon;

  /// No description provided for @enTuTelefono.
  ///
  /// In es, this message translates to:
  /// **'en tu dispositivo'**
  String get enTuTelefono;

  /// No description provided for @al.
  ///
  /// In es, this message translates to:
  /// **'Al {p0} · {p1}'**
  String al(Object? p0, Object? p1);

  /// No description provided for @reducirAnimaciones.
  ///
  /// In es, this message translates to:
  /// **'Reducir animaciones'**
  String get reducirAnimaciones;

  /// No description provided for @sinAnimacionesDecorativasComoElAnillo.
  ///
  /// In es, this message translates to:
  /// **'Sin animaciones decorativas, como el anillo que respira del botón play.'**
  String get sinAnimacionesDecorativasComoElAnillo;

  /// No description provided for @sinAnimacionesDecorativasPorEjemploEl.
  ///
  /// In es, this message translates to:
  /// **'Sin animaciones decorativas (por ejemplo, el anillo que respira del botón play).'**
  String get sinAnimacionesDecorativasPorEjemploEl;

  /// No description provided for @noUsaLosDatosMovilesPara.
  ///
  /// In es, this message translates to:
  /// **'No usa los datos móviles para descargar.'**
  String get noUsaLosDatosMovilesPara;

  /// No description provided for @limiteDeEspacioParaDescargas.
  ///
  /// In es, this message translates to:
  /// **'Límite de espacio para descargas'**
  String get limiteDeEspacioParaDescargas;

  /// No description provided for @usado.
  ///
  /// In es, this message translates to:
  /// **'Usado: {p0}'**
  String usado(Object? p0);

  /// No description provided for @limiteDeLaCache.
  ///
  /// In es, this message translates to:
  /// **'Límite de la caché'**
  String get limiteDeLaCache;

  /// No description provided for @loQueYaEscuchasteSeGuarda.
  ///
  /// In es, this message translates to:
  /// **'Lo que ya escuchaste se guarda para no bajarlo otra vez.'**
  String get loQueYaEscuchasteSeGuarda;

  /// No description provided for @loYaEscuchadoSeGuardaPara.
  ///
  /// In es, this message translates to:
  /// **'Lo ya escuchado se guarda para no bajarlo otra vez. Lo más viejo se borra solo.'**
  String get loYaEscuchadoSeGuardaPara;

  /// No description provided for @vaciarLaCache.
  ///
  /// In es, this message translates to:
  /// **'Vaciar la caché'**
  String get vaciarLaCache;

  /// No description provided for @liberaEspacioLasDescargasNoSe.
  ///
  /// In es, this message translates to:
  /// **'Libera espacio. Las descargas no se tocan.'**
  String get liberaEspacioLasDescargasNoSe;

  /// No description provided for @vaciarLaCache2.
  ///
  /// In es, this message translates to:
  /// **'¿Vaciar la caché?'**
  String get vaciarLaCache2;

  /// No description provided for @lasCancionesQueYaEscuchasteSe.
  ///
  /// In es, this message translates to:
  /// **'Las canciones que ya escuchaste se van a volver a bajar la próxima vez. Las descargas no se tocan.'**
  String get lasCancionesQueYaEscuchasteSe;

  /// No description provided for @vaciar.
  ///
  /// In es, this message translates to:
  /// **'Vaciar'**
  String get vaciar;

  /// No description provided for @cacheVaciada.
  ///
  /// In es, this message translates to:
  /// **'Caché vaciada'**
  String get cacheVaciada;

  /// No description provided for @ahorroDeDatos.
  ///
  /// In es, this message translates to:
  /// **'Ahorro de datos'**
  String get ahorroDeDatos;

  /// No description provided for @conDatosMovilesYoutubeSuenaEn.
  ///
  /// In es, this message translates to:
  /// **'Con datos móviles, YouTube suena en calidad baja. Con WiFi, en la mejor.'**
  String get conDatosMovilesYoutubeSuenaEn;

  /// No description provided for @conDatosMovilesYoutubeSuenaEn2.
  ///
  /// In es, this message translates to:
  /// **'Con datos móviles, YouTube suena en la calidad más baja (gasta unas 4 veces menos). Con WiFi, siempre en la mejor.'**
  String get conDatosMovilesYoutubeSuenaEn2;

  /// No description provided for @verYBorrarDescargas.
  ///
  /// In es, this message translates to:
  /// **'Ver y borrar descargas'**
  String get verYBorrarDescargas;

  /// No description provided for @sinConexion3.
  ///
  /// In es, this message translates to:
  /// **'sin conexion'**
  String get sinConexion3;

  /// No description provided for @queGuardaKiji.
  ///
  /// In es, this message translates to:
  /// **'Qué guarda Kiji'**
  String get queGuardaKiji;

  /// No description provided for @sinCuentasSinAnunciosYSin.
  ///
  /// In es, this message translates to:
  /// **'Sin cuentas, sin anuncios y sin telemetría.'**
  String get sinCuentasSinAnunciosYSin;

  /// No description provided for @sinCuentasSinAnunciosYSin2.
  ///
  /// In es, this message translates to:
  /// **'Sin cuentas, sin anuncios y sin telemetría. Tu cola, tus descargas, tu historial y tus me gusta se guardan solo en este dispositivo.'**
  String get sinCuentasSinAnunciosYSin2;

  /// No description provided for @letrasYTraduccion.
  ///
  /// In es, this message translates to:
  /// **'Letras y traducción'**
  String get letrasYTraduccion;

  /// No description provided for @queSeEnviaAlBuscarO.
  ///
  /// In es, this message translates to:
  /// **'Qué se envía al buscar o traducir una letra.'**
  String get queSeEnviaAlBuscarO;

  /// No description provided for @alAbrirUnaLetraCadaFuente.
  ///
  /// In es, this message translates to:
  /// **'Al abrir una letra, cada fuente recibe solo título, artista, álbum, duración o el id del video. La traducción en el dispositivo no envía nada (solo se baja el modelo del idioma, una vez). Gemini es opcional y está apagado: si lo activas, las líneas de la letra van a Google con tu clave, que queda cifrada solo en este dispositivo.'**
  String get alAbrirUnaLetraCadaFuente;

  /// No description provided for @actualizacionesYGithub.
  ///
  /// In es, this message translates to:
  /// **'Actualizaciones y GitHub'**
  String get actualizacionesYGithub;

  /// No description provided for @queVeGithubCuandoKijiBusca.
  ///
  /// In es, this message translates to:
  /// **'Qué ve GitHub cuando Kiji busca una versión nueva.'**
  String get queVeGithubCuandoKijiBusca;

  /// No description provided for @recomendacionesDeInicio.
  ///
  /// In es, this message translates to:
  /// **'Recomendaciones de Inicio'**
  String get recomendacionesDeInicio;

  /// No description provided for @queSeLePideAYoutube.
  ///
  /// In es, this message translates to:
  /// **'Qué se le pide a YouTube Music para \"Porque escuchaste\", \"Mezcla\" y \"Descubre\".'**
  String get queSeLePideAYoutube;

  /// No description provided for @tuGustoSeCalculaEnEste.
  ///
  /// In es, this message translates to:
  /// **'Tu gusto se calcula en este dispositivo. A YouTube Music solo se le piden, sin cuenta, las canciones relacionadas con hasta 5 que escuchaste (solo su id). Tu historial no sale de aquí.'**
  String get tuGustoSeCalculaEnEste;

  /// No description provided for @borrarLasBusquedasRecientes.
  ///
  /// In es, this message translates to:
  /// **'Borrar las búsquedas recientes'**
  String get borrarLasBusquedasRecientes;

  /// No description provided for @lasQueAparecenEnBuscarAntes.
  ///
  /// In es, this message translates to:
  /// **'Las que aparecen en Buscar antes de escribir.'**
  String get lasQueAparecenEnBuscarAntes;

  /// No description provided for @guardadasEnEsteDispositivo.
  ///
  /// In es, this message translates to:
  /// **'{p0} guardadas en este dispositivo'**
  String guardadasEnEsteDispositivo(Object? p0);

  /// No description provided for @busquedasBorradas.
  ///
  /// In es, this message translates to:
  /// **'Búsquedas borradas'**
  String get busquedasBorradas;

  /// No description provided for @borrarElHistorialDeEscucha.
  ///
  /// In es, this message translates to:
  /// **'Borrar el historial de escucha'**
  String get borrarElHistorialDeEscucha;

  /// No description provided for @vaciaEscuchadoRecientementeYParaTi.
  ///
  /// In es, this message translates to:
  /// **'Vacía \"Escuchado recientemente\" y \"Para ti\".'**
  String get vaciaEscuchadoRecientementeYParaTi;

  /// No description provided for @cancionesRecordadas.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 canción recordada} other{{p0} canciones recordadas}}'**
  String cancionesRecordadas(int p0);

  /// No description provided for @borrarElHistorial.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el historial?'**
  String get borrarElHistorial;

  /// No description provided for @inicioDejaDeMostrarEscuchadoRecientement.
  ///
  /// In es, this message translates to:
  /// **'Inicio deja de mostrar \"Escuchado recientemente\" y \"Para ti\" hasta que vuelvas a escuchar música. No borra canciones ni descargas.'**
  String get inicioDejaDeMostrarEscuchadoRecientement;

  /// No description provided for @historialBorrado.
  ///
  /// In es, this message translates to:
  /// **'Historial borrado'**
  String get historialBorrado;

  /// No description provided for @datosDelReproductorDeYoutubeGithub.
  ///
  /// In es, this message translates to:
  /// **'Datos del reproductor de YouTube (GitHub)'**
  String get datosDelReproductorDeYoutubeGithub;

  /// No description provided for @queSeConsultaParaPoderDescifrar.
  ///
  /// In es, this message translates to:
  /// **'Qué se consulta para poder descifrar el audio.'**
  String get queSeConsultaParaPoderDescifrar;

  /// No description provided for @youtubeCambiaSuReproductorCadaPocos.
  ///
  /// In es, this message translates to:
  /// **'YouTube cambia su reproductor cada pocos días. Para seguir descifrando el audio, Kiji baja como mucho cada 6 horas una tabla pública (player_configs.json del proyecto libre zemer-cipher, en GitHub), igual que Echo y Metrolist. GitHub ve esa consulta como una visita a una página; no se manda nada tuyo.'**
  String get youtubeCambiaSuReproductorCadaPocos;

  /// No description provided for @pruebasAutomaticasDelExtractor.
  ///
  /// In es, this message translates to:
  /// **'Pruebas automáticas del extractor'**
  String get pruebasAutomaticasDelExtractor;

  /// No description provided for @cada12HPruebaLasFormas.
  ///
  /// In es, this message translates to:
  /// **'Cada 12 h prueba las formas con canciones de control; solo avisa si fallan todas.'**
  String get cada12HPruebaLasFormas;

  /// No description provided for @alAbrirKijiSiPasaron12.
  ///
  /// In es, this message translates to:
  /// **'Al abrir Kiji (si pasaron 12 h), cada 12 h en la PC y una vez por día en Android (solo con WiFi y batería no baja). Usa 3 canciones de control, nunca tus datos. Solo avisa si no funciona ninguna forma.'**
  String get alAbrirKijiSiPasaron12;

  /// No description provided for @saludDelExtractor.
  ///
  /// In es, this message translates to:
  /// **'Salud del Extractor'**
  String get saludDelExtractor;

  /// No description provided for @comoEstaFuncionandoYoutubeHoy.
  ///
  /// In es, this message translates to:
  /// **'Cómo está funcionando YouTube hoy.'**
  String get comoEstaFuncionandoYoutubeHoy;

  /// No description provided for @cuentaDeGoogleOpcional.
  ///
  /// In es, this message translates to:
  /// **'Cuenta de Google (opcional)'**
  String get cuentaDeGoogleOpcional;

  /// No description provided for @soloParaCancionesQueYoutubeEntrega.
  ///
  /// In es, this message translates to:
  /// **'Solo para canciones que YouTube entrega únicamente a cuentas.'**
  String get soloParaCancionesQueYoutubeEntrega;

  /// No description provided for @iniciarSesion2.
  ///
  /// In es, this message translates to:
  /// **'iniciar sesion'**
  String get iniciarSesion2;

  /// No description provided for @cerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'cerrar sesion'**
  String get cerrarSesion;

  /// No description provided for @sesionIniciada2.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get sesionIniciada2;

  /// No description provided for @tocaParaVerOCerrarLa.
  ///
  /// In es, this message translates to:
  /// **'Toca para ver o cerrar la sesión.'**
  String get tocaParaVerOCerrarLa;

  /// No description provided for @guardarUnRegistroEnEsteDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Guardar un registro en este dispositivo'**
  String get guardarUnRegistroEnEsteDispositivo;

  /// No description provided for @ayudaAEntenderUnaFallaSin.
  ///
  /// In es, this message translates to:
  /// **'Ayuda a entender una falla. Sin datos personales, ocupa como mucho 1 MB y nunca sale del dispositivo si tú no lo mandas.'**
  String get ayudaAEntenderUnaFallaSin;

  /// No description provided for @ofrecerUnInformeCuandoAlgoFalla.
  ///
  /// In es, this message translates to:
  /// **'Ofrecer un informe cuando algo falla'**
  String get ofrecerUnInformeCuandoAlgoFalla;

  /// No description provided for @kijiPreguntaSiQuieresAvisarAl.
  ///
  /// In es, this message translates to:
  /// **'Kiji pregunta si quieres avisar al desarrollador. Nunca manda nada solo.'**
  String get kijiPreguntaSiQuieresAvisarAl;

  /// No description provided for @verElRegistroYLosInformes.
  ///
  /// In es, this message translates to:
  /// **'Ver el registro y los informes'**
  String get verElRegistroYLosInformes;

  /// No description provided for @leerElRegistroDescargarUnInforme.
  ///
  /// In es, this message translates to:
  /// **'Leer el registro, descargar un informe (.txt) o mandarlo al desarrollador.'**
  String get leerElRegistroDescargarUnInforme;

  /// No description provided for @herramientasDeDesarrollo.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de desarrollo'**
  String get herramientasDeDesarrollo;

  /// No description provided for @registroEnVivoExtractorCacheY.
  ///
  /// In es, this message translates to:
  /// **'Registro en vivo, extractor, caché y descargas.'**
  String get registroEnVivoExtractorCacheY;

  /// No description provided for @buscarActualizaciones.
  ///
  /// In es, this message translates to:
  /// **'Buscar actualizaciones'**
  String get buscarActualizaciones;

  /// No description provided for @unaVezPorDiaPreguntaA.
  ///
  /// In es, this message translates to:
  /// **'Una vez por día pregunta a GitHub si hay una versión nueva. Solo la baja si tocas Actualizar.'**
  String get unaVezPorDiaPreguntaA;

  /// No description provided for @unaVezPorDiaPreguntaA2.
  ///
  /// In es, this message translates to:
  /// **'Una vez por día pregunta a GitHub si hay una versión nueva y te muestra sus novedades. Nunca baja ni instala nada por su cuenta: solo si tocas Actualizar, y después de comprobar el archivo.'**
  String get unaVezPorDiaPreguntaA2;

  /// No description provided for @versionDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Versión de Kiji'**
  String get versionDeKiji;

  /// No description provided for @buscarAhoraYVerLasNovedades.
  ///
  /// In es, this message translates to:
  /// **'Buscar ahora y ver las novedades.'**
  String get buscarAhoraYVerLasNovedades;

  /// No description provided for @buscarAhora.
  ///
  /// In es, this message translates to:
  /// **'buscar ahora'**
  String get buscarAhora;

  /// No description provided for @importarDesdeOtraApp.
  ///
  /// In es, this message translates to:
  /// **'Importar desde otra app'**
  String get importarDesdeOtraApp;

  /// No description provided for @echoMetrolistInnertuneOutertuneM3uExport.
  ///
  /// In es, this message translates to:
  /// **'Echo, Metrolist, InnerTune, OuterTune, .m3u, Spotify, Apple Music, Google Takeout y Exportify.'**
  String get echoMetrolistInnertuneOutertuneM3uExport;

  /// No description provided for @playlistsMeGustaEHistorialDe.
  ///
  /// In es, this message translates to:
  /// **'Playlists, me gusta e historial de Echo, Metrolist, InnerTune u OuterTune (.backup), .m3u, y los archivos que exportan Spotify, Apple Music, Google Takeout o Exportify. También exportar tus playlists.'**
  String get playlistsMeGustaEHistorialDe;

  /// No description provided for @copiaDeSeguridadDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad de Kiji'**
  String get copiaDeSeguridadDeKiji;

  /// No description provided for @copiaDiariaAutomaticaEnDocumentosKiji.
  ///
  /// In es, this message translates to:
  /// **'Copia diaria automática en Documentos/Kiji; restaurar con vista previa.'**
  String get copiaDiariaAutomaticaEnDocumentosKiji;

  /// No description provided for @copiaAutomaticaApagada.
  ///
  /// In es, this message translates to:
  /// **'Copia automática apagada'**
  String get copiaAutomaticaApagada;

  /// No description provided for @ultima.
  ///
  /// In es, this message translates to:
  /// **'última: {p0}'**
  String ultima(Object? p0);

  /// No description provided for @softwareLibreGpl30.
  ///
  /// In es, this message translates to:
  /// **'Software libre (GPL-3.0).'**
  String get softwareLibreGpl30;

  /// No description provided for @canalCompiladaElSoftwareLibreGpl.
  ///
  /// In es, this message translates to:
  /// **'Canal {p0} · compilada el {p1}\nSoftware libre (GPL-3.0). Sin pagos, sin anuncios y sin telemetría.'**
  String canalCompiladaElSoftwareLibreGpl(Object? p0, Object? p1);

  /// No description provided for @losProyectosLibresEnLosQue.
  ///
  /// In es, this message translates to:
  /// **'Los proyectos libres en los que se basa Kiji.'**
  String get losProyectosLibresEnLosQue;

  /// No description provided for @temporizadorLaMusicaQuedoEnPausa.
  ///
  /// In es, this message translates to:
  /// **'Temporizador: la música quedó en pausa. Que descanses.'**
  String get temporizadorLaMusicaQuedoEnPausa;

  /// No description provided for @enUnosMinutos.
  ///
  /// In es, this message translates to:
  /// **'En unos minutos'**
  String get enUnosMinutos;

  /// No description provided for @minutos.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get minutos;

  /// No description provided for @alTerminarEstaCancion.
  ///
  /// In es, this message translates to:
  /// **'Al terminar esta canción'**
  String get alTerminarEstaCancion;

  /// No description provided for @estaCancion.
  ///
  /// In es, this message translates to:
  /// **'Esta canción'**
  String get estaCancion;

  /// No description provided for @alTerminarLaCola.
  ///
  /// In es, this message translates to:
  /// **'Al terminar la cola'**
  String get alTerminarLaCola;

  /// No description provided for @finDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'Fin de la cola'**
  String get finDeLaCola;

  /// No description provided for @hastaUnaCancionDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'Hasta una canción de la cola'**
  String get hastaUnaCancionDeLaCola;

  /// No description provided for @hastaCancion.
  ///
  /// In es, this message translates to:
  /// **'Hasta canción'**
  String get hastaCancion;

  /// No description provided for @enUnMomentoExacto.
  ///
  /// In es, this message translates to:
  /// **'En un momento exacto'**
  String get enUnMomentoExacto;

  /// No description provided for @momentoExacto.
  ///
  /// In es, this message translates to:
  /// **'Momento exacto'**
  String get momentoExacto;

  /// No description provided for @laCancion.
  ///
  /// In es, this message translates to:
  /// **'la canción'**
  String get laCancion;

  /// No description provided for @seQuitoDeLaColaEl.
  ///
  /// In es, this message translates to:
  /// **'Se quitó «{p0}» de la cola: el temporizador se apagó.'**
  String seQuitoDeLaColaEl(Object? p0);

  /// No description provided for @cambioLaCancionElTemporizadorDe.
  ///
  /// In es, this message translates to:
  /// **'Cambió la canción: el temporizador de momento exacto se apagó.'**
  String get cambioLaCancionElTemporizadorDe;

  /// No description provided for @temporizador.
  ///
  /// In es, this message translates to:
  /// **'Temporizador'**
  String get temporizador;

  /// No description provided for @laMusicaBajaDeAPoco.
  ///
  /// In es, this message translates to:
  /// **'La música baja de a poco durante los últimos 30 segundos (o menos, si falta poco) y queda en pausa.'**
  String get laMusicaBajaDeAPoco;

  /// No description provided for @alTerminar.
  ///
  /// In es, this message translates to:
  /// **'Al terminar «{p0}»'**
  String alTerminar(Object? p0);

  /// No description provided for @enElDe.
  ///
  /// In es, this message translates to:
  /// **'En el {p0} de «{p1}»'**
  String enElDe(Object? p0, Object? p1);

  /// No description provided for @activo.
  ///
  /// In es, this message translates to:
  /// **'ACTIVO'**
  String get activo;

  /// No description provided for @faltan.
  ///
  /// In es, this message translates to:
  /// **'Faltan {p0}'**
  String faltan(Object? p0);

  /// No description provided for @apagarElTemporizador.
  ///
  /// In es, this message translates to:
  /// **'Apagar el temporizador'**
  String get apagarElTemporizador;

  /// No description provided for @enUnosMinutos2.
  ///
  /// In es, this message translates to:
  /// **'EN UNOS MINUTOS'**
  String get enUnosMinutos2;

  /// No description provided for @otroNumeroDeMinutos.
  ///
  /// In es, this message translates to:
  /// **'Otro número de minutos'**
  String get otroNumeroDeMinutos;

  /// No description provided for @de1A600.
  ///
  /// In es, this message translates to:
  /// **'De 1 a 600'**
  String get de1A600;

  /// No description provided for @iniciar.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get iniciar;

  /// No description provided for @paraHastaUnaCancionEligelaEn.
  ///
  /// In es, this message translates to:
  /// **'Para \"hasta una canción\", elígela en la Cola (menú ⋮ → luna).'**
  String get paraHastaUnaCancionEligelaEn;

  /// No description provided for @eligeElSegundoDeLaCancion.
  ///
  /// In es, this message translates to:
  /// **'Elige el segundo de la canción que suena'**
  String get eligeElSegundoDeLaCancion;

  /// No description provided for @marcarEnLaOnda.
  ///
  /// In es, this message translates to:
  /// **'Marcar en la onda'**
  String get marcarEnLaOnda;

  /// No description provided for @tocaLaOndaDelReproductorDonde.
  ///
  /// In es, this message translates to:
  /// **'Toca la onda del reproductor donde quieres que se pause'**
  String get tocaLaOndaDelReproductorDonde;

  /// No description provided for @pausarEnEsteMomento.
  ///
  /// In es, this message translates to:
  /// **'Pausar en este momento'**
  String get pausarEnEsteMomento;

  /// No description provided for @eseMomentoYaPasoLaMusica.
  ///
  /// In es, this message translates to:
  /// **'Ese momento ya pasó: la música se pausa cuando vuelva ahí (si vuelves atrás o la canción se repite).'**
  String get eseMomentoYaPasoLaMusica;

  /// No description provided for @laMusicaSeVaAPausar2.
  ///
  /// In es, this message translates to:
  /// **'La música se va a pausar en el {p0}{p1}.'**
  String laMusicaSeVaAPausar2(Object? p0, Object? p1);

  /// No description provided for @tocaLaOndaDondeQuieresQue.
  ///
  /// In es, this message translates to:
  /// **'Toca la onda donde quieres que se pause'**
  String get tocaLaOndaDondeQuieresQue;

  /// No description provided for @youtubeNoDijoElTamanoDel2.
  ///
  /// In es, this message translates to:
  /// **'YouTube no dijo el tamaño del audio'**
  String get youtubeNoDijoElTamanoDel2;

  /// No description provided for @youtubeRechazoElAudioHttpY.
  ///
  /// In es, this message translates to:
  /// **'YouTube rechazó el audio (HTTP {p0}) y no hubo otra URL'**
  String youtubeRechazoElAudioHttpY(Object? p0);

  /// No description provided for @youtubeRechazoElAudioHttp.
  ///
  /// In es, this message translates to:
  /// **'YouTube rechazó el audio (HTTP {p0})'**
  String youtubeRechazoElAudioHttp(Object? p0);

  /// No description provided for @reproduccion2.
  ///
  /// In es, this message translates to:
  /// **'Reproducción'**
  String get reproduccion2;

  /// No description provided for @controlesDeLaMusicaQueEsta.
  ///
  /// In es, this message translates to:
  /// **'Controles de la música que está sonando'**
  String get controlesDeLaMusicaQueEsta;

  /// No description provided for @sinConexionAInternet.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet.'**
  String get sinConexionAInternet;

  /// No description provided for @llegasteAlLimiteGratuitoDeGemini.
  ///
  /// In es, this message translates to:
  /// **'Llegaste al límite gratuito de Gemini por hoy. Prueba mañana.'**
  String get llegasteAlLimiteGratuitoDeGemini;

  /// No description provided for @laClaveNoEsValidaRevisala.
  ///
  /// In es, this message translates to:
  /// **'La clave no es válida. Revisala.'**
  String get laClaveNoEsValidaRevisala;

  /// No description provided for @googleRechazoLaClaveOEl.
  ///
  /// In es, this message translates to:
  /// **'Google rechazó la clave (o el nivel gratuito no está disponible en tu país).'**
  String get googleRechazoLaClaveOEl;

  /// No description provided for @geminiNoRespondioHttp.
  ///
  /// In es, this message translates to:
  /// **'Gemini no respondió (HTTP {p0}).'**
  String geminiNoRespondioHttp(Object? p0);

  /// No description provided for @geminiRespondioAlgoQueKijiNo.
  ///
  /// In es, this message translates to:
  /// **'Gemini respondió algo que Kiji no entiende.'**
  String get geminiRespondioAlgoQueKijiNo;

  /// No description provided for @geminiDevolvioOtraCantidadDeLineas.
  ///
  /// In es, this message translates to:
  /// **'Gemini devolvió otra cantidad de líneas. Prueba de nuevo.'**
  String get geminiDevolvioOtraCantidadDeLineas;

  /// No description provided for @noSePudoSaberEnQue.
  ///
  /// In es, this message translates to:
  /// **'No se pudo saber en qué idioma está la letra.'**
  String get noSePudoSaberEnQue;

  /// No description provided for @laLetraYaEstaEn.
  ///
  /// In es, this message translates to:
  /// **'La letra ya está en {p0}.'**
  String laLetraYaEstaEn(Object? p0);

  /// No description provided for @noSePudoConsultarLaLista.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar la lista de idiomas (¿sin conexión?).'**
  String get noSePudoConsultarLaLista;

  /// No description provided for @todaviaNoHayTraduccionDeA.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay traducción de {p0} a {p1}.'**
  String todaviaNoHayTraduccionDeA(Object? p0, Object? p1);

  /// No description provided for @faltaLaClaveDeGeminiConfiguracion.
  ///
  /// In es, this message translates to:
  /// **'Falta la clave de Gemini (Configuración → Letras → Traducción).'**
  String get faltaLaClaveDeGeminiConfiguracion;

  /// No description provided for @espanol.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get espanol;

  /// No description provided for @ingles.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get ingles;

  /// No description provided for @portugues.
  ///
  /// In es, this message translates to:
  /// **'Portugués'**
  String get portugues;

  /// No description provided for @frances.
  ///
  /// In es, this message translates to:
  /// **'Francés'**
  String get frances;

  /// No description provided for @italiano.
  ///
  /// In es, this message translates to:
  /// **'Italiano'**
  String get italiano;

  /// No description provided for @aleman.
  ///
  /// In es, this message translates to:
  /// **'Alemán'**
  String get aleman;

  /// No description provided for @neerlandes.
  ///
  /// In es, this message translates to:
  /// **'Neerlandés'**
  String get neerlandes;

  /// No description provided for @catalan.
  ///
  /// In es, this message translates to:
  /// **'Catalán'**
  String get catalan;

  /// No description provided for @polaco.
  ///
  /// In es, this message translates to:
  /// **'Polaco'**
  String get polaco;

  /// No description provided for @ruso.
  ///
  /// In es, this message translates to:
  /// **'Ruso'**
  String get ruso;

  /// No description provided for @ucraniano.
  ///
  /// In es, this message translates to:
  /// **'Ucraniano'**
  String get ucraniano;

  /// No description provided for @turco.
  ///
  /// In es, this message translates to:
  /// **'Turco'**
  String get turco;

  /// No description provided for @arabe.
  ///
  /// In es, this message translates to:
  /// **'Árabe'**
  String get arabe;

  /// No description provided for @hebreo.
  ///
  /// In es, this message translates to:
  /// **'Hebreo'**
  String get hebreo;

  /// No description provided for @hindi.
  ///
  /// In es, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @japones.
  ///
  /// In es, this message translates to:
  /// **'Japonés'**
  String get japones;

  /// No description provided for @coreano.
  ///
  /// In es, this message translates to:
  /// **'Coreano'**
  String get coreano;

  /// No description provided for @chinoSimplificado.
  ///
  /// In es, this message translates to:
  /// **'Chino (simplificado)'**
  String get chinoSimplificado;

  /// No description provided for @chinoTradicional.
  ///
  /// In es, this message translates to:
  /// **'Chino (tradicional)'**
  String get chinoTradicional;

  /// No description provided for @indonesio.
  ///
  /// In es, this message translates to:
  /// **'Indonesio'**
  String get indonesio;

  /// No description provided for @vietnamita.
  ///
  /// In es, this message translates to:
  /// **'Vietnamita'**
  String get vietnamita;

  /// No description provided for @tailandes.
  ///
  /// In es, this message translates to:
  /// **'Tailandés'**
  String get tailandes;

  /// No description provided for @sueco.
  ///
  /// In es, this message translates to:
  /// **'Sueco'**
  String get sueco;

  /// No description provided for @danes.
  ///
  /// In es, this message translates to:
  /// **'Danés'**
  String get danes;

  /// No description provided for @noruego.
  ///
  /// In es, this message translates to:
  /// **'Noruego'**
  String get noruego;

  /// No description provided for @fines.
  ///
  /// In es, this message translates to:
  /// **'Finés'**
  String get fines;

  /// No description provided for @griego.
  ///
  /// In es, this message translates to:
  /// **'Griego'**
  String get griego;

  /// No description provided for @checo.
  ///
  /// In es, this message translates to:
  /// **'Checo'**
  String get checo;

  /// No description provided for @rumano.
  ///
  /// In es, this message translates to:
  /// **'Rumano'**
  String get rumano;

  /// No description provided for @hungaro.
  ///
  /// In es, this message translates to:
  /// **'Húngaro'**
  String get hungaro;

  /// No description provided for @laLetraSeTraduceDentroDe.
  ///
  /// In es, this message translates to:
  /// **'La letra se traduce dentro de tu dispositivo. No se envía a nadie y no pierdes anonimato. Solo una vez por idioma se descarga el modelo de traducción (el servidor solo sabe que alguien bajó ese idioma, no qué canción). Es buena para entender la letra, aunque a veces suena literal.'**
  String get laLetraSeTraduceDentroDe;

  /// No description provided for @tituloArtistaAlbumYDuracion.
  ///
  /// In es, this message translates to:
  /// **'título, artista, álbum y duración'**
  String get tituloArtistaAlbumYDuracion;

  /// No description provided for @tituloArtistaAlbumDuracionEId.
  ///
  /// In es, this message translates to:
  /// **'título, artista, álbum, duración e id del video'**
  String get tituloArtistaAlbumDuracionEId;

  /// No description provided for @tituloYArtista.
  ///
  /// In es, this message translates to:
  /// **'título y artista'**
  String get tituloYArtista;

  /// No description provided for @idDelVideoOTituloArtista.
  ///
  /// In es, this message translates to:
  /// **'id del video, o título, artista y duración'**
  String get idDelVideoOTituloArtista;

  /// No description provided for @tituloArtistaYDuracion.
  ///
  /// In es, this message translates to:
  /// **'título, artista y duración'**
  String get tituloArtistaYDuracion;

  /// No description provided for @idDelVideoAYoutube.
  ///
  /// In es, this message translates to:
  /// **'id del video (a YouTube)'**
  String get idDelVideoAYoutube;

  /// No description provided for @idDelVideoAYoutubeMusic.
  ///
  /// In es, this message translates to:
  /// **'id del video (a YouTube Music)'**
  String get idDelVideoAYoutubeMusic;

  /// No description provided for @kijiBuscaLaLetraPrimeroEn.
  ///
  /// In es, this message translates to:
  /// **'Kiji busca la letra primero en el archivo (sin internet) y después en estas fuentes, en este orden, hasta que una la tenga. Arrastra para cambiar el orden. Solo se busca cuando abres la letra, y cada fuente recibe únicamente lo que dice abajo; nada tuyo.'**
  String get kijiBuscaLaLetraPrimeroEn;

  /// No description provided for @arrastrarParaCambiarElOrden.
  ///
  /// In es, this message translates to:
  /// **'Arrastrar para cambiar el orden'**
  String get arrastrarParaCambiarElOrden;

  /// No description provided for @recibe.
  ///
  /// In es, this message translates to:
  /// **'Recibe: {p0}'**
  String recibe(Object? p0);

  /// No description provided for @originalYTraduccionSeVenLinea.
  ///
  /// In es, this message translates to:
  /// **'Original y traducción se ven línea por línea (en la letra: ⋮ → Traducir la letra). Cada traducción se guarda para no repetirla.'**
  String get originalYTraduccionSeVenLinea;

  /// No description provided for @traducirAl.
  ///
  /// In es, this message translates to:
  /// **'Traducir al'**
  String get traducirAl;

  /// No description provided for @n1EnTuTelefonoAnonimo.
  ///
  /// In es, this message translates to:
  /// **'1 · En tu dispositivo (anónimo)'**
  String get n1EnTuTelefonoAnonimo;

  /// No description provided for @idiomasBajados.
  ///
  /// In es, this message translates to:
  /// **'IDIOMAS BAJADOS'**
  String get idiomasBajados;

  /// No description provided for @ningunoTodaviaSeBajanSolosAvisando.
  ///
  /// In es, this message translates to:
  /// **'Ninguno todavía: se bajan solos (avisando el tamaño) la primera vez que traduces.'**
  String get ningunoTodaviaSeBajanSolosAvisando;

  /// No description provided for @n2ConIaGemini.
  ///
  /// In es, this message translates to:
  /// **'2 · Con IA (Gemini)'**
  String get n2ConIaGemini;

  /// No description provided for @traducirConGemini.
  ///
  /// In es, this message translates to:
  /// **'Traducir con Gemini'**
  String get traducirConGemini;

  /// No description provided for @apagadoAntesDeActivarloVasA.
  ///
  /// In es, this message translates to:
  /// **'Apagado. Antes de activarlo vas a ver qué implica.'**
  String get apagadoAntesDeActivarloVasA;

  /// No description provided for @usarGeminiParaTraducir.
  ///
  /// In es, this message translates to:
  /// **'Usar Gemini para traducir'**
  String get usarGeminiParaTraducir;

  /// No description provided for @siLoApagasSeTraduceEn.
  ///
  /// In es, this message translates to:
  /// **'Si lo apagas, se traduce en el dispositivo.'**
  String get siLoApagasSeTraduceEn;

  /// No description provided for @pierdesParteDelAnonimatoLasLineas.
  ///
  /// In es, this message translates to:
  /// **'Pierdes parte del anonimato: las líneas de la letra se envían a Google, asociadas a tu cuenta de Google (por la clave).'**
  String get pierdesParteDelAnonimatoLasLineas;

  /// No description provided for @enElNivelGratuitoGoogleUsa.
  ///
  /// In es, this message translates to:
  /// **'En el nivel gratuito, Google usa ese contenido para mejorar sus productos y personas de Google pueden leerlo (Google dice que lo separa de tu cuenta antes).'**
  String get enElNivelGratuitoGoogleUsa;

  /// No description provided for @kijiNoEnviaTuNombreTu.
  ///
  /// In es, this message translates to:
  /// **'Kiji NO envía tu nombre, tu historial ni tu biblioteca: solo las líneas de la letra y el idioma de destino.'**
  String get kijiNoEnviaTuNombreTu;

  /// No description provided for @requisitosDeGoogleTener18Anos.
  ///
  /// In es, this message translates to:
  /// **'Requisitos de Google: tener 18 años o más. En Europa, Reino Unido y Suiza el nivel gratuito no está permitido para esto.'**
  String get requisitosDeGoogleTener18Anos;

  /// No description provided for @antesDeUsarGemini.
  ///
  /// In es, this message translates to:
  /// **'Antes de usar Gemini'**
  String get antesDeUsarGemini;

  /// No description provided for @queCambiaSiActivasLaTraduccion.
  ///
  /// In es, this message translates to:
  /// **'Qué cambia si activas la traducción con Gemini'**
  String get queCambiaSiActivasLaTraduccion;

  /// No description provided for @siNoQuieresNadaDeEsto.
  ///
  /// In es, this message translates to:
  /// **'Si no quieres nada de esto, la traducción en tu dispositivo sigue disponible y es anónima.'**
  String get siNoQuieresNadaDeEsto;

  /// No description provided for @entiendoActivar.
  ///
  /// In es, this message translates to:
  /// **'Entiendo, activar'**
  String get entiendoActivar;

  /// No description provided for @mejorNo.
  ///
  /// In es, this message translates to:
  /// **'Mejor no'**
  String get mejorNo;

  /// No description provided for @pegaLaClavePrimero.
  ///
  /// In es, this message translates to:
  /// **'Pega la clave primero.'**
  String get pegaLaClavePrimero;

  /// No description provided for @noSePudoGuardarLaClave.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la clave cifrada en este dispositivo.'**
  String get noSePudoGuardarLaClave;

  /// No description provided for @laClaveAndaGuardadaCifrada.
  ///
  /// In es, this message translates to:
  /// **'La clave anda. Guardada cifrada.'**
  String get laClaveAndaGuardadaCifrada;

  /// No description provided for @mientrasTantoPuedesTraducirEnEl.
  ///
  /// In es, this message translates to:
  /// **'{p0} Mientras tanto puedes traducir en el dispositivo.'**
  String mientrasTantoPuedesTraducirEnEl(Object? p0);

  /// No description provided for @comoConseguirTuClave.
  ///
  /// In es, this message translates to:
  /// **'CÓMO CONSEGUIR TU CLAVE'**
  String get comoConseguirTuClave;

  /// No description provided for @n1EntraAAistudioGoogleCom.
  ///
  /// In es, this message translates to:
  /// **'1. Entra a aistudio.google.com con tu cuenta de Google.'**
  String get n1EntraAAistudioGoogleCom;

  /// No description provided for @abrir.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get abrir;

  /// No description provided for @n2TocaGetApiKeyCreate.
  ///
  /// In es, this message translates to:
  /// **'2. Toca \"Get API key\" → \"Create API key\" (no pide tarjeta).'**
  String get n2TocaGetApiKeyCreate;

  /// No description provided for @n3CopiaLaClaveYPegala.
  ///
  /// In es, this message translates to:
  /// **'3. Copia la clave y pégala aquí abajo.'**
  String get n3CopiaLaClaveYPegala;

  /// No description provided for @n4TocaProbar.
  ///
  /// In es, this message translates to:
  /// **'4. Toca \"Probar\".'**
  String get n4TocaProbar;

  /// No description provided for @n5EligeElModeloKijiRecomienda.
  ///
  /// In es, this message translates to:
  /// **'5. Elige el modelo (Kiji recomienda el más liviano, Flash-Lite).'**
  String get n5EligeElModeloKijiRecomienda;

  /// No description provided for @claveDeGemini.
  ///
  /// In es, this message translates to:
  /// **'Clave de Gemini'**
  String get claveDeGemini;

  /// No description provided for @pegar.
  ///
  /// In es, this message translates to:
  /// **'Pegar'**
  String get pegar;

  /// No description provided for @probar.
  ///
  /// In es, this message translates to:
  /// **'Probar'**
  String get probar;

  /// No description provided for @borrarClave.
  ///
  /// In es, this message translates to:
  /// **'Borrar clave'**
  String get borrarClave;

  /// No description provided for @claveBorradaDeEsteDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Clave borrada de este dispositivo.'**
  String get claveBorradaDeEsteDispositivo;

  /// No description provided for @modelo.
  ///
  /// In es, this message translates to:
  /// **'Modelo'**
  String get modelo;

  /// No description provided for @modelo2.
  ///
  /// In es, this message translates to:
  /// **'Modelo: {p0}'**
  String modelo2(Object? p0);

  /// No description provided for @noSePudoTraducir.
  ///
  /// In es, this message translates to:
  /// **'No se pudo traducir: {p0}'**
  String noSePudoTraducir(Object? p0);

  /// No description provided for @paraTraducirDelEnTuTelefono.
  ///
  /// In es, this message translates to:
  /// **'Para traducir del {p0} en tu dispositivo hace falta bajar {p1} (una sola vez). El servidor solo sabe que alguien bajó ese idioma, no qué canción.'**
  String paraTraducirDelEnTuTelefono(Object? p0, Object? p1);

  /// No description provided for @bajar.
  ///
  /// In es, this message translates to:
  /// **'Bajar {p0}'**
  String bajar(Object? p0);

  /// No description provided for @traducirEnElTelefono.
  ///
  /// In es, this message translates to:
  /// **'Traducir en el dispositivo'**
  String get traducirEnElTelefono;

  /// No description provided for @nunca.
  ///
  /// In es, this message translates to:
  /// **'nunca'**
  String get nunca;

  /// No description provided for @recien.
  ///
  /// In es, this message translates to:
  /// **'recién'**
  String get recien;

  /// No description provided for @haceMin.
  ///
  /// In es, this message translates to:
  /// **'hace {p0} min'**
  String haceMin(Object? p0);

  /// No description provided for @kiji.
  ///
  /// In es, this message translates to:
  /// **'Kiji {p0}'**
  String kiji(Object? p0);

  /// No description provided for @abrirLaPaginaOficial.
  ///
  /// In es, this message translates to:
  /// **'Abrir la página oficial'**
  String get abrirLaPaginaOficial;

  /// No description provided for @hayUnaVersionNueva.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva: {p0}'**
  String hayUnaVersionNueva(Object? p0);

  /// No description provided for @ultimaConsulta.
  ///
  /// In es, this message translates to:
  /// **'Última consulta: {p0}.'**
  String ultimaConsulta(Object? p0);

  /// No description provided for @buscarAhora2.
  ///
  /// In es, this message translates to:
  /// **'Buscar ahora'**
  String get buscarAhora2;

  /// No description provided for @todaviaNoHayVersionesPublicadas.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay versiones publicadas.'**
  String get todaviaNoHayVersionesPublicadas;

  /// No description provided for @tienesLaUltimaVersion.
  ///
  /// In es, this message translates to:
  /// **'Tienes la última versión ({p0}).'**
  String tienesLaUltimaVersion(Object? p0);

  /// No description provided for @noSePudoConsultarRevisaTu.
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar. Revisa tu conexión.'**
  String get noSePudoConsultarRevisaTu;

  /// No description provided for @sinTitulo.
  ///
  /// In es, this message translates to:
  /// **'Sin título'**
  String get sinTitulo;

  /// No description provided for @obtenidoOk.
  ///
  /// In es, this message translates to:
  /// **'obtenido OK'**
  String get obtenidoOk;

  /// No description provided for @enLaPcTodaviaNoSe.
  ///
  /// In es, this message translates to:
  /// **'En la PC todavía no se pueden reproducir listas HLS'**
  String get enLaPcTodaviaNoSe;

  /// No description provided for @noSePudoLeerLaPagina.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la página del reproductor incrustado'**
  String get noSePudoLeerLaPagina;

  /// No description provided for @enEsteDispositivoNoSePuede.
  ///
  /// In es, this message translates to:
  /// **'En este dispositivo no se puede descifrar (no hay WebView)'**
  String get enEsteDispositivoNoSePuede;

  /// No description provided for @noSePudoUbicarElReproductor.
  ///
  /// In es, this message translates to:
  /// **'No se pudo ubicar el reproductor de YouTube'**
  String get noSePudoUbicarElReproductor;

  /// No description provided for @youtubeRechazoElPedido.
  ///
  /// In es, this message translates to:
  /// **'YouTube rechazó el pedido ({p0})'**
  String youtubeRechazoElPedido(Object? p0);

  /// No description provided for @youtubeRespondioVacio.
  ///
  /// In es, this message translates to:
  /// **'YouTube respondió vacío'**
  String get youtubeRespondioVacio;

  /// No description provided for @sinEstado.
  ///
  /// In es, this message translates to:
  /// **'Sin estado'**
  String get sinEstado;

  /// No description provided for @sinFormatosDeAudio.
  ///
  /// In es, this message translates to:
  /// **'sin formatos de audio'**
  String get sinFormatosDeAudio;

  /// No description provided for @elFormatoNoTraeUrlNi.
  ///
  /// In es, this message translates to:
  /// **'El formato no trae URL ni firma'**
  String get elFormatoNoTraeUrlNi;

  /// No description provided for @laFirmaCifradaVinoIncompleta.
  ///
  /// In es, this message translates to:
  /// **'La firma cifrada vino incompleta'**
  String get laFirmaCifradaVinoIncompleta;

  /// No description provided for @formatoCifradoEnUnaFormaQue.
  ///
  /// In es, this message translates to:
  /// **'Formato cifrado en una forma que no descifra'**
  String get formatoCifradoEnUnaFormaQue;

  /// No description provided for @sinRespuesta.
  ///
  /// In es, this message translates to:
  /// **'sin respuesta'**
  String get sinRespuesta;

  /// No description provided for @noSePudoDescifrarLaFirma.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descifrar la firma: {p0}'**
  String noSePudoDescifrarLaFirma(Object? p0);

  /// No description provided for @noSePudoTransformarElParametro.
  ///
  /// In es, this message translates to:
  /// **'No se pudo transformar el parámetro \"n\": {p0}'**
  String noSePudoTransformarElParametro(Object? p0);

  /// No description provided for @youtubeNoEntregoLaListaHls.
  ///
  /// In es, this message translates to:
  /// **'YouTube no entregó la lista HLS'**
  String get youtubeNoEntregoLaListaHls;

  /// No description provided for @laListaHlsNoTraeAudio.
  ///
  /// In es, this message translates to:
  /// **'La lista HLS no trae audio solo'**
  String get laListaHlsNoTraeAudio;

  /// No description provided for @laListaDeAudioHlsVino.
  ///
  /// In es, this message translates to:
  /// **'La lista de audio HLS vino vacía'**
  String get laListaDeAudioHlsVino;

  /// No description provided for @unSegmentoHlsNoBajaHttp.
  ///
  /// In es, this message translates to:
  /// **'Un segmento HLS no baja (HTTP {p0})'**
  String unSegmentoHlsNoBajaHttp(Object? p0);

  /// No description provided for @laListaHlsFallo.
  ///
  /// In es, this message translates to:
  /// **'La lista HLS falló: {p0}'**
  String laListaHlsFallo(Object? p0);

  /// No description provided for @youtubeSoloDejaBajarElPrimer.
  ///
  /// In es, this message translates to:
  /// **'YouTube solo deja bajar el primer minuto (HTTP 403 al final del archivo)'**
  String get youtubeSoloDejaBajarElPrimer;

  /// No description provided for @elAudioNoRespondeHttp.
  ///
  /// In es, this message translates to:
  /// **'El audio no responde (HTTP {p0})'**
  String elAudioNoRespondeHttp(Object? p0);

  /// No description provided for @elAudioNoResponde.
  ///
  /// In es, this message translates to:
  /// **'El audio no responde ({p0})'**
  String elAudioNoResponde(Object? p0);

  /// No description provided for @audioDirectoSinDescifrar.
  ///
  /// In es, this message translates to:
  /// **'Audio directo, sin descifrar.'**
  String get audioDirectoSinDescifrar;

  /// No description provided for @listaHlsDeSegmentosChicosOtro.
  ///
  /// In es, this message translates to:
  /// **'Lista HLS de segmentos chicos (otro servidor que VISIONOS directo). No se guarda en la caché.'**
  String get listaHlsDeSegmentosChicosOtro;

  /// No description provided for @televisorSimpleDescifraConElSolver.
  ///
  /// In es, this message translates to:
  /// **'Televisor simple; descifra con el solver y manda un PO token.'**
  String get televisorSimpleDescifraConElSolver;

  /// No description provided for @comoTvhtml5SimplyPeroPidiendoA.
  ///
  /// In es, this message translates to:
  /// **'Como TVHTML5_SIMPLY, pero pidiendo a music.youtube.com.'**
  String get comoTvhtml5SimplyPeroPidiendoA;

  /// No description provided for @entregaSoloElPrimerMibMedido.
  ///
  /// In es, this message translates to:
  /// **'Entrega solo el primer MiB (medido con InnerTubeX, 18/10/2026).'**
  String get entregaSoloElPrimerMibMedido;

  /// No description provided for @youtubeRespondeVolverACargarLa.
  ///
  /// In es, this message translates to:
  /// **'YouTube responde \"volver a cargar la página\" (InnerTubeX: solo de prueba).'**
  String get youtubeRespondeVolverACargarLa;

  /// No description provided for @televisorDescifraConElSolver.
  ///
  /// In es, this message translates to:
  /// **'Televisor; descifra con el solver.'**
  String get televisorDescifraConElSolver;

  /// No description provided for @youtubeYaNoLeDaFormatos.
  ///
  /// In es, this message translates to:
  /// **'YouTube ya no le da formatos de audio (InnerTubeX: NO_PLAYABLE_STREAM).'**
  String get youtubeYaNoLeDaFormatos;

  /// No description provided for @versionViejaDeAndroidVrDe.
  ///
  /// In es, this message translates to:
  /// **'Versión vieja de ANDROID_VR, de control.'**
  String get versionViejaDeAndroidVrDe;

  /// No description provided for @youtubeYaNoLeDaFormatos2.
  ///
  /// In es, this message translates to:
  /// **'YouTube ya no le da formatos de audio (InnerTubeX: rota).'**
  String get youtubeYaNoLeDaFormatos2;

  /// No description provided for @sueleDarSoloElPrimerMinuto.
  ///
  /// In es, this message translates to:
  /// **'Suele dar solo el primer minuto.'**
  String get sueleDarSoloElPrimerMinuto;

  /// No description provided for @laWebDeYoutubeMusicDescifra.
  ///
  /// In es, this message translates to:
  /// **'La web de YouTube Music; descifra con el solver y manda un PO token.'**
  String get laWebDeYoutubeMusicDescifra;

  /// No description provided for @elReproductorIncrustadoUsaElVisitor.
  ///
  /// In es, this message translates to:
  /// **'El reproductor incrustado; usa el visitor de la página embed (como InnerTubeX 0.8.4).'**
  String get elReproductorIncrustadoUsaElVisitor;

  /// No description provided for @necesitaUnPoTokenLigadoA.
  ///
  /// In es, this message translates to:
  /// **'Necesita un PO token ligado a la página, que Kiji no genera (medido el 18/10/2026).'**
  String get necesitaUnPoTokenLigadoA;

  /// No description provided for @laWebParaCelularesDescifraCon.
  ///
  /// In es, this message translates to:
  /// **'La web para celulares; descifra con el solver y manda un PO token.'**
  String get laWebParaCelularesDescifraCon;

  /// No description provided for @enEsteDispositivoNoHayWebview.
  ///
  /// In es, this message translates to:
  /// **'En este dispositivo no hay WebView para descifrar'**
  String get enEsteDispositivoNoHayWebview;

  /// No description provided for @aPlaylist.
  ///
  /// In es, this message translates to:
  /// **'A playlist'**
  String get aPlaylist;

  /// No description provided for @noSePudoAbrirRevisaTu.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir. Revisa tu conexión.'**
  String get noSePudoAbrirRevisaTu;

  /// No description provided for @canciones3.
  ///
  /// In es, this message translates to:
  /// **'CANCIONES'**
  String get canciones3;

  /// No description provided for @albumesYSingles.
  ///
  /// In es, this message translates to:
  /// **'ÁLBUMES Y SINGLES'**
  String get albumesYSingles;

  /// No description provided for @haceH.
  ///
  /// In es, this message translates to:
  /// **'hace {p0} h'**
  String haceH(Object? p0);

  /// No description provided for @ultimaPruebaAutomaticaSePruebaCon.
  ///
  /// In es, this message translates to:
  /// **'Última prueba automática: {p0}. Se prueba con {p1} canciones de control, nunca con tu historial; la prueba pide el último byte del audio para descubrir las formas que cortan al minuto.'**
  String ultimaPruebaAutomaticaSePruebaCon(Object? p0, Object? p1);

  /// No description provided for @probarTodasLasFormasAhora.
  ///
  /// In es, this message translates to:
  /// **'Probar todas las formas ahora'**
  String get probarTodasLasFormasAhora;

  /// No description provided for @formasRetiradasYoutubeYaNoLas.
  ///
  /// In es, this message translates to:
  /// **'Formas retiradas (YouTube ya no las permite) · {p0}'**
  String formasRetiradasYoutubeYaNoLas(Object? p0);

  /// No description provided for @falloCon.
  ///
  /// In es, this message translates to:
  /// **'Falló con {p0}: {p1}'**
  String falloCon(Object? p0, Object? p1);

  /// No description provided for @sinProbarTodavia.
  ///
  /// In es, this message translates to:
  /// **'Sin probar todavía'**
  String get sinProbarTodavia;

  /// No description provided for @ultimaVezQueAnduvo.
  ///
  /// In es, this message translates to:
  /// **'Última vez que anduvo: {p0}'**
  String ultimaVezQueAnduvo(Object? p0);

  /// No description provided for @ultimoProblema.
  ///
  /// In es, this message translates to:
  /// **'Último problema: {p0}'**
  String ultimoProblema(Object? p0);

  /// No description provided for @noSePudoInstalar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo instalar: {p0}'**
  String noSePudoInstalar(Object? p0);

  /// No description provided for @opcionalYSoloEnLaPc.
  ///
  /// In es, this message translates to:
  /// **'Opcional y solo en la PC. Si los motores A y B no pueden con una canción, Kiji puede usar yt-dlp, un programa libre muy conocido. Se baja de su página oficial en GitHub (unos 18 MB), se verifica su huella y se actualiza solo una vez por semana. Nada se baja si no lo pides.'**
  String get opcionalYSoloEnLaPc;

  /// No description provided for @instalado.
  ///
  /// In es, this message translates to:
  /// **'Instalado'**
  String get instalado;

  /// No description provided for @quitarYtDlp.
  ///
  /// In es, this message translates to:
  /// **'Quitar yt-dlp'**
  String get quitarYtDlp;

  /// No description provided for @bajarYUsarYtDlp18.
  ///
  /// In es, this message translates to:
  /// **'Bajar y usar yt-dlp (≈18 MB)'**
  String get bajarYUsarYtDlp18;

  /// No description provided for @artistas.
  ///
  /// In es, this message translates to:
  /// **'Artistas'**
  String get artistas;

  /// No description provided for @albumes.
  ///
  /// In es, this message translates to:
  /// **'Álbumes'**
  String get albumes;

  /// No description provided for @misArchivos.
  ///
  /// In es, this message translates to:
  /// **'Mis archivos'**
  String get misArchivos;

  /// No description provided for @idiomasDeTraduccion.
  ///
  /// In es, this message translates to:
  /// **'Idiomas para traducir'**
  String get idiomasDeTraduccion;

  /// No description provided for @idiomasDeTraduccionNota.
  ///
  /// In es, this message translates to:
  /// **'Los que bajaste para traducir letras sin internet.'**
  String get idiomasDeTraduccionNota;

  /// No description provided for @busquedaFrenada.
  ///
  /// In es, this message translates to:
  /// **'YouTube no está respondiendo a las búsquedas ahora. Prueba de nuevo en un rato.'**
  String get busquedaFrenada;

  /// No description provided for @noSePudoBuscarRevisaTu.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar. Revisa tu conexión a Internet.'**
  String get noSePudoBuscarRevisaTu;

  /// No description provided for @recientes.
  ///
  /// In es, this message translates to:
  /// **'RECIENTES'**
  String get recientes;

  /// No description provided for @quitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get quitar;

  /// No description provided for @tePuedeGustar.
  ///
  /// In es, this message translates to:
  /// **'Te puede gustar'**
  String get tePuedeGustar;

  /// No description provided for @segunLoQueEscuchas.
  ///
  /// In es, this message translates to:
  /// **'según lo que escuchas'**
  String get segunLoQueEscuchas;

  /// No description provided for @exploraPorEstilo.
  ///
  /// In es, this message translates to:
  /// **'Explora por estilo'**
  String get exploraPorEstilo;

  /// No description provided for @generosYAnimosDeYoutubeMusic.
  ///
  /// In es, this message translates to:
  /// **'géneros y ánimos de YouTube Music'**
  String get generosYAnimosDeYoutubeMusic;

  /// No description provided for @noSePudoReproducirEstaCancion.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir esta canción.'**
  String get noSePudoReproducirEstaCancion;

  /// No description provided for @buscarCancionesArtistas.
  ///
  /// In es, this message translates to:
  /// **'Buscar canciones, artistas...'**
  String get buscarCancionesArtistas;

  /// No description provided for @sinResultados.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get sinResultados;

  /// No description provided for @buscaEntreTuMusicaGuardadaY.
  ///
  /// In es, this message translates to:
  /// **'Busca entre tu música guardada y tus descargas'**
  String get buscaEntreTuMusicaGuardadaY;

  /// No description provided for @noHayCoincidenciasEnTusArchivos.
  ///
  /// In es, this message translates to:
  /// **'No hay coincidencias en tus archivos'**
  String get noHayCoincidenciasEnTusArchivos;

  /// No description provided for @soloSePuedenDescargarCancionesDe.
  ///
  /// In es, this message translates to:
  /// **'Solo se pueden descargar canciones de YouTube.'**
  String get soloSePuedenDescargarCancionesDe;

  /// No description provided for @estasSinWifiYElegisteDescargar.
  ///
  /// In es, this message translates to:
  /// **'Estás sin WiFi y elegiste descargar solo con WiFi. Puedes cambiarlo en Biblioteca → Descargadas.'**
  String get estasSinWifiYElegisteDescargar;

  /// No description provided for @noHayEspacioSuficienteEnEl.
  ///
  /// In es, this message translates to:
  /// **'No hay espacio suficiente en el dispositivo.'**
  String get noHayEspacioSuficienteEnEl;

  /// No description provided for @superariaElLimiteDeEspacioPara.
  ///
  /// In es, this message translates to:
  /// **'Superaría el límite de espacio para descargas que elegiste. Puedes cambiarlo o borrar descargas en Biblioteca → Descargadas.'**
  String get superariaElLimiteDeEspacioPara;

  /// No description provided for @enPausa.
  ///
  /// In es, this message translates to:
  /// **'En pausa'**
  String get enPausa;

  /// No description provided for @terminoAntesDeTiempoEnS.
  ///
  /// In es, this message translates to:
  /// **'terminó antes de tiempo en {p0} s de {p1} s'**
  String terminoAntesDeTiempoEnS(Object? p0, Object? p1);

  /// No description provided for @caminosAgotados.
  ///
  /// In es, this message translates to:
  /// **'caminos agotados'**
  String get caminosAgotados;

  /// No description provided for @elVideoTieneRestriccionOEsta.
  ///
  /// In es, this message translates to:
  /// **'«{p0}»: el video tiene restricción o está bloqueado; suena su versión «Canción».'**
  String elVideoTieneRestriccionOEsta(Object? p0);

  /// No description provided for @elAudioNoSePudoAbrir.
  ///
  /// In es, this message translates to:
  /// **'El audio no se pudo abrir'**
  String get elAudioNoSePudoAbrir;

  /// No description provided for @sinConexionSeguimosConQueEsta.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Seguimos con «{p0}», que está guardada en el dispositivo.'**
  String sinConexionSeguimosConQueEsta(Object? p0);

  /// No description provided for @sinConexionLaMusicaQuedoEn.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: la música quedó en pausa. Cuando vuelva internet, toca play.'**
  String get sinConexionLaMusicaQuedoEn;

  /// No description provided for @pasamosALaSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Pasamos a la siguiente.'**
  String get pasamosALaSiguiente;

  /// No description provided for @youtubeNoEstaDejandoReproducirAhora.
  ///
  /// In es, this message translates to:
  /// **'YouTube no está dejando reproducir ahora. Prueba en un rato o escucha tu música guardada.'**
  String get youtubeNoEstaDejandoReproducirAhora;

  /// No description provided for @cargando.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get cargando;

  /// No description provided for @noSePudoReproducirTocaPlay.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir. Toca play para probar otra vez.'**
  String get noSePudoReproducirTocaPlay;

  /// No description provided for @descargaDanadaSuenaPorInternet.
  ///
  /// In es, this message translates to:
  /// **'La descarga de «{p0}» está dañada: suena por internet. Puedes descargarla otra vez.'**
  String descargaDanadaSuenaPorInternet(Object? p0);

  /// No description provided for @noSePudoReproducirPasamosA.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reproducir «{p0}». Pasamos a la siguiente.'**
  String noSePudoReproducirPasamosA(Object? p0);

  /// No description provided for @seCortoDuranteLaReproduccion.
  ///
  /// In es, this message translates to:
  /// **'Se cortó durante la reproducción'**
  String get seCortoDuranteLaReproduccion;

  /// No description provided for @lasCancionesDeEstaColaYa.
  ///
  /// In es, this message translates to:
  /// **'Las canciones de esta cola ya no están en el dispositivo.'**
  String get lasCancionesDeEstaColaYa;

  /// No description provided for @yaNoEstaEnElDispositivo.
  ///
  /// In es, this message translates to:
  /// **'«{p0}» ya no está en el dispositivo. Pasamos a la siguiente.'**
  String yaNoEstaEnElDispositivo(Object? p0);

  /// No description provided for @lasCancionesDeTuUltimaCola.
  ///
  /// In es, this message translates to:
  /// **'Las canciones de tu última cola ya no están en el dispositivo.'**
  String get lasCancionesDeTuUltimaCola;

  /// No description provided for @verDescargadas.
  ///
  /// In es, this message translates to:
  /// **'Ver descargadas'**
  String get verDescargadas;

  /// No description provided for @hayUnaVersionNuevaDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva de Kiji ({p0}).'**
  String hayUnaVersionNuevaDeKiji(Object? p0);

  /// No description provided for @buenosDias.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get buenosDias;

  /// No description provided for @buenasTardes.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get buenasTardes;

  /// No description provided for @buenasNoches.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get buenasNoches;

  /// No description provided for @escuchadoRecientemente.
  ///
  /// In es, this message translates to:
  /// **'Escuchado recientemente'**
  String get escuchadoRecientemente;

  /// No description provided for @tusMasEscuchadas.
  ///
  /// In es, this message translates to:
  /// **'Tus más escuchadas'**
  String get tusMasEscuchadas;

  /// No description provided for @calculadoEnTuTelefono.
  ///
  /// In es, this message translates to:
  /// **'calculado en tu dispositivo'**
  String get calculadoEnTuTelefono;

  /// No description provided for @sinInternet.
  ///
  /// In es, this message translates to:
  /// **'sin internet'**
  String get sinInternet;

  /// No description provided for @sigueDondeQuedaste.
  ///
  /// In es, this message translates to:
  /// **'SIGUE DONDE QUEDASTE'**
  String get sigueDondeQuedaste;

  /// No description provided for @loQueEscuchesApareceAquiTodo.
  ///
  /// In es, this message translates to:
  /// **'Lo que escuches aparece aquí. Todo se calcula en tu dispositivo; nada sale de él.'**
  String get loQueEscuchesApareceAquiTodo;

  /// No description provided for @buscarMusica.
  ///
  /// In es, this message translates to:
  /// **'Buscar música'**
  String get buscarMusica;

  /// No description provided for @tusPlaylists2.
  ///
  /// In es, this message translates to:
  /// **'Tus playlists'**
  String get tusPlaylists2;

  /// No description provided for @nueva2.
  ///
  /// In es, this message translates to:
  /// **'+ Nueva'**
  String get nueva2;

  /// No description provided for @tuBiblioteca.
  ///
  /// In es, this message translates to:
  /// **'TU BIBLIOTECA'**
  String get tuBiblioteca;

  /// No description provided for @descargadas2.
  ///
  /// In es, this message translates to:
  /// **'DESCARGADAS'**
  String get descargadas2;

  /// No description provided for @minimizar.
  ///
  /// In es, this message translates to:
  /// **'Minimizar'**
  String get minimizar;

  /// No description provided for @reproduciendoDesde.
  ///
  /// In es, this message translates to:
  /// **'REPRODUCIENDO DESDE'**
  String get reproduciendoDesde;

  /// No description provided for @escucharSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Escuchar sin conexión'**
  String get escucharSinConexion;

  /// No description provided for @descargarDentroDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Descargar dentro de Kiji'**
  String get descargarDentroDeKiji;

  /// No description provided for @cancionGuardadaEnElDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Canción guardada en el dispositivo'**
  String get cancionGuardadaEnElDispositivo;

  /// No description provided for @yaSuenaSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Ya suena sin conexión'**
  String get yaSuenaSinConexion;

  /// No description provided for @comoEstaFuncionandoYoutubeHoy2.
  ///
  /// In es, this message translates to:
  /// **'Cómo está funcionando YouTube hoy'**
  String get comoEstaFuncionandoYoutubeHoy2;

  /// No description provided for @descargadaSuenaSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Descargada: suena sin conexión'**
  String get descargadaSuenaSinConexion;

  /// No description provided for @repetirApagado.
  ///
  /// In es, this message translates to:
  /// **'Repetir: apagado'**
  String get repetirApagado;

  /// No description provided for @repetirTodaLaCola.
  ///
  /// In es, this message translates to:
  /// **'Repetir: toda la cola'**
  String get repetirTodaLaCola;

  /// No description provided for @repetirEstaCancion.
  ///
  /// In es, this message translates to:
  /// **'Repetir: esta canción'**
  String get repetirEstaCancion;

  /// No description provided for @aleatorioApagado.
  ///
  /// In es, this message translates to:
  /// **'Aleatorio: apagado'**
  String get aleatorioApagado;

  /// No description provided for @anterior.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get anterior;

  /// No description provided for @siguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get siguiente;

  /// No description provided for @letra.
  ///
  /// In es, this message translates to:
  /// **'Letra'**
  String get letra;

  /// No description provided for @temporizadorActivo.
  ///
  /// In es, this message translates to:
  /// **'Temporizador activo: {p0}'**
  String temporizadorActivo(Object? p0);

  /// No description provided for @momento.
  ///
  /// In es, this message translates to:
  /// **'Momento'**
  String get momento;

  /// No description provided for @guardarEsteMomento.
  ///
  /// In es, this message translates to:
  /// **'Guardar este momento'**
  String get guardarEsteMomento;

  /// No description provided for @tusListas.
  ///
  /// In es, this message translates to:
  /// **'TUS LISTAS'**
  String get tusListas;

  /// No description provided for @tusPlaylistsVanAAparecerAqui.
  ///
  /// In es, this message translates to:
  /// **'Tus playlists van a aparecer aquí.'**
  String get tusPlaylistsVanAAparecerAqui;

  /// No description provided for @sinUsarTodavia.
  ///
  /// In es, this message translates to:
  /// **'Sin usar todavía'**
  String get sinUsarTodavia;

  /// No description provided for @saludDelExtractor2.
  ///
  /// In es, this message translates to:
  /// **'SALUD DEL EXTRACTOR'**
  String get saludDelExtractor2;

  /// No description provided for @buscarCancionesArtistas2.
  ///
  /// In es, this message translates to:
  /// **'Buscar canciones, artistas…'**
  String get buscarCancionesArtistas2;

  /// No description provided for @aContinuacion.
  ///
  /// In es, this message translates to:
  /// **'A continuación'**
  String get aContinuacion;

  /// No description provided for @volumen.
  ///
  /// In es, this message translates to:
  /// **'Volumen {p0} %'**
  String volumen(Object? p0);

  /// No description provided for @temporizadorActivo2.
  ///
  /// In es, this message translates to:
  /// **'Temporizador activo'**
  String get temporizadorActivo2;

  /// No description provided for @mostrarLaCola.
  ///
  /// In es, this message translates to:
  /// **'Mostrar la cola'**
  String get mostrarLaCola;

  /// No description provided for @guardarPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Guardar playlist'**
  String get guardarPlaylist;

  /// No description provided for @seGuardo.
  ///
  /// In es, this message translates to:
  /// **'Se guardó «{p0}»'**
  String seGuardo(Object? p0);

  /// No description provided for @noSePudoGuardarElArchivo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el archivo.'**
  String get noSePudoGuardarElArchivo;

  /// No description provided for @progresoDeLaCancion.
  ///
  /// In es, this message translates to:
  /// **'Progreso de la canción'**
  String get progresoDeLaCancion;

  /// No description provided for @pausaDelTemporizador.
  ///
  /// In es, this message translates to:
  /// **'Pausa del temporizador'**
  String get pausaDelTemporizador;

  /// No description provided for @sinSesion.
  ///
  /// In es, this message translates to:
  /// **'Sin sesión'**
  String get sinSesion;

  /// No description provided for @kijiFuncionaSinCuenta.
  ///
  /// In es, this message translates to:
  /// **'Kiji funciona entero sin cuenta. Iniciar sesión es opcional y solo sirve para las canciones que YouTube entrega únicamente a cuentas (por ejemplo, con restricción de edad).'**
  String get kijiFuncionaSinCuenta;

  /// No description provided for @todaviaNoHayCopias.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay copias.'**
  String get todaviaNoHayCopias;

  /// No description provided for @copiaHecha.
  ///
  /// In es, this message translates to:
  /// **'Copia hecha'**
  String get copiaHecha;

  /// No description provided for @nCancionesDescargadas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 canción descargada} other{{count} canciones descargadas}}'**
  String nCancionesDescargadas(num count);

  /// No description provided for @bajandoNCanciones.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Bajando 1 canción} other{Bajando {count} canciones}}'**
  String bajandoNCanciones(num count);

  /// No description provided for @hoyA.
  ///
  /// In es, this message translates to:
  /// **'hoy {time}'**
  String hoyA(Object? time);

  /// No description provided for @ayerA.
  ///
  /// In es, this message translates to:
  /// **'ayer {time}'**
  String ayerA(Object? time);

  /// No description provided for @noEsUnaImagenQueKijiPuedaLeer.
  ///
  /// In es, this message translates to:
  /// **'No es una imagen que Kiji pueda leer'**
  String get noEsUnaImagenQueKijiPuedaLeer;

  /// No description provided for @elArchivoNoTieneUnaLetra.
  ///
  /// In es, this message translates to:
  /// **'El archivo no tiene una letra que Kiji entienda'**
  String get elArchivoNoTieneUnaLetra;

  /// No description provided for @puedesBuscarOtraVersionSufijo.
  ///
  /// In es, this message translates to:
  /// **' Puedes buscar otra versión.'**
  String get puedesBuscarOtraVersionSufijo;

  /// No description provided for @oBuscaOtraVersionSufijo.
  ///
  /// In es, this message translates to:
  /// **' o busca otra versión'**
  String get oBuscaOtraVersionSufijo;

  /// No description provided for @unTamanoDesconocido.
  ///
  /// In es, this message translates to:
  /// **'un tamaño desconocido'**
  String get unTamanoDesconocido;

  /// No description provided for @noSePudoSaberElEspacioLibre.
  ///
  /// In es, this message translates to:
  /// **'No se pudo saber cuánto espacio libre queda.'**
  String get noSePudoSaberElEspacioLibre;

  /// No description provided for @listoYaEstaDescargada.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Ya está descargada.'**
  String get listoYaEstaDescargada;

  /// No description provided for @reintentarIgual.
  ///
  /// In es, this message translates to:
  /// **'Reintentar igual'**
  String get reintentarIgual;

  /// No description provided for @noQuedaNingunaConError.
  ///
  /// In es, this message translates to:
  /// **'No queda ninguna con error. 🎉'**
  String get noQuedaNingunaConError;

  /// No description provided for @falloLaDescarga.
  ///
  /// In es, this message translates to:
  /// **'Falló la descarga'**
  String get falloLaDescarga;

  /// No description provided for @enCola.
  ///
  /// In es, this message translates to:
  /// **'En cola'**
  String get enCola;

  /// No description provided for @bytesDe.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total}'**
  String bytesDe(Object? done, Object? total);

  /// No description provided for @todaviaNoDescargasteNada.
  ///
  /// In es, this message translates to:
  /// **'Todavía no descargaste nada'**
  String get todaviaNoDescargasteNada;

  /// No description provided for @nCanciones.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 canción} other{{count} canciones}}'**
  String nCanciones(num count);

  /// No description provided for @sinLimite.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get sinLimite;

  /// No description provided for @lasBandasAparecenCuandoSuena.
  ///
  /// In es, this message translates to:
  /// **'Las bandas aparecen cuando empieza a sonar algo.'**
  String get lasBandasAparecenCuandoSuena;

  /// No description provided for @cortaAntesDelFinal.
  ///
  /// In es, this message translates to:
  /// **'Corta antes del final (HTTP 403 en el último byte)'**
  String get cortaAntesDelFinal;

  /// No description provided for @cancionesNormalesFormas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Canciones normales: ✓ 1 forma funcionando} other{Canciones normales: ✓ {count} formas funcionando}}'**
  String cancionesNormalesFormas(num count);

  /// No description provided for @haceNDias.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{hace 1 día} other{hace {count} días}}'**
  String haceNDias(num count);

  /// No description provided for @anduvoCon.
  ///
  /// In es, this message translates to:
  /// **'Anduvo con {song} ({ms} ms)'**
  String anduvoCon(Object? song, Object? ms);

  /// No description provided for @ytDlpListo.
  ///
  /// In es, this message translates to:
  /// **'yt-dlp listo y verificado. Se usa solo si los motores A y B fallan.'**
  String get ytDlpListo;

  /// No description provided for @haceNHoras.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{hace 1 hora} other{hace {count} horas}}'**
  String haceNHoras(num count);

  /// No description provided for @sinConexionMinuscula.
  ///
  /// In es, this message translates to:
  /// **'sin conexión'**
  String get sinConexionMinuscula;

  /// No description provided for @ytDlpTardoDemasiado.
  ///
  /// In es, this message translates to:
  /// **'yt-dlp tardó demasiado'**
  String get ytDlpTardoDemasiado;

  /// No description provided for @ytDlpFallo.
  ///
  /// In es, this message translates to:
  /// **'yt-dlp falló ({error})'**
  String ytDlpFallo(Object? error);

  /// No description provided for @ytDlpRespondioAlgoRaro.
  ///
  /// In es, this message translates to:
  /// **'yt-dlp respondió algo raro'**
  String get ytDlpRespondioAlgoRaro;

  /// No description provided for @ytDlpNoDioUrl.
  ///
  /// In es, this message translates to:
  /// **'yt-dlp no dio URL'**
  String get ytDlpNoDioUrl;

  /// No description provided for @falloEstaForma.
  ///
  /// In es, this message translates to:
  /// **'Falló esta forma'**
  String get falloEstaForma;

  /// No description provided for @googleTakeoutCsv.
  ///
  /// In es, this message translates to:
  /// **'Google Takeout de YouTube Music (.csv)'**
  String get googleTakeoutCsv;

  /// No description provided for @noSePudoBuscarLaLetraPorque.
  ///
  /// In es, this message translates to:
  /// **'No se pudo buscar la letra ({reason}). Prueba de nuevo en un rato.'**
  String noSePudoBuscarLaLetraPorque(Object? reason);

  /// No description provided for @quitarLaTraduccion.
  ///
  /// In es, this message translates to:
  /// **'Quitar la traducción'**
  String get quitarLaTraduccion;

  /// No description provided for @elegirLaFuente.
  ///
  /// In es, this message translates to:
  /// **'Elegir la fuente'**
  String get elegirLaFuente;

  /// No description provided for @sinDesfase.
  ///
  /// In es, this message translates to:
  /// **'Sin desfase'**
  String get sinDesfase;

  /// No description provided for @tocaLasLineasQueQuieresCompartir.
  ///
  /// In es, this message translates to:
  /// **'Toca las líneas que quieres compartir'**
  String get tocaLasLineasQueQuieresCompartir;

  /// No description provided for @nLineasElegidas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 línea elegida} other{{count} líneas elegidas}}'**
  String nLineasElegidas(num count);

  /// No description provided for @preguntandoALasFuentes.
  ///
  /// In es, this message translates to:
  /// **'Preguntando a las fuentes… ({pending})'**
  String preguntandoALasFuentes(Object? pending);

  /// No description provided for @enUso.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get enUso;

  /// No description provided for @momentoDesde.
  ///
  /// In es, this message translates to:
  /// **'«{title}» de {artist}, desde el {at}'**
  String momentoDesde(Object? title, Object? artist, Object? at);

  /// No description provided for @tramoGuardado.
  ///
  /// In es, this message translates to:
  /// **'Tramo guardado: {from}–{to}'**
  String tramoGuardado(Object? from, Object? to);

  /// No description provided for @playlistSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Playlist sin nombre'**
  String get playlistSinNombre;

  /// No description provided for @yaEstanTodasDescargadas.
  ///
  /// In es, this message translates to:
  /// **'Ya están todas descargadas.'**
  String get yaEstanTodasDescargadas;

  /// No description provided for @espacioLibreDesconocido.
  ///
  /// In es, this message translates to:
  /// **'Espacio libre: desconocido.'**
  String get espacioLibreDesconocido;

  /// No description provided for @nDescargadas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 descargada} other{{count} descargadas}}'**
  String nDescargadas(num count);

  /// No description provided for @nFallaron.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 falló} other{{count} fallaron}}'**
  String nFallaron(num count);

  /// No description provided for @conErrorSufijo.
  ///
  /// In es, this message translates to:
  /// **' ({count} con error)'**
  String conErrorSufijo(Object? count);

  /// No description provided for @yaEstabaEn.
  ///
  /// In es, this message translates to:
  /// **'Ya estaba en «{name}»'**
  String yaEstabaEn(Object? name);

  /// No description provided for @laColaEstaVacia.
  ///
  /// In es, this message translates to:
  /// **'La cola está vacía'**
  String get laColaEstaVacia;

  /// No description provided for @esLaUltimaCancionDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'Es la última canción de la cola'**
  String get esLaUltimaCancionDeLaCola;

  /// No description provided for @despuesDeEstaN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 canción después de esta} other{{count} canciones después de esta}}'**
  String despuesDeEstaN(num count);

  /// No description provided for @quitarLaPausaProgramada.
  ///
  /// In es, this message translates to:
  /// **'Quitar la pausa programada'**
  String get quitarLaPausaProgramada;

  /// No description provided for @conUnEnlaceDeSongLink.
  ///
  /// In es, this message translates to:
  /// **'Con un enlace de song.link que abre en cualquier app de música'**
  String get conUnEnlaceDeSongLink;

  /// No description provided for @elRegistroGuardadoOcupa.
  ///
  /// In es, this message translates to:
  /// **'El registro guardado ocupa {size}. No tiene tu nombre, tus cuentas, claves ni direcciones de internet. Solo sale del dispositivo si tú lo mandas.'**
  String elRegistroGuardadoOcupa(Object? size);

  /// No description provided for @nSegundos.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 segundo} other{{count} segundos}}'**
  String nSegundos(num count);

  /// No description provided for @todasPrendidas.
  ///
  /// In es, this message translates to:
  /// **'Todas prendidas.'**
  String get todasPrendidas;

  /// No description provided for @nApagadas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 apagada.} other{{count} apagadas.}}'**
  String nApagadas(num count);

  /// No description provided for @conGemini.
  ///
  /// In es, this message translates to:
  /// **'con IA (Beta)'**
  String get conGemini;

  /// No description provided for @privacidadActualizaciones.
  ///
  /// In es, this message translates to:
  /// **'Si \"Buscar actualizaciones\" está prendido, una vez por día Kiji le pide a GitHub cuál es la última versión publicada. GitHub ve esa consulta como una visita a una página (tu IP y que es Kiji); no se manda nada tuyo. Si tocas Actualizar, el archivo se baja de GitHub igual que desde la página. Se apaga en Configuración → Actualizaciones.'**
  String get privacidadActualizaciones;

  /// No description provided for @soloParaCancionesConCuenta.
  ///
  /// In es, this message translates to:
  /// **'Solo para canciones que YouTube entrega únicamente a cuentas.'**
  String get soloParaCancionesConCuenta;

  /// No description provided for @todaviaSinCopias.
  ///
  /// In es, this message translates to:
  /// **'todavía sin copias'**
  String get todaviaSinCopias;

  /// No description provided for @yaPasoPausaCuandoVuelva.
  ///
  /// In es, this message translates to:
  /// **'Ya pasó: pausa cuando vuelva ahí'**
  String get yaPasoPausaCuandoVuelva;

  /// No description provided for @esperandoEsaCancion.
  ///
  /// In es, this message translates to:
  /// **'Esperando esa canción'**
  String get esperandoEsaCancion;

  /// No description provided for @deDuracion.
  ///
  /// In es, this message translates to:
  /// **'de {duration}'**
  String deDuracion(Object? duration);

  /// No description provided for @cuandoVuelvaAhiSufijo.
  ///
  /// In es, this message translates to:
  /// **' (cuando vuelva ahí)'**
  String get cuandoVuelvaAhiSufijo;

  /// No description provided for @motorYModelosDeFirefox.
  ///
  /// In es, this message translates to:
  /// **'Motor y modelos de Firefox Translations (Mozilla, licencia MPL-2.0).'**
  String get motorYModelosDeFirefox;

  /// No description provided for @activadoPierdesAnonimato.
  ///
  /// In es, this message translates to:
  /// **'Activado. Pierdes parte del anonimato al usarlo.'**
  String get activadoPierdesAnonimato;

  /// No description provided for @laClaveAndaSinModelos.
  ///
  /// In es, this message translates to:
  /// **'La clave anda, pero no hay modelos de texto.'**
  String get laClaveAndaSinModelos;

  /// No description provided for @claveGuardadaPegaOtra.
  ///
  /// In es, this message translates to:
  /// **'Clave guardada (pega otra para cambiarla)'**
  String get claveGuardadaPegaOtra;

  /// No description provided for @estaVersionNoTraeNotas.
  ///
  /// In es, this message translates to:
  /// **'Esta versión no trae notas.'**
  String get estaVersionNoTraeNotas;

  /// No description provided for @todaviaNoSeConsulto.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se consultó.'**
  String get todaviaNoSeConsulto;

  /// No description provided for @noSePuedeReproducir.
  ///
  /// In es, this message translates to:
  /// **'no se puede reproducir'**
  String get noSePuedeReproducir;

  /// No description provided for @youtubeNoDejaProbarMotorC.
  ///
  /// In es, this message translates to:
  /// **'YouTube no está dejando reproducir ahora. Puedes probar el motor C (yt-dlp) en Configuración → Salud del Extractor.'**
  String get youtubeNoDejaProbarMotorC;

  /// No description provided for @quitarDeMeGusta.
  ///
  /// In es, this message translates to:
  /// **'Quitar de me gusta'**
  String get quitarDeMeGusta;

  /// No description provided for @aleatorioActivado.
  ///
  /// In es, this message translates to:
  /// **'Aleatorio: activado'**
  String get aleatorioActivado;

  /// No description provided for @youtubeFuncionaNFormas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{YouTube funciona (1 forma)} other{YouTube funciona ({count} formas)}}'**
  String youtubeFuncionaNFormas(num count);

  /// No description provided for @youtubeConProblemas.
  ///
  /// In es, this message translates to:
  /// **'YouTube con problemas'**
  String get youtubeConProblemas;

  /// No description provided for @ocultarLaCola.
  ///
  /// In es, this message translates to:
  /// **'Ocultar la cola'**
  String get ocultarLaCola;

  /// No description provided for @hayVersionNuevaPunto.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva: {version}.'**
  String hayVersionNuevaPunto(Object? version);

  /// No description provided for @informeDeKijiPlayer.
  ///
  /// In es, this message translates to:
  /// **'Informe de Kiji Player'**
  String get informeDeKijiPlayer;

  /// No description provided for @informeVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión: {version}'**
  String informeVersion(Object? version);

  /// No description provided for @informeSistema.
  ///
  /// In es, this message translates to:
  /// **'Sistema: {system}'**
  String informeSistema(Object? system);

  /// No description provided for @informeFecha.
  ///
  /// In es, this message translates to:
  /// **'Fecha: {date}'**
  String informeFecha(Object? date);

  /// No description provided for @informeQuePaso.
  ///
  /// In es, this message translates to:
  /// **'Qué pasó: {summary}'**
  String informeQuePaso(Object? summary);

  /// No description provided for @informeDonde.
  ///
  /// In es, this message translates to:
  /// **'Dónde: {where}'**
  String informeDonde(Object? where);

  /// No description provided for @informeDetalle.
  ///
  /// In es, this message translates to:
  /// **'Detalle: {detail}'**
  String informeDetalle(Object? detail);

  /// No description provided for @informePila.
  ///
  /// In es, this message translates to:
  /// **'Pila:'**
  String get informePila;

  /// No description provided for @informeRegistro.
  ///
  /// In es, this message translates to:
  /// **'Registro (últimas {count} líneas, sin datos personales):'**
  String informeRegistro(Object? count);

  /// No description provided for @informeDeKiji.
  ///
  /// In es, this message translates to:
  /// **'Informe de Kiji'**
  String get informeDeKiji;

  /// No description provided for @informeError.
  ///
  /// In es, this message translates to:
  /// **'Error: {summary}'**
  String informeError(Object? summary);

  /// No description provided for @laPantalla.
  ///
  /// In es, this message translates to:
  /// **'la pantalla'**
  String get laPantalla;

  /// No description provided for @seBorranNDelDispositivo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se borra 1 canción del dispositivo. No se quita de tu cola: vuelve a sonar desde internet.} other{Se borran {count} canciones del dispositivo. No se quitan de tu cola: vuelven a sonar desde internet.}}'**
  String seBorranNDelDispositivo(num count);

  /// No description provided for @cable.
  ///
  /// In es, this message translates to:
  /// **'Cable'**
  String get cable;

  /// No description provided for @perfilDe.
  ///
  /// In es, this message translates to:
  /// **'PERFIL: {profile}'**
  String perfilDe(Object? profile);

  /// No description provided for @ahoraLinea.
  ///
  /// In es, this message translates to:
  /// **'Ahora: {line}'**
  String ahoraLinea(Object? line);

  /// No description provided for @desfijar.
  ///
  /// In es, this message translates to:
  /// **'Desfijar'**
  String get desfijar;

  /// No description provided for @vacio.
  ///
  /// In es, this message translates to:
  /// **'Vacío.'**
  String get vacio;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @nMin.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String nMin(Object? minutes);

  /// No description provided for @recomendadoSufijo.
  ///
  /// In es, this message translates to:
  /// **' (recomendado)'**
  String get recomendadoSufijo;

  /// No description provided for @album.
  ///
  /// In es, this message translates to:
  /// **'Álbum'**
  String get album;

  /// No description provided for @probando.
  ///
  /// In es, this message translates to:
  /// **'Probando…'**
  String get probando;

  /// No description provided for @idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @idiomaDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Sistema, español o inglés. Cambia al instante.'**
  String get idiomaDescripcion;

  /// No description provided for @idiomaDelSistema.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get idiomaDelSistema;

  /// No description provided for @bienvenidaSaltar.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get bienvenidaSaltar;

  /// No description provided for @bienvenidaSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get bienvenidaSiguiente;

  /// No description provided for @bienvenidaEmpezar.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get bienvenidaEmpezar;

  /// No description provided for @bienvenidaSilenciar.
  ///
  /// In es, this message translates to:
  /// **'Silenciar'**
  String get bienvenidaSilenciar;

  /// No description provided for @bienvenidaActivarSonido.
  ///
  /// In es, this message translates to:
  /// **'Activar el sonido'**
  String get bienvenidaActivarSonido;

  /// No description provided for @bienvenidaHola.
  ///
  /// In es, this message translates to:
  /// **'Hola'**
  String get bienvenidaHola;

  /// No description provided for @bienvenidaSoyKiji.
  ///
  /// In es, this message translates to:
  /// **'Esto es Kiji, tu reproductor de música.'**
  String get bienvenidaSoyKiji;

  /// No description provided for @bienvenidaEligeTuIdioma.
  ///
  /// In es, this message translates to:
  /// **'Elige tu idioma'**
  String get bienvenidaEligeTuIdioma;

  /// No description provided for @bienvenidaQueEsKiji.
  ///
  /// In es, this message translates to:
  /// **'Qué es Kiji'**
  String get bienvenidaQueEsKiji;

  /// No description provided for @bienvenidaQueEsKijiNota.
  ///
  /// In es, this message translates to:
  /// **'Un reproductor libre, para Android y Windows.'**
  String get bienvenidaQueEsKijiNota;

  /// No description provided for @bienvenidaTarjeta1Titulo.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios, sin pagos y sin rastreo'**
  String get bienvenidaTarjeta1Titulo;

  /// No description provided for @bienvenidaTarjeta1Texto.
  ///
  /// In es, this message translates to:
  /// **'Nada que comprar, nada que te siga. Solo música.'**
  String get bienvenidaTarjeta1Texto;

  /// No description provided for @bienvenidaTarjeta2Titulo.
  ///
  /// In es, this message translates to:
  /// **'YouTube Music y tu música'**
  String get bienvenidaTarjeta2Titulo;

  /// No description provided for @bienvenidaTarjeta2Texto.
  ///
  /// In es, this message translates to:
  /// **'Busca en YouTube Music sin cuenta y escucha también los archivos de tu dispositivo, todo en un solo lugar.'**
  String get bienvenidaTarjeta2Texto;

  /// No description provided for @bienvenidaTarjeta3Titulo.
  ///
  /// In es, this message translates to:
  /// **'Letras, descargas y temporizador'**
  String get bienvenidaTarjeta3Titulo;

  /// No description provided for @bienvenidaTarjeta3Texto.
  ///
  /// In es, this message translates to:
  /// **'Letras sincronizadas (y traducidas), canciones para escuchar sin conexión y un temporizador para dormir.'**
  String get bienvenidaTarjeta3Texto;

  /// No description provided for @bienvenidaHistoriaTitulo.
  ///
  /// In es, this message translates to:
  /// **'La historia'**
  String get bienvenidaHistoriaTitulo;

  /// No description provided for @bienvenidaHistoria1.
  ///
  /// In es, this message translates to:
  /// **'Kiji es un proyecto independiente. Nació de algo simple: querer escuchar música tranquilo, sin anuncios que interrumpan y sin tener que pagar ni crear una cuenta.'**
  String get bienvenidaHistoria1;

  /// No description provided for @bienvenidaHistoria2.
  ///
  /// In es, this message translates to:
  /// **'Es software libre, con licencia GPL-3.0: el código está abierto para que cualquiera lo lea, lo mejore o aprenda de él.'**
  String get bienvenidaHistoria2;

  /// No description provided for @bienvenidaHistoria3.
  ///
  /// In es, this message translates to:
  /// **'Kiji se programa con ayuda de inteligencia artificial, y cada cambio lo revisa y aprueba una persona antes de llegar a ti.'**
  String get bienvenidaHistoria3;

  /// No description provided for @bienvenidaHistoria4.
  ///
  /// In es, this message translates to:
  /// **'Gracias a Echo Music y a Metrolist: Kiji aprende mucho de su trabajo libre.'**
  String get bienvenidaHistoria4;

  /// No description provided for @bienvenidaAjustaATuGusto.
  ///
  /// In es, this message translates to:
  /// **'A tu gusto'**
  String get bienvenidaAjustaATuGusto;

  /// No description provided for @bienvenidaOpcionalNota.
  ///
  /// In es, this message translates to:
  /// **'Todo esto es opcional. Si no tocas nada, Kiji funciona igual de bien.'**
  String get bienvenidaOpcionalNota;

  /// No description provided for @bienvenidaTraducirLetrasAl.
  ///
  /// In es, this message translates to:
  /// **'Traducir las letras al'**
  String get bienvenidaTraducirLetrasAl;

  /// No description provided for @bienvenidaCalidad.
  ///
  /// In es, this message translates to:
  /// **'Mejor calidad con datos móviles'**
  String get bienvenidaCalidad;

  /// No description provided for @bienvenidaCalidadMejor.
  ///
  /// In es, this message translates to:
  /// **'Siempre la mejor calidad disponible.'**
  String get bienvenidaCalidadMejor;

  /// No description provided for @bienvenidaCalidadAhorro.
  ///
  /// In es, this message translates to:
  /// **'Con datos móviles, calidad baja (unas 4 veces menos datos). Con WiFi, la mejor.'**
  String get bienvenidaCalidadAhorro;

  /// No description provided for @bienvenidaAhorroDeDatos.
  ///
  /// In es, this message translates to:
  /// **'Descargar solo con WiFi'**
  String get bienvenidaAhorroDeDatos;

  /// No description provided for @bienvenidaAhorroDeDatosTexto.
  ///
  /// In es, this message translates to:
  /// **'Las descargas no usan tus datos móviles.'**
  String get bienvenidaAhorroDeDatosTexto;

  /// No description provided for @bienvenidaSeCambiaEnConfiguracion.
  ///
  /// In es, this message translates to:
  /// **'Se puede cambiar después en Configuración.'**
  String get bienvenidaSeCambiaEnConfiguracion;

  /// No description provided for @bienvenidaKijiNoRecopilaNada.
  ///
  /// In es, this message translates to:
  /// **'Kiji no recopila nada'**
  String get bienvenidaKijiNoRecopilaNada;

  /// No description provided for @bienvenidaPrivacidadTexto.
  ///
  /// In es, this message translates to:
  /// **'Sin estadísticas de uso, sin anuncios y sin cuentas obligatorias. Tu música, tu historial y tus ajustes se quedan en este dispositivo.'**
  String get bienvenidaPrivacidadTexto;

  /// No description provided for @bienvenidaPaginaDe.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {total}'**
  String bienvenidaPaginaDe(Object? page, Object? total);

  /// No description provided for @verBienvenidaOtraVez.
  ///
  /// In es, this message translates to:
  /// **'Ver bienvenida otra vez'**
  String get verBienvenidaOtraVez;

  /// No description provided for @verBienvenidaOtraVezTexto.
  ///
  /// In es, this message translates to:
  /// **'Las pantallas del primer inicio.'**
  String get verBienvenidaOtraVezTexto;

  /// No description provided for @traducirLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Traducir la letra'**
  String get traducirLaLetra;

  /// No description provided for @traduccionEnElTelefono.
  ///
  /// In es, this message translates to:
  /// **'Traducción en el dispositivo'**
  String get traduccionEnElTelefono;

  /// No description provided for @traduccionEnElTelefonoTexto.
  ///
  /// In es, this message translates to:
  /// **'Privada: se hace en tu dispositivo y, después de bajar el idioma, sin internet.'**
  String get traduccionEnElTelefonoTexto;

  /// No description provided for @traduccionConIa.
  ///
  /// In es, this message translates to:
  /// **'Traducción con IA'**
  String get traduccionConIa;

  /// No description provided for @traduccionConIaTexto.
  ///
  /// In es, this message translates to:
  /// **'Usa Gemini de Google y tu clave. Las líneas de la letra salen del dispositivo.'**
  String get traduccionConIaTexto;

  /// No description provided for @traduccionConIaPreparar.
  ///
  /// In es, this message translates to:
  /// **'Primero hay que activarla y poner tu clave.'**
  String get traduccionConIaPreparar;

  /// No description provided for @beta.
  ///
  /// In es, this message translates to:
  /// **'Beta'**
  String get beta;

  /// No description provided for @ajustesDeTraduccion.
  ///
  /// In es, this message translates to:
  /// **'Ajustes de traducción'**
  String get ajustesDeTraduccion;

  /// No description provided for @nPlaylists.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 playlist} other{{count} playlists}}'**
  String nPlaylists(num count);

  /// No description provided for @nMeGusta.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 me gusta} other{{count} me gusta}}'**
  String nMeGusta(num count);

  /// No description provided for @unoYOtro.
  ///
  /// In es, this message translates to:
  /// **'{a} y {b}'**
  String unoYOtro(String a, String b);

  /// No description provided for @copiaArticuloDiaRelativo.
  ///
  /// In es, this message translates to:
  /// **'de '**
  String get copiaArticuloDiaRelativo;

  /// No description provided for @copiaArticuloFecha.
  ///
  /// In es, this message translates to:
  /// **'del '**
  String get copiaArticuloFecha;

  /// No description provided for @formatoDeHora.
  ///
  /// In es, this message translates to:
  /// **'Formato de hora'**
  String get formatoDeHora;

  /// No description provided for @formatoDeHoraDescripcion.
  ///
  /// In es, this message translates to:
  /// **'12 o 24 horas; de fábrica, el del sistema'**
  String get formatoDeHoraDescripcion;

  /// No description provided for @horaDelSistema.
  ///
  /// In es, this message translates to:
  /// **'Según el sistema ({ejemplo})'**
  String horaDelSistema(String ejemplo);

  /// No description provided for @hora12.
  ///
  /// In es, this message translates to:
  /// **'12 horas ({ejemplo})'**
  String hora12(String ejemplo);

  /// No description provided for @hora24.
  ///
  /// In es, this message translates to:
  /// **'24 horas ({ejemplo})'**
  String hora24(String ejemplo);

  /// No description provided for @descargarLoQueMeGusta.
  ///
  /// In es, this message translates to:
  /// **'Descargar lo que me gusta'**
  String get descargarLoQueMeGusta;

  /// No description provided for @descargarLoQueMeGustaDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Al dar me gusta a una canción de YouTube, se baja sola para escucharla sin conexión. Respeta \"solo con WiFi\".'**
  String get descargarLoQueMeGustaDescripcion;

  /// No description provided for @nEsperandoParaBajarse.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 canción espera para bajarse: {motivo}} other{{n} canciones esperan para bajarse: {motivo}}}'**
  String nEsperandoParaBajarse(int n, String motivo);

  /// No description provided for @nBajandoseSolas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 canción por bajarse} other{{n} canciones por bajarse}}'**
  String nBajandoseSolas(int n);

  /// No description provided for @tambienLasQueYaTeGustan.
  ///
  /// In es, this message translates to:
  /// **'¿También las que ya te gustan?'**
  String get tambienLasQueYaTeGustan;

  /// No description provided for @tambienLasQueYaTeGustanTexto.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Hay 1 canción de YouTube con me gusta que todavía no está descargada.} other{Hay {n} canciones de YouTube con me gusta que todavía no están descargadas.}}'**
  String tambienLasQueYaTeGustanTexto(int n);

  /// No description provided for @soloLasNuevas.
  ///
  /// In es, this message translates to:
  /// **'Solo las nuevas'**
  String get soloLasNuevas;

  /// No description provided for @tambienEsasN.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Bajar también esa} other{Bajar también esas {n}}}'**
  String tambienEsasN(int n);

  /// No description provided for @novedadesDeEstaVersion.
  ///
  /// In es, this message translates to:
  /// **'Novedades de esta versión'**
  String get novedadesDeEstaVersion;

  /// No description provided for @novedadesDeEstaVersionDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Lo que cambió en Kiji {version}'**
  String novedadesDeEstaVersionDescripcion(String version);

  /// No description provided for @estaVersionNoTraeNovedades.
  ///
  /// In es, this message translates to:
  /// **'Esta versión no trae una lista de novedades.'**
  String get estaVersionNoTraeNovedades;

  /// No description provided for @menuLetraLeer.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get menuLetraLeer;

  /// No description provided for @menuLetraAjustar.
  ///
  /// In es, this message translates to:
  /// **'Ajustar y compartir'**
  String get menuLetraAjustar;

  /// No description provided for @menuLetraSincronizar.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar'**
  String get menuLetraSincronizar;

  /// No description provided for @menuLetraBuscarOtra.
  ///
  /// In es, this message translates to:
  /// **'Buscar otra'**
  String get menuLetraBuscarOtra;

  /// No description provided for @menuLetraImportar.
  ///
  /// In es, this message translates to:
  /// **'Importar .lrc'**
  String get menuLetraImportar;

  /// No description provided for @menuLetraElegirFuente.
  ///
  /// In es, this message translates to:
  /// **'Elegir fuente'**
  String get menuLetraElegirFuente;

  /// No description provided for @tamanoDeLasLetras.
  ///
  /// In es, this message translates to:
  /// **'Tamaño de las letras'**
  String get tamanoDeLasLetras;

  /// No description provided for @tamanoDeLasLetrasDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Qué tan grande se ve la letra de las canciones'**
  String get tamanoDeLasLetrasDescripcion;

  /// No description provided for @tamanoChico.
  ///
  /// In es, this message translates to:
  /// **'Chico'**
  String get tamanoChico;

  /// No description provided for @tamanoNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get tamanoNormal;

  /// No description provided for @tamanoGrande.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get tamanoGrande;

  /// No description provided for @nSeleccionadas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 seleccionada} other{{n} seleccionadas}}'**
  String nSeleccionadas(int n);

  /// No description provided for @seleccionarTodas.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar todas'**
  String get seleccionarTodas;

  /// No description provided for @quitarSeleccion.
  ///
  /// In es, this message translates to:
  /// **'Quitar la selección'**
  String get quitarSeleccion;

  /// No description provided for @seleccionAPlaylist.
  ///
  /// In es, this message translates to:
  /// **'A playlist'**
  String get seleccionAPlaylist;

  /// No description provided for @seleccionDescargar.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get seleccionDescargar;

  /// No description provided for @seleccionAContinuacion.
  ///
  /// In es, this message translates to:
  /// **'A continuación'**
  String get seleccionAContinuacion;

  /// No description provided for @seleccionAlFinal.
  ///
  /// In es, this message translates to:
  /// **'Al final'**
  String get seleccionAlFinal;

  /// No description provided for @seleccionMas.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get seleccionMas;

  /// No description provided for @seleccionQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get seleccionQuitar;

  /// No description provided for @seleccionBorrarDescargas.
  ///
  /// In es, this message translates to:
  /// **'Borrar descargas'**
  String get seleccionBorrarDescargas;

  /// No description provided for @nSuenanDespues.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 canción suena después de esta} other{{n} canciones suenan después de esta}}'**
  String nSuenanDespues(int n);

  /// No description provided for @nAlFinalDeLaCola.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se agregó 1 canción al final de la cola} other{Se agregaron {n} canciones al final de la cola}}'**
  String nAlFinalDeLaCola(int n);

  /// No description provided for @descargarNCanciones.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Descargar 1 canción?} other{¿Descargar {n} canciones?}}'**
  String descargarNCanciones(int n);

  /// No description provided for @descargarNCancionesTexto.
  ///
  /// In es, this message translates to:
  /// **'Se bajan de a dos, en segundo plano. Si falta el WiFi (con \"solo con WiFi\") o el espacio, esperan y siguen solas.'**
  String get descargarNCancionesTexto;

  /// No description provided for @nSeSaltean.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 ya estaba descargada o no es de YouTube: se saltea.} other{{n} ya estaban descargadas o no son de YouTube: se saltean.}}'**
  String nSeSaltean(int n);

  /// No description provided for @nadaParaDescargar.
  ///
  /// In es, this message translates to:
  /// **'Ya están descargadas o no son de YouTube.'**
  String get nadaParaDescargar;

  /// No description provided for @nPorBajarse.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 canción en camino} other{{n} canciones en camino}}'**
  String nPorBajarse(int n);

  /// No description provided for @nQuitadasDeLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se quitó 1 canción} other{Se quitaron {n} canciones}}'**
  String nQuitadasDeLaPlaylist(int n);

  /// No description provided for @borrarNDescargas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¿Borrar 1 descarga?} other{¿Borrar {n} descargas?}}'**
  String borrarNDescargas(int n);

  /// No description provided for @borrarNDescargasTexto.
  ///
  /// In es, this message translates to:
  /// **'Se borra solo el audio guardado en Kiji; las canciones siguen en tus playlists y se pueden volver a bajar. Tus archivos de música no se tocan.'**
  String get borrarNDescargasTexto;

  /// No description provided for @nDescargasBorradas.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se borró 1 descarga} other{Se borraron {n} descargas}}'**
  String nDescargasBorradas(int n);

  /// No description provided for @tema.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get tema;

  /// No description provided for @temaDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Oscuro, más oscuro (negro puro) o claro'**
  String get temaDescripcion;

  /// No description provided for @temaOscuro.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get temaOscuro;

  /// No description provided for @temaMasOscuro.
  ///
  /// In es, this message translates to:
  /// **'Más oscuro (negro puro)'**
  String get temaMasOscuro;

  /// No description provided for @temaClaro.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get temaClaro;

  /// No description provided for @colorDeAcento.
  ///
  /// In es, this message translates to:
  /// **'Color de acento'**
  String get colorDeAcento;

  /// No description provided for @colorDeAcentoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'El degradado de los botones, la onda y lo elegido'**
  String get colorDeAcentoDescripcion;

  /// No description provided for @acentoNocturne.
  ///
  /// In es, this message translates to:
  /// **'Nocturne (violeta y cian)'**
  String get acentoNocturne;

  /// No description provided for @acentoAurora.
  ///
  /// In es, this message translates to:
  /// **'Aurora (verde y violeta)'**
  String get acentoAurora;

  /// No description provided for @acentoEmber.
  ///
  /// In es, this message translates to:
  /// **'Brasa (naranja y rosa)'**
  String get acentoEmber;

  /// No description provided for @acentoMint.
  ///
  /// In es, this message translates to:
  /// **'Menta (verde y celeste)'**
  String get acentoMint;

  /// No description provided for @acentoOcean.
  ///
  /// In es, this message translates to:
  /// **'Océano (azul y cian)'**
  String get acentoOcean;

  /// No description provided for @tipografia.
  ///
  /// In es, this message translates to:
  /// **'Tipografía'**
  String get tipografia;

  /// No description provided for @tipografiaDescripcion.
  ///
  /// In es, this message translates to:
  /// **'La del estilo (Space Grotesk en Nocturne, Inter en Grafito, Newsreader e Inter en Papel), una de las incluidas en Kiji o la del sistema'**
  String get tipografiaDescripcion;

  /// No description provided for @tipografiaKiji.
  ///
  /// In es, this message translates to:
  /// **'La del estilo'**
  String get tipografiaKiji;

  /// No description provided for @tipografiaSistema.
  ///
  /// In es, this message translates to:
  /// **'La del sistema'**
  String get tipografiaSistema;

  /// No description provided for @nEmpiezanASonar.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{No sonaba nada: empieza a sonar 1 canción} other{No sonaba nada: empiezan a sonar {n} canciones}}'**
  String nEmpiezanASonar(int n);

  /// No description provided for @seccionPc.
  ///
  /// In es, this message translates to:
  /// **'En la PC'**
  String get seccionPc;

  /// No description provided for @alCerrarLaVentana.
  ///
  /// In es, this message translates to:
  /// **'Al cerrar la ventana'**
  String get alCerrarLaVentana;

  /// No description provided for @alCerrarDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Seguir sonando en la bandeja del sistema o cerrar Kiji del todo'**
  String get alCerrarDescripcion;

  /// No description provided for @alCerrarPreguntar.
  ///
  /// In es, this message translates to:
  /// **'Preguntar'**
  String get alCerrarPreguntar;

  /// No description provided for @alCerrarBandeja.
  ///
  /// In es, this message translates to:
  /// **'Minimizar a la bandeja'**
  String get alCerrarBandeja;

  /// No description provided for @alCerrarSalir.
  ///
  /// In es, this message translates to:
  /// **'Salir de Kiji'**
  String get alCerrarSalir;

  /// No description provided for @cerrarDialogoTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué hace la ✕?'**
  String get cerrarDialogoTitulo;

  /// No description provided for @cerrarDialogoTexto.
  ///
  /// In es, this message translates to:
  /// **'Kiji puede seguir sonando en la bandeja del sistema, junto al reloj, o cerrarse del todo. Puedes cambiarlo en Configuración → En la PC.'**
  String get cerrarDialogoTexto;

  /// No description provided for @bandejaAbrir.
  ///
  /// In es, this message translates to:
  /// **'Abrir Kiji'**
  String get bandejaAbrir;

  /// No description provided for @bandejaSalir.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get bandejaSalir;

  /// No description provided for @atajosGlobales.
  ///
  /// In es, this message translates to:
  /// **'Atajos globales'**
  String get atajosGlobales;

  /// No description provided for @atajosGlobalesDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Controlan la música aunque Kiji no esté al frente o esté en la bandeja'**
  String get atajosGlobalesDescripcion;

  /// No description provided for @atajoPlayPausa.
  ///
  /// In es, this message translates to:
  /// **'Reproducir o pausar'**
  String get atajoPlayPausa;

  /// No description provided for @atajoSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Canción siguiente'**
  String get atajoSiguiente;

  /// No description provided for @atajoAnterior.
  ///
  /// In es, this message translates to:
  /// **'Canción anterior'**
  String get atajoAnterior;

  /// No description provided for @atajoSinAsignar.
  ///
  /// In es, this message translates to:
  /// **'Sin asignar'**
  String get atajoSinAsignar;

  /// No description provided for @atajoGrabar.
  ///
  /// In es, this message translates to:
  /// **'Presiona la combinación, con Ctrl, Alt, Shift o Win'**
  String get atajoGrabar;

  /// No description provided for @atajoNecesitaModificador.
  ///
  /// In es, this message translates to:
  /// **'Tiene que llevar Ctrl, Alt, Shift o Win (o ser una tecla F)'**
  String get atajoNecesitaModificador;

  /// No description provided for @atajoEnUso.
  ///
  /// In es, this message translates to:
  /// **'Ese atajo ya lo usa otra acción'**
  String get atajoEnUso;

  /// No description provided for @atajosDeFabrica.
  ///
  /// In es, this message translates to:
  /// **'Volver a los de fábrica'**
  String get atajosDeFabrica;

  /// No description provided for @atajosAviso.
  ///
  /// In es, this message translates to:
  /// **'Si otro programa ya usa la misma combinación, en Kiji no va a funcionar: elige otra.'**
  String get atajosAviso;

  /// No description provided for @controlesDeWindows.
  ///
  /// In es, this message translates to:
  /// **'Controles multimedia de Windows'**
  String get controlesDeWindows;

  /// No description provided for @controlesDeWindowsDescripcion.
  ///
  /// In es, this message translates to:
  /// **'La canción aparece en el control de volumen y la pantalla de bloqueo; las teclas multimedia funcionan siempre'**
  String get controlesDeWindowsDescripcion;

  /// No description provided for @teclaEspacio.
  ///
  /// In es, this message translates to:
  /// **'Espacio'**
  String get teclaEspacio;

  /// No description provided for @atajoOcupado.
  ///
  /// In es, this message translates to:
  /// **'Otro programa ya usa este atajo: elige otro'**
  String get atajoOcupado;

  /// No description provided for @modoAltoRendimiento.
  ///
  /// In es, this message translates to:
  /// **'Modo alto rendimiento'**
  String get modoAltoRendimiento;

  /// No description provided for @modoAltoRendimientoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Animaciones a la máxima frecuencia de la pantalla, más partículas, desenfoques reales y colores más intensos. Gasta más batería.'**
  String get modoAltoRendimientoDescripcion;

  /// No description provided for @modoAltoRendimientoGamaBaja.
  ///
  /// In es, this message translates to:
  /// **'Este equipo es de gama baja: te conviene dejarlo apagado.'**
  String get modoAltoRendimientoGamaBaja;

  /// No description provided for @modoAltoRendimientoPantalla.
  ///
  /// In es, this message translates to:
  /// **'Tu pantalla llega a {hz} Hz.'**
  String modoAltoRendimientoPantalla(int hz);

  /// No description provided for @modoAltoRendimientoConfirmar.
  ///
  /// In es, this message translates to:
  /// **'¿Prenderlo igual?'**
  String get modoAltoRendimientoConfirmar;

  /// No description provided for @modoAltoRendimientoConfirmarTexto.
  ///
  /// In es, this message translates to:
  /// **'En este equipo puede ir más lento y gastar más batería. Puedes apagarlo cuando quieras.'**
  String get modoAltoRendimientoConfirmarTexto;

  /// No description provided for @prenderIgual.
  ///
  /// In es, this message translates to:
  /// **'Prender igual'**
  String get prenderIgual;

  /// Título del pedido para quitar la optimización de batería de Android.
  ///
  /// In es, this message translates to:
  /// **'Música sin cortes en segundo plano'**
  String get bateriaTitulo;

  /// No description provided for @bateriaExplicacion.
  ///
  /// In es, this message translates to:
  /// **'Con la pantalla apagada, Android puede frenar a Kiji para ahorrar batería y la música se corta (pasa mucho en Motorola, Xiaomi y Samsung). Si lo permites, Android deja a Kiji seguir sonando. Puedes cambiarlo cuando quieras en Configuración → Reproductor y audio.'**
  String get bateriaExplicacion;

  /// No description provided for @bateriaPermitir.
  ///
  /// In es, this message translates to:
  /// **'Permitir'**
  String get bateriaPermitir;

  /// No description provided for @bateriaActiva.
  ///
  /// In es, this message translates to:
  /// **'Listo: Android no frena a Kiji en segundo plano.'**
  String get bateriaActiva;

  /// No description provided for @bateriaPendiente.
  ///
  /// In es, this message translates to:
  /// **'Android puede frenar a Kiji con la pantalla apagada. Toca para permitir que siga sonando.'**
  String get bateriaPendiente;

  /// Campo para buscar canciones dentro de una playlist (título, artista o álbum).
  ///
  /// In es, this message translates to:
  /// **'Buscar en la playlist'**
  String get buscarEnLaPlaylist;

  /// No description provided for @borrarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get borrarBusqueda;

  /// Configuración → Apariencia: Nocturne, Grafito o Papel.
  ///
  /// In es, this message translates to:
  /// **'Estilo'**
  String get estilo;

  /// No description provided for @estiloDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Las mismas funciones con otro aspecto'**
  String get estiloDescripcion;

  /// Título de la pantalla para elegir el estilo.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres que se vea Kiji?'**
  String get estiloPregunta;

  /// No description provided for @estiloPreguntaTexto.
  ///
  /// In es, this message translates to:
  /// **'Las funciones son las mismas; solo cambia el aspecto. Puedes cambiarlo cuando quieras en Configuración → Apariencia.'**
  String get estiloPreguntaTexto;

  /// No description provided for @estiloNocturne.
  ///
  /// In es, this message translates to:
  /// **'Nocturne'**
  String get estiloNocturne;

  /// No description provided for @estiloNocturneFrase.
  ///
  /// In es, this message translates to:
  /// **'Oscuro, con vidrio, brillos y la aurora del color de cada canción.'**
  String get estiloNocturneFrase;

  /// No description provided for @estiloGrafito.
  ///
  /// In es, this message translates to:
  /// **'Grafito'**
  String get estiloGrafito;

  /// No description provided for @estiloGrafitoFrase.
  ///
  /// In es, this message translates to:
  /// **'Vidrio de museo: blanco y negro, grises y transparencias.'**
  String get estiloGrafitoFrase;

  /// No description provided for @estiloPapel.
  ///
  /// In es, this message translates to:
  /// **'Papel'**
  String get estiloPapel;

  /// No description provided for @estiloPapelFrase.
  ///
  /// In es, this message translates to:
  /// **'Claro y tranquilo, como leer un libro.'**
  String get estiloPapelFrase;

  /// No description provided for @estiloMarea.
  ///
  /// In es, this message translates to:
  /// **'Marea'**
  String get estiloMarea;

  /// No description provided for @estiloMareaFrase.
  ///
  /// In es, this message translates to:
  /// **'Mar de noche: azul profundo, turquesa y vidrio.'**
  String get estiloMareaFrase;

  /// No description provided for @estiloRecorte.
  ///
  /// In es, this message translates to:
  /// **'Recorte'**
  String get estiloRecorte;

  /// No description provided for @estiloRecorteFrase.
  ///
  /// In es, this message translates to:
  /// **'Collage de papel: crema, tinta negra y un rojo vivo.'**
  String get estiloRecorteFrase;

  /// No description provided for @estiloConsola.
  ///
  /// In es, this message translates to:
  /// **'Consola'**
  String get estiloConsola;

  /// No description provided for @estiloConsolaFrase.
  ///
  /// In es, this message translates to:
  /// **'Una terminal: negro, verde fósforo y letra de máquina.'**
  String get estiloConsolaFrase;

  /// No description provided for @estiloTocadiscos.
  ///
  /// In es, this message translates to:
  /// **'Tocadiscos'**
  String get estiloTocadiscos;

  /// No description provided for @estiloTocadiscosFrase.
  ///
  /// In es, this message translates to:
  /// **'Madera, ámbar y la portada girando como un vinilo.'**
  String get estiloTocadiscosFrase;

  /// Botón para confirmar el estilo elegido.
  ///
  /// In es, this message translates to:
  /// **'Continuar con {estilo}'**
  String continuarConEstilo(String estilo);

  /// El tema y el color de acento solo cambian Nocturne.
  ///
  /// In es, this message translates to:
  /// **'Solo en el estilo Nocturne'**
  String get soloEnNocturne;

  /// No description provided for @alineacionDeLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Alineación'**
  String get alineacionDeLaLetra;

  /// No description provided for @alinearIzquierda.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get alinearIzquierda;

  /// No description provided for @alinearCentro.
  ///
  /// In es, this message translates to:
  /// **'Centrada'**
  String get alinearCentro;

  /// No description provided for @sincroniaDeLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Sincronía'**
  String get sincroniaDeLaLetra;

  /// Letra en la PC: título de los ajustes del panel derecho.
  ///
  /// In es, this message translates to:
  /// **'AJUSTES DE LA LETRA'**
  String get ajustesDeLaLetra;

  /// No description provided for @calculadoEnEstaPc.
  ///
  /// In es, this message translates to:
  /// **'calculado en esta PC'**
  String get calculadoEnEstaPc;

  /// Cuántas veces escuchaste una canción (Tus más escuchadas).
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 vez} other{{count} veces}}'**
  String vecesEscuchada(int count);

  /// Lector de pantalla: el puesto en Tus más escuchadas.
  ///
  /// In es, this message translates to:
  /// **'Puesto {n}'**
  String puestoN(int n);

  /// No description provided for @disenoDeLaLetra.
  ///
  /// In es, this message translates to:
  /// **'Diseño'**
  String get disenoDeLaLetra;

  /// No description provided for @disenoAutomatico.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get disenoAutomatico;

  /// No description provided for @disenoUnaColumna.
  ///
  /// In es, this message translates to:
  /// **'Una columna'**
  String get disenoUnaColumna;

  /// No description provided for @disenoDosColumnas.
  ///
  /// In es, this message translates to:
  /// **'Dos columnas'**
  String get disenoDosColumnas;

  /// No description provided for @modoDelPanel.
  ///
  /// In es, this message translates to:
  /// **'Vista'**
  String get modoDelPanel;

  /// No description provided for @panelCompleto.
  ///
  /// In es, this message translates to:
  /// **'Completo'**
  String get panelCompleto;

  /// No description provided for @panelSimple.
  ///
  /// In es, this message translates to:
  /// **'Simple'**
  String get panelSimple;

  /// No description provided for @panelEscaparate.
  ///
  /// In es, this message translates to:
  /// **'Escaparate'**
  String get panelEscaparate;

  /// Botón de la letra que cambia de vista (Completo, Simple, Escaparate).
  ///
  /// In es, this message translates to:
  /// **'Cambiar la vista: {modo}'**
  String cambiarVistaDeLaLetra(String modo);

  /// No description provided for @mostrarMarcaKiji.
  ///
  /// In es, this message translates to:
  /// **'Mostrar marca Kiji'**
  String get mostrarMarcaKiji;

  /// No description provided for @mostrarMarcaKijiDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Un logo chico en una esquina del escaparate'**
  String get mostrarMarcaKijiDescripcion;

  /// No description provided for @descargasYAlmacenamiento.
  ///
  /// In es, this message translates to:
  /// **'Descargas y almacenamiento'**
  String get descargasYAlmacenamiento;

  /// No description provided for @privacidadYDatos.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y datos'**
  String get privacidadYDatos;

  /// Configuración: descripción corta debajo del nombre de cada sección.
  ///
  /// In es, this message translates to:
  /// **'Estilo, tema, colores, letra, idioma y animaciones'**
  String get seccionAparienciaDescripcion;

  /// No description provided for @seccionReproductorDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador, transición, Bluetooth y batería'**
  String get seccionReproductorDescripcion;

  /// No description provided for @seccionLetrasDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Tamaño, fuentes y traducción de las letras'**
  String get seccionLetrasDescripcion;

  /// No description provided for @seccionDescargasDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Descargas, caché, espacio, datos móviles y música local'**
  String get seccionDescargasDescripcion;

  /// No description provided for @seccionPcDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Bandeja, atajos globales y controles de Windows'**
  String get seccionPcDescripcion;

  /// No description provided for @seccionPrivacidadDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Qué guarda Kiji, historial, copias, registros y cuenta'**
  String get seccionPrivacidadDescripcion;

  /// No description provided for @seccionAcercaDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Versión, novedades, actualizaciones y créditos'**
  String get seccionAcercaDescripcion;

  /// No description provided for @seccionDevDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de Kiji Dev'**
  String get seccionDevDescripcion;

  /// No description provided for @disenoDeLaLetraDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Una o dos columnas (automático: dos en la PC y en horizontal)'**
  String get disenoDeLaLetraDescripcion;

  /// No description provided for @modoDelPanelDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Completo, Simple o Escaparate (para grabar y compartir)'**
  String get modoDelPanelDescripcion;

  /// Pantalla que aparece una vez después de actualizar, con lo nuevo de la versión.
  ///
  /// In es, this message translates to:
  /// **'Qué hay de nuevo'**
  String get queHayDeNuevo;

  /// No description provided for @queHayDeNuevoSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Lo que trae Kiji 0.7, en pocas palabras.'**
  String get queHayDeNuevoSubtitulo;

  /// No description provided for @queHayDeNuevoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Lo nuevo de esta versión, en tarjetas'**
  String get queHayDeNuevoDescripcion;

  /// No description provided for @empezar.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get empezar;

  /// No description provided for @nuevoEstilosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tres estilos'**
  String get nuevoEstilosTitulo;

  /// No description provided for @nuevoEstilosTexto.
  ///
  /// In es, this message translates to:
  /// **'Nocturne, Grafito y Papel: las mismas funciones con otro aspecto. Se cambia en Configuración → Apariencia.'**
  String get nuevoEstilosTexto;

  /// No description provided for @nuevoOndaTitulo.
  ///
  /// In es, this message translates to:
  /// **'La onda en vivo'**
  String get nuevoOndaTitulo;

  /// No description provided for @nuevoOndaTexto.
  ///
  /// In es, this message translates to:
  /// **'Con el alto rendimiento, la onda del reproductor salta con el volumen real de la canción, sin usar el micrófono.'**
  String get nuevoOndaTexto;

  /// No description provided for @nuevoLetrasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Letras a tu manera'**
  String get nuevoLetrasTitulo;

  /// No description provided for @nuevoLetrasTexto.
  ///
  /// In es, this message translates to:
  /// **'Tres vistas (Completo, Simple y Escaparate) y dos columnas en la PC y con el teléfono en horizontal.'**
  String get nuevoLetrasTexto;

  /// No description provided for @nuevoBluetoothTitulo.
  ///
  /// In es, this message translates to:
  /// **'La música sigue con el Bluetooth'**
  String get nuevoBluetoothTitulo;

  /// No description provided for @nuevoBluetoothTexto.
  ///
  /// In es, this message translates to:
  /// **'Si los auriculares se desconectan un momento, Kiji espera y retoma sola. Nunca suena por el parlante sin que lo pidas.'**
  String get nuevoBluetoothTexto;

  /// No description provided for @nuevoAleatorioTitulo.
  ///
  /// In es, this message translates to:
  /// **'Aleatorio de verdad'**
  String get nuevoAleatorioTitulo;

  /// No description provided for @nuevoAleatorioTexto.
  ///
  /// In es, this message translates to:
  /// **'La cola muestra el orden real en que van a sonar las canciones.'**
  String get nuevoAleatorioTexto;

  /// No description provided for @nuevoBuscarPlaylistTitulo.
  ///
  /// In es, this message translates to:
  /// **'Buscar dentro de una playlist'**
  String get nuevoBuscarPlaylistTitulo;

  /// No description provided for @nuevoBuscarPlaylistTexto.
  ///
  /// In es, this message translates to:
  /// **'Cada playlist tiene su buscador, para encontrar una canción sin bajar toda la lista.'**
  String get nuevoBuscarPlaylistTexto;

  /// No description provided for @nuevoMasEscuchadasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tus más escuchadas'**
  String get nuevoMasEscuchadasTitulo;

  /// No description provided for @nuevoMasEscuchadasTexto.
  ///
  /// In es, this message translates to:
  /// **'Un top en Inicio con cuántas veces escuchaste cada una, calculado en tu equipo.'**
  String get nuevoMasEscuchadasTexto;

  /// No description provided for @nuevoPcTitulo.
  ///
  /// In es, this message translates to:
  /// **'En la PC'**
  String get nuevoPcTitulo;

  /// No description provided for @nuevoPcTexto.
  ///
  /// In es, this message translates to:
  /// **'Kiji puede quedar en la bandeja del sistema, tiene atajos globales y responde a las teclas multimedia.'**
  String get nuevoPcTexto;

  /// Traducción de la letra: falló algo que no depende de la persona (sin detalle técnico).
  ///
  /// In es, this message translates to:
  /// **'Ahora no se pudo traducir. Vuelve a intentarlo en un momento.'**
  String get traduccionNoDisponibleAhora;

  /// Configuración → Cuenta: YouTube respondió 401 a la sesión guardada.
  ///
  /// In es, this message translates to:
  /// **'YouTube ya no acepta esta sesión. Vuelve a conectar la cuenta.'**
  String get sesionVencidaVuelveAConectar;

  /// Búsqueda, pestaña Todo: el resultado que mejor coincide.
  ///
  /// In es, this message translates to:
  /// **'Resultado principal'**
  String get resultadoPrincipal;

  /// Búsqueda, pestaña Todo: abre la pestaña de esa sección.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get verTodo;

  /// Tipo de resultado de búsqueda: una playlist de YouTube Music.
  ///
  /// In es, this message translates to:
  /// **'Playlist'**
  String get playlist;

  /// Salud del Extractor: por qué se retiró WEB_EMBEDDED_PLAYER.
  ///
  /// In es, this message translates to:
  /// **'YouTube responde «Este vídeo no está disponible» a todos los videos con esta forma, incluso a los comunes.'**
  String get youtubeNoDisponibleIncrustado;

  /// Preset del ecualizador: sin cambios.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get eqNormal;

  /// Preset del ecualizador.
  ///
  /// In es, this message translates to:
  /// **'Bajos'**
  String get eqBajos;

  /// Preset del ecualizador.
  ///
  /// In es, this message translates to:
  /// **'Voz'**
  String get eqVoz;

  /// Preset del ecualizador.
  ///
  /// In es, this message translates to:
  /// **'Acústico'**
  String get eqAcustico;

  /// Preset del ecualizador: suave, para escuchar bajito.
  ///
  /// In es, this message translates to:
  /// **'Noche'**
  String get eqNoche;

  /// Reverb: sin reverb.
  ///
  /// In es, this message translates to:
  /// **'Apagado'**
  String get reverbApagado;

  /// Reverb: como en una sala.
  ///
  /// In es, this message translates to:
  /// **'Sala'**
  String get reverbSala;

  /// Reverb: como en un estadio.
  ///
  /// In es, this message translates to:
  /// **'Estadio'**
  String get reverbEstadio;

  /// Pantalla Sonido (ecualizador y efectos).
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get sonido;

  /// Configuración: subtítulo de Sonido.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador, bajos, velocidad, tono y mezcla entre canciones.'**
  String get sonidoNota;

  /// Sonido: el interruptor que enciende o apaga todos los efectos.
  ///
  /// In es, this message translates to:
  /// **'Efectos'**
  String get efectos;

  /// Sonido: con los efectos apagados.
  ///
  /// In es, this message translates to:
  /// **'Apagados: la música suena tal cual.'**
  String get efectosApagados;

  /// Sonido: con los efectos encendidos.
  ///
  /// In es, this message translates to:
  /// **'Encendidos: {profile}'**
  String efectosEncendidos(String profile);

  /// Sonido: título de las bandas.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador · {count} bandas'**
  String ecualizadorBandas(int count);

  /// Sonido: guarda la curva actual.
  ///
  /// In es, this message translates to:
  /// **'Guardar como preset'**
  String get guardarComoPreset;

  /// Sonido: campo del nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre del preset'**
  String get nombreDelPreset;

  /// Sonido: menú de un preset propio.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get renombrarPreset;

  /// Sonido: confirmación al borrar un preset propio.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el preset «{name}»?'**
  String borrarPresetPregunta(String name);

  /// Sonido: al borrar un preset propio.
  ///
  /// In es, this message translates to:
  /// **'Lo que suena ahora no cambia: queda como Personalizado.'**
  String get borrarPresetNota;

  /// Sonido: ayuda bajo los presets.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado (o clic derecho) un preset propio para renombrarlo o borrarlo.'**
  String get presetsPropiosNota;

  /// Sonido.
  ///
  /// In es, this message translates to:
  /// **'Refuerzo de bajos'**
  String get refuerzoDeBajos;

  /// Sonido.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get velocidad;

  /// Sonido.
  ///
  /// In es, this message translates to:
  /// **'Tono'**
  String get tono;

  /// Sonido: velocidad 1x y tono 0.
  ///
  /// In es, this message translates to:
  /// **'Volver a lo normal'**
  String get volverALoNormal;

  /// Sonido: velocidad y tono.
  ///
  /// In es, this message translates to:
  /// **'Mantener entre canciones'**
  String get mantenerEntreCanciones;

  /// Sonido.
  ///
  /// In es, this message translates to:
  /// **'Apagado, la velocidad y el tono vuelven a lo normal con cada canción.'**
  String get mantenerEntreCancionesNota;

  /// Sonido.
  ///
  /// In es, this message translates to:
  /// **'Reverb'**
  String get reverb;

  /// Sonido: transición suave entre canciones.
  ///
  /// In es, this message translates to:
  /// **'Mezcla entre canciones'**
  String get mezclaEntreCanciones;

  /// Sonido: tono.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 semitono} other{{count} semitonos}}'**
  String semitonos(int count);

  /// Sonido (PC).
  ///
  /// In es, this message translates to:
  /// **'En la PC, el ecualizador tiene 10 bandas.'**
  String get enLaPcLasBandasSon;

  /// Sonido (Android).
  ///
  /// In es, this message translates to:
  /// **'Tu teléfono tiene {count} bandas; los presets se adaptan solos.'**
  String elTelefonoTieneBandas(int count);

  /// Letra: botón para verla a pantalla completa.
  ///
  /// In es, this message translates to:
  /// **'Pantalla completa'**
  String get pantallaCompleta;

  /// Letra: botón para volver a la vista normal (también con Esc en la PC).
  ///
  /// In es, this message translates to:
  /// **'Salir de pantalla completa'**
  String get salirDePantallaCompleta;

  /// Configuración → Almacenamiento.
  ///
  /// In es, this message translates to:
  /// **'Bajar la letra con las descargas'**
  String get bajarLaLetraConLasDescargas;

  /// Configuración → Almacenamiento: qué hace y a quién se pregunta.
  ///
  /// In es, this message translates to:
  /// **'Se guarda junto a la canción para verla sin internet. Se busca en las fuentes de letras que tengas prendidas; con «Descargar solo con WiFi» o el ahorro de datos, espera al WiFi.'**
  String get bajarLaLetraConLasDescargasNota;

  /// Color de acento elegido por el usuario.
  ///
  /// In es, this message translates to:
  /// **'Tu color'**
  String get acentoPropio;

  /// Color de acento: el propio de Grafito o Papel.
  ///
  /// In es, this message translates to:
  /// **'El del estilo'**
  String get acentoDelEstilo;

  /// No description provided for @colorNumero.
  ///
  /// In es, this message translates to:
  /// **'Color {n}'**
  String colorNumero(int n);

  /// Selector de color: el tono (la rueda de colores).
  ///
  /// In es, this message translates to:
  /// **'Tono'**
  String get colorMatiz;

  /// Selector de color: más claro o más oscuro.
  ///
  /// In es, this message translates to:
  /// **'Luz'**
  String get colorLuz;

  /// Selector de color: el color en código, como #7C5CFF.
  ///
  /// In es, this message translates to:
  /// **'Código (hex)'**
  String get colorHex;

  /// Selector de color: muestra del color ya ajustado.
  ///
  /// In es, this message translates to:
  /// **'Así se verá'**
  String get asiSeVera;

  /// Selector de color: por qué el color puede verse un poco distinto.
  ///
  /// In es, this message translates to:
  /// **'Kiji lo aclara u oscurece lo justo para que siempre se lea.'**
  String get acentoAjustadoNota;

  /// Apariencia: qué es el fondo propio.
  ///
  /// In es, this message translates to:
  /// **'Una imagen, un GIF o un video tuyo detrás de Kiji'**
  String get fondoDescripcion;

  /// Apariencia (PC, sin video): qué es el fondo propio.
  ///
  /// In es, this message translates to:
  /// **'Una imagen o un GIF tuyo detrás de Kiji'**
  String get fondoDescripcionPc;

  /// Apariencia: sin fondo propio.
  ///
  /// In es, this message translates to:
  /// **'El del estilo'**
  String get fondoNinguno;

  /// Fondo propio: es una imagen o un GIF.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get fondoImagen;

  /// Fondo propio: es un video.
  ///
  /// In es, this message translates to:
  /// **'Video'**
  String get fondoVideo;

  /// Fondo propio: botón.
  ///
  /// In es, this message translates to:
  /// **'Elegir una imagen o un GIF'**
  String get elegirImagen;

  /// Fondo propio: botón.
  ///
  /// In es, this message translates to:
  /// **'Elegir un video'**
  String get elegirVideo;

  /// Fondo propio: botón para volver al del estilo.
  ///
  /// In es, this message translates to:
  /// **'Quitar fondo'**
  String get quitarFondo;

  /// Fondo propio: deslizador.
  ///
  /// In es, this message translates to:
  /// **'Desenfoque'**
  String get desenfoque;

  /// Fondo propio: deslizador (cuánto se ve).
  ///
  /// In es, this message translates to:
  /// **'Opacidad'**
  String get opacidad;

  /// Fondo propio: privacidad y comportamiento.
  ///
  /// In es, this message translates to:
  /// **'Se copia dentro de Kiji y nunca sale de este dispositivo. El video va sin sonido y en bucle, y se queda quieto cuando Kiji no está a la vista o con el ahorro de batería.'**
  String get fondoPrivadoNota;

  /// Fondo propio (PC): privacidad.
  ///
  /// In es, this message translates to:
  /// **'Se copia dentro de Kiji y nunca sale de este dispositivo.'**
  String get fondoPrivadoNotaPc;

  /// Fondo propio: el archivo no se pudo copiar o leer (sin detalle técnico).
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar ese archivo. Prueba con otro.'**
  String get fondoNoSePudo;

  /// Personaliza Kiji: cerrar el asistente.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get saltar;

  /// Personaliza Kiji: volver al paso anterior.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get atras;

  /// Personaliza Kiji: en qué paso va.
  ///
  /// In es, this message translates to:
  /// **'Paso {n} de {total}'**
  String pasoDe(int n, int total);

  /// Configuración → Apariencia: abre el asistente.
  ///
  /// In es, this message translates to:
  /// **'Personaliza Kiji'**
  String get personalizaKiji;

  /// Configuración → Apariencia.
  ///
  /// In es, this message translates to:
  /// **'Estilo, color, fuente y fondo, con la vista previa en vivo'**
  String get personalizaKijiDescripcion;

  /// Reproductor: todo en menos espacio.
  ///
  /// In es, this message translates to:
  /// **'Modo compacto'**
  String get modoCompacto;

  /// Reproductor: qué hace el modo compacto.
  ///
  /// In es, this message translates to:
  /// **'Todo en menos espacio (ideal para una ventana chica)'**
  String get modoCompactoNota;

  /// Reproductor: qué hace la pantalla completa.
  ///
  /// In es, this message translates to:
  /// **'Portada grande y las barras se esconden solas'**
  String get pantallaCompletaNota;

  /// ⋯ del reproductor: fondo, color y vista de la letra solo para esta canción.
  ///
  /// In es, this message translates to:
  /// **'Estilo de esta canción'**
  String get estiloDeEstaCancion;

  /// ⋯ del reproductor.
  ///
  /// In es, this message translates to:
  /// **'Fondo, color y vista de la letra solo para esta canción'**
  String get estiloDeEstaCancionNota;

  /// Estilo de esta canción: quita lo propio de la canción.
  ///
  /// In es, this message translates to:
  /// **'Volver al estilo general'**
  String get volverAlEstiloGeneral;

  /// Estilo de esta canción: usar el del estilo general.
  ///
  /// In es, this message translates to:
  /// **'El general'**
  String get elGeneral;

  /// Estilo de esta canción: Completo, Simple o Escaparate.
  ///
  /// In es, this message translates to:
  /// **'Vista de la letra'**
  String get vistaDeLaLetra;

  /// Apariencia: exportar e importar temas .kiji.
  ///
  /// In es, this message translates to:
  /// **'Temas'**
  String get temas;

  /// Apariencia.
  ///
  /// In es, this message translates to:
  /// **'Comparte tu estilo como archivo .kiji o usa uno'**
  String get temasDescripcion;

  /// Temas: guardar el estilo actual como .kiji.
  ///
  /// In es, this message translates to:
  /// **'Exportar mi estilo'**
  String get exportarTema;

  /// Temas: abrir un archivo .kiji.
  ///
  /// In es, this message translates to:
  /// **'Importar un tema'**
  String get importarTema;

  /// Temas: se exportó.
  ///
  /// In es, this message translates to:
  /// **'Tema guardado'**
  String get temaGuardado;

  /// Temas: se importó y se aplicó.
  ///
  /// In es, this message translates to:
  /// **'Tema aplicado'**
  String get temaAplicado;

  /// Temas: el archivo no es válido (sin detalle técnico).
  ///
  /// In es, this message translates to:
  /// **'Ese archivo no es un tema de Kiji.'**
  String get esoNoEsUnTemaDeKiji;

  /// Temas: qué lleva un .kiji.
  ///
  /// In es, this message translates to:
  /// **'Un tema guarda el estilo, el color, la fuente, el desenfoque, la opacidad y la imagen de fondo (los videos no). Es solo datos: nada se ejecuta.'**
  String get temasNota;

  /// Configuración → Reproductor: nombres bajo los íconos de la fila de abajo.
  ///
  /// In es, this message translates to:
  /// **'Mostrar nombres de los botones'**
  String get mostrarNombresDeLosBotones;

  /// Configuración: explicación de mostrar nombres de los botones.
  ///
  /// In es, this message translates to:
  /// **'Letra, Cola, Sonido, Temporizador y Momento, con su nombre debajo. Apagado quedan solo los íconos (el nombre aparece al mantenerlos presionados o al pasar el mouse).'**
  String get mostrarNombresDeLosBotonesNota;

  /// Biblioteca: pasar a la vista de lista.
  ///
  /// In es, this message translates to:
  /// **'Ver en lista'**
  String get verEnLista;

  /// Biblioteca: pasar a la vista de cuadrícula.
  ///
  /// In es, this message translates to:
  /// **'Ver en cuadrícula'**
  String get verEnCuadricula;

  /// Biblioteca: el filtro elegido no deja ninguna.
  ///
  /// In es, this message translates to:
  /// **'No hay canciones con este filtro.'**
  String get noHayCancionesConEsteFiltro;

  /// Biblioteca: ordenar por duración.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get duracion;

  /// Biblioteca: el orden de siempre (lo más nuevo primero).
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get ordenRecientes;

  /// Biblioteca: filtro de la música local (del teléfono o la PC).
  ///
  /// In es, this message translates to:
  /// **'En el equipo'**
  String get enEsteEquipo;

  /// Biblioteca: botón del orden.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get ordenar;

  /// Biblioteca: lo que ocupa cada parte, bajo la barra de espacio.
  ///
  /// In es, this message translates to:
  /// **'DESCARGAS {downloads} · CACHÉ {cache}'**
  String descargasYCache(String downloads, String cache);

  /// Descarga de varias: cuántas van de la tanda.
  ///
  /// In es, this message translates to:
  /// **'Bajando: {done} de {total}'**
  String bajandoNDeM(int done, int total);

  /// Descarga de varias: frenadas por el ahorro de datos con datos móviles.
  ///
  /// In es, this message translates to:
  /// **'Con el ahorro de datos, esperan al WiFi.'**
  String get conElAhorroDeDatosEsperanAlWifi;

  /// Descarga de varias: cuántas fallaron (se ven en Descargadas).
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 no se pudo bajar} other{{count} no se pudieron bajar}}'**
  String nNoSePudieron(int count);

  /// Biblioteca: vuelve a leer todos los archivos de música del equipo.
  ///
  /// In es, this message translates to:
  /// **'Volver a escanear'**
  String get volverAEscanear;

  /// Biblioteca: cuántos álbumes tiene un artista.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 álbum} other{{count} álbumes}}'**
  String nAlbumes(int count);

  /// Biblioteca: terminó de volver a escanear.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No se encontró música} =1{Listo: 1 canción} other{Listo: {count} canciones}}'**
  String bibliotecaEscaneada(int count);

  /// Álbum o carpeta: elegir la portada con el selector de fotos del sistema.
  ///
  /// In es, this message translates to:
  /// **'Elegir portada'**
  String get elegirPortada;

  /// Álbum o carpeta: cambiar la portada elegida.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra portada'**
  String get elegirOtraPortada;

  /// Álbum o carpeta: vuelve la del archivo o la generada.
  ///
  /// In es, this message translates to:
  /// **'Quitar la portada elegida'**
  String get quitarLaPortadaElegida;

  /// Importar por enlace: la página no se pudo leer (sin detalles técnicos).
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer esa playlist. Revisa que el enlace sea público y que tengas conexión.'**
  String get noSePudoLeerEseEnlace;

  /// Importar por enlace: enlace no reconocido.
  ///
  /// In es, this message translates to:
  /// **'Ese enlace no es de una playlist que Kiji sepa leer (YouTube Music, Spotify, Apple Music o SoundCloud).'**
  String get eseEnlaceNoEsDeUnaPlaylist;

  /// Importar: título de la sección del enlace.
  ///
  /// In es, this message translates to:
  /// **'IMPORTAR DESDE UN ENLACE'**
  String get importarDesdeUnEnlace;

  /// Importar por enlace: la página del servicio corta las listas largas.
  ///
  /// In es, this message translates to:
  /// **'Puede que falten canciones: la página pública de {source} solo deja leer las primeras {count}. Para traer la lista entera, usa el archivo que exporta {source}.'**
  String importarPuedeFaltar(String source, int count);

  /// Importar: qué hace el enlace (privacidad).
  ///
  /// In es, this message translates to:
  /// **'Pega el enlace público de una playlist de YouTube Music, Spotify, Apple Music o SoundCloud. Kiji solo abre ese enlace (sin iniciar sesión) y busca cada canción en YouTube Music.'**
  String get importarDesdeUnEnlaceNota;

  /// Importar: pista del campo del enlace.
  ///
  /// In es, this message translates to:
  /// **'Pega el enlace de la playlist'**
  String get pegaElEnlaceDeLaPlaylist;

  /// Importar: botón del enlace.
  ///
  /// In es, this message translates to:
  /// **'Importar enlace'**
  String get importarEnlace;

  /// Importar: canciones no encontradas para elegir a mano.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sin encontrar: elígela a mano} other{{count} sin encontrar: elígelas a mano}}'**
  String sinEncontrarElegirAMano(int count);

  /// Botón: elegir algo de una lista.
  ///
  /// In es, this message translates to:
  /// **'Elegir'**
  String get elegir;

  /// Importar: hoja para elegir una canción a mano.
  ///
  /// In es, this message translates to:
  /// **'Elige la canción'**
  String get eligeLaCancion;

  /// Copia de seguridad: guardar la copia completa donde el usuario elija.
  ///
  /// In es, this message translates to:
  /// **'Exportar a un archivo'**
  String get exportarAUnArchivo;

  /// Copia de seguridad: se exportó a un archivo.
  ///
  /// In es, this message translates to:
  /// **'Copia guardada. Ábrela desde \"Restaurar desde un archivo\" en otro teléfono o en la PC.'**
  String get copiaExportada;

  /// Cuenta: interruptor de la sincronización.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar con YouTube Music'**
  String get sincronizarConYoutube;

  /// Cuenta: qué hace la sincronización (privacidad).
  ///
  /// In es, this message translates to:
  /// **'Muestra en Kiji tus «Me gusta» y tus playlists de YouTube Music. Lo que agregues o quites en esas playlists se manda a tu cuenta solo cuando tocas «Sincronizar». Lo leído queda solo en este dispositivo; al apagarlo se borra.'**
  String get sincronizarConYoutubeNota;

  /// Cuenta: sincronización sin leer.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se leyó la cuenta'**
  String get todaviaNoSeLeyoLaCuenta;

  /// Cuenta: lo que se leyó.
  ///
  /// In es, this message translates to:
  /// **'De tu cuenta: {liked} me gusta y {playlists, plural, =1{1 playlist} other{{playlists} playlists}}'**
  String deTuCuentaMeGustaYPlaylists(int liked, int playlists);

  /// Cuenta: volver a leer la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Leer ahora'**
  String get leerAhora;

  /// Biblioteca: playlists leídas de la cuenta (solo lectura).
  ///
  /// In es, this message translates to:
  /// **'DE TU CUENTA DE YOUTUBE'**
  String get deTuCuentaDeYoutube;

  /// Biblioteca: los me gusta leídos de la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Me gusta de YouTube'**
  String get meGustaDeYoutube;

  /// Reproductor: reacción de teatro (abucheo).
  ///
  /// In es, this message translates to:
  /// **'Tirar un tomate'**
  String get tirarUnTomate;

  /// Reproductor: reacción de teatro (aplausos, cuenta como me gusta).
  ///
  /// In es, this message translates to:
  /// **'Tirar una rosa'**
  String get tirarUnaRosa;

  /// Teatro: tercer tomate a la misma canción.
  ///
  /// In es, this message translates to:
  /// **'«{title}» se fue abucheada: no vuelve a recomendarse.'**
  String abucheadaNoVuelveARecomendarse(String title);

  /// Pantalla de estadísticas de las reacciones de teatro.
  ///
  /// In es, this message translates to:
  /// **'Tu Teatro'**
  String get tuTeatro;

  /// Tu Teatro: sin reacciones todavía.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hubo función. Tira tomates 🍅 o rosas 🌹 desde el reproductor (o sacude el teléfono para un tomate).'**
  String get tuTeatroVacio;

  /// Tu Teatro: compartir la tarjeta como imagen.
  ///
  /// In es, this message translates to:
  /// **'Compartir esta tarjeta'**
  String get compartirEstaTarjeta;

  /// Tu Teatro: las canciones con más tomates.
  ///
  /// In es, this message translates to:
  /// **'Top Tomateadas'**
  String get topTomateadas;

  /// Tu Teatro: las canciones con más rosas.
  ///
  /// In es, this message translates to:
  /// **'Top Aplaudidas'**
  String get topAplaudidas;

  /// Tu Teatro: tarjeta vacía.
  ///
  /// In es, this message translates to:
  /// **'Nada por ahora.'**
  String get nadaPorAhora;

  /// Tu Teatro: tarjeta de datos graciosos.
  ///
  /// In es, this message translates to:
  /// **'Datos del teatro'**
  String get datosDelTeatro;

  /// Tu Teatro: total de tomates.
  ///
  /// In es, this message translates to:
  /// **'tomates en total'**
  String get tomatesEnTotal;

  /// Tu Teatro: total de rosas.
  ///
  /// In es, this message translates to:
  /// **'rosas en total'**
  String get rosasEnTotal;

  /// Tu Teatro: artista con más tomates.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{el artista más abucheado (1 tomate)} other{el artista más abucheado ({count} tomates)}}'**
  String elMasAbucheado(int count);

  /// Tu Teatro: día con más tomates.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{el peor día de tomates (1)} other{el peor día de tomates ({count})}}'**
  String peorDiaDeTomates(int count);

  /// Configuración: interruptor de tomates y rosas.
  ///
  /// In es, this message translates to:
  /// **'Reacciones de teatro'**
  String get reaccionesDeTeatro;

  /// Configuración: qué hacen las reacciones de teatro.
  ///
  /// In es, this message translates to:
  /// **'🍅 y 🌹 en el reproductor (y sacudir el teléfono para un tomate). Con 3 tomates una canción se va y no vuelve a recomendarse; una rosa cuenta como \"me gusta\". Todo queda solo en tu dispositivo.'**
  String get reaccionesDeTeatroNota;

  /// Inicio: entrada a Tu Teatro.
  ///
  /// In es, this message translates to:
  /// **'Tu Teatro 🎭'**
  String get verTuTeatro;

  /// Tu Teatro: se perdonó una canción abucheada.
  ///
  /// In es, this message translates to:
  /// **'«{title}» fue perdonada: vuelve a recomendarse.'**
  String perdonadaVuelveARecomendarse(String title);

  /// Ajuste: carpetas que no se leen como música
  ///
  /// In es, this message translates to:
  /// **'Carpetas excluidas'**
  String get carpetasExcluidas;

  /// Descripción del ajuste Carpetas excluidas
  ///
  /// In es, this message translates to:
  /// **'Las notas de voz y los audios de WhatsApp, Telegram y las grabadoras no aparecen como música. Puedes quitar o agregar carpetas.'**
  String get carpetasExcluidasDescripcion;

  /// Explicación debajo de la lista de carpetas excluidas
  ///
  /// In es, this message translates to:
  /// **'Un nombre (por ejemplo «WhatsApp») deja afuera cualquier carpeta que se llame así, con todo lo que tenga adentro. Los archivos con nombre de nota de voz de WhatsApp nunca son música.'**
  String get carpetasExcluidasNota;

  /// Botón: agregar una carpeta excluida escribiendo su nombre
  ///
  /// In es, this message translates to:
  /// **'Agregar por nombre'**
  String get agregarCarpetaPorNombre;

  /// Campo de texto para el nombre de una carpeta excluida
  ///
  /// In es, this message translates to:
  /// **'Nombre de la carpeta'**
  String get nombreDeLaCarpeta;

  /// Botón: confirmar agregar
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get agregar;

  /// Botón: volver a la lista de carpetas excluidas de fábrica
  ///
  /// In es, this message translates to:
  /// **'Volver a las de fábrica'**
  String get volverALasDeFabrica;

  /// Lista vacía de carpetas excluidas
  ///
  /// In es, this message translates to:
  /// **'Ninguna carpeta excluida: se lee toda la música del dispositivo.'**
  String get ningunaCarpetaExcluida;

  /// Aviso antes de exportar una copia grande
  ///
  /// In es, this message translates to:
  /// **'Esta copia pesa {size} porque incluye tus fondos (también los videos). ¿Guardarla?'**
  String copiaExportadaPesa(String size);

  /// Ajuste: vibración del teatro
  ///
  /// In es, this message translates to:
  /// **'Vibrar con las reacciones'**
  String get vibracionDelTeatro;

  /// Descripción del ajuste de vibración del teatro
  ///
  /// In es, this message translates to:
  /// **'Un golpe con cada tomate y uno largo con la ovación.'**
  String get vibracionDelTeatroNota;

  /// Contador sobre la portada con el segundo tomate seguido
  ///
  /// In es, this message translates to:
  /// **'x{count} ¡BUUU!'**
  String tomateBuuu(int count);

  /// Contador sobre la portada con el tercer tomate seguido (la canción se va)
  ///
  /// In es, this message translates to:
  /// **'x{count} ¡FUERA!'**
  String tomateFuera(int count);

  /// Grito de la ovación de pie (5 rosas o más)
  ///
  /// In es, this message translates to:
  /// **'¡BRAVO!'**
  String get bravo;

  /// Cartel de Tu Teatro: la canción estrella
  ///
  /// In es, this message translates to:
  /// **'En cartelera'**
  String get teatroEnCartelera;

  /// Subtítulo: la canción con más rosas
  ///
  /// In es, this message translates to:
  /// **'La estrella de la temporada'**
  String get teatroEstrella;

  /// Cartel de Tu Teatro: el top de tomates
  ///
  /// In es, this message translates to:
  /// **'Las más abucheadas de la temporada'**
  String get teatroMasAbucheadas;

  /// Cartel de Tu Teatro: premios graciosos
  ///
  /// In es, this message translates to:
  /// **'Los premios del público'**
  String get teatroPremios;

  /// Premio gracioso: la canción con más tomates este mes
  ///
  /// In es, this message translates to:
  /// **'Canción más odiada del mes'**
  String get teatroPremioOdiadaMes;

  /// Premio: la canción con más rosas
  ///
  /// In es, this message translates to:
  /// **'Ovación de la temporada'**
  String get teatroPremioOvacion;

  /// Premio gracioso: artista con más tomates
  ///
  /// In es, this message translates to:
  /// **'Artista más abucheado'**
  String get teatroPremioArtista;

  /// Premio gracioso: el día con más tomates
  ///
  /// In es, this message translates to:
  /// **'La peor función'**
  String get teatroPremioNoche;

  /// Premio gracioso: cuántas canciones se abuchearon (3 tomates)
  ///
  /// In es, this message translates to:
  /// **'Salieron de escena'**
  String get teatroPremioTelon;

  /// Pie del cartel: totales
  ///
  /// In es, this message translates to:
  /// **'{tomatoes, plural, =1{1 tomate} other{{tomatoes} tomates}} · {roses, plural, =1{1 rosa} other{{roses} rosas}}'**
  String teatroFunciones(int tomatoes, int roses);

  /// Cartel vacío de Tu Teatro
  ///
  /// In es, this message translates to:
  /// **'Todavía no hubo función: tira un 🍅 o una 🌹 desde el reproductor.'**
  String get teatroSinFuncion;

  /// Cantidad de canciones en un premio
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 canción} other{{count} canciones}}'**
  String teatroCanciones(int count);

  /// Cartel cuando el telón se abre con la canción siguiente (después de 3 tomates)
  ///
  /// In es, this message translates to:
  /// **'¡Siguiente acto!'**
  String get siguienteActo;

  /// Cartel cuando una canción ya abucheada recibe otro tomate y se va
  ///
  /// In es, this message translates to:
  /// **'¡FUERA!'**
  String get fuera;

  /// Tarjeta de la Biblioteca sin sesión
  ///
  /// In es, this message translates to:
  /// **'Conecta tu YouTube Music (opcional)'**
  String get conectaTuYoutubeMusic;

  /// Qué trae iniciar sesión (tarjeta de la Biblioteca)
  ///
  /// In es, this message translates to:
  /// **'Tus Me gusta y las playlists de tu biblioteca, en Kiji. Solo en este dispositivo; Kiji funciona igual sin cuenta.'**
  String get conectaTuYoutubeMusicNota;

  /// Botón para iniciar sesión en YouTube Music
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get iniciarSesionBoton;

  /// Botón para cerrar sesión (y borrarla del dispositivo)
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get cerrarSesionBoton;

  /// Cerrar la tarjeta para siempre
  ///
  /// In es, this message translates to:
  /// **'No mostrar más'**
  String get noMostrarMas;

  /// Opción en Importar por enlace
  ///
  /// In es, this message translates to:
  /// **'¿Prefieres iniciar sesión en YouTube Music?'**
  String get prefieresIniciarSesion;

  /// Explicación de la opción de iniciar sesión en Importar
  ///
  /// In es, this message translates to:
  /// **'Trae tus Me gusta y tus playlists sin pegar enlaces (opcional).'**
  String get prefieresIniciarSesionNota;

  /// Sección de Configuración: la cuenta de YouTube Music opcional
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get seccionCuenta;

  /// Descripción de la sección Cuenta
  ///
  /// In es, this message translates to:
  /// **'YouTube Music opcional: iniciar sesión y sincronizar'**
  String get seccionCuentaDescripcion;

  /// Ajuste: estado de la cuenta
  ///
  /// In es, this message translates to:
  /// **'Cuenta de YouTube Music'**
  String get cuentaYoutubeMusic;

  /// Descripción sin sesión
  ///
  /// In es, this message translates to:
  /// **'Opcional: tus Me gusta y playlists en Kiji. Kiji funciona igual sin cuenta.'**
  String get cuentaOpcionalNota;

  /// Descripción con la sesión iniciada
  ///
  /// In es, this message translates to:
  /// **'Guardada cifrada, solo en este dispositivo.'**
  String get sesionSoloEnEsteDispositivo;

  /// El interruptor de sincronizar sin sesión
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para usarla.'**
  String get iniciaSesionParaSincronizar;

  /// Cuándo se sincronizó por última vez
  ///
  /// In es, this message translates to:
  /// **'Última sincronización: {when}'**
  String ultimaSincronizacion(String when);

  /// Sin sincronizar todavía
  ///
  /// In es, this message translates to:
  /// **'Todavía no se sincronizó.'**
  String get todaviaNoSeSincronizo;

  /// Botón para sincronizar ya
  ///
  /// In es, this message translates to:
  /// **'Sincronizar ahora'**
  String get sincronizarAhora;

  /// Pregunta una vez después de iniciar sesión
  ///
  /// In es, this message translates to:
  /// **'¿Sincronizar con YouTube Music?'**
  String get activarSincronizacionTitulo;

  /// Explicación de la pregunta de sincronizar
  ///
  /// In es, this message translates to:
  /// **'Kiji puede leer tus Me gusta y las playlists de tu biblioteca para mostrarlos aquí, como mucho cada 12 horas, guardados solo en este dispositivo. Tu cuenta solo cambia cuando tocas «Sincronizar». Lo puedes cambiar cuando quieras en Configuración → Cuenta.'**
  String get activarSincronizacionNota;

  /// Botón: activar la sincronización
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get activarSincronizacion;

  /// En Importar, con la sesión iniciada
  ///
  /// In es, this message translates to:
  /// **'Ya tienes la sesión: activa «Sincronizar» en Configuración → Cuenta.'**
  String get conSesionActivaSincronizar;

  /// Sonido: Android no pudo crear el ecualizador (aviso suave)
  ///
  /// In es, this message translates to:
  /// **'El ecualizador no está disponible ahora. La música suena igual, sin él; vuelve a intentarlo en un rato.'**
  String get ecualizadorNoDisponibleAhora;

  /// Configuración → Apariencia: el ícono de la app con los colores del estilo
  ///
  /// In es, this message translates to:
  /// **'Ícono a juego con el estilo'**
  String get iconoAJuegoConElEstilo;

  /// Subtítulo del ajuste del ícono
  ///
  /// In es, this message translates to:
  /// **'El ícono de Kiji toma los colores de tu estilo y de tu acento.'**
  String get iconoAJuegoConElEstiloNota;

  /// Aviso antes de activar el ícono a juego (Android)
  ///
  /// In es, this message translates to:
  /// **'¿Cambiar el ícono de Kiji?'**
  String get iconoAvisoTitulo;

  /// Aviso honesto antes de activar el ícono a juego (Android)
  ///
  /// In es, this message translates to:
  /// **'En algunos teléfonos la app se cierra un momento y el acceso directo de la pantalla de inicio puede tener que volver a ponerse. El cambio se hace al salir de Kiji, nunca en medio de la música.'**
  String get iconoAviso;

  /// Botón del aviso del ícono
  ///
  /// In es, this message translates to:
  /// **'Cambiar el ícono'**
  String get iconoActivar;

  /// Etiqueta de accesibilidad de la vista previa del fondo
  ///
  /// In es, this message translates to:
  /// **'Vista previa de Kiji con este fondo'**
  String get fondoVistaPrevia;

  /// Vista previa del fondo: saludo de ejemplo
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get fondoVistaPreviaSaludo;

  /// Vista previa del fondo: título de la tarjeta de ejemplo
  ///
  /// In es, this message translates to:
  /// **'Tus playlists'**
  String get fondoVistaPreviaTarjeta;

  /// Vista previa del fondo: texto de la tarjeta de ejemplo
  ///
  /// In es, this message translates to:
  /// **'Así se ven las tarjetas'**
  String get fondoVistaPreviaTarjetaNota;

  /// Vista previa del fondo: texto de ejemplo
  ///
  /// In es, this message translates to:
  /// **'El texto siempre se lee: Kiji ajusta la capa de encima a tu foto.'**
  String get fondoVistaPreviaTexto;

  /// Vista previa del fondo: título de ejemplo en el mini-reproductor
  ///
  /// In es, this message translates to:
  /// **'Una canción'**
  String get fondoVistaPreviaCancion;

  /// Vista previa del fondo: artista de ejemplo en el mini-reproductor
  ///
  /// In es, this message translates to:
  /// **'Un artista'**
  String get fondoVistaPreviaArtista;

  /// Traducción: Gemini en pausa tras un rechazo; se ofrece traducir en el teléfono
  ///
  /// In es, this message translates to:
  /// **'Gemini no está respondiendo ahora. Puedes traducir en el dispositivo mientras tanto.'**
  String get geminiEnPausa;

  /// Botón que baja e instala la versión nueva
  ///
  /// In es, this message translates to:
  /// **'Actualizar ({size})'**
  String actualizarConTamano(String size);

  /// Abre la página oficial de la versión
  ///
  /// In es, this message translates to:
  /// **'Descargar desde la página'**
  String get descargarDesdeLaPagina;

  /// Explicación bajo el botón Actualizar
  ///
  /// In es, this message translates to:
  /// **'Kiji baja el archivo oficial solo cuando tocas Actualizar, y comprueba que sea el publicado (suma y firma) antes de instalarlo.'**
  String get actualizarComoFunciona;

  /// Progreso de la descarga
  ///
  /// In es, this message translates to:
  /// **'Bajando: {received} de {total}'**
  String bajandoDe(String received, String total);

  /// Mientras se verifica la descarga
  ///
  /// In es, this message translates to:
  /// **'Comprobando que el archivo sea el oficial…'**
  String get comprobandoElArchivo;

  /// Título de la pregunta por datos móviles
  ///
  /// In es, this message translates to:
  /// **'No estás con Wi-Fi'**
  String get noEstasConWifi;

  /// Pregunta antes de usar datos móviles
  ///
  /// In es, this message translates to:
  /// **'Tienes «solo con Wi-Fi» o el ahorro de datos. ¿Bajar la actualización ({size}) con datos móviles?'**
  String bajarConDatosMoviles(String size);

  /// Botón
  ///
  /// In es, this message translates to:
  /// **'Usar datos móviles'**
  String get usarDatosMoviles;

  /// Botón
  ///
  /// In es, this message translates to:
  /// **'Esperar al Wi-Fi'**
  String get esperarAlWifi;

  /// Título de la explicación del permiso
  ///
  /// In es, this message translates to:
  /// **'Un permiso para instalar'**
  String get unPermisoParaInstalar;

  /// Explicación antes de abrir el ajuste de instalar apps
  ///
  /// In es, this message translates to:
  /// **'Para instalar una actualización, Android pide que permitas a Kiji instalar apps. Kiji solo lo usa para instalar versiones oficiales de Kiji, ya comprobadas (la misma firma y la misma suma que las publicadas), y solo cuando tocas Actualizar. Lo puedes quitar cuando quieras en los ajustes del teléfono.'**
  String get permisoInstalarExplicacion;

  /// Botón
  ///
  /// In es, this message translates to:
  /// **'Ir a los ajustes'**
  String get irALosAjustes;

  /// Botón al volver de los ajustes
  ///
  /// In es, this message translates to:
  /// **'Ya lo permití'**
  String get yaLoPermiti;

  /// Después de abrir el instalador
  ///
  /// In es, this message translates to:
  /// **'Se abrió el instalador de Android. Si lo cerraste sin querer, puedes abrirlo de nuevo.'**
  String get seAbrioElInstalador;

  /// Botón
  ///
  /// In es, this message translates to:
  /// **'Abrir el instalador'**
  String get abrirElInstalador;

  /// Windows: antes de instalar
  ///
  /// In es, this message translates to:
  /// **'Listo y comprobado. Kiji se cerrará para instalar la versión nueva y volverá a abrirse. Tu música, tus playlists y tus ajustes no se tocan.'**
  String get listoParaInstalarEnPc;

  /// Botón en Windows
  ///
  /// In es, this message translates to:
  /// **'Instalar y volver a abrir Kiji'**
  String get instalarYVolverAAbrir;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Esta versión no trae un archivo para este equipo.'**
  String get actualizacionSinArchivo;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'No se pudo bajar la actualización. Revisa tu conexión o bájala desde la página.'**
  String get actualizacionNoSeBajo;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Esta versión no publica una suma para comprobar el archivo, así que no se instaló.'**
  String get actualizacionSinSuma;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'El archivo bajado no coincide con el publicado: se borró y no se instaló.'**
  String get actualizacionSumaDistinta;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'El archivo no está firmado como Kiji: se borró y no se instaló.'**
  String get actualizacionFirmaDistinta;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el instalador.'**
  String get actualizacionNoSeInstalo;

  /// Aviso en Kiji Dev
  ///
  /// In es, this message translates to:
  /// **'Kiji Dev no se actualiza a la versión pública.'**
  String get kijiDevNoSeActualiza;

  /// Aviso en Configuración y Biblioteca cuando YouTube rechaza la sesión
  ///
  /// In es, this message translates to:
  /// **'Tu sesión de YouTube venció. Vuelve a iniciarla.'**
  String get tuSesionDeYoutubeVencio;

  /// Botón del aviso de sesión vencida
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get volverAIniciarSesion;

  /// Biblioteca: canciones agregadas a la biblioteca de YouTube Music (recientes primero)
  ///
  /// In es, this message translates to:
  /// **'Agregadas a tu biblioteca'**
  String get agregadasATuBiblioteca;

  /// Resultado de Leer ahora
  ///
  /// In es, this message translates to:
  /// **'Leído: {liked} me gusta, {recent} en tu biblioteca y {playlists, plural, =1{1 playlist} other{{playlists} playlists}}'**
  String leidoDeTuCuenta(int liked, int recent, int playlists);

  /// Leer ahora falló (no por la sesión)
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer tu cuenta: revisa la conexión y vuelve a probar.'**
  String get noSePudoLeerTuCuenta;

  /// Botón que aparece a los 2 minutos en el inicio de sesión
  ///
  /// In es, this message translates to:
  /// **'Ya inicié sesión'**
  String get yaInicieSesion;

  /// Mientras se comprueba la sesión con YouTube Music
  ///
  /// In es, this message translates to:
  /// **'Comprobando tu sesión…'**
  String get comprobandoTuSesion;

  /// Ya inicié sesión: no hay cookies de sesión
  ///
  /// In es, this message translates to:
  /// **'Todavía no aparece tu sesión de Google. Termina de iniciar sesión en la página (con tu contraseña y el segundo paso, si lo tienes) y vuelve a tocar «Ya inicié sesión».'**
  String get todaviaNoApareceTuSesion;

  /// La comprobación con YouTube Music falló por la sesión
  ///
  /// In es, this message translates to:
  /// **'Google inició la sesión, pero YouTube Music no la aceptó. Vuelve a intentarlo; si sigue igual, abre music.youtube.com en un navegador y revisa que la cuenta pueda usar YouTube Music.'**
  String get youtubeNoAceptoLaSesion;

  /// Aviso al terminar el inicio de sesión
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get sesionIniciadaCorto;

  /// Encabezado de la cartelera del Teatro (en mayúsculas, con espacios)
  ///
  /// In es, this message translates to:
  /// **'KIJI  ·  TEATRO'**
  String get cartelKijiTeatro;

  /// Botón del panel de letras: adelantar la letra medio segundo
  ///
  /// In es, this message translates to:
  /// **'−0,5 s'**
  String get letraMenosMedioSegundo;

  /// Botón del panel de letras: atrasar la letra medio segundo
  ///
  /// In es, this message translates to:
  /// **'+0,5 s'**
  String get letraMasMedioSegundo;

  /// Ecualizador: aviso cuando se elige un preset con los efectos apagados
  ///
  /// In es, this message translates to:
  /// **'Los efectos están apagados: el preset elegido va a sonar cuando los prendas.'**
  String get efectosApagadosPresetElegido;

  /// Botón para prender los efectos desde el aviso
  ///
  /// In es, this message translates to:
  /// **'Prender'**
  String get prenderEfectos;

  /// Ajuste de privacidad
  ///
  /// In es, this message translates to:
  /// **'Guardar búsquedas recientes'**
  String get guardarBusquedasRecientes;

  /// Nota del ajuste
  ///
  /// In es, this message translates to:
  /// **'Se muestran arriba al buscar y quedan solo en este dispositivo. Apagarlo borra las que hay.'**
  String get guardarBusquedasRecientesNota;

  /// Botón en Recientes de la búsqueda
  ///
  /// In es, this message translates to:
  /// **'No guardar búsquedas'**
  String get noGuardarBusquedas;

  /// Configuración: elegir qué carpetas del teléfono se ven en la Biblioteca
  ///
  /// In es, this message translates to:
  /// **'Carpetas de música'**
  String get carpetasDeMusica;

  /// Subtítulo del ajuste
  ///
  /// In es, this message translates to:
  /// **'Elige qué carpetas del teléfono se ven en la Biblioteca'**
  String get carpetasDeMusicaDescripcion;

  /// Explicación arriba de la lista
  ///
  /// In es, this message translates to:
  /// **'Ocultar una carpeta no borra nada: solo deja de verse en la Biblioteca, y la puedes volver a mostrar cuando quieras. Las que tienen sobre todo audios sin artista (grabaciones, audios sueltos) empiezan ocultas.'**
  String get carpetasDeMusicaNota;

  /// Lista vacía
  ///
  /// In es, this message translates to:
  /// **'No hay carpetas con música en este teléfono (o falta el permiso).'**
  String get carpetasDeMusicaVacio;

  /// Cantidad de audios de una carpeta
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 audio} other{{count} audios}}'**
  String nAudios(int count);

  /// Acerca de: abre la página de Kiji en el navegador
  ///
  /// In es, this message translates to:
  /// **'Página oficial'**
  String get paginaOficial;

  /// Subtítulo de la página oficial
  ///
  /// In es, this message translates to:
  /// **'Descargas y novedades de Kiji, en el navegador'**
  String get paginaOficialDescripcion;

  /// Aviso de actualización: abre la página oficial junto a Actualizar
  ///
  /// In es, this message translates to:
  /// **'Ver qué hay de nuevo'**
  String get verQueHayDeNuevo;

  /// Hoja «Guardar un momento»: abre la lista de Momentos
  ///
  /// In es, this message translates to:
  /// **'Ver tus momentos'**
  String get verTusMomentos;

  /// Configuración → Acerca de: enlace a la política de privacidad
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get politicaDePrivacidad;

  /// No description provided for @politicaDePrivacidadDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Qué guarda Kiji y a qué servicios se conecta. Se abre en el navegador.'**
  String get politicaDePrivacidadDescripcion;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Buscar en esta lista'**
  String get buscarEnEstaLista;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Buscar en tu biblioteca'**
  String get buscarEnTuBiblioteca;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'TU MÚSICA'**
  String get tuMusica;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Qué ver en la Biblioteca'**
  String get queVerEnLaBiblioteca;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Elige qué aparece. Lo que ocultes no se borra.'**
  String get queVerEnLaBibliotecaNota;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Música de este dispositivo'**
  String get musicaDelDispositivo;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Las canciones guardadas en el teléfono o la PC aparecen en la Biblioteca, junto a las descargadas.'**
  String get musicaDelDispositivoNota;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'¿Quieres ver la música de este dispositivo?'**
  String get musicaDelDispositivoPregunta;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Kiji puede mostrar las canciones que ya tienes guardadas, junto a las que bajes. Si prefieres solo lo de Kiji, elige «No»: se puede cambiar en Configuración.'**
  String get musicaDelDispositivoPreguntaNota;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Sí, mostrarla'**
  String get siMostrarla;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'No, solo lo de Kiji'**
  String get noSoloKiji;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Nada con ese nombre en tu biblioteca.'**
  String get nadaEnTuBiblioteca;

  /// Biblioteca 0.9
  ///
  /// In es, this message translates to:
  /// **'Con la música de este dispositivo'**
  String get necesitaMusicaDelDispositivo;

  /// No description provided for @quitarDescarga.
  ///
  /// In es, this message translates to:
  /// **'Quitar descarga'**
  String get quitarDescarga;

  /// No description provided for @listasInteligentes.
  ///
  /// In es, this message translates to:
  /// **'Listas inteligentes'**
  String get listasInteligentes;

  /// No description provided for @calculadasEnTuTelefono.
  ///
  /// In es, this message translates to:
  /// **'Calculadas en tu dispositivo'**
  String get calculadasEnTuTelefono;

  /// No description provided for @skipSinMusica.
  ///
  /// In es, this message translates to:
  /// **'Partes sin música'**
  String get skipSinMusica;

  /// No description provided for @skipIntro.
  ///
  /// In es, this message translates to:
  /// **'Intro'**
  String get skipIntro;

  /// No description provided for @skipOutro.
  ///
  /// In es, this message translates to:
  /// **'Final'**
  String get skipOutro;

  /// No description provided for @skipAvance.
  ///
  /// In es, this message translates to:
  /// **'Avance'**
  String get skipAvance;

  /// No description provided for @skipAutopromocion.
  ///
  /// In es, this message translates to:
  /// **'Autopromoción'**
  String get skipAutopromocion;

  /// No description provided for @skipPatrocinio.
  ///
  /// In es, this message translates to:
  /// **'Patrocinio'**
  String get skipPatrocinio;

  /// No description provided for @skipSuscribete.
  ///
  /// In es, this message translates to:
  /// **'«Suscríbete»'**
  String get skipSuscribete;

  /// No description provided for @saltarSinMusica.
  ///
  /// In es, this message translates to:
  /// **'Saltar las partes sin música'**
  String get saltarSinMusica;

  /// No description provided for @saltarSinMusicaNota.
  ///
  /// In es, this message translates to:
  /// **'En los videos musicales salta intros, finales y diálogos con la base pública de SponsorBlock. Apagado de fábrica. Para buscar los tramos se manda a SponsorBlock un trozo del código del video (los primeros 4 caracteres de su hash), nada más.'**
  String get saltarSinMusicaNota;

  /// No description provided for @queSaltar.
  ///
  /// In es, this message translates to:
  /// **'Qué saltar'**
  String get queSaltar;

  /// Aviso al saltar un tramo
  ///
  /// In es, this message translates to:
  /// **'Saltado: {category}'**
  String saltadoCategoria(String category);

  /// No description provided for @editarEtiquetas.
  ///
  /// In es, this message translates to:
  /// **'Editar etiquetas'**
  String get editarEtiquetas;

  /// No description provided for @editarEtiquetasNota.
  ///
  /// In es, this message translates to:
  /// **'Cambia el título, el artista, el álbum y la portada en el archivo. Kiji escribe primero en una copia y la comprueba: si algo falla, el archivo queda como estaba.'**
  String get editarEtiquetasNota;

  /// No description provided for @etiquetasGuardadas.
  ///
  /// In es, this message translates to:
  /// **'Etiquetas guardadas en el archivo.'**
  String get etiquetasGuardadas;

  /// No description provided for @etiquetasFormatoNoSoportado.
  ///
  /// In es, this message translates to:
  /// **'Kiji todavía no puede escribir etiquetas en este formato (sí en MP3, M4A, FLAC y WAV).'**
  String get etiquetasFormatoNoSoportado;

  /// No description provided for @etiquetasNoPermitido.
  ///
  /// In es, this message translates to:
  /// **'El sistema no deja a Kiji cambiar este archivo. Puedes cambiar cómo se ve solo en Kiji.'**
  String get etiquetasNoPermitido;

  /// No description provided for @etiquetasNoSePudo.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron guardar las etiquetas. El archivo quedó como estaba.'**
  String get etiquetasNoSePudo;

  /// No description provided for @portadaElegida.
  ///
  /// In es, this message translates to:
  /// **'Portada elegida'**
  String get portadaElegida;

  /// No description provided for @scrobblingListenBrainz.
  ///
  /// In es, this message translates to:
  /// **'Scrobbling a ListenBrainz'**
  String get scrobblingListenBrainz;

  /// No description provided for @scrobblingListenBrainzNota.
  ///
  /// In es, this message translates to:
  /// **'Opcional: guarda lo que escuchas en tu cuenta de ListenBrainz. Apagado.'**
  String get scrobblingListenBrainzNota;

  /// No description provided for @listenBrainzExplicacion.
  ///
  /// In es, this message translates to:
  /// **'Cada canción que escuches (más de la mitad, o 4 minutos) se manda a tu cuenta de ListenBrainz: artista, título, álbum y la hora. Va directo de este dispositivo a ListenBrainz. Tu token se guarda cifrado solo aquí, y lo puedes desconectar cuando quieras.'**
  String get listenBrainzExplicacion;

  /// No description provided for @tuTokenDeListenBrainz.
  ///
  /// In es, this message translates to:
  /// **'Tu token de ListenBrainz'**
  String get tuTokenDeListenBrainz;

  /// No description provided for @dondeEstaMiToken.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde está mi token?'**
  String get dondeEstaMiToken;

  /// No description provided for @tokenNoValido.
  ///
  /// In es, this message translates to:
  /// **'ListenBrainz no aceptó ese token.'**
  String get tokenNoValido;

  /// No description provided for @conectar.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get conectar;

  /// No description provided for @desconectar.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get desconectar;

  /// ListenBrainz conectado
  ///
  /// In es, this message translates to:
  /// **'Conectado como {user}'**
  String conectadoComo(String user);

  /// Racha en Inicio
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día seguido escuchando} other{{count} días seguidos escuchando}}'**
  String rachaDias(int count);

  /// No description provided for @iniciarConLaPc.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Kiji al encender la PC'**
  String get iniciarConLaPc;

  /// No description provided for @iniciarConLaPcNota.
  ///
  /// In es, this message translates to:
  /// **'Kiji arranca en la bandeja, sin abrir la ventana y sin sonar. Apagado de fábrica.'**
  String get iniciarConLaPcNota;

  /// No description provided for @iniciarConLaPcNoSePudo.
  ///
  /// In es, this message translates to:
  /// **'Windows no dejó cambiar el inicio de Kiji. Prueba otra vez.'**
  String get iniciarConLaPcNoSePudo;

  /// No description provided for @seguirDondeLoDeje.
  ///
  /// In es, this message translates to:
  /// **'Seguir donde lo dejé'**
  String get seguirDondeLoDeje;

  /// No description provided for @seguirDondeLoDejeNota.
  ///
  /// In es, this message translates to:
  /// **'Deja lista la última canción, en pausa.'**
  String get seguirDondeLoDejeNota;

  /// No description provided for @tarjetaSonandoAhora.
  ///
  /// In es, this message translates to:
  /// **'Sonando ahora'**
  String get tarjetaSonandoAhora;

  /// No description provided for @tarjetaVinilo.
  ///
  /// In es, this message translates to:
  /// **'Vinilo'**
  String get tarjetaVinilo;

  /// No description provided for @tarjetaPoster.
  ///
  /// In es, this message translates to:
  /// **'Póster'**
  String get tarjetaPoster;

  /// No description provided for @sonandoAhoraEnKiji.
  ///
  /// In es, this message translates to:
  /// **'Sonando en Kiji'**
  String get sonandoAhoraEnKiji;

  /// No description provided for @compartirTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Compartir tarjeta'**
  String get compartirTarjeta;

  /// No description provided for @compartirTarjetaNota.
  ///
  /// In es, this message translates to:
  /// **'Una imagen con la portada, el título y el artista'**
  String get compartirTarjetaNota;

  /// No description provided for @fraseDelDia.
  ///
  /// In es, this message translates to:
  /// **'Frase del día'**
  String get fraseDelDia;

  /// No description provided for @compartirFrase.
  ///
  /// In es, this message translates to:
  /// **'Compartir la frase'**
  String get compartirFrase;

  /// Ajuste: vidrio líquido real (0.9)
  ///
  /// In es, this message translates to:
  /// **'Refracción en el borde del vidrio'**
  String get vidrioReal;

  /// No description provided for @vidrioRealNota.
  ///
  /// In es, this message translates to:
  /// **'Refracción de verdad y un poco de arcoíris en el borde del vidrio. Si lo apagas o tu equipo no puede, queda el vidrio de siempre.'**
  String get vidrioRealNota;

  /// Biblioteca: las playlists de Kiji (0.9)
  ///
  /// In es, this message translates to:
  /// **'MIS PLAYLISTS'**
  String get misPlaylists;

  /// Biblioteca: las playlists de la cuenta de YouTube Music (0.9)
  ///
  /// In es, this message translates to:
  /// **'YOUTUBE MUSIC'**
  String get seccionYoutubeMusic;

  /// Botón: sincronizar con YouTube Music de ida y vuelta
  ///
  /// In es, this message translates to:
  /// **'Sincronizar'**
  String get sincronizar;

  /// No description provided for @sincronizadoListo.
  ///
  /// In es, this message translates to:
  /// **'Listo: {count, plural, =0{todo estaba al día} =1{1 cambio enviado a YouTube Music} other{{count} cambios enviados a YouTube Music}}.'**
  String sincronizadoListo(int count);

  /// No description provided for @sincronizadoJuntos.
  ///
  /// In es, this message translates to:
  /// **'En «{names}» había cambios en Kiji y en YouTube Music: se juntaron los dos.'**
  String sincronizadoJuntos(String names);

  /// No description provided for @noSePudoSincronizar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar. Prueba de nuevo en un rato.'**
  String get noSePudoSincronizar;

  /// No description provided for @playlistAjenaNota.
  ///
  /// In es, this message translates to:
  /// **'Guardada de otra persona en YouTube Music: lo que cambies aquí queda solo en Kiji.'**
  String get playlistAjenaNota;

  /// Nombre del servicio (marca)
  ///
  /// In es, this message translates to:
  /// **'YouTube Music'**
  String get youtubeMusicNombre;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Tu racha'**
  String get rachaTitulo;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{día seguido} other{días seguidos}}'**
  String rachaDiasSeguidos(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Mejor racha: {count, plural, =1{1 día} other{{count} días}}'**
  String rachaMejor(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'mejor racha'**
  String get rachaMejorTitulo;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Escucha algo hoy y empieza tu racha'**
  String get rachaEmpezar;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Esta semana: {count} de 7 días'**
  String rachaSemana(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Ocultar la tarjeta de racha'**
  String get rachaOcultar;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de racha oculta. La vuelves a mostrar en Configuración → Apariencia.'**
  String get rachaOcultada;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de racha en Inicio'**
  String get rachaTarjetaAjuste;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Días seguidos escuchando, tu mejor racha y la semana. Todo queda en este dispositivo.'**
  String get rachaTarjetaAjusteNota;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get rachaLogros;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String rachaLogroDias(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Ganado el {date}'**
  String rachaLogroGanado(String date);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Te falta 1 día} other{Te faltan {count} días}}'**
  String rachaLogroFalta(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'¡Logro nuevo: {count} días seguidos!'**
  String rachaLogroNuevo(int count);

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Compartir tu racha'**
  String get rachaCompartir;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'escuchaste música'**
  String get rachaDiaEscuchado;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get mesAnterior;

  /// Rachas (0.9)
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get mesSiguiente;

  /// Estado de una playlist de YouTube Music (0.9)
  ///
  /// In es, this message translates to:
  /// **'Sincronizada con YouTube Music'**
  String get ytSincronizada;

  /// Estado de una playlist de YouTube Music (0.9)
  ///
  /// In es, this message translates to:
  /// **'Cambios sin subir a YouTube Music'**
  String get ytCambiosSinSubir;

  /// Estado de una playlist de YouTube Music (0.9)
  ///
  /// In es, this message translates to:
  /// **'Sincronizando…'**
  String get ytSincronizando;

  /// Ajuste: Liquid Glass real (0.9)
  ///
  /// In es, this message translates to:
  /// **'Liquid Glass real'**
  String get liquidGlassReal;

  /// Ajuste: Liquid Glass real (0.9)
  ///
  /// In es, this message translates to:
  /// **'Vidrio transparente con refracción y animaciones tipo agua en la barra, el mini-reproductor y los botones. Pensado para teléfonos de gama alta. Puede gastar más batería y verse menos fluido en otros teléfonos.'**
  String get liquidGlassRealNota;

  /// Ajuste: Liquid Glass real (0.9)
  ///
  /// In es, this message translates to:
  /// **'Este teléfono no puede: su motor de dibujo no tiene los efectos que hacen falta. Queda el vidrio de siempre.'**
  String get liquidGlassRealSinShaders;

  /// Ajuste: Liquid Glass real (0.9)
  ///
  /// In es, this message translates to:
  /// **'Este teléfono no puede: es de 32 bits. Queda el vidrio de siempre.'**
  String get liquidGlassReal32Bits;

  /// Sincronizar: borrar copias con cambios sin subir (0.9)
  ///
  /// In es, this message translates to:
  /// **'Hay cambios sin subir a YouTube Music'**
  String get cambiosSinSubirTitulo;

  /// Sincronizar: borrar copias con cambios sin subir (0.9)
  ///
  /// In es, this message translates to:
  /// **'En «{names}» agregaste o quitaste canciones que todavía no están en tu cuenta. Si borras las copias sin sincronizar, esos cambios se pierden.'**
  String cambiosSinSubirTexto(String names);

  /// Sincronizar: borrar copias con cambios sin subir (0.9)
  ///
  /// In es, this message translates to:
  /// **'Borrar igual'**
  String get borrarIgual;

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar la imagen. Prueba de nuevo.'**
  String get noSePudoPrepararLaImagen;

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir. Prueba de nuevo.'**
  String get noSePudoCompartir;

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'Imagen guardada en {path}'**
  String imagenGuardadaEn(String path);

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'Abrir carpeta'**
  String get abrirCarpeta;

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'Compartir el logro'**
  String get rachaCompartirLogro;

  /// Compartir imágenes (0.9)
  ///
  /// In es, this message translates to:
  /// **'Logro de racha en Kiji'**
  String get rachaLogroTitulo;

  /// No description provided for @frasesDelDia.
  ///
  /// In es, this message translates to:
  /// **'Frase del día en Inicio'**
  String get frasesDelDia;

  /// No description provided for @frasesDelDiaNota.
  ///
  /// In es, this message translates to:
  /// **'Frases de escritores, músicos y poetas de dominio público, elegidas según la hora y lo que escuchas. Todo en el dispositivo.'**
  String get frasesDelDiaNota;

  /// Ruleta Aleatorio de Inicio: no hay ninguna canción posible.
  ///
  /// In es, this message translates to:
  /// **'Agrega música o conéctate a internet para girar la ruleta.'**
  String get ruletaSinCanciones;

  /// Ruleta: la canción ganadora es de la biblioteca («<Canción> · de tu biblioteca»).
  ///
  /// In es, this message translates to:
  /// **'de tu biblioteca'**
  String get deTuBiblioteca;

  /// Ruleta: la canción ganadora viene de YouTube («<Canción> · nueva en YouTube»).
  ///
  /// In es, this message translates to:
  /// **'nueva en YouTube'**
  String get nuevaEnYoutube;

  /// Botón redondo de la ruleta Aleatorio.
  ///
  /// In es, this message translates to:
  /// **'Girar la ruleta'**
  String get girarLaRuleta;

  /// Inicio 1.0: título de la constelación de artistas.
  ///
  /// In es, this message translates to:
  /// **'Tus artistas'**
  String get constelacionDeArtistas;

  /// Constelación: artista parecido que todavía no escuchaste.
  ///
  /// In es, this message translates to:
  /// **'Nuevo para ti'**
  String get nuevoParaTi;

  /// Acceso rápido de Inicio: toda tu biblioteca en orden aleatorio.
  ///
  /// In es, this message translates to:
  /// **'Mezclar'**
  String get mezclar;

  /// Acceso rápido de Inicio.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador'**
  String get ecualizador;

  /// Acceso rápido y pantalla de estadísticas de escucha.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get estadisticas;

  /// Acceso rápido de Inicio.
  ///
  /// In es, this message translates to:
  /// **'Descargas'**
  String get descargas;

  /// Acceso rápido de Inicio: cómo está la conexión con YouTube (Salud del Extractor).
  ///
  /// In es, this message translates to:
  /// **'Red'**
  String get red;

  /// Inicio 1.0: resumen corto de la semana.
  ///
  /// In es, this message translates to:
  /// **'Tu semana'**
  String get tuSemana;

  /// Tu semana: debajo del número de minutos escuchados.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{minuto} other{minutos}}'**
  String minutosEscuchados(int count);

  /// Tu semana: debajo del artista que más escuchaste.
  ///
  /// In es, this message translates to:
  /// **'artista top'**
  String get artistaTop;

  /// Tu semana: debajo de los días seguidos escuchando.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{día de racha} other{días de racha}}'**
  String diasDeRacha(int count);

  /// Estadísticas: aviso de privacidad arriba de todo.
  ///
  /// In es, this message translates to:
  /// **'Se calcula solo en este dispositivo. Kiji no manda nada a ningún lado.'**
  String get soloEnEsteDispositivo;

  /// Estadísticas: lectura de una barra del día (TalkBack).
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 minuto} other{{p0} minutos}}'**
  String minutosDelDia(int p0);

  /// Estadísticas.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 minuto} other{{p0} minutos}} en los últimos 7 días'**
  String minutosEnSieteDias(int p0);

  /// Estadísticas.
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 minuto} other{{p0} minutos}} en los últimos 30 días'**
  String minutosEnTreintaDias(int p0);

  /// Estadísticas: lista de los artistas más escuchados en 30 días.
  ///
  /// In es, this message translates to:
  /// **'Artistas del mes'**
  String get artistasDelMes;

  /// Estadísticas sin nada registrado.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay datos: aparecen cuando escuchas música.'**
  String get todaviaNoHayDatos;

  /// Estadísticas: minutos de un artista.
  ///
  /// In es, this message translates to:
  /// **'{p0} min'**
  String nMinutos(Object? p0);

  /// Reproductor inmersivo: el arco de progreso (lector de pantalla)
  ///
  /// In es, this message translates to:
  /// **'Posición de la canción'**
  String get posicionDeLaCancion;

  /// Botón de me gusta del reproductor inmersivo
  ///
  /// In es, this message translates to:
  /// **'Me gusta'**
  String get meGustaBoton;

  /// Modo del reproductor 1.0
  ///
  /// In es, this message translates to:
  /// **'Reproductor inmersivo'**
  String get reproductorInmersivo;

  /// Nota del modo inmersivo
  ///
  /// In es, this message translates to:
  /// **'La portada con un arco de progreso, la letra grande y los botones al costado.'**
  String get reproductorInmersivoNota;

  /// Almacenamiento: error al medir
  ///
  /// In es, this message translates to:
  /// **'No se pudo medir el espacio.'**
  String get noSePudoMedirElEspacio;

  /// Almacenamiento: total
  ///
  /// In es, this message translates to:
  /// **'Kiji ocupa {p0}'**
  String kijiOcupa(Object? p0);

  /// Almacenamiento: nota de descargas
  ///
  /// In es, this message translates to:
  /// **'Tu música para escuchar sin conexión. Solo se borra desde Descargas, y siempre te pregunta.'**
  String get descargasNotaAlmacenamiento;

  /// Almacenamiento: caché de audio
  ///
  /// In es, this message translates to:
  /// **'Caché de audio'**
  String get cacheDeAudio;

  /// Almacenamiento: nota de la caché de audio
  ///
  /// In es, this message translates to:
  /// **'Lo que sonó de YouTube hace poco, para no bajarlo otra vez. Se rehace solo.'**
  String get cacheDeAudioNota;

  /// Almacenamiento: portadas
  ///
  /// In es, this message translates to:
  /// **'Portadas guardadas'**
  String get portadasGuardadas;

  /// Almacenamiento: nota de portadas
  ///
  /// In es, this message translates to:
  /// **'Las portadas de lo importado y de tu música. No se limpian: tu música local se quedaría sin portada.'**
  String get portadasGuardadasNota;

  /// Almacenamiento: temporales
  ///
  /// In es, this message translates to:
  /// **'Archivos temporales'**
  String get archivosTemporales;

  /// Almacenamiento: nota de temporales
  ///
  /// In es, this message translates to:
  /// **'Restos de descargas a medias y archivos de paso.'**
  String get archivosTemporalesNota;

  /// Botón limpiar
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get limpiar;

  /// Almacenamiento: confirmación
  ///
  /// In es, this message translates to:
  /// **'¿Limpiar esto?'**
  String get limpiarEstoPregunta;

  /// Almacenamiento: confirmación, nota
  ///
  /// In es, this message translates to:
  /// **'No se borra tu música ni tus descargas. Lo que se limpie se vuelve a crear cuando haga falta.'**
  String get limpiarEstoNota;

  /// Almacenamiento: aviso tras limpiar
  ///
  /// In es, this message translates to:
  /// **'Se liberó {p0}.'**
  String seLibero(Object? p0);

  /// Configuración: entrada de Almacenamiento
  ///
  /// In es, this message translates to:
  /// **'Cuánto ocupa Kiji y qué se puede limpiar.'**
  String get almacenamientoNota;

  /// PC: tarjeta y pestaña de lo que suena
  ///
  /// In es, this message translates to:
  /// **'Sonando'**
  String get sonando;

  /// Ajuste de densidad de la interfaz
  ///
  /// In es, this message translates to:
  /// **'Densidad'**
  String get densidad;

  /// Densidad cómoda
  ///
  /// In es, this message translates to:
  /// **'Cómoda'**
  String get densidadComoda;

  /// Densidad compacta
  ///
  /// In es, this message translates to:
  /// **'Compacta'**
  String get densidadCompacta;

  /// Nota del ajuste de densidad
  ///
  /// In es, this message translates to:
  /// **'Cuánto aire hay entre filas y botones.'**
  String get densidadNota;

  /// PC: panel derecho, pestaña Letra
  ///
  /// In es, this message translates to:
  /// **'Mostrar la letra aquí'**
  String get mostrarLaLetraAqui;

  /// PC: nota de la pestaña Letra
  ///
  /// In es, this message translates to:
  /// **'Kiji la busca solo cuando la pides.'**
  String get mostrarLaLetraAquiNota;

  /// PC: pestaña Letra sin letra
  ///
  /// In es, this message translates to:
  /// **'No hay letra sincronizada para esta canción.'**
  String get sinLetraParaEsta;

  /// Sound screen: switch that lowers louder songs
  ///
  /// In es, this message translates to:
  /// **'Volumen parejo'**
  String get volumenParejo;

  /// Sound screen: explanation of Even volume
  ///
  /// In es, this message translates to:
  /// **'Baja las canciones más fuertes para que todas suenen parecido, también las de YouTube (con el dato de volumen que ya manda YouTube).'**
  String get volumenParejoNota;

  /// Sound screen: gapless playback switch
  ///
  /// In es, this message translates to:
  /// **'Sin silencios entre canciones'**
  String get sinSilenciosEntreCanciones;

  /// Sound screen: gapless explanation
  ///
  /// In es, this message translates to:
  /// **'La siguiente entra sin corte, como en un disco en vivo. Solo con la mezcla entre canciones apagada.'**
  String get sinSilenciosEntreCancionesNota;

  /// Settings: which full-screen player to use
  ///
  /// In es, this message translates to:
  /// **'Tipo de reproductor'**
  String get tipoDeReproductor;

  /// Settings: player style explanation
  ///
  /// In es, this message translates to:
  /// **'Clásico, compacto o inmersivo. Puedes volver al clásico cuando quieras.'**
  String get tipoDeReproductorNota;

  /// Settings: classic player style
  ///
  /// In es, this message translates to:
  /// **'Clásico'**
  String get reproductorClasico;

  /// Settings: compact player style
  ///
  /// In es, this message translates to:
  /// **'Compacto'**
  String get reproductorCompacto;

  /// Settings: immersive player style
  ///
  /// In es, this message translates to:
  /// **'Inmersivo'**
  String get reproductorInmersivoCorto;

  /// Track info screen title
  ///
  /// In es, this message translates to:
  /// **'Ficha de la pista'**
  String get fichaDeLaPista;

  /// Track info: quality row
  ///
  /// In es, this message translates to:
  /// **'Calidad'**
  String get fichaCalidad;

  /// Track info: where the audio comes from
  ///
  /// In es, this message translates to:
  /// **'Fuente'**
  String get fichaFuente;

  /// Track info: local file source
  ///
  /// In es, this message translates to:
  /// **'Archivo del dispositivo'**
  String get fichaFuenteLocal;

  /// Track info: downloaded YouTube source
  ///
  /// In es, this message translates to:
  /// **'YouTube Music (descargada)'**
  String get fichaFuenteDescarga;

  /// Track info: streaming YouTube source
  ///
  /// In es, this message translates to:
  /// **'YouTube Music'**
  String get fichaFuenteYoutube;

  /// Track info: bitrate row
  ///
  /// In es, this message translates to:
  /// **'Bitrate'**
  String get fichaBitrate;

  /// Track info: sample rate row
  ///
  /// In es, this message translates to:
  /// **'Frecuencia de muestreo'**
  String get fichaFrecuencia;

  /// Track info: bit depth row
  ///
  /// In es, this message translates to:
  /// **'Profundidad'**
  String get fichaBits;

  /// Track info: channels row
  ///
  /// In es, this message translates to:
  /// **'Canales'**
  String get fichaCanales;

  /// Track info: file size row
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get fichaTamano;

  /// Track info: file path row
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get fichaUbicacion;

  /// Track info: quality unknown
  ///
  /// In es, this message translates to:
  /// **'Todavía no se sabe: suena una vez y aparece.'**
  String get fichaSinDatos;

  /// Track info: privacy note
  ///
  /// In es, this message translates to:
  /// **'Todo se calcula en este dispositivo.'**
  String get fichaCalculadoAqui;

  /// Spectrogram tool name
  ///
  /// In es, this message translates to:
  /// **'Rayos X'**
  String get rayosX;

  /// X-ray explanation
  ///
  /// In es, this message translates to:
  /// **'Muestra hasta dónde llegan los agudos. Un FLAC hecho desde un MP3 corta antes.'**
  String get rayosXNota;

  /// Button that computes the spectrogram
  ///
  /// In es, this message translates to:
  /// **'Ver Rayos X'**
  String get verRayosX;

  /// X-ray in progress
  ///
  /// In es, this message translates to:
  /// **'Analizando 30 segundos de la canción…'**
  String get rayosXAnalizando;

  /// X-ray unavailable for streaming
  ///
  /// In es, this message translates to:
  /// **'Rayos X necesita el archivo: descárgala o escúchala entera una vez.'**
  String get rayosXSinArchivo;

  /// X-ray failed
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el audio de este archivo.'**
  String get rayosXNoSePudo;

  /// X-ray: cutoff frequency
  ///
  /// In es, this message translates to:
  /// **'Llega hasta {p0}'**
  String rayosXLlegaHasta(Object? p0);

  /// X-ray verdict genuine
  ///
  /// In es, this message translates to:
  /// **'Probablemente sin pérdida de verdad: tiene agudos hasta arriba.'**
  String get rayosXGenuino;

  /// X-ray verdict fake lossless
  ///
  /// In es, this message translates to:
  /// **'Probablemente viene de un MP3 o AAC: corta los agudos en {p0}.'**
  String rayosXFalso(Object? p0);

  /// X-ray verdict lossy file
  ///
  /// In es, this message translates to:
  /// **'Archivo con pérdida: es normal que corte en {p0}.'**
  String rayosXConPerdida(Object? p0);

  /// X-ray verdict unsure
  ///
  /// In es, this message translates to:
  /// **'No se puede asegurar: corta en {p0}, puede ser la grabación.'**
  String rayosXDudoso(Object? p0);

  /// Track info: one channel
  ///
  /// In es, this message translates to:
  /// **'Mono'**
  String get canalMono;

  /// Track info: two channels
  ///
  /// In es, this message translates to:
  /// **'Estéreo'**
  String get canalEstereo;

  /// Track info: more than two channels
  ///
  /// In es, this message translates to:
  /// **'{p0} canales'**
  String nCanales(Object? p0);

  /// X-ray: one-line note that the verdict is only an estimate
  ///
  /// In es, this message translates to:
  /// **'Es una estimación: una grabación muy saturada o un máster con filtro puede engañarla.'**
  String get rayosXEstimacion;

  /// Account screen on Linux, instead of the sign-in button
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión todavía no está en la beta de Linux. La música, las letras y las descargas funcionan sin cuenta.'**
  String get iniciarSesionNoEnLinux;

  /// Lyrics translation on Linux
  ///
  /// In es, this message translates to:
  /// **'La traducción en el dispositivo todavía no está en la beta de Linux.'**
  String get traduccionNoEnLinux;

  /// Sound: title of the bit-perfect section
  ///
  /// In es, this message translates to:
  /// **'DAC USB (experimental)'**
  String get bitPerfectTitulo;

  /// Sound: switch for bit-perfect USB output
  ///
  /// In es, this message translates to:
  /// **'Salida bit-perfect'**
  String get bitPerfectInterruptor;

  /// Sound: explanation and warning of bit-perfect output
  ///
  /// In es, this message translates to:
  /// **'La música va al DAC sin que Android la mezcle ni la convierta. Mientras está activa no actúan el ecualizador, el 8D, Volumen parejo, la mezcla ni la velocidad. Atención: empieza con el volumen del DAC bajo; el del teléfono puede no tener efecto. Las canciones de 24 bits salen en 16.'**
  String get bitPerfectNota;

  /// Sound: bit-perfect on, no DAC
  ///
  /// In es, this message translates to:
  /// **'No hay un DAC USB compatible conectado.'**
  String get bitPerfectSinDac;

  /// Sound: bit-perfect active
  ///
  /// In es, this message translates to:
  /// **'Activa: {khz} en {dac}.'**
  String bitPerfectActiva(String khz, String dac);

  /// Sound: the DAC does not support the song's rate
  ///
  /// In es, this message translates to:
  /// **'El DAC no acepta {khz} sin cambios: esta canción suena como siempre.'**
  String bitPerfectNoAcepta(String khz);

  /// Sound: switch for the rotating 8D effect
  ///
  /// In es, this message translates to:
  /// **'Sonido 8D'**
  String get sonido8d;

  /// Sound: explanation of 8D sound
  ///
  /// In es, this message translates to:
  /// **'La música gira despacio alrededor de tu cabeza. Mejor con auriculares.'**
  String get sonido8dNota;

  /// Wrapped-style stats screen title
  ///
  /// In es, this message translates to:
  /// **'Tu resumen'**
  String get tuResumen;

  /// Wrapped: list of past months and years
  ///
  /// In es, this message translates to:
  /// **'Resúmenes anteriores'**
  String get resumenHistorial;

  /// Wrapped period chip
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get resumenSemana;

  /// Wrapped period chip
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get resumenMes;

  /// Wrapped period chip
  ///
  /// In es, this message translates to:
  /// **'Este año'**
  String get resumenAno;

  /// Minutes, short
  ///
  /// In es, this message translates to:
  /// **'{p0} min'**
  String minutosCorto(Object? p0);

  /// Button to share a poster image
  ///
  /// In es, this message translates to:
  /// **'Compartir póster'**
  String get compartirPoster;

  /// Text shared with the recap poster
  ///
  /// In es, this message translates to:
  /// **'Mi resumen en Kiji ({p0}): {p1, plural, =1{1 minuto} other{{p1} minutos}} de música'**
  String resumenTexto(Object? p0, int p1);

  /// Wrapped empty state
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay música en este periodo. Escucha algo y vuelve.'**
  String get resumenVacio;

  /// Wrapped: before the minutes number
  ///
  /// In es, this message translates to:
  /// **'Escuchaste'**
  String get resumenEscuchaste;

  /// Wrapped: after the minutes number
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{minuto} other{minutos}}'**
  String resumenMinutos(int count);

  /// Wrapped: active days and artist count
  ///
  /// In es, this message translates to:
  /// **'En {p0, plural, =1{1 día} other{{p0} días}} con música, con {p1, plural, =1{1 artista distinto} other{{p1} artistas distintos}}.'**
  String resumenDiasYArtistas(int p0, int p1);

  /// Wrapped: top artist kicker
  ///
  /// In es, this message translates to:
  /// **'Tu artista'**
  String get resumenTuArtista;

  /// Wrapped: top songs kicker
  ///
  /// In es, this message translates to:
  /// **'Tus canciones'**
  String get resumenTusCanciones;

  /// Queue origin when playing the top songs of a period
  ///
  /// In es, this message translates to:
  /// **'Tu top: {p0}'**
  String resumenTopDe(Object? p0);

  /// Wrapped: play top songs button
  ///
  /// In es, this message translates to:
  /// **'Escuchar tu top'**
  String get resumenEscucharTop;

  /// Wrapped: time of day kicker
  ///
  /// In es, this message translates to:
  /// **'Tu momento'**
  String get resumenTuMomento;

  /// Wrapped: most listening before 6 am
  ///
  /// In es, this message translates to:
  /// **'De madrugada'**
  String get resumenMadrugada;

  /// Wrapped: most listening 6-12
  ///
  /// In es, this message translates to:
  /// **'Por la mañana'**
  String get resumenManana;

  /// Wrapped: most listening 12-19
  ///
  /// In es, this message translates to:
  /// **'Por la tarde'**
  String get resumenTarde;

  /// Wrapped: most listening after 19
  ///
  /// In es, this message translates to:
  /// **'De noche'**
  String get resumenNoche;

  /// Wrapped: peak listening hour
  ///
  /// In es, this message translates to:
  /// **'Tu hora con más música: {p0}'**
  String resumenHoraPico(Object? p0);

  /// Wrapped: day with most listening
  ///
  /// In es, this message translates to:
  /// **'Tu mejor día: {p0}, {p1, plural, =1{1 minuto} other{{p1} minutos}}'**
  String resumenMejorDia(Object? p0, int p1);

  /// Wrapped poster header
  ///
  /// In es, this message translates to:
  /// **'Mi resumen · {p0}'**
  String resumenPosterTitulo(Object? p0);

  /// Mini mode: no track
  ///
  /// In es, this message translates to:
  /// **'Nada sonando'**
  String get nadaSonando;

  /// Mini mode: back to the full window
  ///
  /// In es, this message translates to:
  /// **'Ampliar'**
  String get ampliar;

  /// PC: small always-on-top window
  ///
  /// In es, this message translates to:
  /// **'Modo mini'**
  String get modoMini;

  /// Setting: pill at the top that shows the new song
  ///
  /// In es, this message translates to:
  /// **'Isla de música'**
  String get islaDeMusica;

  /// Setting: music island explanation
  ///
  /// In es, this message translates to:
  /// **'Al cambiar de canción, una cápsula arriba muestra cuál suena. Tócala para ver los controles.'**
  String get islaDeMusicaNota;

  /// Music island screen reader label
  ///
  /// In es, this message translates to:
  /// **'Sonando: {p0}, de {p1}'**
  String islaSonando(Object? p0, Object? p1);

  /// Car mode: leave
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get salir;

  /// Big-button screen for driving
  ///
  /// In es, this message translates to:
  /// **'Modo auto'**
  String get modoAuto;

  /// Car mode explanation
  ///
  /// In es, this message translates to:
  /// **'Botones gigantes y el título grande, para usar de un vistazo.'**
  String get modoAutoNota;

  /// Automatic local mix (brand-like name)
  ///
  /// In es, this message translates to:
  /// **'DJ Kiji'**
  String get djKiji;

  /// DJ segment announcement
  ///
  /// In es, this message translates to:
  /// **'tus favoritas de estos días'**
  String get djTusFavoritas;

  /// DJ segment announcement
  ///
  /// In es, this message translates to:
  /// **'algo para redescubrir'**
  String get djParaRedescubrir;

  /// DJ segment announcement with artist
  ///
  /// In es, this message translates to:
  /// **'más de {p0}'**
  String djMasDe(Object? p0);

  /// DJ segment announcement
  ///
  /// In es, this message translates to:
  /// **'algo distinto de tu biblioteca'**
  String get djAlgoDistinto;

  /// DJ Kiji: nothing to mix
  ///
  /// In es, this message translates to:
  /// **'DJ Kiji necesita algo de música: escucha unas canciones o agrega tu biblioteca.'**
  String get djSinMusica;

  /// Achievement: hours listened
  ///
  /// In es, this message translates to:
  /// **'{p0} h de música'**
  String logroHoras(Object? p0);

  /// Achievement: distinct artists
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 artista} other{{p0} artistas}}'**
  String logroArtistas(int p0);

  /// Achievement: active days
  ///
  /// In es, this message translates to:
  /// **'{p0, plural, =1{1 día} other{{p0} días}} con música'**
  String logroDias(int p0);

  /// Achievement earned
  ///
  /// In es, this message translates to:
  /// **'Ganado'**
  String get logroGanado;

  /// Achievement progress
  ///
  /// In es, this message translates to:
  /// **'{p0} de {p1}'**
  String logroAvance(Object? p0, Object? p1);

  /// Text shared with an achievement poster
  ///
  /// In es, this message translates to:
  /// **'Logro en Kiji: {p0}'**
  String logroCompartirTexto(Object? p0);

  /// Achievement poster kicker
  ///
  /// In es, this message translates to:
  /// **'Logro en Kiji'**
  String get logroNuevo;

  /// Achievement poster: under the number
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{hora de música} other{horas de música}}'**
  String logroHorasDeMusica(int count);

  /// Achievement poster: under the number
  ///
  /// In es, this message translates to:
  /// **'artistas distintos'**
  String get logroArtistasDistintos;

  /// Achievement poster: under the number
  ///
  /// In es, this message translates to:
  /// **'días con música'**
  String get logroDiasConMusica;

  /// Stats section title
  ///
  /// In es, this message translates to:
  /// **'Logros de escucha'**
  String get logrosDeEscucha;

  /// Subsonic browse: newest albums
  ///
  /// In es, this message translates to:
  /// **'Agregados hace poco'**
  String get agregadosHacePoco;

  /// Servers screen button
  ///
  /// In es, this message translates to:
  /// **'Agregar servidor'**
  String get agregarServidor;

  /// Free music search hint
  ///
  /// In es, this message translates to:
  /// **'Buscar discos libres'**
  String get buscarDiscosLibres;

  /// Subsonic search hint
  ///
  /// In es, this message translates to:
  /// **'Buscar en el servidor'**
  String get buscarEnElServidor;

  /// Server error
  ///
  /// In es, this message translates to:
  /// **'No se encontró esa carpeta en el servidor.'**
  String get carpetaNoEncontrada;

  /// Empty remote folder
  ///
  /// In es, this message translates to:
  /// **'No hay música aquí.'**
  String get carpetaSinMusica;

  /// Server kind
  ///
  /// In es, this message translates to:
  /// **'Carpeta compartida (SMB)'**
  String get carpetaSmb;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// Password helper
  ///
  /// In es, this message translates to:
  /// **'Se guarda cifrada, solo en este dispositivo.'**
  String get contrasenaCifradaNota;

  /// Snackbar
  ///
  /// In es, this message translates to:
  /// **'Servidor guardado. La contraseña no se pudo guardar cifrada: vale hasta cerrar Kiji.'**
  String get contrasenaSinCifrar;

  /// Password helper when editing
  ///
  /// In es, this message translates to:
  /// **'Déjala vacía para conservar la guardada.'**
  String get contrasenaVaciaSeConserva;

  /// Free album button
  ///
  /// In es, this message translates to:
  /// **'Descargar FLAC'**
  String get descargarFlac;

  /// Free album button
  ///
  /// In es, this message translates to:
  /// **'Descargar las que faltan'**
  String get descargarLasQueFaltan;

  /// Server URL field
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get direccion;

  /// Server error
  ///
  /// In es, this message translates to:
  /// **'Esa dirección no es válida.'**
  String get direccionNoValida;

  /// Free album empty
  ///
  /// In es, this message translates to:
  /// **'Este disco ya no tiene FLAC con una licencia libre.'**
  String get discoSinFlacLibre;

  /// License label
  ///
  /// In es, this message translates to:
  /// **'Dominio público'**
  String get dominioPublico;

  /// Dialog title
  ///
  /// In es, this message translates to:
  /// **'Editar servidor'**
  String get editarServidor;

  /// Snackbar
  ///
  /// In es, this message translates to:
  /// **'La descarga se cortó. Lo que ya bajó queda guardado.'**
  String get laDescargaSeCorto;

  /// Free music section label
  ///
  /// In es, this message translates to:
  /// **'LOS MÁS ESCUCHADOS'**
  String get losMasEscuchados;

  /// Library entry and screen title
  ///
  /// In es, this message translates to:
  /// **'Música libre en FLAC'**
  String get musicaLibreFlac;

  /// Free music intro
  ///
  /// In es, this message translates to:
  /// **'Discos del Internet Archive con licencia Creative Commons o de dominio público, en FLAC. Kiji solo consulta el Internet Archive cuando abres esta sección, sin cuenta ni datos tuyos. Cada disco muestra su licencia: respétala.'**
  String get musicaLibreNota;

  /// Library entry subtitle
  ///
  /// In es, this message translates to:
  /// **'Internet Archive · licencias libres'**
  String get musicaLibreSubtitulo;

  /// Server error
  ///
  /// In es, this message translates to:
  /// **'El servidor respondió, pero no como Subsonic o Navidrome.'**
  String get noEsUnServidorSubsonic;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Nombre (opcional)'**
  String get nombreOpcional;

  /// Server error
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con el servidor. Revisa la dirección y la red.'**
  String get noSePudoConectarAlServidor;

  /// Free music error
  ///
  /// In es, this message translates to:
  /// **'No se pudo consultar el Internet Archive. Revisa la conexión.'**
  String get noSePudoConsultarElArchivo;

  /// Dialog button
  ///
  /// In es, this message translates to:
  /// **'Probar y guardar'**
  String get probarYGuardar;

  /// Section label
  ///
  /// In es, this message translates to:
  /// **'RESULTADOS'**
  String get resultados;

  /// Servers intro
  ///
  /// In es, this message translates to:
  /// **'Tu propia música en tu servidor: Navidrome u otro compatible con Subsonic, una carpeta WebDAV (Nextcloud, un NAS) o una carpeta compartida SMB. Kiji solo se conecta con los que agregas aquí.'**
  String get servidoresNota;

  /// Library entry subtitle
  ///
  /// In es, this message translates to:
  /// **'Navidrome, Subsonic, WebDAV, SMB'**
  String get servidoresSubtitulo;

  /// Library entry and screen title
  ///
  /// In es, this message translates to:
  /// **'Servidores y carpetas en red'**
  String get servidoresYCarpetasEnRed;

  /// Snackbar
  ///
  /// In es, this message translates to:
  /// **'Servidor guardado.'**
  String get servidorGuardado;

  /// Server kind
  ///
  /// In es, this message translates to:
  /// **'Subsonic / Navidrome'**
  String get servidorSubsonic;

  /// Free music empty
  ///
  /// In es, this message translates to:
  /// **'No hay discos libres con esa búsqueda.'**
  String get sinDiscosLibres;

  /// Servers empty
  ///
  /// In es, this message translates to:
  /// **'Todavía no agregaste ninguno.'**
  String get sinServidores;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get tipo;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get usuario;

  /// Server error
  ///
  /// In es, this message translates to:
  /// **'Usuario o contraseña incorrectos.'**
  String get usuarioOContrasenaIncorrectos;

  /// Link button
  ///
  /// In es, this message translates to:
  /// **'Ver en el Internet Archive'**
  String get verEnInternetArchive;

  /// Link button
  ///
  /// In es, this message translates to:
  /// **'Ver licencia'**
  String get verLicencia;

  /// Snackbar
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 canción descargada} other{{count} canciones descargadas}}'**
  String discoDescargado(num count);

  /// Free album license row
  ///
  /// In es, this message translates to:
  /// **'Licencia: {license}'**
  String licenciaDelDisco(String license);

  /// Button: opens Last.fm auth page
  ///
  /// In es, this message translates to:
  /// **'Autorizar en Last.fm'**
  String get autorizarEnLastFm;

  /// Button
  ///
  /// In es, this message translates to:
  /// **'Cambiar mi clave de API'**
  String get cambiarMiClaveDeApi;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Clave de API (API key)'**
  String get claveDeApi;

  /// Link to Last.fm API account page
  ///
  /// In es, this message translates to:
  /// **'Crear una clave'**
  String get crearUnaClave;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Last.fm todavía no recibió tu autorización. Autoriza en la página y vuelve a tocar.'**
  String get lastFmAunSinAutorizar;

  /// Own API key note
  ///
  /// In es, this message translates to:
  /// **'Tu clave se guarda cifrada, solo en este dispositivo, y solo se usa para hablar con Last.fm.'**
  String get lastFmClavePropiaNota;

  /// Last.fm notice
  ///
  /// In es, this message translates to:
  /// **'Apagado de fábrica. Si lo conectas, cada canción que escuches hasta la mitad (o 4 minutos) se manda a tu cuenta de Last.fm: artista, título, álbum, duración y hora. Nada más. Va directo de tu dispositivo a Last.fm, un servicio externo con su propia política de privacidad; Kiji no guarda nada fuera de tu dispositivo. Puedes desconectarlo cuando quieras.'**
  String get lastFmExplicacion;

  /// Error
  ///
  /// In es, this message translates to:
  /// **'Last.fm no respondió. Revisa la conexión y prueba otra vez.'**
  String get lastFmNoRespondio;

  /// No built-in key
  ///
  /// In es, this message translates to:
  /// **'Last.fm se conecta con tu propia clave de API (Kiji no trae una). Es gratis: 1) toca «Crear una clave» e inicia sesión en Last.fm; 2) completa el formulario (nombre de la aplicación: Kiji; lo demás puede quedar vacío); 3) copia aquí la «API key» y el «Shared secret»; 4) toca «Autorizar en Last.fm».'**
  String get lastFmSinClave;

  /// Auth step 2
  ///
  /// In es, this message translates to:
  /// **'Se abrió Last.fm en el navegador. Autoriza a Kiji allí y después vuelve y toca el botón.'**
  String get lastFmVuelveCuandoAutorices;

  /// Settings tile title
  ///
  /// In es, this message translates to:
  /// **'Scrobbling a Last.fm'**
  String get scrobblingLastFm;

  /// Settings tile subtitle
  ///
  /// In es, this message translates to:
  /// **'Apagado. Opcional: lo que escuchas, en tu cuenta de Last.fm'**
  String get scrobblingLastFmNota;

  /// Field label
  ///
  /// In es, this message translates to:
  /// **'Secreto compartido (shared secret)'**
  String get secretoCompartido;

  /// Button
  ///
  /// In es, this message translates to:
  /// **'Clave de API'**
  String get usarMiPropiaClaveDeApi;

  /// Button
  ///
  /// In es, this message translates to:
  /// **'Ya autoricé a Kiji'**
  String get yaAutoriceEnLastFm;

  /// No description provided for @temaEnVivo.
  ///
  /// In es, this message translates to:
  /// **'Tema en vivo'**
  String get temaEnVivo;

  /// No description provided for @temaEnVivoNota.
  ///
  /// In es, this message translates to:
  /// **'El fondo late con la música que suena. Con canciones en el dispositivo sigue su volumen real; con las de internet, respira a un ritmo tranquilo. Gasta un poco más de batería.'**
  String get temaEnVivoNota;

  /// No description provided for @temaEnVivoSoloAurora.
  ///
  /// In es, this message translates to:
  /// **'Solo en los estilos con aurora: Nocturne, Marea y Tocadiscos.'**
  String get temaEnVivoSoloAurora;

  /// Botón: aplicar un tema.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get aplicar;

  /// Título de la tienda de temas de la comunidad (gratis).
  ///
  /// In es, this message translates to:
  /// **'Tienda de estilos'**
  String get tiendaDeEstilos;

  /// No description provided for @tiendaNota.
  ///
  /// In es, this message translates to:
  /// **'Temas de la comunidad, gratis. Solo traen colores, una de las fuentes incluidas y, si quieren, un fondo: nunca código. Kiji revisa cada uno (también que el texto se lea) antes de aplicarlo, y siempre puedes deshacerlo.'**
  String get tiendaNota;

  /// No description provided for @tiendaCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get tiendaCatalogo;

  /// No description provided for @tiendaDesdeArchivo.
  ///
  /// In es, this message translates to:
  /// **'Instalar desde un archivo (.kijitheme)'**
  String get tiendaDesdeArchivo;

  /// No description provided for @tiendaNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'El catálogo no está disponible ahora (sin conexión o todavía sin temas). Puedes instalar uno desde un archivo.'**
  String get tiendaNoDisponible;

  /// No description provided for @tiendaVacia.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay temas en el catálogo.'**
  String get tiendaVacia;

  /// No description provided for @tiendaNoSePudoInstalar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo instalar ese tema. Prueba más tarde.'**
  String get tiendaNoSePudoInstalar;

  /// No description provided for @tiendaConFondo.
  ///
  /// In es, this message translates to:
  /// **'Con imagen de fondo'**
  String get tiendaConFondo;

  /// No description provided for @tiendaEnUso.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get tiendaEnUso;

  /// No description provided for @tiendaCompartir.
  ///
  /// In es, this message translates to:
  /// **'¿Hiciste uno? Exporta tu estilo como .kijitheme y proponlo en la carpeta themes del repositorio de Kiji: se revisa antes de entrar al catálogo.'**
  String get tiendaCompartir;

  /// No description provided for @temaNoSeLee.
  ///
  /// In es, this message translates to:
  /// **'Ese tema no se aplicó: con sus colores el texto no se leería bien.'**
  String get temaNoSeLee;

  /// No description provided for @tiendaTemaActivo.
  ///
  /// In es, this message translates to:
  /// **'Tema de la comunidad: {name}'**
  String tiendaTemaActivo(String name);

  /// No description provided for @tiendaPor.
  ///
  /// In es, this message translates to:
  /// **'por {author}'**
  String tiendaPor(String author);

  /// No description provided for @iconoDeLaApp.
  ///
  /// In es, this message translates to:
  /// **'Ícono de la app'**
  String get iconoDeLaApp;

  /// No description provided for @iconoDeLaAppDescripcion.
  ///
  /// In es, this message translates to:
  /// **'El de siempre, a juego con el estilo o uno de los paquetes'**
  String get iconoDeLaAppDescripcion;

  /// No description provided for @iconoDeLaAppNota.
  ///
  /// In es, this message translates to:
  /// **'Cambia el ícono de la ventana y de la barra de tareas al momento.'**
  String get iconoDeLaAppNota;

  /// No description provided for @iconoDeLaAppNotaAndroid.
  ///
  /// In es, this message translates to:
  /// **'El ícono cambia cuando sales de Kiji y no suena música (en algunos teléfonos el lanzador tarda un poco).'**
  String get iconoDeLaAppNotaAndroid;

  /// No description provided for @iconoDeSiempre.
  ///
  /// In es, this message translates to:
  /// **'El de siempre'**
  String get iconoDeSiempre;

  /// No description provided for @paqueteIconosKiji.
  ///
  /// In es, this message translates to:
  /// **'Kiji'**
  String get paqueteIconosKiji;

  /// No description provided for @paqueteIconosEstilos.
  ///
  /// In es, this message translates to:
  /// **'Estilos'**
  String get paqueteIconosEstilos;

  /// No description provided for @paqueteIconosNeon.
  ///
  /// In es, this message translates to:
  /// **'Neón'**
  String get paqueteIconosNeon;

  /// No description provided for @paqueteIconosMinimal.
  ///
  /// In es, this message translates to:
  /// **'Minimal'**
  String get paqueteIconosMinimal;

  /// No description provided for @paqueteIconosPastel.
  ///
  /// In es, this message translates to:
  /// **'Pastel'**
  String get paqueteIconosPastel;

  /// No description provided for @telefonoSincronizado.
  ///
  /// In es, this message translates to:
  /// **'Teléfono sincronizado'**
  String get telefonoSincronizado;

  /// No description provided for @sincTituloPc.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar con el teléfono'**
  String get sincTituloPc;

  /// No description provided for @sincTituloTelefono.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar con la PC'**
  String get sincTituloTelefono;

  /// No description provided for @sincResumen.
  ///
  /// In es, this message translates to:
  /// **'Playlists, «Me gusta», rachas y estadísticas por tu Wi‑Fi, sin nube'**
  String get sincResumen;

  /// No description provided for @sincNota.
  ///
  /// In es, this message translates to:
  /// **'Kiji del teléfono y Kiji de la PC se hablan directo por la red de tu casa, con la conexión cifrada. Sin servidores ni cuentas: nada sale de tu red.'**
  String get sincNota;

  /// No description provided for @sincPrenderPc.
  ///
  /// In es, this message translates to:
  /// **'Permitir que el teléfono se conecte'**
  String get sincPrenderPc;

  /// No description provided for @sincPrenderPcNota.
  ///
  /// In es, this message translates to:
  /// **'Solo mientras Kiji está abierto. Si Windows pregunta, permite las redes privadas.'**
  String get sincPrenderPcNota;

  /// No description provided for @sincAutomatica.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar al abrir Kiji'**
  String get sincAutomatica;

  /// No description provided for @sincAutomaticaNota.
  ///
  /// In es, this message translates to:
  /// **'Si la PC está encendida y en la misma red.'**
  String get sincAutomaticaNota;

  /// No description provided for @sincEmparejar.
  ///
  /// In es, this message translates to:
  /// **'Emparejar'**
  String get sincEmparejar;

  /// No description provided for @sincEmparejarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Emparejar con esta PC?'**
  String get sincEmparejarTitulo;

  /// No description provided for @sincEmparejarCon.
  ///
  /// In es, this message translates to:
  /// **'Kiji va a sincronizar tus playlists, «Me gusta», rachas y estadísticas con «{name}». Acepta solo si acabas de leer el código en tu propia PC.'**
  String sincEmparejarCon(String name);

  /// No description provided for @sincEmparejado.
  ///
  /// In es, this message translates to:
  /// **'Listo: el teléfono y la PC están emparejados.'**
  String get sincEmparejado;

  /// No description provided for @sincNoSePudoEmparejar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con la PC. Revisa que los dos estén en la misma red y que Kiji esté abierto en la PC.'**
  String get sincNoSePudoEmparejar;

  /// No description provided for @sincCodeInvalido.
  ///
  /// In es, this message translates to:
  /// **'Ese código no es de Kiji. Revísalo en la PC.'**
  String get sincCodeInvalido;

  /// No description provided for @sincNoSePudo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar. Revisa que la PC esté encendida, con Kiji abierto y en la misma red.'**
  String get sincNoSePudo;

  /// No description provided for @sincListo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Todo estaba al día} =1{Sincronizado: 1 novedad} other{Sincronizado: {count} novedades}}'**
  String sincListo(int count);

  /// No description provided for @sincDesemparejar.
  ///
  /// In es, this message translates to:
  /// **'Desemparejar'**
  String get sincDesemparejar;

  /// No description provided for @sincDesemparejarNota.
  ///
  /// In es, this message translates to:
  /// **'Dejan de sincronizarse y se borra la clave. Lo que ya se sincronizó se queda en los dos. Para volver a emparejar hace falta un código nuevo.'**
  String get sincDesemparejarNota;

  /// No description provided for @sincEmparejadoCon.
  ///
  /// In es, this message translates to:
  /// **'Emparejado con {name}'**
  String sincEmparejadoCon(String name);

  /// No description provided for @sincTodaviaNo.
  ///
  /// In es, this message translates to:
  /// **'Todavía no se sincronizó'**
  String get sincTodaviaNo;

  /// No description provided for @sincUltima.
  ///
  /// In es, this message translates to:
  /// **'{ago} · {count, plural, =0{sin novedades} =1{1 novedad} other{{count} novedades}}'**
  String sincUltima(String ago, int count);

  /// No description provided for @sincAhora.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar ahora'**
  String get sincAhora;

  /// No description provided for @sincVerCodigo.
  ///
  /// In es, this message translates to:
  /// **'Ver el código'**
  String get sincVerCodigo;

  /// No description provided for @sincOcultarCodigo.
  ///
  /// In es, this message translates to:
  /// **'Ocultar el código'**
  String get sincOcultarCodigo;

  /// No description provided for @sincSinRed.
  ///
  /// In es, this message translates to:
  /// **'Esta PC no está conectada a una red. Conéctala al Wi‑Fi o por cable y vuelve a abrir esta pantalla.'**
  String get sincSinRed;

  /// No description provided for @sincComoEmparejarTelefono.
  ///
  /// In es, this message translates to:
  /// **'En la PC, abre Kiji → Configuración → Sincronizar con el teléfono. Lee el código QR con la cámara de tu teléfono, o escribe aquí el código que aparece debajo.'**
  String get sincComoEmparejarTelefono;

  /// No description provided for @sincCodigo.
  ///
  /// In es, this message translates to:
  /// **'Código de la PC'**
  String get sincCodigo;

  /// No description provided for @sincComoEmparejarPc.
  ///
  /// In es, this message translates to:
  /// **'Lee este código con la cámara del teléfono, conectado a la misma red. No lo compartas: con él, cualquiera en tu red podría emparejarse.'**
  String get sincComoEmparejarPc;

  /// No description provided for @sincOCodigo.
  ///
  /// In es, this message translates to:
  /// **'O escríbelo en Kiji del teléfono (Configuración → Sincronizar con la PC):'**
  String get sincOCodigo;

  /// No description provided for @sincQueSeSincroniza.
  ///
  /// In es, this message translates to:
  /// **'Qué se sincroniza'**
  String get sincQueSeSincroniza;

  /// No description provided for @sincSiempre.
  ///
  /// In es, this message translates to:
  /// **'Siempre: playlists, «Me gusta», rachas y estadísticas. Los ajustes, solo si los eliges; se activan en los dos equipos.'**
  String get sincSiempre;

  /// No description provided for @sincGrupoApariencia.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get sincGrupoApariencia;

  /// No description provided for @sincGrupoAparienciaNota.
  ///
  /// In es, this message translates to:
  /// **'Estilo, tema, colores y tipografía'**
  String get sincGrupoAparienciaNota;

  /// No description provided for @sincGrupoReproduccion.
  ///
  /// In es, this message translates to:
  /// **'Reproducción'**
  String get sincGrupoReproduccion;

  /// No description provided for @sincGrupoReproduccionNota.
  ///
  /// In es, this message translates to:
  /// **'Mezcla entre canciones, sin silencios y Volumen parejo'**
  String get sincGrupoReproduccionNota;

  /// No description provided for @sincNuncaBorra.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar suma, no borra. Si cambiaste la misma playlist en los dos equipos, queda la versión más reciente. Las canciones guardadas como archivo suenan si el otro equipo también las tiene.'**
  String get sincNuncaBorra;

  /// No description provided for @bienvenidaPrueba.
  ///
  /// In es, this message translates to:
  /// **'Para empezar'**
  String get bienvenidaPrueba;

  /// No description provided for @bienvenidaPruebaNota.
  ///
  /// In es, this message translates to:
  /// **'Tres cosas que vale la pena probar primero.'**
  String get bienvenidaPruebaNota;

  /// No description provided for @bienvenidaPrueba1Titulo.
  ///
  /// In es, this message translates to:
  /// **'Gira la ruleta'**
  String get bienvenidaPrueba1Titulo;

  /// No description provided for @bienvenidaPrueba1Texto.
  ///
  /// In es, this message translates to:
  /// **'¿No sabes qué poner? «Aleatorio», en Inicio, elige por ti. Y DJ Kiji arma una mezcla con lo que escuchas.'**
  String get bienvenidaPrueba1Texto;

  /// No description provided for @bienvenidaPrueba2Titulo.
  ///
  /// In es, this message translates to:
  /// **'Tu resumen, cuando quieras'**
  String get bienvenidaPrueba2Titulo;

  /// No description provided for @bienvenidaPrueba2Texto.
  ///
  /// In es, this message translates to:
  /// **'Tus artistas, tus canciones y tus horas de la semana, el mes o el año. Se calcula aquí y no sale de tu dispositivo.'**
  String get bienvenidaPrueba2Texto;

  /// No description provided for @bienvenidaPrueba3Titulo.
  ///
  /// In es, this message translates to:
  /// **'Hazlo tuyo'**
  String get bienvenidaPrueba3Titulo;

  /// No description provided for @bienvenidaPrueba3Texto.
  ///
  /// In es, this message translates to:
  /// **'Siete estilos y temas de la comunidad. En el siguiente paso eliges el tuyo.'**
  String get bienvenidaPrueba3Texto;

  /// No description provided for @novedades10Subtitulo.
  ///
  /// In es, this message translates to:
  /// **'Kiji 1.0 ya está aquí. Esto es lo mejor:'**
  String get novedades10Subtitulo;

  /// No description provided for @novedades10RuletaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Gira la ruleta'**
  String get novedades10RuletaTitulo;

  /// No description provided for @novedades10RuletaTexto.
  ///
  /// In es, this message translates to:
  /// **'El Inicio nuevo empieza con «Aleatorio»: gíralo y Kiji elige por ti. Debajo, tus artistas y tu semana.'**
  String get novedades10RuletaTexto;

  /// No description provided for @novedades10InmersivoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Reproductor inmersivo'**
  String get novedades10InmersivoTitulo;

  /// No description provided for @novedades10InmersivoTexto.
  ///
  /// In es, this message translates to:
  /// **'La pantalla toma los colores de la portada. Actívalo en Configuración → Reproductor; mientras tanto, sigue el tuyo.'**
  String get novedades10InmersivoTexto;

  /// No description provided for @novedades10ResumenTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tu resumen y DJ Kiji'**
  String get novedades10ResumenTitulo;

  /// No description provided for @novedades10ResumenTexto.
  ///
  /// In es, this message translates to:
  /// **'Tus artistas, canciones y horas por semana, mes o año, y una mezcla hecha con lo que escuchas. Todo se calcula aquí.'**
  String get novedades10ResumenTexto;

  /// No description provided for @novedades10SincTitulo.
  ///
  /// In es, this message translates to:
  /// **'Teléfono y PC, en sincronía'**
  String get novedades10SincTitulo;

  /// No description provided for @novedades10SincTexto.
  ///
  /// In es, this message translates to:
  /// **'Playlists, «Me gusta» y rachas por tu Wi‑Fi, cifradas y sin nube. Se empareja con un código, en Configuración.'**
  String get novedades10SincTexto;

  /// No description provided for @novedades10EstilosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Siete estilos'**
  String get novedades10EstilosTitulo;

  /// No description provided for @novedades10EstilosTexto.
  ///
  /// In es, this message translates to:
  /// **'Llegan Marea, Recorte, Consola y Tocadiscos, y temas de la comunidad para instalar.'**
  String get novedades10EstilosTexto;

  /// No description provided for @novedades10SonidoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Mejor sonido'**
  String get novedades10SonidoTitulo;

  /// No description provided for @novedades10SonidoTexto.
  ///
  /// In es, this message translates to:
  /// **'Sin silencios entre canciones, Volumen parejo, y Rayos X para ver la calidad real de un archivo.'**
  String get novedades10SonidoTexto;

  /// No description provided for @novedades10FuentesTitulo.
  ///
  /// In es, this message translates to:
  /// **'Más de dónde escuchar'**
  String get novedades10FuentesTitulo;

  /// No description provided for @novedades10FuentesTexto.
  ///
  /// In es, this message translates to:
  /// **'Música libre en FLAC del Internet Archive, y tu propio servidor Navidrome o WebDAV. En Biblioteca → Más.'**
  String get novedades10FuentesTexto;

  /// No description provided for @novedades10AndroidTitulo.
  ///
  /// In es, this message translates to:
  /// **'Isla, modo auto y widgets'**
  String get novedades10AndroidTitulo;

  /// No description provided for @novedades10AndroidTexto.
  ///
  /// In es, this message translates to:
  /// **'Un aviso con controles al cambiar de canción, botones gigantes para el auto, y widgets e íconos nuevos.'**
  String get novedades10AndroidTexto;

  /// No description provided for @novedades10PcTitulo.
  ///
  /// In es, this message translates to:
  /// **'En la PC'**
  String get novedades10PcTitulo;

  /// No description provided for @novedades10PcTexto.
  ///
  /// In es, this message translates to:
  /// **'Modo mini siempre encima, isla de música, panel con la letra y la cola, y listas en columnas.'**
  String get novedades10PcTexto;

  /// Tarjeta para compartir: formato vertical 9:16, para historias.
  ///
  /// In es, this message translates to:
  /// **'Historia'**
  String get formatoHistoria;

  /// No description provided for @formatoPublicacion.
  ///
  /// In es, this message translates to:
  /// **'Publicación'**
  String get formatoPublicacion;

  /// No description provided for @formatoCuadrado.
  ///
  /// In es, this message translates to:
  /// **'Cuadrado'**
  String get formatoCuadrado;

  /// Buscar: título de la tarjeta de búsquedas recientes
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get recientesTitulo;

  /// No description provided for @nBusquedas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin búsquedas} =1{1 búsqueda} other{{count} búsquedas}}'**
  String nBusquedas(int count);

  /// Botón que pliega la tarjeta Recientes
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get ocultar;

  /// Botón que despliega la tarjeta Recientes
  ///
  /// In es, this message translates to:
  /// **'Mostrar'**
  String get mostrar;

  /// Tarjeta Recientes con el historial apagado en Privacidad
  ///
  /// In es, this message translates to:
  /// **'Kiji no guarda tus búsquedas.'**
  String get busquedasSinGuardar;

  /// Botón de la tarjeta Recientes con el historial apagado
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get volverAGuardarlas;

  /// No description provided for @quitarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Quitar «{query}»'**
  String quitarBusqueda(String query);

  /// Etiqueta chica de la cabecera de una playlist
  ///
  /// In es, this message translates to:
  /// **'PLAYLIST'**
  String get etiquetaPlaylist;

  /// No description provided for @etiquetaListaInteligente.
  ///
  /// In es, this message translates to:
  /// **'LISTA INTELIGENTE'**
  String get etiquetaListaInteligente;

  /// No description provided for @minutosEnTotal.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String minutosEnTotal(int minutes);

  /// No description provided for @horasYMinutosEnTotal.
  ///
  /// In es, this message translates to:
  /// **'{hours} h {minutes} min'**
  String horasYMinutosEnTotal(int hours, int minutes);

  /// Chip de una playlist: lo que se escuchó hace poco
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get filtroRecientes;

  /// No description provided for @filtrarCanciones.
  ///
  /// In es, this message translates to:
  /// **'Filtrar'**
  String get filtrarCanciones;

  /// No description provided for @ordenDeLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Orden de la playlist'**
  String get ordenDeLaPlaylist;

  /// Orden de una playlist: lo último que se agregó, primero
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get ordenMasRecientes;

  /// No description provided for @nadaRecienteEnLaPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has escuchado nada de esta lista.'**
  String get nadaRecienteEnLaPlaylist;

  /// No description provided for @personalizarCabecera.
  ///
  /// In es, this message translates to:
  /// **'Personalizar cabecera'**
  String get personalizarCabecera;

  /// No description provided for @personalizarCabeceraNota.
  ///
  /// In es, this message translates to:
  /// **'Imagen, tamaño y difuminado. Solo en este dispositivo.'**
  String get personalizarCabeceraNota;

  /// No description provided for @cabeceraImagen.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get cabeceraImagen;

  /// No description provided for @cabeceraPortada.
  ///
  /// In es, this message translates to:
  /// **'Portada'**
  String get cabeceraPortada;

  /// No description provided for @cabeceraFoto.
  ///
  /// In es, this message translates to:
  /// **'Una foto'**
  String get cabeceraFoto;

  /// No description provided for @cabeceraNinguna.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get cabeceraNinguna;

  /// No description provided for @elegirOtraFoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir otra foto'**
  String get elegirOtraFoto;

  /// No description provided for @cabeceraTamano.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get cabeceraTamano;

  /// No description provided for @cabeceraGrande.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get cabeceraGrande;

  /// No description provided for @cabeceraCompacta.
  ///
  /// In es, this message translates to:
  /// **'Compacta'**
  String get cabeceraCompacta;

  /// No description provided for @cabeceraDifuminar.
  ///
  /// In es, this message translates to:
  /// **'Difuminar la imagen'**
  String get cabeceraDifuminar;

  /// No description provided for @cabeceraIntensidad.
  ///
  /// In es, this message translates to:
  /// **'Intensidad'**
  String get cabeceraIntensidad;

  /// No description provided for @reordenarCanciones.
  ///
  /// In es, this message translates to:
  /// **'Reordenar canciones'**
  String get reordenarCanciones;

  /// No description provided for @reordenarNota.
  ///
  /// In es, this message translates to:
  /// **'Arrastra cada canción a su lugar.'**
  String get reordenarNota;

  /// No description provided for @descargadasDeTotal.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} descargadas'**
  String descargadasDeTotal(int done, int total);

  /// No description provided for @agregarAMeGusta.
  ///
  /// In es, this message translates to:
  /// **'Agregar a me gusta'**
  String get agregarAMeGusta;

  /// No description provided for @opcionesDe.
  ///
  /// In es, this message translates to:
  /// **'Opciones de «{title}»'**
  String opcionesDe(String title);

  /// Lectores de pantalla: la fila de la canción que suena
  ///
  /// In es, this message translates to:
  /// **'Sonando ahora'**
  String get sonandoAhora2;

  /// No description provided for @quitarFiltro.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro'**
  String get quitarFiltro;

  /// No description provided for @playlistVacia.
  ///
  /// In es, this message translates to:
  /// **'Esta playlist está vacía. Agrega canciones desde el menú «…» de cualquier canción.'**
  String get playlistVacia;

  /// No description provided for @sorprendemePregunta.
  ///
  /// In es, this message translates to:
  /// **'¿No sabes qué escuchar?'**
  String get sorprendemePregunta;

  /// No description provided for @sorprendeme.
  ///
  /// In es, this message translates to:
  /// **'Sorpréndeme'**
  String get sorprendeme;

  /// No description provided for @sorprendemeDetalle.
  ///
  /// In es, this message translates to:
  /// **'Descubre algo nuevo según tu momento'**
  String get sorprendemeDetalle;

  /// No description provided for @sorprendemeBoton.
  ///
  /// In es, this message translates to:
  /// **'¡Ponle play!'**
  String get sorprendemeBoton;

  /// No description provided for @sorprendemeGenero.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get sorprendemeGenero;

  /// No description provided for @sorprendemeDecada.
  ///
  /// In es, this message translates to:
  /// **'Década'**
  String get sorprendemeDecada;

  /// No description provided for @sorprendemeAnimo.
  ///
  /// In es, this message translates to:
  /// **'Ánimo'**
  String get sorprendemeAnimo;

  /// No description provided for @sorprendemePais.
  ///
  /// In es, this message translates to:
  /// **'País o idioma'**
  String get sorprendemePais;

  /// No description provided for @sorprendemeNunca.
  ///
  /// In es, this message translates to:
  /// **'Nunca escuché'**
  String get sorprendemeNunca;

  /// No description provided for @alAzar.
  ///
  /// In es, this message translates to:
  /// **'Al azar'**
  String get alAzar;

  /// No description provided for @sorprendemeSinRed.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: te sorprendo con tu música'**
  String get sorprendemeSinRed;

  /// No description provided for @sorprendemeSinMusica.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay música para sorprenderte. Conéctate o agrega canciones.'**
  String get sorprendemeSinMusica;

  /// No description provided for @sorprendemeTodoEscuchado.
  ///
  /// In es, this message translates to:
  /// **'Ya escuchaste toda tu música: va algo nuevo'**
  String get sorprendemeTodoEscuchado;

  /// No description provided for @sorprendemeDesde.
  ///
  /// In es, this message translates to:
  /// **'Sorpréndeme · {p0}'**
  String sorprendemeDesde(String p0);

  /// No description provided for @anosDecada.
  ///
  /// In es, this message translates to:
  /// **'Años {p0}'**
  String anosDecada(String p0);

  /// No description provided for @buscaExitosDecada.
  ///
  /// In es, this message translates to:
  /// **'éxitos de los años {p0}'**
  String buscaExitosDecada(String p0);

  /// No description provided for @buscaMusicaDe.
  ///
  /// In es, this message translates to:
  /// **'lo mejor de la música {p0}'**
  String buscaMusicaDe(String p0);

  /// No description provided for @accesosPorAnimo.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos por ánimo'**
  String get accesosPorAnimo;

  /// No description provided for @animoFeliz.
  ///
  /// In es, this message translates to:
  /// **'Feliz'**
  String get animoFeliz;

  /// No description provided for @animoTranquilo.
  ///
  /// In es, this message translates to:
  /// **'Tranquilo'**
  String get animoTranquilo;

  /// No description provided for @animoConEnergia.
  ///
  /// In es, this message translates to:
  /// **'Con energía'**
  String get animoConEnergia;

  /// No description provided for @animoMelancolico.
  ///
  /// In es, this message translates to:
  /// **'Melancólico'**
  String get animoMelancolico;

  /// No description provided for @animoConcentrado.
  ///
  /// In es, this message translates to:
  /// **'Concentrado'**
  String get animoConcentrado;

  /// No description provided for @animoRomantico.
  ///
  /// In es, this message translates to:
  /// **'Romántico'**
  String get animoRomantico;

  /// No description provided for @exploraPorGenero.
  ///
  /// In es, this message translates to:
  /// **'Explora por género'**
  String get exploraPorGenero;

  /// No description provided for @animosYGeneros.
  ///
  /// In es, this message translates to:
  /// **'Ánimos y géneros'**
  String get animosYGeneros;

  /// No description provided for @sugerenciasMientrasEscribes.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias mientras escribes'**
  String get sugerenciasMientrasEscribes;

  /// No description provided for @tendencia.
  ///
  /// In es, this message translates to:
  /// **'Tendencia'**
  String get tendencia;

  /// No description provided for @completarCon.
  ///
  /// In es, this message translates to:
  /// **'Completar con «{p0}»'**
  String completarCon(String p0);

  /// No description provided for @busqueda.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda'**
  String get busqueda;

  /// No description provided for @cancion1.
  ///
  /// In es, this message translates to:
  /// **'Canción'**
  String get cancion1;

  /// No description provided for @tipoConDetalle.
  ///
  /// In es, this message translates to:
  /// **'{p0} · {p1}'**
  String tipoConDetalle(String p0, String p1);

  /// No description provided for @enTuPc.
  ///
  /// In es, this message translates to:
  /// **'En tu computadora'**
  String get enTuPc;

  /// No description provided for @enMiTelefono.
  ///
  /// In es, this message translates to:
  /// **'En mi teléfono'**
  String get enMiTelefono;

  /// No description provided for @enMiPc.
  ///
  /// In es, this message translates to:
  /// **'En mi computadora'**
  String get enMiPc;

  /// No description provided for @queBuscar.
  ///
  /// In es, this message translates to:
  /// **'Qué buscar'**
  String get queBuscar;

  /// No description provided for @borrarTexto.
  ///
  /// In es, this message translates to:
  /// **'Borrar lo escrito'**
  String get borrarTexto;

  /// No description provided for @paisLatino.
  ///
  /// In es, this message translates to:
  /// **'Latina'**
  String get paisLatino;

  /// No description provided for @paisEspana.
  ///
  /// In es, this message translates to:
  /// **'Española'**
  String get paisEspana;

  /// No description provided for @paisMexico.
  ///
  /// In es, this message translates to:
  /// **'Mexicana'**
  String get paisMexico;

  /// No description provided for @paisColombia.
  ///
  /// In es, this message translates to:
  /// **'Colombiana'**
  String get paisColombia;

  /// No description provided for @paisArgentina.
  ///
  /// In es, this message translates to:
  /// **'Argentina'**
  String get paisArgentina;

  /// No description provided for @paisBrasil.
  ///
  /// In es, this message translates to:
  /// **'Brasileña'**
  String get paisBrasil;

  /// No description provided for @paisEstadosUnidos.
  ///
  /// In es, this message translates to:
  /// **'Estadounidense'**
  String get paisEstadosUnidos;

  /// No description provided for @paisReinoUnido.
  ///
  /// In es, this message translates to:
  /// **'Británica'**
  String get paisReinoUnido;

  /// No description provided for @paisFrancia.
  ///
  /// In es, this message translates to:
  /// **'Francesa'**
  String get paisFrancia;

  /// No description provided for @paisItalia.
  ///
  /// In es, this message translates to:
  /// **'Italiana'**
  String get paisItalia;

  /// No description provided for @paisAlemania.
  ///
  /// In es, this message translates to:
  /// **'Alemana'**
  String get paisAlemania;

  /// No description provided for @paisJapon.
  ///
  /// In es, this message translates to:
  /// **'Japonesa'**
  String get paisJapon;

  /// No description provided for @paisCorea.
  ///
  /// In es, this message translates to:
  /// **'Coreana'**
  String get paisCorea;

  /// No description provided for @paisIndia.
  ///
  /// In es, this message translates to:
  /// **'India'**
  String get paisIndia;

  /// No description provided for @paisArabe.
  ///
  /// In es, this message translates to:
  /// **'Árabe'**
  String get paisArabe;

  /// No description provided for @paisAfrica.
  ///
  /// In es, this message translates to:
  /// **'Africana'**
  String get paisAfrica;

  /// No description provided for @sugerenciaTelefono.
  ///
  /// In es, this message translates to:
  /// **'En tu teléfono'**
  String get sugerenciaTelefono;

  /// No description provided for @tusPlaylistsTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tus playlists'**
  String get tusPlaylistsTitulo;

  /// No description provided for @todasLasPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Todas las playlists'**
  String get todasLasPlaylists;

  /// No description provided for @playlistsRecientes.
  ///
  /// In es, this message translates to:
  /// **'Playlists recientes'**
  String get playlistsRecientes;

  /// No description provided for @playlistsDeYoutubeMusic.
  ///
  /// In es, this message translates to:
  /// **'Playlists de YouTube Music'**
  String get playlistsDeYoutubeMusic;

  /// No description provided for @filtroMias.
  ///
  /// In es, this message translates to:
  /// **'Mías'**
  String get filtroMias;

  /// No description provided for @filtroYt.
  ///
  /// In es, this message translates to:
  /// **'YT'**
  String get filtroYt;

  /// No description provided for @filtroFijadas.
  ///
  /// In es, this message translates to:
  /// **'Fijadas'**
  String get filtroFijadas;

  /// No description provided for @filtrarPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Filtrar playlists'**
  String get filtrarPlaylists;

  /// No description provided for @comoSeVeLaBiblioteca.
  ///
  /// In es, this message translates to:
  /// **'Cómo se ve la Biblioteca'**
  String get comoSeVeLaBiblioteca;

  /// No description provided for @vistaCarrusel.
  ///
  /// In es, this message translates to:
  /// **'Carrusel y lista'**
  String get vistaCarrusel;

  /// No description provided for @vistaEstanteria.
  ///
  /// In es, this message translates to:
  /// **'Estantería'**
  String get vistaEstanteria;

  /// No description provided for @probarEstanteria.
  ///
  /// In es, this message translates to:
  /// **'¿Probar la Estantería?'**
  String get probarEstanteria;

  /// No description provided for @probarEstanteriaNota.
  ///
  /// In es, this message translates to:
  /// **'Tienes {n} playlists. En la Estantería se ven en repisas: recientes, tuyas y de YouTube Music. Se cambia cuando quieras con el botón de vista.'**
  String probarEstanteriaNota(int n);

  /// No description provided for @ordenCantidadDeCanciones.
  ///
  /// In es, this message translates to:
  /// **'Cantidad de canciones'**
  String get ordenCantidadDeCanciones;

  /// No description provided for @ningunaPlaylistConEsteFiltro.
  ///
  /// In es, this message translates to:
  /// **'Ninguna playlist con este filtro.'**
  String get ningunaPlaylistConEsteFiltro;

  /// No description provided for @todaviaSinPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes playlists. Crea una con «Nueva» o mantén presionada una canción → «Agregar a playlist».'**
  String get todaviaSinPlaylists;

  /// No description provided for @moverALaIzquierda.
  ///
  /// In es, this message translates to:
  /// **'Ver las anteriores'**
  String get moverALaIzquierda;

  /// No description provided for @moverALaDerecha.
  ///
  /// In es, this message translates to:
  /// **'Ver las siguientes'**
  String get moverALaDerecha;

  /// No description provided for @novedades10BibliotecaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca, playlists y Buscar'**
  String get novedades10BibliotecaTitulo;

  /// No description provided for @novedades10BibliotecaTexto.
  ///
  /// In es, this message translates to:
  /// **'Elige entre carrusel y estantería, personaliza la cabecera de cada playlist y, en Buscar, toca el dado para que Kiji te sorprenda.'**
  String get novedades10BibliotecaTexto;

  /// No description provided for @aquiTusBusquedas.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán tus búsquedas.'**
  String get aquiTusBusquedas;

  /// No description provided for @dejarDeGuardarlas.
  ///
  /// In es, this message translates to:
  /// **'Desactivar'**
  String get dejarDeGuardarlas;

  /// No description provided for @canalDeActualizaciones.
  ///
  /// In es, this message translates to:
  /// **'Canal de actualizaciones'**
  String get canalDeActualizaciones;

  /// No description provided for @canalEstable.
  ///
  /// In es, this message translates to:
  /// **'Estable'**
  String get canalEstable;

  /// No description provided for @canalBeta.
  ///
  /// In es, this message translates to:
  /// **'Beta'**
  String get canalBeta;

  /// No description provided for @canalNota.
  ///
  /// In es, this message translates to:
  /// **'Estable: solo versiones finales. Beta: también las de prueba, que llegan antes y pueden fallar. Kiji solo lee la lista de versiones de GitHub; no envía ningún dato.'**
  String get canalNota;

  /// No description provided for @filtros.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtros;

  /// No description provided for @filtrosDeSorprendeme.
  ///
  /// In es, this message translates to:
  /// **'Filtros de Sorpréndeme'**
  String get filtrosDeSorprendeme;

  /// No description provided for @filtrosActivos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Filtros, 1 activo} other{Filtros, {n} activos}}'**
  String filtrosActivos(int n);

  /// No description provided for @filtrosNota.
  ///
  /// In es, this message translates to:
  /// **'Se guardan y valen cada vez que tocas Sorpréndeme.'**
  String get filtrosNota;

  /// No description provided for @filtroCualquiera.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera'**
  String get filtroCualquiera;

  /// No description provided for @filtroNunca.
  ///
  /// In es, this message translates to:
  /// **'Solo lo que nunca escuché'**
  String get filtroNunca;

  /// No description provided for @filtroDescargadas.
  ///
  /// In es, this message translates to:
  /// **'Solo descargadas'**
  String get filtroDescargadas;

  /// No description provided for @filtroDescargadasNota.
  ///
  /// In es, this message translates to:
  /// **'Tus descargas y la música del dispositivo. El género y la década se leen de cada archivo; el ánimo y el país no se pueden saber.'**
  String get filtroDescargadasNota;

  /// No description provided for @filtroSinGeneros.
  ///
  /// In es, this message translates to:
  /// **'Los géneros y ánimos aparecen cuando hay conexión.'**
  String get filtroSinGeneros;

  /// No description provided for @quitarFiltros.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get quitarFiltros;

  /// No description provided for @sorprendemeSinResultados.
  ///
  /// In es, this message translates to:
  /// **'Nada cumple con todos tus filtros. Quita alguno y prueba otra vez.'**
  String get sorprendemeSinResultados;

  /// No description provided for @sorprendemeSinRedFiltros.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: va tu música, sin el ánimo ni el país'**
  String get sorprendemeSinRedFiltros;

  /// No description provided for @islaDeMusicaNotaTelefono.
  ///
  /// In es, this message translates to:
  /// **'Una cápsula arriba, siempre a la vista mientras haya música. Tócala para ver los controles; toca fuera para cerrarla. Solo dentro de Kiji.'**
  String get islaDeMusicaNotaTelefono;

  /// No description provided for @islaEnPausa.
  ///
  /// In es, this message translates to:
  /// **'En pausa: {p0}, de {p1}'**
  String islaEnPausa(Object? p0, Object? p1);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
