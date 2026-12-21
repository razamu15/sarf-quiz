// Merges the parsed site roots, our hand-written lexicon and the fills into the
// imported lexicon and its verification rows, then prints a report.
//
//   node tools/lexicon-import/merge.mjs
//
// Writes js/lexicon/imported/<file>.json and js/lexicon/verification/<file>.json,
// one each per lexicon file, plus merged/report.json. It reads the previous
// run's files from the same place, so a verified row and its value, a form added
// by hand and a `common` mark survive a re-run. The hand-written js/lexicon/roots/*.js are read and never written. Running it twice gives the same files. Fails loudly on a written root
// in the wrong file, a root in two files, or a bāb outside Form I.

import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { FORM_IDS } from '../../js/vocabulary.js';
import { LEXICON, checkCommonMark, checkMeanings, classify } from '../../js/lexicon/lexicon-service.js';
import { LEXICON_FILE_IDS, lexiconFileOf } from './lexicon-files.mjs';
import { isCompleteForm } from './complete-form.mjs';
import { checkFillFile } from './fill-check.mjs';
import { FACT_IDS, SOURCE_IDS, STATUS_IDS, mergeRoot } from './merge-root.mjs';
import { MERGE_REPORT_PATH, PARSED_ROOTS_PATH, fillPath, importedRootsPath, verificationPath } from './paths.mjs';
import { radicalsOf } from './site-root.mjs';

const readJsonIfThere = (path) => (existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : null);

if (!existsSync(PARSED_ROOTS_PATH)) throw new Error(`merge: ${PARSED_ROOTS_PATH} is missing; run fetch.mjs then parse.mjs`);
const parsed = JSON.parse(readFileSync(PARSED_ROOTS_PATH, 'utf8'));
const siteByKey = new Map(parsed.roots.map((root) => [root.root.join(''), root]));
const oursByKey = new Map(LEXICON.map((root) => [root.root.join(''), root]));

// --- Read the fills and the previous run, checking each at the door ------
const fillsByKey = new Map();
const previousRootsByKey = new Map();
const previousRowsByKey = new Map();
for (const file of LEXICON_FILE_IDS) {
  const fills = readJsonIfThere(fillPath(file)) ?? {};
  checkFillFile(file, fills);
  for (const [rootKey, forms] of Object.entries(fills)) {
    if (!siteByKey.has(rootKey)) throw new Error(`merge: fills/${file}.json has ${rootKey}, which is not in Hans Wehr`);
    fillsByKey.set(rootKey, forms);
  }
  for (const root of readJsonIfThere(importedRootsPath(file)) ?? []) previousRootsByKey.set(root.root.join(''), root);
  for (const row of readJsonIfThere(verificationPath(file)) ?? []) {
    checkRow(row);
    if (!previousRowsByKey.has(row.root)) previousRowsByKey.set(row.root, []);
    previousRowsByKey.get(row.root).push(row);
  }
}

// --- Merge, root by root ---------------------------------------------------
// Each file lists our roots first, in their current order, then the site's new ones in the site's order.
const orderedKeys = [...oursByKey.keys(), ...[...siteByKey.keys()].filter((key) => !oursByKey.has(key))];
const byFile = Object.fromEntries(LEXICON_FILE_IDS.map((file) => [file, { roots: [], rows: [] }]));
const droppedForms = [];
const rootsOnlyOurs = [];
for (const rootKey of orderedKeys) {
  const site = siteByKey.get(rootKey) ?? null;
  const ours = oursByKey.get(rootKey) ?? null;
  const merged = mergeRoot({
    site,
    ours,
    fills: fillsByKey.get(rootKey) ?? null,
    previous: { root: previousRootsByKey.get(rootKey) ?? null, rows: previousRowsByKey.get(rootKey) ?? [] },
  });
  const file = lexiconFileOf(merged.root.type);
  byFile[file].roots.push(merged.root);
  byFile[file].rows.push(...merged.rows);
  droppedForms.push(...merged.droppedForms.map((formId) => `${rootKey} ${formId}`));
  if (site === null) rootsOnlyOurs.push(rootKey);
}

// --- What every written file must hold -------------------------------------
const fileOfWrittenKey = new Map();
for (const [file, { roots }] of Object.entries(byFile)) {
  for (const root of roots) {
    const rootKey = root.root.join('');
    if (fileOfWrittenKey.has(rootKey)) throw new Error(`merge: ${rootKey} is written to both ${fileOfWrittenKey.get(rootKey)} and ${file}`);
    fileOfWrittenKey.set(rootKey, file);
    if (root.type !== classify(root.root)) throw new Error(`merge: ${rootKey} says type ${root.type}, its radicals say ${classify(root.root)}`);
    if (lexiconFileOf(classify(root.root)) !== file) throw new Error(`merge: ${rootKey} is in ${file} but classifies to ${lexiconFileOf(classify(root.root))}`);
    for (const [formId, form] of Object.entries(root.forms)) {
      if ('bab' in form && formId !== 'I') throw new Error(`merge: ${rootKey} ${formId} has a bāb; only Form I has one`);
      checkMeanings(rootKey, formId, form.meanings);
      checkCommonMark(rootKey, formId, form.common);
    }
  }
}
const rowId = (row) => `${row.root}|${row.form}|${row.fact}`;
const writtenRows = new Map(Object.values(byFile).flatMap(({ rows }) => rows).map((row) => [rowId(row), row]));
for (const row of [...previousRowsByKey.values()].flat().filter((previous) => previous.status === 'verified')) {
  if (JSON.stringify(writtenRows.get(rowId(row))) !== JSON.stringify(row)) {
    throw new Error(`merge: the verified row ${rowId(row)} would be lost or changed`);
  }
}

