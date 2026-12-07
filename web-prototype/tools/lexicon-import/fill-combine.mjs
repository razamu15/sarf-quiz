// Joins the parts the fill agents wrote into the one fills file per lexicon file.
//
//   node tools/lexicon-import/fill-combine.mjs [--check-only]
//
// --check-only checks every part and writes nothing.
//
// A part is fills/batches/parts/<lexiconFile>.<anything>.json, in the fills shape:
//   { "<root>": { "<formId>": { bab?, trans?, masdar?, en? } } }
// Every part is checked on its own first, so a fault names the part it is in.

import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { checkFillFile } from './fill-check.mjs';
import { LEXICON_FILE_IDS } from './lexicon-files.mjs';
import { FILL_PARTS_DIR, fillPath } from './paths.mjs';

/**
 * One fills object from several parts. Two parts may fill different facts of a
 * form; the same fact twice with different values stops the run.
 * Used by: this script only.
 */
function combinedFills(parts) {
  const combined = {};
  for (const { name, fills } of parts) {
    for (const [rootKey, forms] of Object.entries(fills)) {
      for (const [formId, fill] of Object.entries(forms)) {
        const target = ((combined[rootKey] ??= {})[formId] ??= {});
        for (const [fact, value] of Object.entries(fill)) {
          if (fact in target && JSON.stringify(target[fact]) !== JSON.stringify(value)) {
            throw new Error(`${name}: ${rootKey} ${formId} ${fact} is filled twice with different values`);
          }
          target[fact] = value;
        }
      }
    }
  }
  return combined;
}

const checkOnly = process.argv.includes('--check-only');
const partNames = readdirSync(FILL_PARTS_DIR).filter((name) => name.endsWith('.json')).sort();
for (const lexiconFile of LEXICON_FILE_IDS) {
  const parts = partNames
    .filter((name) => name.startsWith(`${lexiconFile}.`))
    .map((name) => ({ name, fills: JSON.parse(readFileSync(FILL_PARTS_DIR + name, 'utf8')) }));
  if (parts.length === 0) continue;
  for (const { name, fills } of parts) {
    try {
      checkFillFile(lexiconFile, fills);
    } catch (error) {
      throw new Error(`${name}: ${error.message}`);
    }
  }
  const combined = combinedFills(parts);
  if (!checkOnly) writeFileSync(fillPath(lexiconFile), `${JSON.stringify(combined, null, 1)}\n`);
  const forms = Object.values(combined).reduce((count, formsOfRoot) => count + Object.keys(formsOfRoot).length, 0);
  console.log(`${lexiconFile}: ${parts.length} parts, ${Object.keys(combined).length} roots, ${forms} forms`);
}
