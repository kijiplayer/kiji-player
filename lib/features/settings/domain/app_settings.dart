import 'dart:ui' show Color;

import '../../local_library/domain/local_exclusions.dart';
import '../../lyrics/domain/lyrics.dart';

/// Preferencias de Kiji. Se guardan solo en el teléfono.
///
/// Las de descargas ("solo con WiFi", límite de espacio) siguen en
/// `DownloadSettings`, para que haya una sola fuente de verdad; la pantalla
/// de Configuración las muestra igual.
class AppSettings {
  const AppSettings({
    this.rememberQueue = true,
    this.reduceMotion = false,
    this.streamCacheLimitBytes = defaultCacheLimit,
    this.hideShortAudios = false,
    this.musicFolderChoices = const {},
    this.searchHistoryOn = true,
    this.playlistsSort = 'recent',
    this.shelvesSuggested = false,
    this.libraryStyle = 'carousel',
    this.recentSearchesOpen = true,
    this.pauseOnMute = false,
    this.resumeOnBluetooth = true,
    this.batteryAsked = false,
    this.style = 'nocturne',
    this.styleChosen = false,
    this.personalized = false,
    this.playerMode = 'normal',
    this.playerButtonLabels = true,
    this.playerLyrics = false,
    this.normalizeVolume = false,
    this.gapless = true,
    this.bitPerfect = false,
    this.musicIsland = true,
    this.density = 'comfortable',
    this.librarySort = 'recent',
    this.libraryFilter = 'all',
    this.libraryView = 'list',
    this.libraryTab = 'playlists', // l10n-ignore
    this.phoneMusic = 'ask',
    this.libraryEntries = defaultLibraryEntries,
    this.sponsorBlock = false,
    this.solverUpdates = true,
    this.startWithWindows = false,
    this.startupResume = true,
    this.dailyQuotes = true,
    this.realGlass = true,
    this.liveTheme = false,
    this.streakCard = true,
    this.liquidGlassPro = false,
    this.sponsorBlockCategories = const ['music_offtopic', 'intro', 'outro'], // l10n-ignore
    this.ytSync = false,
    this.theaterReactions = true,
    this.theaterVibration = true,
    this.ytConnectCardHidden = false,
    this.ytSyncOffered = false,
    this.crossfadeSeconds = 0,
    this.dataSaver = false,
    this.downloadLyrics = true,
    this.matchIconToStyle = false,
    this.appIcon = '',
    this.autoBackup = true,
    this.backupFolder,
    this.excludedFolders,
    this.disabledLyricsSources = const {},
    this.translationTarget = 'es',
    this.useGemini = false,
    this.geminiEnabled = false,
    this.geminiModel,
    this.checkUpdates = true,
    this.updateChannel = 'stable',
    this.surpriseFilters = const {},
    this.autoExtractorTests = true,
    this.ytDlpAccepted = false,
    this.saveLogs = true,
    this.offerErrorReports = true,
    this.lyricsSourceOrder = LyricsSource.online,
    this.accountPromptsOff = false,
    this.language = 'system',
    this.timeFormat = 'system',
    this.downloadLiked = false,
    this.accent = 'nocturne',
    this.customAccent,
    this.backgroundFile,
    this.themeColors,
    this.backgroundKind = 'image',
    this.backgroundBlur = 12,
    this.backgroundOpacity = 0.6,
    this.theme = 'dark',
    this.font = 'kiji',
    this.lyricsSize = 'normal',
    this.lyricsAlign = 'start',
    this.lyricsLayout = 'auto',
    this.lyricsPanel = 'full',
    this.showcaseMark = false,
    this.lastSeenVersion,
    this.closeAction = 'ask',
    this.globalHotkeys = false,
    this.hotkeys = const {},
    this.highPerformance = false,
  });

  /// Opciones rápidas de la transición suave entre canciones (0 = apagada). En Sonido se elige
  /// cualquier valor entero de 0 a [maxCrossfadeSeconds].
  static const crossfadeOptions = [0, 3, 5, 8, 12];
  static const maxCrossfadeSeconds = 12;

  static const _mb = 1024 * 1024;
  static const defaultCacheLimit = 300 * _mb;

  /// Opciones del límite de la caché de lo escuchado.
  static const cacheLimitOptions = [100 * _mb, 300 * _mb, 1024 * _mb, 2048 * _mb];

  /// Idiomas de la app: 'system' sigue al del teléfono.
  static const languages = ['system', 'es', 'en'];

  /// Formato de hora: el del sistema, 12 h o 24 h.
  static const timeFormats = ['system', '12', '24'];

  /// Colores de acento (Configuración → Apariencia). El primero es el de siempre.
  static const accents = ['nocturne', 'aurora', 'ember', 'mint', 'ocean'];

  /// Acento propio (un color elegido por el usuario, en los tres estilos): va en [customAccent].
  static const customAccentName = 'custom';

  /// Temas: oscuro (el de siempre), más oscuro (negro puro, ahorra batería en OLED) y claro.
  static const themes = ['dark', 'darker', 'light'];

  /// Tipografía: la del estilo, una de las incluidas en la app (OFL, `assets/fonts`) o la del sistema.
  static const fonts = ['kiji', 'spacegrotesk', 'inter', 'newsreader', 'jetbrainsmono', 'system'];

  /// Estilos de Kiji (ver `KijiStyle`): Nocturne (de fábrica), Grafito y Papel; desde la 1.0,
  /// Marea, Recorte, Consola y Tocadiscos.
  static const styles = ['nocturne', 'graphite', 'paper', 'marea', 'recorte', 'consola', 'tocadiscos'];

  /// Tamaño de la letra de las canciones.
  static const lyricsSizes = ['small', 'normal', 'large'];

