// Lo común de tool/solver_check.mjs (prueba diaria) y tool/solver_mechanic.mjs (mecánico): bajar el
// reproductor público de YouTube y probar un solver de yt-dlp/ejs contra él.
import vm from 'node:vm';

// Igual que _workerBridge en lib/features/yt_music/data/webview_ejs_solver.dart.
const BRIDGE = `
var meriyah = lib.meriyah;
var astring = lib.astring;
function require(name) {
  var result = ((lib && lib.lib) || lib)[name];
  if (!result) throw 'Missing library: ' + name;
  return result;
}
if (typeof structuredClone !== 'function') {
  self.structuredClone = function (x) { return JSON.parse(JSON.stringify(x)); };
}
`;

const PROBE = `(function () {
  var kijiJsc = typeof jsc === 'function' ? jsc : jsc.default;
  var output = kijiJsc({ type: 'player', player: PLAYER, requests: [], output_preprocessed: true });
  if (output.type === 'error') return { error: String(output.error) };
  var result = { n: null, sig: null };
  (new Function('_result', output.preprocessed_player))(result);
  if (typeof result.n !== 'function') return { error: 'sin función de n' };
  var inputs = ['rYKKd90cGmViBQaX', 'zyfc6LXJJ_Fc8A16e'];
  var n = inputs.map(function (x) { return String(result.n(x)); });
  var sigIn = '';
  for (var i = 0; i < 107; i++) sigIn += String.fromCharCode(48 + (i % 60));
  var sig = typeof result.sig === 'function' ? String(result.sig(sigIn)) : null;
  return { n: n, nOk: n.every(function (v, i) { return v && v !== inputs[i]; }), sigOk: !!sig && sig !== sigIn };
})()`;

export async function text(url) {
  const response = await fetch(url, { headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' } });
  if (!response.ok) throw new Error(`HTTP ${response.status} en ${url}`);
  return response.text();
}

export function probe(lib, core, player) {
  const context = { console };
  context.self = context;
  vm.createContext(context);
  const started = Date.now();
  try {
    vm.runInContext(`${lib}\n${BRIDGE}\n${core}`, context, { timeout: 60000 });
    context.PLAYER = player;
    const out = vm.runInContext(PROBE, context, { timeout: 120000 });
    const ok = !out.error && out.nOk && out.sigOk;
    return { ok, ms: Date.now() - started, detail: out.error ?? `n ${out.nOk ? 'ok' : 'MAL'}, firma ${out.sigOk ? 'ok' : 'MAL'}` };
  } catch (error) {
    return { ok: false, ms: Date.now() - started, detail: String(error && error.message ? error.message : error).split('\n')[0] };
  }
}

/** El reproductor de hoy: { hash, player }. La misma variante que baja la app (player_script.dart). */
export async function currentPlayer() {
  const iframe = await text('https://www.youtube.com/iframe_api');
  const hash = /player\\?\/([0-9a-f]{8})\\?\//.exec(iframe)?.[1];
  if (!hash) throw new Error('no se encontró el hash del reproductor en iframe_api');
  return { hash, player: await text(`https://www.youtube.com/s/player/${hash}/tv-player-ias.vflset/tv-player-ias.js`) };
}