// --- Write -----------------------------------------------------------------
const writeFile = (path, text) => {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, text);
};
for (const [file, { roots, rows }] of Object.entries(byFile)) {
  writeFile(importedRootsPath(file), rootsText(roots));
  // One row a line, so a row can be found and ticked by hand.
  writeFile(verificationPath(file), `[\n${rows.map((row) => JSON.stringify(row)).join(',\n')}\n]\n`);
}

// --- Report ------------------------------------------------------------------
const files = Object.fromEntries(Object.entries(byFile).map(([file, { roots }]) => {
  const forms = roots.flatMap((root) => Object.entries(root.forms));
  const complete = forms.filter(([formId, form]) => isCompleteForm(formId, form)).length;
  return [file, { roots: roots.length, forms: forms.length, complete, incomplete: forms.length - complete }];
}));
const rows = {};
for (const row of writtenRows.values()) {
  rows[row.fact] ??= {};
  rows[row.fact][row.source] ??= {};
  rows[row.fact][row.source][row.status] = (rows[row.fact][row.source][row.status] ?? 0) + 1;
}
// A root only we have may be on the site under another spelling: named by an entry that the parse
// filed elsewhere, or written with the other weak letter last (our وصي, the site's وصو). Listed for a
// person to settle; the merge keeps both and remaps nothing.
const spellingOf = (name) => radicalsOf(name.trim()).radicals?.join('') ?? null;
const otherWeakLast = (key) => ({ و: `${key.slice(0, 2)}ي`, ي: `${key.slice(0, 2)}و` })[key[2]] ?? null;
const rootsOnlyOursPossiblyOnSite = rootsOnlyOurs.flatMap((ourKey) => parsed.roots
  .filter((site) => site.siteRoots.flatMap((name) => name.split('/')).map(spellingOf).includes(spellingOf(ourKey))
    || site.root.join('') === otherWeakLast(ourKey))
  .map((site) => `${ourKey} → ${site.root.join('')} (${site.siteRoots.join(', ')})`));
const report = { source: parsed.source, files, rows, droppedForms, rootsOnlyOurs, rootsOnlyOursPossiblyOnSite };
writeFile(MERGE_REPORT_PATH, `${JSON.stringify(report, null, 1)}\n`);

console.log('complete forms: see isCompleteForm in complete-form.mjs');
console.log('file      roots  forms  complete  incomplete');
for (const [file, counts] of Object.entries(files)) {
  console.log(`${file.padEnd(8)} ${String(counts.roots).padStart(6)} ${String(counts.forms).padStart(6)} ${String(counts.complete).padStart(9)} ${String(counts.incomplete).padStart(11)}`);
}
console.log('\nrows: fact / source / status');
for (const fact of FACT_IDS) {
  for (const [source, statuses] of Object.entries(rows[fact] ?? {})) {
    console.log(`  ${fact.padEnd(8)} ${source.padEnd(14)} ${Object.entries(statuses).map(([status, n]) => `${status} ${n}`).join(', ')}`);
  }
}
console.log(`\nforms only we had, dropped: ${droppedForms.length}\n  ${droppedForms.join('\n  ')}`);
console.log(`\nroots only we have, kept: ${rootsOnlyOurs.length}\n  ${rootsOnlyOurs.join('\n  ')}`);
console.log(`\nof those, possibly on the site under another spelling: ${rootsOnlyOursPossiblyOnSite.length}\n  ${rootsOnlyOursPossiblyOnSite.join('\n  ')}`);

/** The roots file's text: one form a line, so a changed fact is one changed line. */
function rootsText(roots) {
  const rootText = (root) => {
    const { forms, ...rest } = root;
    const formLines = Object.entries(forms).map(([formId, form]) => `   ${JSON.stringify(formId)}:${JSON.stringify(form)}`);
    return ` ${JSON.stringify(rest).slice(0, -1)},"forms":{\n${formLines.join(',\n')}\n }}`;
  };
  return `[\n${roots.map(rootText).join(',\n')}\n]\n`;
}

/** A row read back from the previous run must use the known facts, sources and statuses. */
function checkRow(row) {
  const fine = FACT_IDS.includes(row.fact) && FORM_IDS.includes(row.form)
    && (row.source === null || SOURCE_IDS.includes(row.source)) && STATUS_IDS.includes(row.status);
  if (!fine) throw new Error(`merge: a previous verification row is not shaped as expected: ${JSON.stringify(row)}`);
}
