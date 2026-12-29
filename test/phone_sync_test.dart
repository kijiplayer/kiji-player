import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiji_player/features/listening_stats/listening_stats.dart';
import 'package:kiji_player/features/phone_sync/data/phone_sync.dart';
import 'package:kiji_player/features/phone_sync/domain/sync_merge.dart';
import 'package:kiji_player/features/phone_sync/domain/sync_protocol.dart';
import 'package:kiji_player/features/phone_sync/presentation/phone_sync_screen.dart';
import 'package:kiji_player/features/playlists/domain/playlist.dart';
import 'package:kiji_player/features/playlists/playlists_provider.dart';
import 'package:kiji_player/features/settings/data/settings_store.dart';
import 'package:kiji_player/features/settings/domain/app_settings.dart';
import 'package:kiji_player/features/streaks/streaks.dart';
import 'package:kiji_player/l10n/l10n.dart';
import 'package:kiji_player/models/track.dart';
import 'package:kiji_player/providers/local_library_provider.dart';
import 'package:kiji_player/utils/secret_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _MemorySecrets implements SecretStore {
  final map = <String, String>{};
  @override
  bool get isSupported => true;
  @override
  Future<bool> write(String name, String value) async => (map[name] = value) == value;
  @override
  Future<String?> read(String name) async => map[name];
  @override
  Future<void> delete(String name) async => map.remove(name);
}

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  String path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
}

Track _yt(String id, String title) =>
    Track(id: 'yt-$id', title: title, artist: 'The Velvet Tides', coverColor: Colors.teal, audioUrl: '', source: TrackSource.youtube);
Track _file(String id, String title, String path, {int ms = 180000}) => Track(
  id: id,
  title: title,
  artist: 'The Velvet Tides',
  coverColor: Colors.teal,
  audioUrl: path,
  source: TrackSource.local,
  durationMs: ms,
);
Playlist _pl(String id, List<Track> tracks, int at, {YtLink? yt, String? name}) => Playlist(
  id: id,
  name: name ?? id,
  tracks: tracks,
  createdAt: DateTime(2026),
  updatedAt: DateTime.fromMillisecondsSinceEpoch(at),
  yt: yt,
);

/// Un equipo de mentira con sus datos en su propia carpeta.
class _Device {
  _Device(this.dir, SyncRole role, {List<Track> local = const [], _MemorySecrets? secrets}) : secrets = secrets ?? _MemorySecrets() {
    container = ProviderContainer(
      overrides: [
        phoneSyncConfigProvider.overrideWithValue(
          PhoneSyncConfig(role: role, directory: () async => dir, secrets: this.secrets, port: 0, bindLoopback: true),
        ),
        settingsProvider.overrideWith(() => SettingsNotifier(directory: () async => dir)),
        playlistsProvider.overrideWith(() => PlaylistsNotifier(directory: () async => dir)),
        streaksProvider.overrideWith(() => StreaksNotifier(directory: () async => dir.path)),
        listeningStatsProvider.overrideWith(() => ListeningStatsNotifier(directory: () async => dir)),
        localTracksProvider.overrideWith((ref) async => local),
      ],
    );
  }
  final Directory dir;
  final _MemorySecrets secrets;
  late final ProviderContainer container;
  PhoneSyncNotifier get sync => container.read(phoneSyncProvider.notifier);
  PhoneSyncState get state => container.read(phoneSyncProvider);

  static void seed(Directory dir, {List<Playlist> playlists = const [], List<String> days = const [], ListeningLog? log}) {
    File(p.join(dir.path, 'playlists.json')).writeAsStringSync(jsonEncode({'version': 1, 'playlists': playlists}));
    File(p.join(dir.path, 'streaks.json')).writeAsStringSync(jsonEncode(StreakData(days: days.toSet()).toJson()));
    if (log != null) File(p.join(dir.path, 'listening_stats.json')).writeAsStringSync(jsonEncode(log.toJson()));
  }
}

