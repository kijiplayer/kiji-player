// l10n-ignore-file: textos técnicos (no se muestran en la interfaz).

import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'solver_keys.dart';

/// Número de serie del solver que viene dentro de la app (`assets/solver/`). Sube cada vez que
/// cambian esos `.js`. Uno bajado del repo solo se usa si su número es MAYOR.
/// 1 = yt-dlp/ejs 0.9.0 (Kiji 0.9.1).
const bundledSolverSerial = 1;

/// Formato de `solver.json` que entiende esta versión de Kiji.
const solverBundleFormat = 1;

/// Los dos `.js` del solver de yt-dlp/ejs y de dónde salieron.
class SolverScripts {
  const SolverScripts({required this.lib, required this.core, required this.serial, required this.remote});

  final String lib;
  final String core;
  final int serial;

  /// Bajado del repo oficial (y con la firma comprobada); si no, el incluido en la app.
  final bool remote;

  /// Para el nombre del preprocesado en disco: cambia si cambia el solver.
  String get tag => '${remote ? 'r' : 'b'}$serial';
}

/// Comprueba la firma Ed25519 de [bytes] (el `solver.json` tal cual llegó) con alguna de las
/// [publicKeys] (base64, 32 bytes) y lo decodifica. Null si la firma no cuadra o el paquete no
/// sirve: en ese caso se usa el solver incluido.
Future<SolverScripts?> verifiedSolverBundle(List<int> bytes, String signature, List<String> publicKeys) async {
  final List<int> sig;
  try {
    sig = base64.decode(signature.trim());
  } catch (_) {
    debugPrint('=== SOLVER REMOTO: la firma no es base64 ===');
    return null;
  }
  if (sig.length != 64) return null;
  var valid = false;
  for (final key in publicKeys) {
    try {
      final publicKey = SimplePublicKey(base64.decode(key), type: KeyPairType.ed25519);
      if (await Ed25519().verify(bytes, signature: Signature(sig, publicKey: publicKey))) {
        valid = true;
        break;
      }
    } catch (error) {
      debugPrint('=== SOLVER REMOTO: llave pública inválida: $error ===');
    }
  }
  if (!valid) {
    debugPrint('=== SOLVER REMOTO: la firma no cuadra: se descarta ===');
    return null;
  }
  try {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map) return null;
    final lib = json['lib'];
    final core = json['core'];
    final serial = json['serial'];
    if (json['format'] != solverBundleFormat || serial is! int || lib is! String || core is! String) return null;
    if (lib.length < 1000 || core.length < 1000) return null;
    return SolverScripts(lib: lib, core: core, serial: serial, remote: true);
  } catch (error) {
    debugPrint('=== SOLVER REMOTO: paquete dañado: $error ===');
    return null;
  }
}