  /// Alineación de la letra: a la izquierda o centrada.
  static const lyricsAligns = ['start', 'center'];

  /// Diseño de la letra: automático (dos columnas en la PC y con el teléfono en horizontal), una
  /// columna o dos columnas.
  static const lyricsLayouts = ['auto', 'single', 'double'];

  /// Modo del panel de la letra: completo, simple o escaparate (para grabar y compartir).
  static const lyricsPanels = ['full', 'simple', 'showcase'];

  /// PC: qué hace la ✕ de la ventana. 'ask' pregunta la primera vez.
  static const closeActions = ['ask', 'tray', 'exit'];

  /// Duración mínima para no ser "audio corto" (sonidos de juegos, avisos).
  static const shortAudioMs = 30 * 1000;

  /// Reproductor: al reabrir, volver a la cola y al segundo donde quedó.
  /// Si se apaga, se borra la cola guardada.
  final bool rememberQueue;

  /// Apariencia: sin animaciones decorativas (además de lo del sistema).
  final bool reduceMotion;

  /// Almacenamiento: espacio máximo de la caché de lo escuchado.
  final int streamCacheLimitBytes;

  /// Contenido: ocultar de la Biblioteca los audios de menos de 30 s.
  final bool hideShortAudios;

  /// Guardar y mostrar las búsquedas recientes (apagado: no se guardan ni se muestran).
  final bool searchHistoryOn;

  /// Orden de las playlists en la Biblioteca.
  final String playlistsSort;
  static const playlistsSorts = ['recent', 'name', 'count']; // l10n-ignore

  /// Ya se sugirió la Estantería (una sola vez, con muchas playlists).
  final bool shelvesSuggested;

  /// Biblioteca: carrusel y lista (de fábrica) o estantería. Solo cambia cuando la persona lo elige.
  final String libraryStyle;
  static const libraryStyles = ['carousel', 'shelves']; // l10n-ignore

  /// Buscar: la tarjeta «Recientes» abierta (Ocultar y Mostrar solo la pliegan: no borran nada).
  final bool recentSearchesOpen;

  /// Reproductor: pausar si el volumen del teléfono llega a cero y
  /// seguir al subirlo (solo si fue esa la causa de la pausa).
  final bool pauseOnMute;

  /// Reproductor: si se cortó la música al desconectarse los
  /// auriculares Bluetooth, seguir al reconectarlos (dentro de 10 minutos).
  final bool resumeOnBluetooth;

  /// Android: ya se explicó y pidió una vez quitar la optimización de batería.
  final bool batteryAsked;

  /// Estilo de Kiji: 'nocturne', 'graphite' o 'paper'.
  final String style;

  /// Ya se mostró "¿Cómo quieres que se vea Kiji?" (al instalar o, una vez, al actualizar a la 0.7).
  final bool styleChosen;

  /// Ya se vio "Personaliza Kiji" (al instalar, o una vez al actualizar a la 0.8.0).
  final bool personalized;

  /// Modo del reproductor: 'normal' o 'compact' (todo en menos espacio, para una ventana chica).
  final String playerMode;
  static const playerModes = ['normal', 'compact', 'immersive'];

  /// La fila de abajo del reproductor muestra el nombre de cada botón (si no, solo los íconos).
  final bool playerButtonLabels;

  /// Reproductor inmersivo: la letra grande bajo la portada. Apagada hasta que la persona toca
  /// «Letra» (la letra nunca se busca sola).
  final bool playerLyrics;

  /// «Volumen parejo» (1.0): baja las canciones más fuertes para que todas suenen parecido. Solo baja,
  /// nunca sube (no satura). Apagado de fábrica.
  final bool normalizeVolume;

  /// Salida bit-perfect por un DAC USB (1.0, experimental, Android 14+; ver features/bit_perfect). Apagada de fábrica.
  final bool bitPerfect;

  /// «Sin silencios entre canciones» (1.0): la siguiente entra sin corte (sin mezcla entre canciones).
  final bool gapless;

  /// Isla de música (1.0): la cápsula de arriba que avisa la canción nueva.
  final bool musicIsland;

  /// Densidad de la interfaz: 'comfortable' (de fábrica) o 'compact' (filas y botones más juntos).
  final String density;
  static const densities = ['comfortable', 'compact'];

  /// Biblioteca → Canciones: el orden ('recent', 'title', 'artist', 'duration'), qué se muestra
  /// ('all', 'downloaded', 'local') y la vista de canciones y playlists ('list' o 'grid').
  final String librarySort;
  final String libraryFilter;
  final String libraryView;
  static const librarySorts = ['recent', 'title', 'artist', 'duration'];
  static const libraryFilters = ['all', 'downloaded', 'local'];
  static const libraryViews = ['list', 'grid'];

  /// La última pestaña de la Biblioteca (se abre ahí).
  final String libraryTab;

  /// Música del teléfono (o de la PC) en la Biblioteca: 'ask' (todavía no se preguntó), 'on' u
  /// 'off'. Con 'off' no se pide permiso ni se lee nada, y no aparecen Carpetas ni lo local.
  final String phoneMusic;
  static const phoneMusicValues = ['ask', 'on', 'off'];
  bool get showsPhoneMusic => phoneMusic == 'on';

  /// Qué entradas se ven en la Biblioteca (el usuario elige). Artistas y Álbumes, apagadas de
  /// fábrica; Carpetas, solo con la música del teléfono.
  final List<String> libraryEntries;
  static const libraryEntryNames = ['playlists', 'songs', 'downloads', 'artists', 'albums', 'folders']; // l10n-ignore
  static const defaultLibraryEntries = ['playlists', 'songs', 'downloads', 'folders']; // l10n-ignore

