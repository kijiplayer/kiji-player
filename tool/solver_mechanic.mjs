// El mecánico: si el solver de Kiji ya no descifra el reproductor de hoy, busca la última versión
// publicada de yt-dlp/ejs, la prueba y deja un CANDIDATO sin firmar para que lo revise una persona.
// Lo corre .github/workflows/mecanico.yml; también a mano: `node tool/solver_mechanic.mjs [--forzar]`
// (con --forzar sigue aunque el solver actual ande, para ensayar).
//
// Escribe build/mecanico/resultado.json ({ resultado, version, serie, motivo }), build/mecanico/pr.md y,
// si hay arreglo, build/mecanico/solver.json. Nunca firma, une ni publica: Kiji solo acepta un solver
// firmado con la llave del mantenedor (docs/SOLVER.md).

import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';

import { currentPlayer, probe, text } from './solver_probe.mjs';

const OUT = 'build/mecanico';
const force = process.argv.includes('--forzar');
rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });

function finish(resultado, motivo, extra = {}) {
  writeFileSync(`${OUT}/resultado.json`, JSON.stringify({ resultado, motivo, ...extra }, null, 2));
  console.log(`Mecánico: ${resultado}. ${motivo}`);
  process.exit(0);
}

const sha256 = (data) => createHash('sha256').update(data).digest('hex');
const json = (path) => (existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : null);

let hash, player;
try {
  ({ hash, player } = await currentPlayer());
} catch (error) {
  finish('sin-datos', `No se pudo bajar el reproductor de YouTube: ${error.message}`);
}

const published = json('solver/solver.json');
const candidate = json('solver/candidato/solver.json');
const current = [
  { name: 'incluido en la app', lib: readFileSync('assets/solver/yt.solver.lib.js', 'utf8'), core: readFileSync('assets/solver/yt.solver.core.js', 'utf8') },
  ...(published ? [{ name: `publicado (serie ${published.serial})`, lib: published.lib, core: published.core }] : []),
].map((s) => ({ name: s.name, ...probe(s.lib, s.core, player) }));
for (const s of current) console.log(`${s.name}: ${s.ok ? 'ok' : 'falla'} (${s.detail})`);
if (!force && current.some((s) => s.ok)) finish('sano', `El solver descifra el reproductor ${hash}: nada que arreglar.`);

// La última versión publicada de yt-dlp/ejs, con el SHA-256 que da GitHub de cada archivo.
let release;
try {
  const headers = { Accept: 'application/vnd.github+json', 'User-Agent': 'kiji-mecanico' };
  if (process.env.GH_TOKEN) headers.Authorization = `Bearer ${process.env.GH_TOKEN}`;
  const response = await fetch('https://api.github.com/repos/yt-dlp/ejs/releases/latest', { headers });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  release = await response.json();
} catch (error) {
  finish('sin-datos', `No se pudo consultar yt-dlp/ejs: ${error.message}`);
}
const version = String(release.tag_name).replace(/^v/, '');
if (!/^\d+\.\d+\.\d+$/.test(version)) finish('sin-arreglo', 'La última versión de yt-dlp/ejs tiene un número que no se entiende.');
const source = `yt-dlp/ejs ${version}`;
if (!force && [published, candidate].some((s) => s?.source === source)) {
  finish('sin-arreglo', `La última versión (${source}) es la que ya tiene Kiji: hay que esperar a que yt-dlp publique otra.`);
}

async function asset(name) {
  const found = release.assets?.find((a) => a.name === name);
  const prefix = `https://github.com/yt-dlp/ejs/releases/download/${release.tag_name}/`;
  if (!found?.browser_download_url?.startsWith(prefix)) throw new Error(`falta ${name}`);
  const content = await text(found.browser_download_url);
  const sum = sha256(content);
  if (found.digest && found.digest !== `sha256:${sum}`) throw new Error(`${name} no coincide con su SHA-256`);
  return { content: content.replaceAll('\r\n', '\n'), sum };
}

let lib, core;
try {
  [lib, core] = await Promise.all([asset('yt.solver.lib.js'), asset('yt.solver.core.js')]);
} catch (error) {
  finish('sin-datos', `No se pudo bajar ${source}: ${error.message}`);
}
const tried = probe(lib.content, core.content, player);
console.log(`${source}: ${tried.ok ? 'ok' : 'falla'} (${tried.detail})`);
if (!tried.ok) finish('sin-arreglo', `${source} tampoco descifra el reproductor ${hash} (${tried.detail}).`, { version });

const serie = Math.max(1, published?.serial ?? 0, candidate?.serial ?? 0) + 1;
writeFileSync(
  `${OUT}/solver.json`,
  JSON.stringify({ format: 1, serial: serie, source, created: new Date().toISOString().slice(0, 10), lib: lib.content, core: core.content }),
);
const clean = (value) => String(value).replace(/[`|\r\n]/g, ' ').slice(0, 200);
writeFileSync(
  `${OUT}/pr.md`,
  `YouTube cambió su reproductor (\`${hash}\`) y el solver de Kiji dejó de descifrarlo. **${source}** sí puede.

| Solver | Resultado |
|---|---|
${current.map((s) => `| ${clean(s.name)} | ${s.ok ? '✅' : '❌'} ${clean(s.detail)} |`).join('\n')}
| ${source} | ✅ ${clean(tried.detail)} |

**Todavía no está firmado y Kiji no lo usa.** Unir esto sin firmar no cambia nada en las apps.

1. Revisa la versión en https://github.com/yt-dlp/ejs/releases/tag/${release.tag_name} (SHA-256 abajo).
2. En tu PC, dentro del repo: \`git fetch\` y \`git switch mecanico/solver-${version}\`.
3. \`dart run tool/solver_sign.dart accept <ruta de tu llave privada>\` (firma y comprueba).
4. \`git add -A solver\`, \`git commit -m "Solver ${version} firmado"\` y \`git push\`.
5. Une este PR. Las apps lo bajan solas en unas 12 horas (o enseguida, si el suyo falla).

Paso a paso: \`docs/MANTENIMIENTO.md\`.

- \`yt.solver.lib.js\`: \`${lib.sum}\`
- \`yt.solver.core.js\`: \`${core.sum}\`
`,
);
finish('arreglo', `${source} descifra el reproductor ${hash}: candidato con serie ${serie}.`, { version, serie });
