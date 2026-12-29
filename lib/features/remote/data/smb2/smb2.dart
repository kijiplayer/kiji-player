// l10n-ignore-file: protocolo (no se muestra nada).
//
// Cliente SMB 2.0.2/2.1 de solo lectura, escrito para Kiji según [MS-SMB2]: entrar, listar los recursos compartidos y las
// carpetas, y leer archivos por partes. Firma los mensajes (Windows 11 lo exige). Reemplaza a `smb_connect`, que entregaba
// bytes dañados al leer seguido, no firmaba y leía a 0,5 MB/s (probado contra Samba y Windows, integration_test/smb_test.dart).
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'ntlm.dart';

/// El servidor respondió con un error (el número es el NTSTATUS de Windows).
class Smb2Exception implements Exception {
  const Smb2Exception(this.status, this.what);
  final int status;
  final String what;

  /// Usuario o contraseña mal, cuenta bloqueada o sin permiso.
  bool get badCredentials => const {
    0xC000006D, 0xC000006E, 0xC000006A, 0xC0000064, 0xC0000022, 0xC0000071, 0xC0000072, 0xC0000234, 0xC000015B, 0xC0000193, //
  }.contains(status);

  /// No existe la carpeta, el archivo o el recurso compartido.
  bool get notFound => const {0xC0000034, 0xC000003A, 0xC0000033, 0xC00000CC, 0xC0000103}.contains(status);

  /// La sesión o la conexión ya no sirven: hay que volver a entrar.
  bool get sessionLost => const {0xC0000203, 0xC000035C, 0xC00000C9, 0xC0000128, 0xC000020C}.contains(status);

  @override
  String toString() => 'SMB $what: 0x${status.toRadixString(16)}';
}

/// La conexión se cortó o no respondió a tiempo.
class Smb2Closed extends SocketException {
  const Smb2Closed(super.message);
}

typedef Smb2Entry = ({String name, bool folder, int size});

const _negotiate = 0, _sessionSetup = 1, _treeConnect = 3, _create = 5, _close = 6, _read = 8, _ioctl = 11, _queryDirectory = 14;

const _statusPending = 0x103, _moreProcessing = 0xC0000016, _noMoreFiles = 0x80000006, _endOfFile = 0xC0000011;
const _bufferOverflow = 0x80000005;

class _Reply {
  _Reply(this.bytes) : data = ByteData.sublistView(bytes);
  final Uint8List bytes;
  final ByteData data;
  int u16(int at) => data.getUint16(at, Endian.little);
  int u32(int at) => data.getUint32(at, Endian.little);
  int u64(int at) => data.getUint64(at, Endian.little);
  int get status => u32(8);
  int get credits => u16(14);
  int get flags => u32(16);
  int get messageId => u64(24);
  int get treeId => u32(36);
  int get sessionId => u64(40);

  Uint8List slice(int offset, int length) {
    if (offset < 0 || length < 0 || offset + length > bytes.length) throw const FormatException('SMB');
    return Uint8List.sublistView(bytes, offset, offset + length);
  }
}

class Smb2Connection {
  Smb2Connection._(this._socket, this.host);

  static const timeout = Duration(seconds: 15);