  /// Saltar las partes sin música con SponsorBlock (0.9). Apagado de fábrica: manda un prefijo
  /// del hash del ID del video a SponsorBlock.
  final bool sponsorBlock;

  /// Bajar del repo oficial un descifrador (solver) nuevo y firmado cuando YouTube cambia (0.9.1).
  /// Prendido de fábrica: es una descarga de GitHub sin datos del usuario.
  final bool solverUpdates;

  /// PC: iniciar Kiji al encender la PC (en la bandeja, sin sonar). Apagado de fábrica.
  final bool startWithWindows;

  /// Al iniciar con la PC, dejar lista la última canción (en pausa).
  final bool startupResume;

  /// La frase del día en Inicio (frases de dominio público, en el dispositivo).
  final bool dailyQuotes;

  /// Vidrio líquido real (0.9): refracción con la GPU donde el dispositivo la soporta (Android con
  /// Impeller y Flutter GPU). Apagado, o si el dispositivo no puede, queda el vidrio de siempre.
  final bool realGlass;

  /// Tema en vivo (1.0): el fondo (la aurora) late con la música que suena. Apagado de fábrica.
  final bool liveTheme;

  /// La tarjeta de racha arriba de Inicio (0.9); se puede ocultar.
  final bool streakCard;

  /// «Liquid Glass real» (0.9): barra, mini-reproductor y botones con liquid_glass_widgets.
  /// Apagado de fábrica: pensado para teléfonos de gama alta.
  final bool liquidGlassPro;

  /// Qué categorías de SponsorBlock saltar (nombres de su API).
  final List<String> sponsorBlockCategories;

  /// Sincronizar con YouTube (solo con sesión iniciada): leer "Me gusta" y las playlists de la
  /// cuenta. Apagado de fábrica; solo lectura.
  final bool ytSync;

  /// Reacciones de teatro en el reproductor (tomates y rosas). Encendido de fábrica.
  final bool theaterReactions;

  /// Vibrar con cada tomate y con la ovación (se puede apagar).
  final bool theaterVibration;

  /// La tarjeta "Conecta tu YouTube Music" de la Biblioteca se cerró (no vuelve a aparecer).
  final bool ytConnectCardHidden;

  /// Ya se preguntó una vez, al iniciar sesión, si activar la sincronización.
  final bool ytSyncOffered;
  static const libraryTabs = ['songs', 'artists', 'albums', 'downloads', 'playlists', 'folders']; // l10n-ignore

  /// Reproductor: segundos de la transición suave entre canciones.
  final int crossfadeSeconds;

  /// Almacenamiento: con datos móviles, YouTube a la calidad más
  /// baja. Con WiFi, siempre la mejor.
  final bool dataSaver;

  /// Al descargar una canción, bajar también su letra (con las fuentes que estén prendidas).
  final bool downloadLyrics;

  /// El ícono de la app con los colores del estilo (y del acento). Apagado de fábrica.
  final bool matchIconToStyle;

  /// Paquetes de íconos (1.0): el ícono elegido a mano (una variante o 'default'); vacío = ninguno
  /// elegido (manda "Ícono a juego con el estilo").
  final String appIcon;

  /// Copia de seguridad: una copia por día, automática.
  final bool autoBackup;

  /// Carpeta elegida para las copias; null = la de fábrica (Documentos/Kiji).
  final String? backupFolder;

  /// "Carpetas excluidas" de la música del dispositivo; null = las de fábrica
  /// ([LocalExclusions.defaultFolders]: WhatsApp, Telegram y grabadoras).
  final List<String>? excludedFolders;

  /// "Carpetas de música": cada carpeta mostrada u oculta en la Biblioteca (ocultar no borra nada).
  final Map<String, bool> musicFolderChoices;

  LocalExclusions get localExclusions =>
      LocalExclusions(excludedFolders ?? LocalExclusions.defaultFolders, choices: musicFolderChoices);

  /// Letras: fuentes por internet apagadas por el usuario.
  final Set<LyricsSource> disabledLyricsSources;

  /// Traducción de letras: idioma al que se traduce.
  final String translationTarget;

  /// Traducir con Gemini en vez de en el teléfono (solo si está activado).
  final bool useGemini;

  /// Apartado "Con IA (Gemini)": apagado de fábrica; se activa después de
  /// leer los avisos.
  final bool geminiEnabled;

  /// Modelo de Gemini elegido (por ejemplo, "models/gemini-2.5-flash-lite").
  final String? geminiModel;

  /// Buscar actualizaciones en GitHub una vez por día. Se puede apagar.
  final bool checkUpdates;

  /// Qué versiones se buscan (1.0): 'stable' (las finales) o 'beta' (también las pre-releases de GitHub).
  final String updateChannel;
  static const updateChannels = ['stable', 'beta']; // l10n-ignore

  /// Los filtros de «Sorpréndeme» (1.0), como los guarda `SurpriseFilters`.
  final Map<String, Object?> surpriseFilters;

  /// Pruebas automáticas del extractor con canciones de control. Se puede apagar.
  final bool autoExtractorTests;

  /// Motor C (solo PC): el usuario aceptó bajar y usar yt-dlp. Apagado de fábrica.
  final bool ytDlpAccepted;

  /// Guardar un registro en el dispositivo, sin datos personales.
  final bool saveLogs;

  /// Cuando algo falla, preguntar si se quiere mandar un informe.
  final bool offerErrorReports;

  /// En qué orden se buscan las letras en internet (Configuración → Letras → Fuentes).
  final List<LyricsSource> lyricsSourceOrder;

  /// "No volver a preguntar" si iniciar sesión (Configuración → Cuenta).
  final bool accountPromptsOff;

