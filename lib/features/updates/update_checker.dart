import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../utils/json_file.dart';
import 'domain/update_assets.dart';
import '../settings/data/settings_store.dart';
import '../../store_flavor.dart';
import '../../version.dart';

import 'package:kiji_player/l10n/l10n.dart';

export '../../version.dart';

/// Repositorio oficial. Kiji solo baja versiones de aquí, y solo cuando la persona toca "Actualizar".
const kijiRepo = 'kijiplayer/kiji-player';
const kijiReleasesPage = 'https://github.com/$kijiRepo/releases';

/// Una versión publicada en GitHub.
@immutable
class Release {
  const Release({
    required this.version,
    required this.name,
    required this.notes,
    required this.url,
    this.assets = const [],
  });

  /// Sin la "v" del principio ("1.2.0").
  final String version;
  final String name;
  final String notes;

  /// Página oficial de esa versión (siempre dentro del repositorio de Kiji).
  final String url;

  /// Los archivos publicados (APK, instaladores y SHA256SUMS.txt).
  final List<ReleaseAsset> assets;

  /// [beta]: acepta también las pre-releases (canal Beta).
  static Release? fromJson(Object? json, {bool beta = false}) {
    if (json is! Map) return null;
    final tag = '${json['tag_name'] ?? ''}'.trim();
    if (tag.isEmpty || json['draft'] == true || (json['prerelease'] == true && !beta)) return null;
    final url = '${json['html_url'] ?? ''}';
    return Release(
      version: tag.replaceFirst(RegExp('^[vV]'), ''),
      name: '${json['name'] ?? tag}'.trim().isEmpty ? tag : '${json['name']}',
      notes: '${json['body'] ?? ''}'.trim(),
      // Solo páginas del repositorio oficial: otra dirección no se abre nunca.
      url: url.startsWith('https://github.com/$kijiRepo/') ? url : kijiReleasesPage,
      assets: [
        if (json['assets'] case final List list)
          for (final item in list) ?ReleaseAsset.fromJson(item),
      ],
    );
  }
}

/// La versión más nueva de una lista de GitHub (`/releases`), betas incluidas: GitHub la ordena por fecha y un arreglo
/// de la estable puede salir después de una beta más nueva.
Release? newestRelease(Object? json) {
  if (json is! List) return null;
  final releases = [for (final item in json) ?Release.fromJson(item, beta: true)];
  if (releases.isEmpty) return null;
  return releases.reduce((a, b) => compareVersions(b.version, a.version) > 0 ? b : a);
}

