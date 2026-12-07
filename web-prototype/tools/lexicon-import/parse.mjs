// Turns the site's data file into clean parsed roots, with nothing guessed.
//
//   node tools/lexicon-import/parse.mjs
//
// Reads the file fetch.mjs downloaded. Writes parsed/roots.json (every root
// with at least one real verb form) and parsed/skipped.json (everything left
// out, each with its reason). Running it twice gives the same files.
//
// A parsed form, with what the site gave and nothing else:
//
//   { headword: 'كَتَبَ', transliteration: 'kataba u',
//     meanings: ['to write, pen, ...', 'to compose, ...'],
//     bab: 'au', babReason: null, otherBabReadings: [],
//     masdarHints: [{ arabic: 'كتابة', transliteration: 'kitāba' }],
//     takesDirectObject: true,          // true or null, never false
//     otherEntries: [] }                 // the same form in a second entry for these letters

import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { FORM_IDS, groupOfVerbType } from '../../js/vocabulary.js';
import { classify } from '../../js/lexicon/lexicon-service.js';
import { babFromSite } from './bab-rule.mjs';
import { masdarHintsOf, meaningsOf, openingOf, plain } from './clean-text.mjs';
import { MANIFEST_PATH, PARSED_DIR, PARSED_ROOTS_PATH, SKIPPED_PATH, sourceDataPath } from './paths.mjs';
import { radicalsOf } from './site-root.mjs';

/** One of the site's verb rows as a parsed form, or null with the reason it isn't one. */
function parseForm(row, verbType) {
  if (!FORM_IDS.includes(row.form)) return { form: null, reason: 'form-above-x' };
  const { isVerb, bracketGroups, italicNotes, senses } = openingOf(row.translation?.text ?? '');
  if (!isVerb) return { form: null, reason: 'not-a-verb' };
  const { meanings, takesDirectObject } = meaningsOf(senses);
  if (meanings.length === 0) return { form: null, reason: 'no-readable-meaning' };

  const form = {
    headword: plain(row.text ?? ''),
    transliteration: plain(row.transliteration ?? ''),
    meanings,
    takesDirectObject,
    otherEntries: [],
  };
  // Only Form I has a bāb and a maṣdar that can't be worked out from its pattern.
  if (row.form === 'I') {
    const { bab, reason = null, otherReadings = [] } = babFromSite(form.transliteration, groupOfVerbType(verbType), italicNotes);
    Object.assign(form, { bab, babReason: reason, otherBabReadings: otherReadings, masdarHints: masdarHintsOf(bracketGroups) });
  }
  return { form, reason: null };
}

const manifest = JSON.parse(readFileSync(MANIFEST_PATH, 'utf8'));
const entries = JSON.parse(readFileSync(sourceDataPath(manifest.sha256), 'utf8'));

const rootsByKey = new Map();
const skipped = [];

for (const entry of entries) {
  // An entry can list two spellings ("دعو / دعي"). The first that is a root of ours is used.
  // The entry's own name comes first: the search spellings write a hamza as a bare alif (سال for سأل).
  const named = (entry.root ?? '').split('/').map((name) => plain(name)).filter((name) => name && !name.includes(' '));
  const spellings = [...named, ...(entry.searchableRoots ?? [])].map((spelling) => ({ spelling, ...radicalsOf(spelling) }));
  const usable = spellings.find((candidate) => candidate.radicals !== null);
  if (!usable) {
    skipped.push({ siteRoot: entry.root, form: null, reason: spellings[0]?.reason ?? 'no-root-spelling' });
    continue;
  }
  const key = usable.radicals.join('');
  const verbType = classify(usable.radicals);

  for (const row of entry.forms ?? []) {
    const { form, reason } = parseForm(row, verbType);
    if (form === null) {
      skipped.push({ siteRoot: entry.root, form: row.form, reason });
      continue;
    }
    if (!rootsByKey.has(key)) {
      rootsByKey.set(key, { root: usable.radicals, type: verbType, siteRoots: [], forms: {} });
    }
    const root = rootsByKey.get(key);
    if (!root.siteRoots.includes(entry.root)) root.siteRoots.push(entry.root);

    const existing = root.forms[row.form];
    if (existing === undefined) {
      root.forms[row.form] = form;
    } else if (JSON.stringify(existing.meanings) !== JSON.stringify(form.meanings)) {
      // Two entries for the same letters both have this form. The first stays; the other is kept beside it.
      existing.otherEntries.push({ siteRoot: entry.root, headword: form.headword, meanings: form.meanings });
    }
  }
}

const roots = [...rootsByKey.values()];
mkdirSync(PARSED_DIR, { recursive: true });
writeFileSync(PARSED_ROOTS_PATH, `${JSON.stringify({
  source: { site: 'hanswehr.app', version: manifest.version, sha256: manifest.sha256 },
  roots,
}, null, 1)}\n`);
writeFileSync(SKIPPED_PATH, `${JSON.stringify(skipped, null, 1)}\n`);

// The summary, so a run can be read at a glance.
const count = (items, keyOf) => items.reduce((totals, item) => {
  const key = keyOf(item);
  totals[key] = (totals[key] ?? 0) + 1;
  return totals;
}, {});
const forms = roots.flatMap((root) => Object.entries(root.forms).map(([id, form]) => ({ id, form, root })));
const formOnes = forms.filter(({ id }) => id === 'I');
console.log(`roots ${roots.length}, verb forms ${forms.length}`);
console.log('roots by type', count(roots, (root) => groupOfVerbType(root.type)));
console.log('forms by id', count(forms, ({ id }) => id));
console.log(`Form I: ${formOnes.length}, bāb read ${formOnes.filter(({ form }) => form.bab !== null).length}`);
console.log('Form I with no bāb, by reason', count(formOnes.filter(({ form }) => form.bab === null), ({ form }) => form.babReason));
console.log(`forms with more than one meaning ${forms.filter(({ form }) => form.meanings.length > 1).length}`);
console.log(`forms known to take a direct object ${forms.filter(({ form }) => form.takesDirectObject === true).length}`);
console.log(`forms with a second entry for the same letters ${forms.filter(({ form }) => form.otherEntries.length > 0).length}`);
console.log('skipped, by reason', count(skipped, (item) => item.reason));