  /// Idioma de la app (Configuración → Idioma): 'system', 'es' o 'en'.
  final String language;

  /// Hora de 12 o 24 horas: 'system' (la del teléfono), '12' o '24'.
  final String timeFormat;

  /// Al marcar "me gusta" una canción de YouTube, bajarla (respeta "solo con WiFi"). Apagado de
  /// fábrica.
  final bool downloadLiked;

  /// Personalización: color de acento, tema, tipografía y tamaño de la letra de las canciones.
  final String accent;

  /// Con `accent == 'custom'`: el color elegido (ARGB). Kiji lo ajusta para que se lea.
  final int? customAccent;

  /// Fondo propio: el archivo copiado en `<datos de Kiji>/backgrounds/` (null = sin fondo propio).
  final String? backgroundFile;

  /// Tema de la comunidad aplicado (1.0, `.kijitheme`): sus colores mandan sobre los del estilo
  /// mientras el estilo sea el suyo. null = los colores de siempre.
  final ThemeColors? themeColors;

  /// 'image' (también GIF) o 'video'.
  final String backgroundKind;

  /// Desenfoque del fondo (0 a [maxBackgroundBlur]) y cuánto se ve (0,1 a 1).
  final double backgroundBlur;
  final double backgroundOpacity;

  /// La opacidad más baja del fondo propio: con menos, la foto desaparecía en el fondo del estilo
  /// (casi negro en Grafito y Nocturne) y no tenía sentido tenerla puesta.
  static const minBackgroundOpacity = 0.25;
  static const maxBackgroundBlur = 30.0;

  /// El color propio, si se eligió uno.
  Color? get customAccentColor => accent == customAccentName && customAccent != null ? Color(customAccent!) : null;
  final String theme;
  final String font;
  final String lyricsSize;

  /// Alineación de la letra (`lyricsAligns`).
  final String lyricsAlign;

  /// Diseño de la letra (`lyricsLayouts`) y modo del panel (`lyricsPanels`).
  final String lyricsLayout;
  final String lyricsPanel;

  /// Escaparate: un logo chico de Kiji en una esquina (apagado de fábrica).
  final bool showcaseMark;

  /// Última versión cuyas novedades se mostraron (para "Novedades de esta versión").
  final String? lastSeenVersion;

  /// PC: al cerrar la ventana, 'ask' (preguntar), 'tray' (seguir en la bandeja) o 'exit'.
  final String closeAction;

  /// PC: atajos de teclado que funcionan aunque Kiji no esté al frente. Apagados de fábrica.
  final bool globalHotkeys;

  /// PC: atajo de cada acción ('playPause', 'next', 'previous'), como lo guarda hotkey_manager.
  /// Las acciones que faltan usan el de fábrica.
  final Map<String, Map<String, dynamic>> hotkeys;

  /// Apariencia: "Modo alto rendimiento" (pantalla a su máxima frecuencia, más partículas,
  /// desenfoques reales, colores más intensos). Apagado de fábrica: gasta más batería.
  final bool highPerformance;