/// Compara versiones "1.2.10" > "1.2.9". Lo que no sea número cuenta como 0.
int compareVersions(String a, String b) {
  // "0.5.0-beta.2+7": núcleo 0.5.0, prelanzamiento beta.2 (el +7 no cuenta). Una versión sin
  // prelanzamiento es más nueva que cualquier beta del mismo núcleo.
  (List<int>, List<String>?) parse(String v) {
    final clean = v.trim().replaceFirst(RegExp(r'^v'), '').split('+').first;
    final dash = clean.indexOf('-');
    final core = dash < 0 ? clean : clean.substring(0, dash);
    final pre = dash < 0 ? null : clean.substring(dash + 1).split('.');
    return ([for (final x in core.split('.')) int.tryParse(x) ?? 0], pre);
  }

  final (ca, pa) = parse(a);
  final (cb, pb) = parse(b);
  for (var i = 0; i < ca.length || i < cb.length; i++) {
    final x = i < ca.length ? ca[i] : 0, y = i < cb.length ? cb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  if (pa == null || pb == null) return pa == pb ? 0 : (pa == null ? 1 : -1);
  for (var i = 0; i < pa.length || i < pb.length; i++) {
    if (i >= pa.length) return -1;
    if (i >= pb.length) return 1;
    final x = int.tryParse(pa[i]), y = int.tryParse(pb[i]);
    final c = x != null && y != null ? x.compareTo(y) : pa[i].compareTo(pb[i]);
    if (c != 0) return c;
  }
  return 0;
}

/// Estado de "Actualizaciones".
@immutable
class UpdateState {
  const UpdateState({this.lastCheck, this.latest, this.checking = false, this.note, this.noteVersion});

  final DateTime? lastCheck;

  /// La última versión publicada, si es más nueva que esta.
  final Release? latest;
  final bool checking;

  /// Qué dijo la última consulta (se traduce al mostrarlo: si se cambia el idioma después, el
  /// aviso cambia con él).
  final UpdateNote? note;

  /// La versión de la que habla [note].
  final String? noteVersion;

  /// Resultado de la última consulta, en palabras simples y en el idioma de ahora.
  String? get message => switch (note) {
    null => null,
    UpdateNote.noReleases => tx.todaviaNoHayVersionesPublicadas,
    UpdateNote.newer => tx.hayVersionNuevaPunto(noteVersion ?? ''),
    UpdateNote.upToDate => tx.tienesLaUltimaVersion(noteVersion ?? kijiVersion),
    UpdateNote.failed => tx.noSePudoConsultarRevisaTu,
  };
}

/// Lo que respondió la última consulta de versiones.
enum UpdateNote { noReleases, newer, upToDate, failed }

/// Una vez por día (si está prendido) le pregunta a GitHub cuál es la última
/// versión. GitHub ve esa consulta como cualquier visita a una página; no se
/// manda nada más, tampoco en el canal Beta: solo cambia qué lista se lee. Nunca descarga ni instala nada: solo muestra las novedades
/// y un botón a la página oficial.
class UpdateNotifier extends Notifier<UpdateState> {
  UpdateNotifier({Dio? dio, Future<String> Function()? directory, DateTime Function()? now})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'KijiPlayer'}, // l10n-ignore
            ),
          ),
      _directoryPath = directory,
      _now = now ?? DateTime.now;

  final Dio _dio;
  final Future<String> Function()? _directoryPath;
  final DateTime Function() _now;
  JsonFile? _file;

  static const interval = Duration(days: 1);

  Future<JsonFile> _jsonFile() async => _file ??= JsonFile(
    p.join(await (_directoryPath ?? () async => (await getApplicationSupportDirectory()).path)(), 'updates.json'),
    logTag: 'ACTUALIZACIONES',
  );

  @override
  UpdateState build() => const UpdateState();

  /// Al abrir Kiji: consulta solo si está prendido y pasó un día.
  Future<void> checkIfDue() async {
    // Google Play actualiza la app: el sabor «play» no busca versiones por su cuenta.
    if (isPlayStore) return;
    // Primero se leen los ajustes: si el usuario lo apagó, no se consulta nunca.
    final settings = await ref.read(settingsProvider.notifier).loaded;
    if (!settings.checkUpdates) return;
    DateTime? last;
    try {
      final json = await (await _jsonFile()).read();
      if (json is Map) last = DateTime.tryParse('${json['lastCheck']}');
    } catch (error) {
      debugPrint('=== ACTUALIZACIONES: no se pudo leer la última consulta: $error ===');
    }
    state = UpdateState(lastCheck: last, latest: state.latest);
    if (last != null && _now().difference(last) < interval) return;
    await checkNow();
  }

  /// Cambiar de canal (1.0): lo encontrado en el otro ya no vale y, si la búsqueda está prendida, se consulta de nuevo.
  Future<void> setChannel(String channel) async {
    if (ref.read(settingsProvider).updateChannel == channel) return;
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(updateChannel: channel));
    state = UpdateState(lastCheck: state.lastCheck);
    if (!isPlayStore && ref.read(settingsProvider).checkUpdates) await checkNow();
  }

  /// "Buscar ahora".
  Future<void> checkNow() async {
    if (state.checking) return;
    state = UpdateState(lastCheck: state.lastCheck, latest: state.latest, checking: true);
    try {
      // «latest» es la última estable: GitHub deja afuera las betas. El canal Beta mira la lista.
      final channel = ref.read(settingsProvider).updateChannel;
      final beta = channel == 'beta';
      final response = await _dio.get<Object>(
        'https://api.github.com/repos/$kijiRepo/releases${beta ? '?per_page=20' : '/latest'}',
        options: Options(validateStatus: (s) => s == 200 || s == 404),
      );
      final now = _now();
      unawaited((await _jsonFile()).write({'lastCheck': now.toIso8601String()}));
      if (response.statusCode == 404) {
        state = UpdateState(lastCheck: now, note: UpdateNote.noReleases);
        return;
      }
      final release = beta ? newestRelease(response.data) : Release.fromJson(response.data);
      if (beta && release == null) {
        state = UpdateState(lastCheck: now, note: UpdateNote.noReleases);
        return;
      }
      final newer = release != null && compareVersions(release.version, kijiVersion) > 0;
      state = UpdateState(
        lastCheck: now,
        latest: newer ? release : null,
        note: newer ? UpdateNote.newer : UpdateNote.upToDate,
        noteVersion: newer ? release.version : kijiVersion,
      );
      debugPrint('=== ACTUALIZACIONES ($channel): última ${release?.version ?? '?'}, esta $kijiVersion ===');
    } catch (error) {
      debugPrint('=== ACTUALIZACIONES: no se pudo consultar (${error.runtimeType}) ===');
      state = UpdateState(lastCheck: state.lastCheck, latest: state.latest, note: UpdateNote.failed);
    }
  }
}

final updateProvider = NotifierProvider<UpdateNotifier, UpdateState>(UpdateNotifier.new);