/// El solver se puede actualizar sin sacar una versión nueva de Kiji: el repo oficial publica
/// `solver/solver.json` y su firma `solver/solver.json.sig`. Kiji pregunta como mucho cada 12 h
/// (y enseguida si el solver falla, como mucho cada 10 min), comprueba la firma con la llave
/// pública incluida en la app y solo entonces lo guarda. El pedido es una descarga simple de
/// GitHub: no lleva identificadores, ni estadísticas, ni nada del usuario.
/// Configuración → Privacidad → «Actualizar el descifrador» lo apaga.
class SolverUpdates {
  SolverUpdates({
    Dio? dio,
    Future<Directory> Function()? directory,
    DateTime Function()? now,
    List<String>? publicKeys,
    Future<String> Function(String asset)? asset,
  }) : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 30))),
       _directory = directory ?? getApplicationSupportDirectory,
       _now = now ?? DateTime.now,
       publicKeys = publicKeys ?? solverPublicKeys,
       _asset = asset ?? rootBundle.loadString;

  static final instance = SolverUpdates();

  static const baseUrl = 'https://raw.githubusercontent.com/kijiplayer/kiji-player/master/solver/';
  static const checkEvery = Duration(hours: 12);
  static const forcedCooldown = Duration(minutes: 10);

  final Dio _dio;
  final Future<Directory> Function() _directory;
  final DateTime Function() _now;
  final Future<String> Function(String asset) _asset;

  /// Llaves públicas que valen (base64). Vacía: nunca se usa un solver bajado.
  final List<String> publicKeys;

  /// Configuración → Privacidad. Apagado: ni se pregunta ni se usa el guardado.
  bool enabled = true;

  /// Un solver bajado que falló en esta sesión: hasta reiniciar se usa el incluido.
  int? _distrusted;
  DateTime? _lastForced;

  bool get _active => enabled && publicKeys.isNotEmpty;

  Future<Directory> _folder() async => Directory(p.join((await _directory()).path, 'solver_remote'));

  /// El solver que hay que usar ahora: el bajado (firma comprobada otra vez) si es más nuevo que
  /// el incluido; si no, el incluido.
  Future<SolverScripts> current() async {
    if (_active) {
      final stored = await _stored();
      if (stored != null && stored.serial > bundledSolverSerial && stored.serial != _distrusted) {
        debugPrint('=== SOLVER: se usa el bajado del repo (serie ${stored.serial}) ===');
        return stored;
      }
    }
    return bundled();
  }

  Future<SolverScripts> bundled() async => SolverScripts(
    lib: await _asset('assets/solver/yt.solver.lib.js'),
    core: await _asset('assets/solver/yt.solver.core.js'),
    serial: bundledSolverSerial,
    remote: false,
  );

  /// El solver bajado falló: hasta reiniciar Kiji se vuelve al incluido.
  void distrust(SolverScripts scripts) {
    if (!scripts.remote) return;
    _distrusted = scripts.serial;
    debugPrint('=== SOLVER: el bajado (serie ${scripts.serial}) falló; se vuelve al incluido ===');
  }

  Future<SolverScripts?> _stored() async {
    try {
      final folder = await _folder();
      final body = File(p.join(folder.path, 'solver.json'));
      final sig = File(p.join(folder.path, 'solver.json.sig'));
      if (!await body.exists() || !await sig.exists()) return null;
      return await verifiedSolverBundle(await body.readAsBytes(), await sig.readAsString(), publicKeys);
    } catch (error) {
      debugPrint('=== SOLVER REMOTO: no se pudo leer el guardado: $error ===');
      return null;
    }
  }

  /// Pregunta si hay un solver nuevo. Devuelve true si quedó guardado uno más nuevo (firmado).
  /// [force]: el solver falló; se pregunta aunque no hayan pasado 12 h (como mucho cada 10 min).
  Future<bool> refresh({bool force = false}) async {
    if (!_active) return false;
    try {
      final folder = await _folder();
      final meta = File(p.join(folder.path, 'meta.json'));
      String? etag;
      DateTime? checkedAt;
      if (await meta.exists()) {
        try {
          final m = jsonDecode(await meta.readAsString()) as Map;
          etag = m['etag'] as String?;
          checkedAt = DateTime.tryParse('${m['at']}');
        } catch (error) {
          debugPrint('=== SOLVER REMOTO: meta dañada: $error ===');
        }
      }
      if (force) {
        final last = _lastForced;
        if (last != null && _now().difference(last) < forcedCooldown) return false;
        _lastForced = _now();
      } else if (checkedAt != null && _now().difference(checkedAt) < checkEvery) {
        return false;
      }
      final stored = await _stored();
      final response = await _dio.get<List<int>>(
        '${baseUrl}solver.json',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {if (etag != null && stored != null) 'If-None-Match': etag},
          validateStatus: (s) => s == 200 || s == 304 || s == 404,
        ),
      );
      Future<void> saveMeta(String? newEtag) async {
        await folder.create(recursive: true);
        await meta.writeAsString(jsonEncode({'etag': newEtag, 'at': _now().toIso8601String()}));
      }

      if (response.statusCode != 200) {
        // 304: nada nuevo. 404: el repo todavía no publica un solver.
        await saveMeta(response.statusCode == 304 ? etag : null);
        return false;
      }
      final bytes = response.data ?? const <int>[];
      final sig = await _dio.get<String>('${baseUrl}solver.json.sig', options: Options(responseType: ResponseType.plain));
      final bundle = await verifiedSolverBundle(bytes, sig.data ?? '', publicKeys);
      if (bundle == null) {
        // Firma que no cuadra: se descarta y se sigue con lo que había.
        await saveMeta(null);
        return false;
      }
      await saveMeta(response.headers.value('etag'));
      if (bundle.serial <= bundledSolverSerial || (stored != null && bundle.serial <= stored.serial)) return false;
      await File(p.join(folder.path, 'solver.json')).writeAsBytes(bytes);
      await File(p.join(folder.path, 'solver.json.sig')).writeAsString(sig.data!.trim());
      debugPrint('=== SOLVER REMOTO: guardado el solver nuevo (serie ${bundle.serial}) ===');
      return true;
    } catch (error) {
      debugPrint('=== SOLVER REMOTO: sin conexión o error (${error.runtimeType}); sigue el que había ===');
      return false;
    }
  }
}