  AppSettings copyWith({
    bool? rememberQueue,
    bool? reduceMotion,
    int? streamCacheLimitBytes,
    bool? hideShortAudios,
    Map<String, bool>? musicFolderChoices,
    bool? searchHistoryOn,
    String? playlistsSort,
    bool? shelvesSuggested,
    String? libraryStyle,
    bool? recentSearchesOpen,
    bool? pauseOnMute,
    bool? resumeOnBluetooth,
    bool? batteryAsked,
    String? style,
    bool? styleChosen,
    bool? personalized,
    String? playerMode,
    bool? playerButtonLabels,
    bool? playerLyrics,
    bool? normalizeVolume,
    bool? gapless,
    bool? bitPerfect,
    bool? musicIsland,
    String? density,
    String? librarySort,
    String? libraryFilter,
    String? libraryView,
    String? libraryTab,
    String? phoneMusic,
    List<String>? libraryEntries,
    bool? sponsorBlock,
    bool? solverUpdates,
    bool? startWithWindows,
    bool? startupResume,
    bool? dailyQuotes,
    bool? realGlass,
    bool? liveTheme,
    bool? streakCard,
    bool? liquidGlassPro,
    List<String>? sponsorBlockCategories,
    bool? ytSync,
    bool? theaterReactions,
    bool? theaterVibration,
    bool? ytConnectCardHidden,
    bool? ytSyncOffered,
    int? crossfadeSeconds,
    bool? dataSaver,
    bool? downloadLyrics,
    bool? matchIconToStyle,
    String? appIcon,
    bool? autoBackup,
    String? backupFolder,
    bool defaultBackupFolder = false,
    List<String>? excludedFolders,
    bool defaultExcludedFolders = false,
    Set<LyricsSource>? disabledLyricsSources,
    String? translationTarget,
    bool? useGemini,
    bool? geminiEnabled,
    String? geminiModel,
    bool? checkUpdates,
    String? updateChannel,
    Map<String, Object?>? surpriseFilters,
    bool? autoExtractorTests,
    bool? ytDlpAccepted,
    bool? saveLogs,
    bool? offerErrorReports,
    List<LyricsSource>? lyricsSourceOrder,
    bool? accountPromptsOff,
    String? language,
    String? timeFormat,
    bool? downloadLiked,
    String? accent,
    int? customAccent,
    String? backgroundFile,
    bool clearBackground = false,
    ThemeColors? themeColors,
    bool clearThemeColors = false,
    String? backgroundKind,
    double? backgroundBlur,
    double? backgroundOpacity,
    String? theme,
    String? font,
    String? lyricsSize,
    String? lyricsAlign,
    String? lyricsLayout,
    String? lyricsPanel,
    bool? showcaseMark,
    String? lastSeenVersion,
    String? closeAction,
    bool? globalHotkeys,
    Map<String, Map<String, dynamic>>? hotkeys,
    bool? highPerformance,
  }) =>
      AppSettings(
        rememberQueue: rememberQueue ?? this.rememberQueue,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        streamCacheLimitBytes: streamCacheLimitBytes ?? this.streamCacheLimitBytes,
        hideShortAudios: hideShortAudios ?? this.hideShortAudios,
        musicFolderChoices: musicFolderChoices ?? this.musicFolderChoices,
        searchHistoryOn: searchHistoryOn ?? this.searchHistoryOn,
        playlistsSort: playlistsSort ?? this.playlistsSort,
        shelvesSuggested: shelvesSuggested ?? this.shelvesSuggested,
        libraryStyle: libraryStyle ?? this.libraryStyle,
        recentSearchesOpen: recentSearchesOpen ?? this.recentSearchesOpen,
        pauseOnMute: pauseOnMute ?? this.pauseOnMute,
        resumeOnBluetooth: resumeOnBluetooth ?? this.resumeOnBluetooth,
        batteryAsked: batteryAsked ?? this.batteryAsked,
        style: style ?? this.style,
        styleChosen: styleChosen ?? this.styleChosen,
        personalized: personalized ?? this.personalized,
        playerMode: playerMode ?? this.playerMode,
        playerButtonLabels: playerButtonLabels ?? this.playerButtonLabels,
        playerLyrics: playerLyrics ?? this.playerLyrics,
        normalizeVolume: normalizeVolume ?? this.normalizeVolume,
        gapless: gapless ?? this.gapless,
        bitPerfect: bitPerfect ?? this.bitPerfect,
        musicIsland: musicIsland ?? this.musicIsland,
        density: density ?? this.density,
        librarySort: librarySort ?? this.librarySort,
        libraryFilter: libraryFilter ?? this.libraryFilter,
        libraryView: libraryView ?? this.libraryView,
        libraryTab: libraryTab ?? this.libraryTab,
        phoneMusic: phoneMusic ?? this.phoneMusic,
        libraryEntries: libraryEntries ?? this.libraryEntries,
        sponsorBlock: sponsorBlock ?? this.sponsorBlock,
        solverUpdates: solverUpdates ?? this.solverUpdates,
        startWithWindows: startWithWindows ?? this.startWithWindows,
        startupResume: startupResume ?? this.startupResume,
        dailyQuotes: dailyQuotes ?? this.dailyQuotes,
        realGlass: realGlass ?? this.realGlass,
        liveTheme: liveTheme ?? this.liveTheme,
        streakCard: streakCard ?? this.streakCard,
        liquidGlassPro: liquidGlassPro ?? this.liquidGlassPro,
        sponsorBlockCategories: sponsorBlockCategories ?? this.sponsorBlockCategories,
        ytSync: ytSync ?? this.ytSync,
        theaterReactions: theaterReactions ?? this.theaterReactions,
        theaterVibration: theaterVibration ?? this.theaterVibration,
        ytConnectCardHidden: ytConnectCardHidden ?? this.ytConnectCardHidden,
        ytSyncOffered: ytSyncOffered ?? this.ytSyncOffered,
        crossfadeSeconds: crossfadeSeconds ?? this.crossfadeSeconds,
        dataSaver: dataSaver ?? this.dataSaver,
        downloadLyrics: downloadLyrics ?? this.downloadLyrics,
        matchIconToStyle: matchIconToStyle ?? this.matchIconToStyle,
        appIcon: appIcon ?? this.appIcon,
        autoBackup: autoBackup ?? this.autoBackup,
        backupFolder: defaultBackupFolder ? null : (backupFolder ?? this.backupFolder),
        excludedFolders: defaultExcludedFolders ? null : (excludedFolders ?? this.excludedFolders),
        disabledLyricsSources: disabledLyricsSources ?? this.disabledLyricsSources,
        translationTarget: translationTarget ?? this.translationTarget,
        useGemini: useGemini ?? this.useGemini,
        geminiEnabled: geminiEnabled ?? this.geminiEnabled,
        geminiModel: geminiModel ?? this.geminiModel,
        checkUpdates: checkUpdates ?? this.checkUpdates,
        updateChannel: updateChannel ?? this.updateChannel,
        surpriseFilters: surpriseFilters ?? this.surpriseFilters,
        autoExtractorTests: autoExtractorTests ?? this.autoExtractorTests,
        ytDlpAccepted: ytDlpAccepted ?? this.ytDlpAccepted,
        saveLogs: saveLogs ?? this.saveLogs,
        offerErrorReports: offerErrorReports ?? this.offerErrorReports,
        lyricsSourceOrder: lyricsSourceOrder ?? this.lyricsSourceOrder,
        accountPromptsOff: accountPromptsOff ?? this.accountPromptsOff,
        language: language ?? this.language,
        timeFormat: timeFormat ?? this.timeFormat,
        downloadLiked: downloadLiked ?? this.downloadLiked,
        accent: accent ?? this.accent,
        customAccent: customAccent ?? this.customAccent,
        backgroundFile: clearBackground ? null : backgroundFile ?? this.backgroundFile,
        themeColors: clearThemeColors ? null : themeColors ?? this.themeColors,
        backgroundKind: backgroundKind ?? this.backgroundKind,
        backgroundBlur: backgroundBlur ?? this.backgroundBlur,
        backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
        theme: theme ?? this.theme,
        font: font ?? this.font,
        lyricsSize: lyricsSize ?? this.lyricsSize,
        lyricsAlign: lyricsAlign ?? this.lyricsAlign,
        lyricsLayout: lyricsLayout ?? this.lyricsLayout,
        lyricsPanel: lyricsPanel ?? this.lyricsPanel,
        showcaseMark: showcaseMark ?? this.showcaseMark,
        lastSeenVersion: lastSeenVersion ?? this.lastSeenVersion,
        closeAction: closeAction ?? this.closeAction,
        globalHotkeys: globalHotkeys ?? this.globalHotkeys,
        hotkeys: hotkeys ?? this.hotkeys,
        highPerformance: highPerformance ?? this.highPerformance,
      );

