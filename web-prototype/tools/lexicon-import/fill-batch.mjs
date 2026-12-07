// Lists what the fill has to supply for a run of roots in one lexicon file.
//
//   node tools/lexicon-import/fill-batch.mjs <lexiconFile> [--limit N] [--offset K]
//
// Reads the last merge (merged/roots, merged/verification) and the parsed site
// roots. Counts only roots with at least one missing fact, in file order: the
// batch holds N of them starting at the K-th (all of them when --limit is not
// given). Writes fills/batches/<file>.<offset>.json and prints a summary.
//
// One form in a batch:
//
//   { form: 'I', headword: 'كَتَبَ', transliteration: 'kataba u',
//     quizMeaning: 'to write', firstSense: 'to write, pen, write down',
//     masdarHints: [{ arabic: 'كتابة', transliteration: 'kitāba' }],   // null on forms II–X
//     takesDirectObject: true,                                        // true or null, never false
//     missing: ['masdar', 'en'] }

import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { FORM_IDS } from '../../js/vocabulary.js';
import { LEXICON_FILE_IDS } from './lexicon-files.mjs';
import { PARSED_ROOTS_PATH, fillBatchPath, mergedRootsPath, mergedVerificationPath } from './paths.mjs';

/** The facts a fill can supply, in the order a batch lists them. */
const FILLABLE_FACTS = ['bab', 'trans', 'masdar', 'en'];

/** The command line as { lexiconFile, limit, offset }; limit is null for "every root". */
function argumentsOf(argv) {
  const [lexiconFile, ...flags] = argv;
  if (!LEXICON_FILE_IDS.includes(lexiconFile)) {
    throw new Error(`fill-batch: name a lexicon file, one of ${LEXICON_FILE_IDS.join(' ')}`);
  }
  const numberAfter = (flag) => {
    const at = flags.indexOf(flag);
    if (at === -1) return null;
    const value = Number(flags[at + 1]);
    if (!Number.isInteger(value) || value < 0) throw new Error(`fill-batch: ${flag} needs a whole number`);
    return value;
  };
  return { lexiconFile, limit: numberAfter('--limit'), offset: numberAfter('--offset') ?? 0 };
}

/**
 * The gaps of one lexicon file, root by root, with what the site printed for each gapped form.
 * A root with gaps that is not on the site goes in `notOnSite`; the merge takes no fills for it.
 * Used by: this script.
 */
function gapsOf(mergedRoots, rows, siteByKey) {
  const missingByForm = new Map();
  for (const row of rows) {
    if (row.status !== 'missing' || !FILLABLE_FACTS.includes(row.fact)) continue;
    const key = `${row.root}|${row.form}`;
    if (!missingByForm.has(key)) missingByForm.set(key, []);
    missingByForm.get(key).push(row.fact);
  }
  const roots = [];
  const notOnSite = [];
  for (const merged of mergedRoots) {
    const rootKey = merged.root.join('');
    const gappedIds = FORM_IDS.filter((id) => missingByForm.has(`${rootKey}|${id}`));
    if (gappedIds.length === 0) continue;
    const site = siteByKey.get(rootKey);
    if (site === undefined) {
      notOnSite.push(rootKey);
      continue;
    }
    roots.push({
      root: rootKey,
      forms: gappedIds.map((formId) => {
        const siteForm = site.forms[formId];
        return {
          form: formId,
          headword: siteForm.headword,
          transliteration: siteForm.transliteration,
          quizMeaning: merged.forms[formId].meanings[0],
          firstSense: siteForm.firstSense,
          masdarHints: formId === 'I' ? siteForm.masdarHints : null,
          takesDirectObject: siteForm.takesDirectObject,
          missing: FILLABLE_FACTS.filter((fact) => missingByForm.get(`${rootKey}|${formId}`).includes(fact)),
        };
      }),
    });
  }
  return { roots, notOnSite };
}

const { lexiconFile, limit, offset } = argumentsOf(process.argv.slice(2));
for (const path of [mergedRootsPath(lexiconFile), mergedVerificationPath(lexiconFile), PARSED_ROOTS_PATH]) {
  if (!existsSync(path)) throw new Error(`fill-batch: ${path} is missing; run parse.mjs and merge.mjs first`);
}
const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const siteByKey = new Map(readJson(PARSED_ROOTS_PATH).roots.map((root) => [root.root.join(''), root]));
const { roots, notOnSite } = gapsOf(readJson(mergedRootsPath(lexiconFile)), readJson(mergedVerificationPath(lexiconFile)), siteByKey);

const batchRoots = roots.slice(offset, limit === null ? undefined : offset + limit);
const batch = { lexiconFile, offset, limit, rootsWithGaps: roots.length, roots: batchRoots };
const path = fillBatchPath(lexiconFile, offset);
mkdirSync(dirname(path), { recursive: true });
writeFileSync(path, `${JSON.stringify(batch, null, 1)}\n`);

const forms = batchRoots.flatMap((root) => root.forms);
const count = (fact) => forms.filter((form) => form.missing.includes(fact)).length;
console.log(`${lexiconFile}: ${roots.length} roots have gaps; this batch holds ${batchRoots.length} (from ${offset}), ${forms.length} forms`);
console.log(`missing in this batch: ${FILLABLE_FACTS.map((fact) => `${fact} ${count(fact)}`).join(', ')}`);
if (notOnSite.length > 0) console.log(`roots with gaps that are not on the site, so take no fills: ${notOnSite.join(' ')}`);
console.log(`wrote ${path}`);
