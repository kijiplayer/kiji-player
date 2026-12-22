import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../widgets/global_mini_player.dart' show kijiNavigatorKey;
import '../domain/sync_protocol.dart';
import 'phone_sync_screen.dart';

const _channel = MethodChannel('kiji/links');

/// Android: el QR de la PC leído con la cámara abre Kiji con un enlace `kiji://sync` (KijiActivity).
/// Solo se ofrece emparejar: nada pasa sin confirmarlo.
void watchSyncLinks() {
  if (!Platform.isAndroid) return;
  void open(Object? link) {
    if (link is! String) return;
    final pairing = SyncPairing.fromUri(link);
    final context = kijiNavigatorKey.currentContext;
    if (pairing == null || context == null) {
      debugPrint('=== SINCRONIZAR: enlace que no es de una PC con Kiji ===');
      return;
    }
    unawaited(PhoneSyncScreen.open(context, pairing: pairing));
  }

  _channel.setMethodCallHandler((call) async {
    if (call.method == 'link') open(call.arguments);
  });
  unawaited(
    _channel.invokeMethod<String>('take').then(open).catchError(
      (Object e) => debugPrint('=== SINCRONIZAR: sin enlaces (${e.runtimeType}) ==='),
    ),
  );
}