  Map<String, dynamic> toJson() => {
        'version': 1,
        'rememberQueue': rememberQueue,
        'reduceMotion': reduceMotion,
        'streamCacheLimitBytes': streamCacheLimitBytes,
        'hideShortAudios': hideShortAudios,
        if (musicFolderChoices.isNotEmpty) 'musicFolderChoices': musicFolderChoices,
        'searchHistoryOn': searchHistoryOn,
        'playlistsSort': playlistsSort,
        'shelvesSuggested': shelvesSuggested,
        'libraryStyle': libraryStyle,
        'recentSearchesOpen': recentSearchesOpen,
        'pauseOnMute': pauseOnMute,
        'resumeOnBluetooth': resumeOnBluetooth,
        'batteryAsked': batteryAsked,
        'style': style,
        'styleChosen': styleChosen,
        'personalized': personalized,
        'playerMode': playerMode,
        'playerButtonLabels': playerButtonLabels,
        'playerLyrics': playerLyrics,
        'normalizeVolume': normalizeVolume,
        'gapless': gapless,
        'bitPerfect': bitPerfect,
        'musicIsland': musicIsland,
        'density': density,
        'librarySort': librarySort,
        'libraryFilter': libraryFilter,
        'libraryView': libraryView,
        'libraryTab': libraryTab,
        'phoneMusic': phoneMusic,
        'libraryEntries': libraryEntries,
        'sponsorBlock': sponsorBlock,
        'solverUpdates': solverUpdates,
        'startWithWindows': startWithWindows,
        'startupResume': startupResume,
        'dailyQuotes': dailyQuotes,
        'realGlass': realGlass,
        'liveTheme': liveTheme,
        'streakCard': streakCard,
        'liquidGlassPro': liquidGlassPro,
        'sponsorBlockCategories': sponsorBlockCategories,
        'ytSync': ytSync,
        'theaterReactions': theaterReactions,
        'theaterVibration': theaterVibration,
        'ytConnectCardHidden': ytConnectCardHidden,
        'ytSyncOffered': ytSyncOffered,
        'crossfadeSeconds': crossfadeSeconds,
        'dataSaver': dataSaver,
        'downloadLyrics': downloadLyrics,
        'matchIconToStyle': matchIconToStyle,
        'appIcon': appIcon,
        'autoBackup': autoBackup,
        if (backupFolder != null) 'backupFolder': backupFolder,
        'excludedFolders': ?excludedFolders,
        'disabledLyricsSources': [for (final s in disabledLyricsSources) s.name],
        'translationTarget': translationTarget,
        'useGemini': useGemini,
        'geminiEnabled': geminiEnabled,
        if (geminiModel != null) 'geminiModel': geminiModel,
        'checkUpdates': checkUpdates,
        'updateChannel': updateChannel,
        'surpriseFilters': surpriseFilters,
        'autoExtractorTests': autoExtractorTests,
        'ytDlpAccepted': ytDlpAccepted,
        'saveLogs': saveLogs,
        'offerErrorReports': offerErrorReports,
        'lyricsSourceOrder': [for (final s in lyricsSourceOrder) s.name],
        'accountPromptsOff': accountPromptsOff,
        'language': language,
        'timeFormat': timeFormat,
        'downloadLiked': downloadLiked,
        'accent': accent,
        'customAccent': ?customAccent,
        'backgroundFile': ?backgroundFile,
        'themeColors': ?themeColors?.toJson(),
        'backgroundKind': backgroundKind,
        'backgroundBlur': backgroundBlur,
        'backgroundOpacity': backgroundOpacity,
        'theme': theme,
        'font': font,
        'lyricsSize': lyricsSize,
        'lyricsAlign': lyricsAlign,
        'lyricsLayout': lyricsLayout,
        'lyricsPanel': lyricsPanel,
        'showcaseMark': showcaseMark,
        if (lastSeenVersion != null) 'lastSeenVersion': lastSeenVersion,
        'closeAction': closeAction,
        'globalHotkeys': globalHotkeys,
        'hotkeys': hotkeys,
        'highPerformance': highPerformance,
      };

