// Prueba del SOLVER de Kiji (yt-dlp/ejs, assets/solver/) contra el reproductor actual de YouTube.
// La corre la Action diaria del extractor con Node 22 (`node tool/solver_check.mjs`). Usa el mismo
// puente que el Web Worker de la app (webview_ejs_solver.dart: `require` propio y `jsc.default`).
// Si el repo publica un solver nuevo (solver/solver.json), también lo prueba.
// Escribe build/solver_check.json ({ resultado: ok | falla | sin-datos }) y build/solver_check.md.
// No manda nada de nadie: solo baja iframe_api y el reproductor público de YouTube.

import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';

import { currentPlayer, probe } from './solver_probe.mjs';

const lines = ['### Solver (descifrar con WebView: WEB_REMIX, TVHTML5_SIMPLY)'];
const summary = { resultado: 'sin-datos', reproductor: null, solvers: [] };
mkdirSync('build', { recursive: true });

try {
  const { hash, player } = await currentPlayer();
  summary.reproductor = hash;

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