  static Future<Smb2Connection> connect(
    String host, {
    required String user,
    required String password,
    String domain = '',
    int port = 445,
  }) async {
    // ignore: close_sinks, se cierra en _fail (destroy)
    final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 10));
    socket.setOption(SocketOption.tcpNoDelay, true);
    final connection = Smb2Connection._(socket, host).._listen();
    try {
      await connection._negotiateDialect();
      await connection._logOn(user, domain, password);
      return connection;
    } catch (_) {
      connection.close();
      rethrow;
    }
  }

  final Socket _socket;
  final String host;
  final Map<int, Completer<_Reply>> _waiting = {};
  final Map<String, Future<int>> _trees = {};
  final List<Completer<void>> _creditQueue = [];
  int _credits = 1;
  int _nextMessage = 0;
  int _session = 0;
  int _maxRead = 65536;
  bool _largeReads = false;
  bool _mustSign = false;
  Hmac? _signer;
  Object? _closed;

  bool get isClosed => _closed != null;

  // --- Transporte: mensajes con 4 bytes de largo adelante --------------------------------------------------

  void _listen() {
    final head = Uint8List(4);
    var headAt = 0;
    Uint8List? body;
    var bodyAt = 0;
    _socket.listen(
      (chunk) {
        var at = 0;
        while (at < chunk.length && _closed == null) {
          final target = body;
          if (target == null) {
            head[headAt++] = chunk[at++];
            if (headAt < 4) continue;
            headAt = 0;
            final length = head[1] << 16 | head[2] << 8 | head[3];
            if (head[0] != 0 || length == 0) continue; // mensajes de control de NetBIOS
            body = Uint8List(length);
            bodyAt = 0;
          } else {
            final n = min(target.length - bodyAt, chunk.length - at);
            target.setRange(bodyAt, bodyAt + n, chunk, at);
            bodyAt += n;
            at += n;
            if (bodyAt < target.length) continue;
            body = null;
            try {
              _receive(target);
            } catch (error) {
              _fail(error);
            }
          }
        }
      },
      onError: _fail,
      onDone: () => _fail(const Smb2Closed('SMB cerrado por el servidor')),
      cancelOnError: true,
    );
    // Lo que falle al escribir ya llega por la lectura.
    unawaited(_socket.done.then((_) {}, onError: _fail));
  }

  void _receive(Uint8List message) {
    // Varias respuestas pueden venir pegadas (NextCommand).
    for (var start = 0; start + 64 <= message.length;) {
      final next = ByteData.sublistView(message, start).getUint32(20, Endian.little);
      final end = next == 0 ? message.length : start + next;
      final reply = _Reply(Uint8List.sublistView(message, start, end));
      if (reply.u32(0) != 0x424D53FE) throw const Smb2Closed('El servidor no habla SMB2');
      _grant(reply.credits);
      // «Pendiente»: el servidor avisa que va a tardar; la respuesta de verdad llega después.
      if (reply.status != _statusPending) {
        _waiting.remove(reply.messageId)?.complete(reply);
      }
      if (next == 0) break;
      start = end;
    }
  }

  void _grant(int credits) {
    _credits += credits;
    final queue = [..._creditQueue];
    _creditQueue.clear();
    for (final waiter in queue) {
      waiter.complete();
    }
  }

  void _fail(Object error) {
    if (_closed != null) return;
    _closed = error;
    _socket.destroy();
    final waiting = [..._waiting.values];
    _waiting.clear();
    for (final completer in waiting) {
      completer.completeError(error is Smb2Closed ? error : Smb2Closed('$error'));
    }
    _grant(0);
  }

  void close() => _fail(const Smb2Closed('SMB cerrado'));

  Future<_Reply> _send(int command, Uint8List body, {int tree = 0, int size = 0, Set<int> accept = const {0}}) async {
    // Cada 64 KB cuestan un crédito (SMB 2.1); en 2.0.2 cada pedido, uno.
    final charge = _largeReads ? max(1, (size + 65535) ~/ 65536) : 1;
    while (_closed == null && _credits < charge) {
      final waiter = Completer<void>();
      _creditQueue.add(waiter);
      await waiter.future.timeout(timeout, onTimeout: () => _fail(const Smb2Closed('SMB sin créditos')));
    }
    if (_closed case final closed?) throw closed is Smb2Closed ? closed : Smb2Closed('$closed');
    _credits -= charge;
    final id = _nextMessage;
    _nextMessage += charge;

    final message = Uint8List(4 + 64 + body.length);
    final data = ByteData.sublistView(message, 4);
    data
      ..setUint32(0, 0x424D53FE, Endian.little)
      ..setUint16(4, 64, Endian.little)
      ..setUint16(6, _largeReads ? charge : 0, Endian.little)
      ..setUint16(12, command, Endian.little)
      ..setUint16(14, max(64, charge), Endian.little)
      ..setUint64(24, id, Endian.little)
      ..setUint32(36, tree, Endian.little)
      ..setUint64(40, _session, Endian.little);
    message.setAll(68, body);
    ByteData.sublistView(message).setUint32(0, 64 + body.length);
    final signer = _signer;
    if (signer != null) {
      data.setUint32(16, 0x8, Endian.little);
      message.setRange(52, 68, signer.convert(Uint8List.sublistView(message, 4)).bytes);
    }
    final completer = _waiting[id] = Completer<_Reply>();
    _socket.add(message);
    final reply = await completer.future.timeout(
      timeout,
      onTimeout: () {
        _fail(const Smb2Closed('SMB sin respuesta'));
        throw const Smb2Closed('SMB sin respuesta');
      },
    );
    if (signer != null) _verify(reply, signer);
    if (!accept.contains(reply.status)) throw Smb2Exception(reply.status, 'orden $command');
    return reply;
  }

  void _verify(_Reply reply, Hmac signer) {
    if (reply.flags & 0x8 == 0) {
      // Sin firma solo pueden venir los avisos de que la sesión terminó.
      if (_mustSign && reply.status == 0) _fail(const Smb2Closed('SMB sin firma'));
      return;
    }
    final sent = Uint8List.fromList(reply.slice(48, 16));
    reply.bytes.fillRange(48, 64, 0);
    final expected = signer.convert(reply.bytes).bytes;
    for (var i = 0; i < 16; i++) {
      if (sent[i] != expected[i]) {
        _fail(const Smb2Closed('SMB con firma inválida'));
        throw const Smb2Closed('SMB con firma inválida');
      }
    }
  }

  // --- Entrar ----------------------------------------------------------------------------------------------

  Future<void> _negotiateDialect() async {
    final random = Random.secure();
    const dialects = [0x0202, 0x0210];
    final body = ByteData(36 + dialects.length * 2)
      ..setUint16(0, 36, Endian.little)
      ..setUint16(2, dialects.length, Endian.little)
      ..setUint16(4, 1, Endian.little); // puedo firmar
    for (var i = 0; i < 16; i++) {
      body.setUint8(12 + i, random.nextInt(256));
    }
    for (final (i, dialect) in dialects.indexed) {
      body.setUint16(36 + i * 2, dialect, Endian.little);
    }
    final reply = await _send(_negotiate, body.buffer.asUint8List());
    _mustSign = reply.u16(64 + 2) & 2 != 0;
    _largeReads = reply.u16(64 + 4) >= 0x0210 && reply.u32(64 + 24) & 4 != 0;
    _maxRead = min(reply.u32(64 + 32), _largeReads ? 262144 : 65536);
  }

  Future<void> _logOn(String user, String domain, String password) async {
    Uint8List body(Uint8List token) {
      final out = ByteData(24 + token.length)
        ..setUint16(0, 25, Endian.little)
        ..setUint8(3, 1)
        ..setUint16(12, 64 + 24, Endian.little)
        ..setUint16(14, token.length, Endian.little);
      return out.buffer.asUint8List()..setAll(24, token);
    }

    final first = await _send(_sessionSetup, body(spnegoInit(ntlmNegotiate())), accept: const {_moreProcessing});
    _session = first.sessionId;
    final challenge = findNtlm(first.slice(first.u16(64 + 4), first.u16(64 + 6)));
    final answer = ntlmAuthenticate(challenge, user: user, domain: domain, password: password);
    final done = await _send(_sessionSetup, body(spnegoResponse(answer.message)));
    // Como invitado (1) o anónimo (2) no hay clave: esas sesiones no se firman.
    if (done.u16(64 + 2) & 3 == 0) _signer = Hmac(sha256, answer.sessionKey);
  }

  Future<int> _tree(String share) => _trees[share] ??= () async {
    try {
      final path = utf16le('\\\\$host\\$share');
      final body = ByteData(8 + path.length)
        ..setUint16(0, 9, Endian.little)
        ..setUint16(4, 72, Endian.little)
        ..setUint16(6, path.length, Endian.little);
      final reply = await _send(_treeConnect, body.buffer.asUint8List()..setAll(8, path));
      return reply.treeId;
    } catch (_) {
      unawaited(_trees.remove(share));
      rethrow;
    }
  }();

  // --- Archivos y carpetas ---------------------------------------------------------------------------------

  Future<({Uint8List id, int size})> _open(int tree, String path, {required int access, required int options}) async {
    final name = utf16le(path.replaceAll('/', '\\'));
    final body = ByteData(56 + max(1, name.length))
      ..setUint16(0, 57, Endian.little)
      ..setUint32(4, 2, Endian.little)
      ..setUint32(24, access, Endian.little)
      ..setUint32(32, 7, Endian.little) // otros pueden leer, escribir y borrar mientras tanto
      ..setUint32(36, 1, Endian.little) // abrir, nunca crear
      ..setUint32(40, options, Endian.little)
      ..setUint16(44, 120, Endian.little)
      ..setUint16(46, name.length, Endian.little);
    final reply = await _send(_create, body.buffer.asUint8List()..setAll(56, name), tree: tree);
    return (id: Uint8List.fromList(reply.slice(64 + 64, 16)), size: reply.u64(64 + 48));
  }

  Future<void> _closeHandle(int tree, Uint8List id) async {
    if (isClosed) return;
    try {
      final body = Uint8List(24)..setAll(8, id);
      body[0] = 24;
      await _send(_close, body, tree: tree);
    } on Object {
      // Ya no hay nada que cerrar: el servidor suelta lo abierto cuando se corta la conexión.
    }
  }

  Future<List<Smb2Entry>> listDirectory(String share, String path) async {
    final tree = await _tree(share);
    final (:id, size: _) = await _open(tree, path, access: 0x00100081, options: 0x21);
    try {
      final entries = <Smb2Entry>[];
      while (true) {
        final body = ByteData(34)
          ..setUint16(0, 33, Endian.little)
          ..setUint8(2, 1) // FileDirectoryInformation
          ..setUint16(24, 96, Endian.little)
          ..setUint16(26, 2, Endian.little)
          ..setUint32(28, 65536, Endian.little)
          ..setUint16(32, 0x2a, Endian.little); // «*»
        final bytes = body.buffer.asUint8List()..setAll(8, id);
        final reply = await _send(_queryDirectory, bytes, tree: tree, size: 65536, accept: const {0, _noMoreFiles});
        if (reply.status == _noMoreFiles) return entries;
        final list = _Reply(reply.slice(reply.u16(64 + 2), reply.u32(64 + 4)));
        for (var at = 0; ;) {
          final name = _text(list.slice(at + 64, list.u32(at + 60)));
          if (name != '.' && name != '..') {
            entries.add((name: name, folder: list.u32(at + 56) & 0x10 != 0, size: list.u64(at + 40)));
          }
          final next = list.u32(at);
          if (next == 0) break;
          at += next;
        }
      }
    } finally {
      await _closeHandle(tree, id);
    }
  }

  Future<Smb2File> openFile(String share, String path) async {
    final tree = await _tree(share);
    final (:id, :size) = await _open(tree, path, access: 0x00120089, options: 0x40);
    return Smb2File._(this, tree, id, size);
  }

  Future<Uint8List> _readAt(int tree, Uint8List id, int offset, int length) async {
    final body = ByteData(49)
      ..setUint16(0, 49, Endian.little)
      ..setUint8(2, 0x50)
      ..setUint32(4, length, Endian.little)
      ..setUint64(8, offset, Endian.little);
    final bytes = body.buffer.asUint8List()..setAll(16, id);
    final reply = await _send(_read, bytes, tree: tree, size: length, accept: const {0, _endOfFile, _bufferOverflow});
    if (reply.status == _endOfFile) return Uint8List(0);
    return reply.slice(reply.bytes[64 + 2], reply.u32(64 + 4));
  }

  // --- Recursos compartidos (srvsvc, NetrShareEnum) ---------------------------------------------------------

  /// Las carpetas que comparte el servidor (sin impresoras ni las ocultas, que terminan en `$`).
  Future<List<String>> listShares() async {
    final tree = await _tree(r'IPC$');
    final (:id, size: _) = await _open(tree, 'srvsvc', access: 0x0012019F, options: 0);
    try {
      await _pipe(tree, id, _rpc(11, [
        ..._le32(4280 << 16 | 4280), ..._le32(0), 1, 0, 0, 0, 0, 0, 1, 0, //
        ...const [0xc8, 0x4f, 0x32, 0x4b, 0x70, 0x16, 0xd3, 0x01, 0x12, 0x78, 0x5a, 0x47, 0xbf, 0x6e, 0xe1, 0x88], ..._le32(3),
        ...const [0x04, 0x5d, 0x88, 0x8a, 0xeb, 0x1c, 0xc9, 0x11, 0x9f, 0xe8, 0x08, 0x00, 0x2b, 0x10, 0x48, 0x60], ..._le32(2),
      ]));
      final name = '\\\\$host\x00';
      final padded = utf16le(name.length.isOdd ? '$name\x00' : name);
      final stub = [
        ..._le32(0x20000), ..._le32(name.length), ..._le32(0), ..._le32(name.length), ...padded, //
        ..._le32(1), ..._le32(1), ..._le32(0x20004), ..._le32(0), ..._le32(0), ..._le32(0xffffffff), ..._le32(0),
      ];
      final answer = await _pipe(tree, id, _rpc(0, [..._le32(stub.length), 0, 0, 15, 0, ...stub]));
      return _shareNames(answer);
    } finally {
      await _closeHandle(tree, id);
    }
  }

  static List<int> _le32(int v) => [v & 0xff, v >> 8 & 0xff, v >> 16 & 0xff, v >> 24 & 0xff];

  static Uint8List _rpc(int type, List<int> content) {
    final length = 16 + content.length;
    return Uint8List.fromList([5, 0, type, 3, 0x10, 0, 0, 0, length & 0xff, length >> 8, 0, 0, 1, 0, 0, 0, ...content]);
  }

  /// Manda [pdu] a la tubería y junta la respuesta (puede venir en varios fragmentos). Devuelve los datos, sin cabeceras.
  Future<_Reply> _pipe(int tree, Uint8List id, Uint8List pdu) async {
    final body = ByteData(56 + pdu.length)
      ..setUint16(0, 57, Endian.little)
      ..setUint32(4, 0x0011C017, Endian.little) // FSCTL_PIPE_TRANSCEIVE
      ..setUint32(24, 120, Endian.little)
      ..setUint32(28, pdu.length, Endian.little)
      ..setUint32(44, 65536, Endian.little)
      ..setUint32(48, 1, Endian.little);
    final bytes = body.buffer.asUint8List()
      ..setAll(8, id)
      ..setAll(56, pdu);
    final reply = await _send(_ioctl, bytes, tree: tree, size: 65536, accept: const {0, _bufferOverflow});
    var pending = Uint8List.fromList(reply.slice(reply.u32(64 + 32), reply.u32(64 + 36)));
    final out = BytesBuilder();
    while (true) {
      final data = _Reply(pending);
      if (pending.length < 24 || pending.length < data.u16(8)) {
        final more = await _readAt(tree, id, 0, 65536);
        if (more.isEmpty) throw const FormatException('SMB');
        pending = Uint8List.fromList([...pending, ...more]);
        continue;
      }
      final type = pending[2], last = pending[3] & 2 != 0, length = data.u16(8);
      if (type != 2 && type != 12) throw const FormatException('SMB');
      out.add(Uint8List.sublistView(pending, 24, length));
      if (last) return _Reply(out.takeBytes());
      pending = Uint8List.fromList(Uint8List.sublistView(pending, length));
    }
  }

  static List<String> _shareNames(_Reply data) {
    if (data.bytes.length < 24 || data.u32(8) == 0 || data.u32(16) == 0) return const [];
    final count = data.u32(12);
    var at = 24 + count * 12;
    String next() {
      final length = data.u32(at + 8);
      final text = _text(data.slice(at + 12, length * 2)).replaceAll('\x00', '');
      at += 12 + (length * 2 + 3) ~/ 4 * 4;
      return text;
    }

    final names = <String>[];
    for (var i = 0; i < count; i++) {
      final entry = 24 + i * 12;
      final name = data.u32(entry) == 0 ? '' : next();
      if (data.u32(entry + 8) != 0) next(); // el comentario
      final disk = data.u32(entry + 4) & 0x0fffffff == 0;
      if (disk && name.isNotEmpty && !name.endsWith(r'$')) names.add(name);
    }
    return names;
  }

  static String _text(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    return String.fromCharCodes([for (var i = 0; i + 1 < bytes.length; i += 2) data.getUint16(i, Endian.little)]);
  }
}

/// Un archivo abierto: se lee por partes, desde donde haga falta.
class Smb2File {
  Smb2File._(this._connection, this._tree, this._id, this.size);

  final Smb2Connection _connection;
  final int _tree;
  final Uint8List _id;
  final int size;

  /// Los bytes desde [start] hasta [end] (sin incluirlo). Al dejar de escuchar se cierra el archivo.
  Stream<Uint8List> read(int start, int end) async* {
    try {
      var at = start;
      while (at < end) {
        final part = await _connection._readAt(_tree, _id, at, min(_connection._maxRead, end - at));
        if (part.isEmpty) throw const Smb2Closed('El archivo terminó antes de tiempo');
        at += part.length;
        yield part;
      }
    } finally {
      unawaited(close());
    }
  }

  Future<void> close() => _connection._closeHandle(_tree, _id);
}