  /// Valores que falten o tengan otro tipo vuelven al de fábrica (un archivo
  /// de una versión vieja o nueva no rompe nada).
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    const d = AppSettings();
    T read<T>(String key, T fallback) => json[key] is T ? json[key] as T : fallback;
    final limit = read<int>('streamCacheLimitBytes', d.streamCacheLimitBytes);
    final crossfade = read<int>('crossfadeSeconds', d.crossfadeSeconds);
    return AppSettings(
      rememberQueue: read('rememberQueue', d.rememberQueue),
      reduceMotion: read('reduceMotion', d.reduceMotion),
      streamCacheLimitBytes: cacheLimitOptions.contains(limit) ? limit : d.streamCacheLimitBytes,
      hideShortAudios: read('hideShortAudios', d.hideShortAudios),
      musicFolderChoices: {
        if (json['musicFolderChoices'] case final Map choices)
          for (final MapEntry(:key, :value) in choices.entries)
            if (key is String && value is bool) key: value,
      },
      searchHistoryOn: read('searchHistoryOn', d.searchHistoryOn),
      playlistsSort: playlistsSorts.contains(json['playlistsSort']) ? json['playlistsSort'] as String : d.playlistsSort,
      shelvesSuggested: read('shelvesSuggested', d.shelvesSuggested),
      libraryStyle: libraryStyles.contains(json['libraryStyle']) ? json['libraryStyle'] as String : d.libraryStyle,
      recentSearchesOpen: read('recentSearchesOpen', d.recentSearchesOpen),
      pauseOnMute: read('pauseOnMute', d.pauseOnMute),
      resumeOnBluetooth: read('resumeOnBluetooth', d.resumeOnBluetooth),
      batteryAsked: read('batteryAsked', d.batteryAsked),
      style: styles.contains(json['style']) ? json['style'] as String : d.style,
      styleChosen: read('styleChosen', d.styleChosen),
      personalized: read('personalized', d.personalized),
      playerMode: playerModes.contains(json['playerMode']) ? json['playerMode'] as String : d.playerMode,
      playerButtonLabels: read('playerButtonLabels', d.playerButtonLabels),
      playerLyrics: read('playerLyrics', d.playerLyrics),
      normalizeVolume: read('normalizeVolume', d.normalizeVolume),
      gapless: read('gapless', d.gapless),
      bitPerfect: read('bitPerfect', d.bitPerfect),
      musicIsland: read('musicIsland', d.musicIsland),
      density: densities.contains(json['density']) ? json['density'] as String : d.density,
      librarySort: librarySorts.contains(json['librarySort']) ? json['librarySort'] as String : d.librarySort,
      libraryFilter: libraryFilters.contains(json['libraryFilter']) ? json['libraryFilter'] as String : d.libraryFilter,
      libraryView: libraryViews.contains(json['libraryView']) ? json['libraryView'] as String : d.libraryView,
      libraryTab: libraryTabs.contains(json['libraryTab']) ? json['libraryTab'] as String : d.libraryTab,
      phoneMusic: phoneMusicValues.contains(json['phoneMusic']) ? json['phoneMusic'] as String : d.phoneMusic,
      libraryEntries: json['libraryEntries'] is List
          ? [
              for (final e in json['libraryEntries'] as List)
                if (e is String && libraryEntryNames.contains(e)) e,
            ]
          : d.libraryEntries,
      sponsorBlock: read('sponsorBlock', d.sponsorBlock),
      solverUpdates: read('solverUpdates', d.solverUpdates),
      startWithWindows: read('startWithWindows', d.startWithWindows),
      startupResume: read('startupResume', d.startupResume),
      dailyQuotes: read('dailyQuotes', d.dailyQuotes),
      realGlass: read('realGlass', d.realGlass),
      liveTheme: read('liveTheme', d.liveTheme),
      streakCard: read('streakCard', d.streakCard),
      liquidGlassPro: read('liquidGlassPro', d.liquidGlassPro),
      sponsorBlockCategories: json['sponsorBlockCategories'] is List
          ? [
              for (final e in json['sponsorBlockCategories'] as List)
                if (e is String) e,
            ]
          : d.sponsorBlockCategories,
      ytSync: read('ytSync', d.ytSync),
      theaterReactions: read('theaterReactions', d.theaterReactions),
      theaterVibration: read('theaterVibration', d.theaterVibration),
      ytConnectCardHidden: read('ytConnectCardHidden', d.ytConnectCardHidden),
      ytSyncOffered: read('ytSyncOffered', d.ytSyncOffered),
      crossfadeSeconds: crossfade >= 0 && crossfade <= maxCrossfadeSeconds ? crossfade : d.crossfadeSeconds,
      dataSaver: read('dataSaver', d.dataSaver),
      downloadLyrics: read('downloadLyrics', d.downloadLyrics),
      matchIconToStyle: read('matchIconToStyle', d.matchIconToStyle),
      appIcon: read<String>('appIcon', d.appIcon).replaceAll(RegExp(r'[^a-z_]'), ''),
      autoBackup: read('autoBackup', d.autoBackup),
      backupFolder: json['backupFolder'] is String && (json['backupFolder'] as String).isNotEmpty
          ? json['backupFolder'] as String
          : null,
      excludedFolders: json['excludedFolders'] is List
          ? [for (final f in json['excludedFolders'] as List) if (f is String && f.trim().isNotEmpty) f]
          : null,
      disabledLyricsSources: {
        if (json['disabledLyricsSources'] is List)
          for (final name in json['disabledLyricsSources'] as List) ?LyricsSource.values.asNameMap()['$name'],
      },
      translationTarget: read('translationTarget', d.translationTarget),
      useGemini: read('useGemini', d.useGemini),
      geminiEnabled: read('geminiEnabled', d.geminiEnabled),
      geminiModel: json['geminiModel'] is String ? json['geminiModel'] as String : null,
      checkUpdates: read('checkUpdates', d.checkUpdates),
      updateChannel: updateChannels.contains(json['updateChannel']) ? json['updateChannel'] as String : d.updateChannel,
      surpriseFilters: {
        if (json['surpriseFilters'] case final Map map)
          for (final MapEntry(:key, :value) in map.entries) '$key': value,
      },
      autoExtractorTests: read('autoExtractorTests', d.autoExtractorTests),
      ytDlpAccepted: read('ytDlpAccepted', d.ytDlpAccepted),
      saveLogs: read('saveLogs', d.saveLogs),
      offerErrorReports: read('offerErrorReports', d.offerErrorReports),
      lyricsSourceOrder: lyricsOrderFrom(json['lyricsSourceOrder']),
      accountPromptsOff: read('accountPromptsOff', d.accountPromptsOff),
      language: languages.contains(json['language']) ? json['language'] as String : d.language,
      timeFormat: timeFormats.contains(json['timeFormat']) ? json['timeFormat'] as String : d.timeFormat,
      downloadLiked: read('downloadLiked', d.downloadLiked),
      accent: accents.contains(json['accent']) || (json['accent'] == customAccentName && json['customAccent'] is int)
          ? json['accent'] as String
          : d.accent,
      customAccent: json['customAccent'] is int ? json['customAccent'] as int : null,
      // Solo un nombre de archivo (nunca una ruta: siempre dentro de la carpeta de Kiji).
      backgroundFile: json['backgroundFile'] is String && !(json['backgroundFile'] as String).contains(RegExp(r'[\\/]'))
          ? json['backgroundFile'] as String
          : null,
      themeColors: ThemeColors.fromJson(json['themeColors']),
      backgroundKind: json['backgroundKind'] == 'video' ? 'video' : 'image',
      backgroundBlur: (json['backgroundBlur'] as num?)?.toDouble().clamp(0, maxBackgroundBlur) ?? d.backgroundBlur,
      backgroundOpacity: (json['backgroundOpacity'] as num?)?.toDouble().clamp(minBackgroundOpacity, 1) ?? d.backgroundOpacity,
      theme: themes.contains(json['theme']) ? json['theme'] as String : d.theme,
      font: fonts.contains(json['font']) ? json['font'] as String : d.font,
      lyricsSize: lyricsSizes.contains(json['lyricsSize']) ? json['lyricsSize'] as String : d.lyricsSize,
      lyricsAlign: lyricsAligns.contains(json['lyricsAlign']) ? json['lyricsAlign'] as String : d.lyricsAlign,
      lyricsLayout: lyricsLayouts.contains(json['lyricsLayout']) ? json['lyricsLayout'] as String : d.lyricsLayout,
      lyricsPanel: lyricsPanels.contains(json['lyricsPanel']) ? json['lyricsPanel'] as String : d.lyricsPanel,
      showcaseMark: read('showcaseMark', d.showcaseMark),
      lastSeenVersion: json['lastSeenVersion'] is String ? json['lastSeenVersion'] as String : null,
      closeAction: closeActions.contains(json['closeAction']) ? json['closeAction'] as String : d.closeAction,
      globalHotkeys: read('globalHotkeys', d.globalHotkeys),
      hotkeys: {
        if (json['hotkeys'] is Map)
          for (final MapEntry(:key, :value) in (json['hotkeys'] as Map).entries)
            if (key is String && value is Map) key: Map<String, dynamic>.from(value),
      },
      highPerformance: read('highPerformance', d.highPerformance),
    );
  }

  /// true si [durationMs] es un audio corto que hay que ocultar.
  bool hides(int durationMs) =>
      hideShortAudios && durationMs > 0 && durationMs < shortAudioMs;
}

