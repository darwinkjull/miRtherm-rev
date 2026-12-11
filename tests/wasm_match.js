// Check that the committed WebAssembly engine (docs/mirtherm_wasm.wasm, used by
// the dashboard) gives the same output as the command line program. It fails
// when the C++ changed but `make wasm` was not run, and it backs up the
// README's claim that both give identical output.
//
// usage: make && node tests/wasm_match.js
'use strict';
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const root = path.join(__dirname, '..');
const mirFile = path.join(__dirname, 'data', 'mir-956-3p.fa');
const utrFiles = [path.join(root, 'docs', 'example_utrs.fasta'), path.join(__dirname, 'data', 'alphabet.fa'),
  path.join(__dirname, 'data', 'edge.fa')];
const temps = [15, 37];

// Same rules as parseFasta / utrRecords in docs/app.js.
function parseFasta(text) {
  const out = [];
  let cur = null;
  for (let line of text.split('\n')) {
    const cr = line.indexOf('\r');
    if (cr >= 0) line = line.slice(0, cr);
    if (line[0] === '>') { cur = { id: line.slice(1), seq: '' }; out.push(cur); }
    else if (cur) cur.seq += line;
  }
  for (const s of out) s.seq = s.seq.toUpperCase().replaceAll('U', 'T').replace(/\s+/g, '');
  return out;
}

// Hand the .wasm bytes over directly: the Emscripten loader would otherwise try
// fetch() on a file path, which newer Node versions reject.
const wasmBinary = fs.readFileSync(path.join(root, 'docs', 'mirtherm_wasm.wasm'));
require(path.join(root, 'docs', 'mirtherm_wasm.js'))({ wasmBinary }).then((m) => {
  const configure = m.cwrap('mt_configure', null, Array(13).fill('number'));
  const header = m.cwrap('mt_header', 'string', []);
  const scan = m.cwrap('mt_scan', 'number', ['string', 'string', 'string']);
  const mir = parseFasta(fs.readFileSync(mirFile, 'utf8'))[0];
  let fail = 0;
  for (const utrFile of utrFiles) {
    const utrs = parseFasta(fs.readFileSync(utrFile, 'utf8'));
    for (const T of temps) {
      // Same defaults as the command line and the dashboard, with -energy -20.
      configure(5, 5, 2, -3, -8, -2, T, -20, -1000, -1000, 0, 0, 0);
      // Assembled the way runAll in docs/app.js builds its output file.
      const blocks = utrs.map((u) => { const p = scan(mir.id, mir.seq, u.seq); return p ? m.UTF8ToString(p) : ''; });
      const wasm = header() + utrs.map((u, i) => u.id + '\n' + blocks[i]).join('\n');
      const cli = execFileSync(path.join(root, 'mirtherm'), [mirFile, utrFile, '-energy', '-20', '-T', String(T)],
        { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
      const name = `${path.basename(utrFile)} at ${T} C`;
      if (wasm === cli) { console.log(`ok    ${name}`); continue; }
      fail = 1;
      const a = cli.split('\n'), b = wasm.split('\n');
      let i = 0;
      while (i < a.length && a[i] === b[i]) i++;
      console.log(`FAIL  ${name}: first difference at line ${i + 1}\n  command line: ${a[i]}\n  wasm:         ${b[i]}`);
    }
  }
  if (fail) console.log('Did the C++ change without `make wasm`?');
  else console.log('all wasm checks passed');
  process.exit(fail);
});