void main() {
  group('Conexión', () {
    test('el QR y el código llevan lo mismo, y nada fuera de la red local', () {
      final a = SyncPairing.create(host: '192.168.1.20', port: 47821, name: 'Sala & más');
      final b = SyncPairing.fromUri(a.toUri())!;
      expect((b.host, b.port, b.name), ('192.168.1.20', 47821, 'Sala & más'));
      expect(b.secret, a.secret);
      final c = SyncPairing.fromCode(a.toCode()!.toLowerCase())!;
      expect((c.host, c.port), ('192.168.1.20', 47821));
      expect(c.secret, a.secret);
      expect(SyncPairing.fromUri(SyncPairing(host: '8.8.8.8', port: 1, secret: a.secret).toUri()), isNull);
      expect(SyncPairing.fromUri(a.toUri().replaceFirst('192.168.1.20', 'ejemplo.com')), isNull);
      expect(SyncPairing.fromCode(SyncPairing(host: '8.8.8.8', port: 1, secret: a.secret).toCode()!), isNull);
      expect(SyncPairing.fromUri('https://ejemplo.com'), isNull);
    });

    test('solo direcciones privadas', () {
      for (final ip in ['10.0.0.1', '172.16.0.1', '172.31.9.9', '192.168.0.1', '169.254.1.1', '127.0.0.1', '::1', 'fe80::1', 'fd00::1', '::ffff:192.168.0.1']) {
        expect(isLanAddress(InternetAddress(ip)), isTrue, reason: ip);
      }
      for (final ip in ['8.8.8.8', '172.32.0.1', '192.169.0.1', '100.64.0.1', '2001:4860:4860::8888', '::ffff:8.8.8.8']) {
        expect(isLanAddress(InternetAddress(ip)), isFalse, reason: ip);
      }
    });

    test('la dirección de la casa va antes que las redes virtuales', () {
      InternetAddress a(String ip) => InternetAddress(ip);
      expect(pickLanAddress([('vEthernet (WSL)', a('172.20.0.1')), ('Wi-Fi', a('192.168.0.7'))]), '192.168.0.7');
      expect(pickLanAddress([('VirtualBox Host-Only', a('192.168.56.1')), ('Ethernet', a('10.0.0.4'))]), '10.0.0.4');
      expect(pickLanAddress([('Ethernet', a('8.8.8.8'))]), isNull);
    });

    test('un mensaje alterado, repetido, viejo o de otra clave se rechaza', () async {
      final secret = List<int>.generate(16, (i) => i);
      final one = await SyncCipher.fromSecret(secret), two = await SyncCipher.fromSecret(secret);
      final sealed = await one.seal('sync', 'a', {'x': 'Glass Harbor'});
      expect(latin1.decode(sealed), isNot(contains('Glass Harbor')));
      expect((await two.open(sealed)).body['x'], 'Glass Harbor');
      await expectLater(two.open(sealed), throwsA(isA<SyncRejected>()));
      final bad = Uint8List.fromList(await one.seal('sync', 'a', {}));
      bad[20] ^= 1;
      await expectLater(two.open(bad), throwsA(isA<SyncRejected>()));
      final old = await one.seal('sync', 'a', {}, now: DateTime.now().subtract(const Duration(minutes: 10)));
      await expectLater(two.open(old), throwsA(isA<SyncRejected>()));
      final other = await SyncCipher.fromSecret(List<int>.filled(16, 9));
      await expectLater(other.open(await one.seal('sync', 'a', {})), throwsA(isA<SyncRejected>()));
    });
  });

  group('Juntar', () {
    test('playlists: suma las que faltan y deja la más reciente; las de YouTube Music no se tocan', () {
      final local = [_pl('a', [_yt('1', 'Uno')], 100), _pl('b', [], 300), _pl('y', [], 1, yt: const YtLink(id: 'x', base: []))];
      final (merged, changed) = mergePlaylists(local, [
        _pl('a', [_yt('1', 'Uno'), _yt('2', 'Dos')], 200),
        _pl('b', [_yt('3', 'Tres')], 200),
        _pl('c', [], 1),
        _pl('y', [_yt('9', 'Nueve')], 999),
      ]);
      expect(changed, 2);
      expect([for (final x in merged) (x.id, x.tracks.length)], [('a', 2), ('b', 0), ('y', 0), ('c', 0)]);
    });

    test('estadísticas: repetir la sincronización no suma dos veces', () {
      final now = DateTime(2026, 12, 20, 10);
      final a = const ListeningLog().add('The Velvet Tides', 60, now), b = const ListeningLog().add('The Velvet Tides', 90, now);
      final once = mergeStats(a, b);
      expect(once.days.values.single['The Velvet Tides'], 90);
      expect(jsonEncode(mergeStats(once, b).toJson()), jsonEncode(once.toJson()));
    });

    test('archivos del otro equipo: se cambian por los de aquí; si no están, no ensucian las favoritas', () {
      final here = _file('local-file-1', 'Glass Harbor', r'C:\m\1.mp3');
      final snapshot = SyncSnapshot(
        favorites: [_file('local-7', 'glass harbor ', '/m/1.mp3', ms: 181000), _file('local-8', 'Low Tide', '/m/2.mp3')],
        playlists: [_pl('a', [_file('local-7', 'Glass Harbor', '/m/1.mp3'), _file('local-8', 'Low Tide', '/m/2.mp3')], 1)],
      ).adaptedTo([here]);
      expect([for (final t in snapshot.favorites) t.id], ['local-file-1']);
      expect([for (final t in snapshot.playlists.single.tracks) t.id], ['local-file-1', 'local-8']);
    });

    test('ajustes: solo los del grupo elegido, y nunca otros', () {
      final json = SyncSnapshot(settings: {'playback': (DateTime(2026), {'gapless': false, 'language': 'en'})}).toJson();
      final back = SyncSnapshot.fromJson(json);
      expect(back.settings['playback']!.$2, {'gapless': false});
      final s = applySettingsGroup(const AppSettings(), 'playback', {'gapless': false, 'language': 'en'});
      expect((s.gapless, s.language), (false, const AppSettings().language));
    });
  });

  group('Dos equipos de verdad (en este equipo)', () {
    late Directory root;
    late _Device pc, phone;
    final day = DateTime(2026, 12, 20, 10);

    setUp(() {
      root = Directory.systemTemp.createTempSync('kiji_sync_test');
      PathProviderPlatform.instance = _Paths(root.path);
      final a = Directory(p.join(root.path, 'pc'))..createSync();
      final b = Directory(p.join(root.path, 'telefono'))..createSync();
      _Device.seed(a, playlists: [_pl('pc', [_yt('1', 'Uno')], 5)], days: ['2026-12-19'], log: const ListeningLog().add('The Velvet Tides', 60, day));
      _Device.seed(b, playlists: [_pl('tel', [_yt('2', 'Dos')], 5)], days: ['2026-12-20']);
      pc = _Device(a, SyncRole.host);
      phone = _Device(b, SyncRole.phone);
    });
    tearDown(() async {
      await pc.sync.setEnabled(false);
      for (final d in [pc, phone]) {
        await d.container.read(playlistsProvider.notifier).flush();
        await d.container.read(streaksProvider.notifier).flush();
        d.container.dispose();
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
      root.deleteSync(recursive: true);
    });

    List<String> ids(_Device d) => [for (final x in d.container.read(playlistsProvider)) x.id]..sort();

    test('emparejar junta todo en los dos (también lo guardado que aún no se había leído)', () async {
      await pc.sync.setEnabled(true);
      // Nada tocó todavía playlistsProvider en ninguno: se leen antes de juntar.
      expect(await phone.sync.pairWith(pc.state.offer!), isTrue);
      expect(ids(pc), ['pc', 'tel']);
      expect(ids(phone), ['pc', 'tel']);
      expect(phone.container.read(streaksProvider).days, {'2026-12-19', '2026-12-20'});
      expect(phone.container.read(listeningStatsProvider).days.values.single['The Velvet Tides'], 60);
      expect((pc.state.paired, phone.state.paired), (true, true));
      expect(await phone.sync.syncNow(), 0, reason: 'la segunda vez no cambia nada');
      await phone.container.read(playlistsProvider.notifier).flush();
      final saved = jsonDecode(File(p.join(phone.dir.path, 'playlists.json')).readAsStringSync()) as Map;
      expect((saved['playlists'] as List).length, 2);
      // La clave no queda en el archivo.
      final file = File(p.join(phone.dir.path, 'phone_sync.json')).readAsStringSync();
      expect(file, isNot(contains(phone.secrets.map.values.single)));
    });

    test('los ajustes viajan solo si se eligieron', () async {
      await pc.sync.setEnabled(true);
      await pc.sync.setGroup('playback', true);
      await pc.container.read(settingsProvider.notifier).update((s) => s.copyWith(gapless: false));
      await Future<void>.delayed(Duration.zero);
      await phone.sync.pairWith(pc.state.offer!);
      expect(phone.container.read(settingsProvider).gapless, isTrue);
      await phone.sync.setGroup('playback', true);
      await phone.sync.syncNow();
      expect(phone.container.read(settingsProvider).gapless, isFalse);
    });

    test('con otra clave no se empareja, y al desemparejar el código viejo ya no sirve', () async {
      await pc.sync.setEnabled(true);
      final offer = pc.state.offer!;
      final fake = SyncPairing(host: offer.host, port: offer.port, secret: List<int>.filled(16, 1));
      expect(await phone.sync.pairWith(fake), isFalse);
      expect(ids(pc), isNot(contains('tel')));
      expect(await phone.sync.pairWith(offer), isTrue);
      await phone.sync.unpair();
      expect((phone.state.paired, phone.secrets.map.isEmpty, pc.state.paired), (false, true, false));
      expect(await phone.sync.pairWith(offer), isFalse);
      expect(await phone.sync.pairWith(pc.state.offer!), isTrue);
    });

    test('si la PC tarda en responder (Wi-Fi dormido), insiste en vez de rendirse', () async {
      await pc.sync.setEnabled(true);
      final offer = pc.state.offer!;
      // Un puerto donde todavía no escucha nadie; un segundo después, lleva a la PC.
      final free = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = free.port;
      await free.close();
      final pairing = phone.sync.pairWith(SyncPairing(host: offer.host, port: port, secret: offer.secret));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      final late = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
      addTearDown(late.close);
      late.listen((client) async {
        final server = await Socket.connect(InternetAddress.loopbackIPv4, offer.port);
        client.cast<List<int>>().pipe(server).ignore();
        server.cast<List<int>>().pipe(client).ignore();
      });
      expect(await pairing, isTrue);
      expect(phone.state.paired, isTrue);
    });

    test('si el router le dio otra dirección a la PC, «Sincronizar ahora» la encuentra y la recuerda', () async {
      await pc.sync.setEnabled(true);
      expect(await phone.sync.pairWith(pc.state.offer!), isTrue);
      final file = File(p.join(phone.dir.path, 'phone_sync.json'));
      final saved = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      (saved['peer']! as Map)['host'] = '127.0.0.77';
      file.writeAsStringSync(jsonEncode(saved));
      final moved = _Device(phone.dir, SyncRole.phone, secrets: phone.secrets);
      addTearDown(moved.container.dispose);
      await moved.sync.ready;
      expect(moved.state.peer?.host, '127.0.0.77');
      // Sola (al abrir Kiji) no recorre la red de nadie.
      expect(await moved.sync.syncNow(), isNull);
      expect(moved.state.peer?.host, '127.0.0.77');
      expect(await moved.sync.syncNow(search: true), isNotNull);
      expect((moved.state.status, moved.state.peer?.host), (SyncStatus.done, '127.0.0.1'));
      expect(file.readAsStringSync(), contains('127.0.0.1'));
      // Si la PC está apagada, se dice y no queda buscando.
      await pc.sync.setEnabled(false);
      expect(await moved.sync.syncNow(search: true), isNull);
      expect(moved.state.status, SyncStatus.failed);
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('las direcciones vecinas son las de la misma red, sin la propia ni repetidas', () {
      final hosts = neighbourAddresses(['192.168.1.20', '192.168.1.21', '10.0.0.5']).toList();
      expect(hosts.length, 252 + 253);
      expect(hosts.toSet().length, hosts.length);
      expect(hosts, contains('192.168.1.6'));
      expect(hosts, isNot(contains('192.168.1.20')));
      expect(neighbourAddresses(const []), isEmpty);
    });

    test('con la PC apagada, sola insiste cada vez menos (1, 5, 15 y 60 min) y vuelve a empezar al lograrlo', () {
      var now = DateTime(2026);
      final backoff = SyncBackoff(now: () => now);
      expect(backoff.ready, isTrue);
      for (final minutes in [1, 5, 15, 60, 60]) {
        expect(backoff.failed(), Duration(minutes: minutes));
        now = now.add(Duration(minutes: minutes) - const Duration(seconds: 1));
        expect(backoff.ready, isFalse);
        now = now.add(const Duration(seconds: 1));
        expect(backoff.ready, isTrue);
      }
      backoff.reset();
      expect(backoff.failed(), const Duration(minutes: 1));
    });

    test('apagada en la PC, el teléfono no se conecta', () async {
      await pc.sync.setEnabled(true);
      final offer = pc.state.offer!;
      await pc.sync.setEnabled(false);
      expect(pc.state.offer, isNull);
      expect(await phone.sync.pairWith(offer), isFalse);
    });
  });

  for (final role in SyncRole.values) {
    for (final lang in ['es', 'en']) {
      testWidgets('pantalla: ${role.name} en $lang, angosta y con letra grande, sin desbordes', (tester) async {
        setKijiLocale(Locale(lang));
        addTearDown(() => setKijiLocale(const Locale('es')));
        tester.view.physicalSize = const Size(340, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              phoneSyncConfigProvider.overrideWithValue(PhoneSyncConfig(role: role)),
              phoneSyncProvider.overrideWith(() => _FixedSync(role)),
            ],
            child: const MediaQuery(
              data: MediaQueryData(size: Size(340, 700), textScaler: TextScaler.linear(1.5)),
              child: MaterialApp(home: PhoneSyncScreen()),
            ),
          ),
        );
        await tester.pump();
        final (shown, absent) = role == SyncRole.host ? ('sync-qr', 'sync-code') : ('sync-code', 'sync-qr');
        await tester.scrollUntilVisible(find.byKey(Key(shown)), 120, scrollable: find.byType(Scrollable).first);
        expect(find.byKey(Key(absent)), findsNothing);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

class _FixedSync extends PhoneSyncNotifier {
  _FixedSync(this.role);
  final SyncRole role;
  @override
  PhoneSyncState build() => PhoneSyncState(
    loaded: true,
    enabled: role == SyncRole.host,
    offer: role == SyncRole.host
        ? SyncPairing(host: '192.168.1.20', port: 47821, secret: List<int>.generate(16, (i) => i), name: 'Kiji (PC)')
        : null,
  );
  @override
  Future<void> refreshOffer() async {}
}