/// El orden guardado de las fuentes de letras: las conocidas en ese orden y, al final, las que
/// falten (fuentes nuevas de una versión más nueva de Kiji).
List<LyricsSource> lyricsOrderFrom(Object? json) {
  final names = LyricsSource.values.asNameMap();
  final order = <LyricsSource>[
    if (json is List)
      for (final name in json)
        if (names['$name'] case final source? when LyricsSource.online.contains(source)) source,
  ];
  return [...order.toSet(), for (final s in LyricsSource.online) if (!order.contains(s)) s];
}

/// ¿La hora se muestra en 24 horas? `timeFormat` es el ajuste ('system', '12' o '24');
/// con 'system' manda la preferencia del teléfono o de la PC ([system]).
bool use24HourClock(String timeFormat, {required bool system}) => switch (timeFormat) {
      '12' => false,
      '24' => true,
      _ => system,
    };

/// Cuánto se agranda la letra de las canciones según "Tamaño de las letras".
double lyricsScaleFor(String size) => switch (size) {
  'small' => 0.85,
  'large' => 1.2,
  _ => 1.0,
};

/// Los colores de un tema de la comunidad (`.kijitheme`), ya revisados: el [name] para mostrarlo,
/// el [style] al que pertenecen y cada color (`#RRGGBB` → ARGB opaco) por su nombre
/// ([keys]: fondo, superficie, texto, gris secundario, acento, segundo acento y "me gusta").
class ThemeColors {
  const ThemeColors({required this.name, required this.style, required this.colors});

  static const keys = ['background', 'surface', 'text', 'muted', 'accent', 'accent2', 'like'];
  static const required = ['background', 'text', 'muted', 'accent'];

  final String name;
  final String style;
  final Map<String, int> colors;

  Map<String, Object> toJson() => {'name': name, 'style': style, 'colors': colors};

  /// null si falta algo o tiene otro tipo (un archivo viejo o roto no rompe nada).
  static ThemeColors? fromJson(Object? json) {
    if (json is! Map || json['name'] is! String || !AppSettings.styles.contains(json['style'])) return null;
    final raw = json['colors'];
    if (raw is! Map) return null;
    final colors = <String, int>{
      for (final MapEntry(:key, :value) in raw.entries)
        if (keys.contains(key) && value is int) key as String: 0xFF000000 | value,
    };
    if (!required.every(colors.containsKey)) return null;
    return ThemeColors(name: json['name'] as String, style: json['style'] as String, colors: colors);
  }

  @override
  bool operator ==(Object other) =>
      other is ThemeColors &&
      other.name == name &&
      other.style == style &&
      other.colors.length == colors.length &&
      colors.entries.every((e) => other.colors[e.key] == e.value);

  @override
  int get hashCode => Object.hash(name, style, Object.hashAllUnordered(colors.entries.map((e) => Object.hash(e.key, e.value))));
}
