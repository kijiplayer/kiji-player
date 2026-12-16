// Prueba del SOLVER de Kiji (yt-dlp/ejs, assets/solver/) contra el reproductor actual de YouTube.
// La corre la Action diaria del extractor con Node 22 (`node tool/solver_check.mjs`). Usa el mismo
// puente que el Web Worker de la app (webview_ejs_solver.dart: `require` propio y `jsc.default`).
// Si el repo publica un solver nuevo (solver/solver.json), también lo prueba.
// Escribe build/solver_check.json ({ resultado: ok | falla | sin-datos }) y build/solver_check.md.
// No manda nada de nadie: solo baja iframe_api y el reproductor público de YouTube.

import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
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

async function text(url) {
  const response = await fetch(url, { headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' } });
  if (!response.ok) throw new Error(`HTTP ${response.status} en ${url}`);
  return response.text();
}

function probe(lib, core, player) {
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

const lines = ['### Solver (descifrar con WebView: WEB_REMIX, TVHTML5_SIMPLY)'];
const summary = { resultado: 'sin-datos', reproductor: null, solvers: [] };
mkdirSync('build', { recursive: true });

try {
  const iframe = await text('https://www.youtube.com/iframe_api');
  const hash = /player\\?\/([0-9a-f]{8})\\?\//.exec(iframe)?.[1];
  if (!hash) throw new Error('no se encontró el hash del reproductor en iframe_api');
  summary.reproductor = hash;
  // La misma variante que baja la app (player_script.dart).
  const player = await text(`https://www.youtube.com/s/player/${hash}/tv-player-ias.vflset/tv-player-ias.js`);

  const candidates = [
    {
      name: 'incluido en la app',
      lib: readFileSync('assets/solver/yt.solver.lib.js', 'utf8'),
      core: readFileSync('assets/solver/yt.solver.core.js', 'utf8'),
    },
  ];
  if (existsSync('solver/solver.json')) {
    const remote = JSON.parse(readFileSync('solver/solver.json', 'utf8'));
    candidates.push({ name: `publicado en el repo (serie ${remote.serial}, ${remote.source})`, lib: remote.lib, core: remote.core });
  }

  lines.push(`Reproductor \`${hash}\` (variante TV).`, '', '| Solver | Resultado |', '|---|---|');
  for (const c of candidates) {
    const r = probe(c.lib, c.core, player);
    summary.solvers.push({ solver: c.name, ...r });
    lines.push(`| ${c.name} | ${r.ok ? '✅' : '❌'} ${r.detail} (${r.ms} ms) |`);
  }
  // La app usa el del repo si es más nuevo y, si falla, vuelve al incluido: alcanza con uno.
  summary.resultado = summary.solvers.some((s) => s.ok) ? 'ok' : 'falla';
} catch (error) {
  // Sin red o YouTube no respondió: no se sabe (no cuenta como falla).
  lines.push(`No se pudo probar: ${String(error && error.message ? error.message : error)}`);
}

lines.push('', `Solver: **${summary.resultado}**`);
writeFileSync('build/solver_check.json', JSON.stringify(summary, null, 2));
writeFileSync('build/solver_check.md', `${lines.join('\n')}\n`);
console.log(lines.join('\n'));
