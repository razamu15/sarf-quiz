// Writes docs/max/MAP.md: every Swift file, one line each, by layer, in reading order.
//
//   node ios/tools/map.mjs          (from the repo root)
//
// Each line is the file's own opening comment, so the map cannot drift from the code.
// A file over 400 lines is marked, because the house rules cap files there.
//
// Used by: the merge into max, after every sprint unit.

import { readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO = fileURLToPath(new URL('../../', import.meta.url));
const OUT = join(REPO, 'docs/max/MAP.md');
const LINE_CAP = 400;

// The layers, in the order a reader meets them. Inside a layer, the listed folders come first, in this order,
// then any other folder alphabetically.
const LAYERS = [
  { title: 'SarfCore — morphology', root: 'ios/Packages/SarfCore/Sources/SarfCore',
    folders: ['Models', 'Text', 'Lexicon', 'Grammar', 'Conjugation', 'Conjugation/Corpus', 'Conjugation/Engines'] },
  { title: 'SarfQuiz — quiz rules and their wording', root: 'ios/Packages/SarfQuiz/Sources/SarfQuiz',
    folders: ['Models', 'Glossary'] },
  { title: 'SarfTips — the tip each mistake gets', root: 'ios/Packages/SarfTips/Sources/SarfTips', folders: [] },
  { title: 'Awzan — the app', root: 'ios/Awzan',
    folders: ['DesignSystem/Tokens', 'DesignSystem', 'DesignSystem/Components', 'DesignSystem/Gallery',
              'Services/Settings', 'App', 'Features/Tables', 'Features/Practice', 'Features/Quiz',
              'Features/Results', 'Features/Home', 'Features/More'] },
  { title: 'Tests — SarfCore', root: 'ios/Packages/SarfCore/Tests', folders: [] },
  { title: 'Tests — SarfQuiz', root: 'ios/Packages/SarfQuiz/Tests', folders: [] },
  { title: 'Tests — SarfTips', root: 'ios/Packages/SarfTips/Tests', folders: [] },
  { title: 'Tests — Awzan', root: 'ios/AwzanTests', folders: [] },
];

const SKIP = new Set(['.build', 'DerivedData', '.swiftpm', 'Resources']);

/** Every folder under `dir` (itself included) that holds a Swift file, keyed by its path from `root`. */
function swiftFolders(root) {
  const found = new Map();
  const walk = (dir) => {
    const files = [];
    for (const name of readdirSync(dir)) {
      if (SKIP.has(name)) continue;
      const path = join(dir, name);
      if (statSync(path).isDirectory()) walk(path);
      else if (name.endsWith('.swift')) files.push(name);
    }
    if (files.length) found.set(relative(root, dir) || '.', files.sort());
  };
  walk(root);
  return found;
}

/** The file's opening `//` comment, joined into one line; null when it has none. */
function openingComment(path) {
  const lines = readFileSync(path, 'utf8').split('\n');
  const comment = [];
  for (const line of lines) {
    if (!line.startsWith('//')) break;
    const text = line.replace(/^\/\/\s?/, '').trim();
    if (!text) break;
    comment.push(text);
  }
  return comment.length ? comment.join(' ') : null;
}

function folderOrder(preferred, folders) {
  const rank = (folder) => {
    const i = preferred.indexOf(folder);
    return i === -1 ? preferred.length : i;
  };
  return [...folders].sort((a, b) => rank(a) - rank(b) || a.localeCompare(b));
}

const out = [
  '# Map',
  '',
  'Every Swift file, one line each, by layer, in reading order. Each line is the file\'s own opening comment.',
  `Written by \`node ios/tools/map.mjs\`; do not edit by hand. ⚠ marks a file over ${LINE_CAP} lines.`,
  '',
];

let total = 0;
for (const layer of LAYERS) {
  const root = join(REPO, layer.root);
  const folders = swiftFolders(root);
  if (!folders.size) continue;
  out.push(`## ${layer.title}`, '', `\`${layer.root}/\``, '');
  for (const folder of folderOrder(layer.folders, folders.keys())) {
    out.push(`**${folder === '.' ? '(top level)' : folder + '/'}**`, '');
    for (const name of folders.get(folder)) {
      const path = join(root, folder, name);
      const text = readFileSync(path, 'utf8');
      const lineCount = text.split('\n').length - (text.endsWith('\n') ? 1 : 0);
      const comment = openingComment(path) ?? '*(no opening comment)*';
      const mark = lineCount > LINE_CAP ? ' ⚠' : '';
      out.push(`- \`${name}\` · ${lineCount}${mark} — ${comment}`);
      total += 1;
    }
    out.push('');
  }
}
out.push(`*${total} files.*`, '');

writeFileSync(OUT, out.join('\n'));
console.log(`wrote ${relative(REPO, OUT)}: ${total} files`);
