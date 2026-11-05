// Meanings dump — every English reading the JS gives, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/meanings.json
//
//   verbMeanings         one line per chart of each root-form: verbMeaning()
//                        for every slot that has a word, with the mood's usual
//                        particle (no particle is asked for by name).
//   derivedNounMeanings  one line per root-form: derivedNounMeaning() for every
//                        derived noun that has a word.
//
// THE RULES THE FORMAT FOLLOWS
//   CHOICE: the dump holds only words that exist, each read with its mood's
//   usual particle, rather than every root-form × chart × slot.
//   · Only words that exist. A chart or a slot with no word (majhūl of an
//     intransitive verb, the amr outside the 2nd person, a verb type with no
//     engine) is left out, so the Swift test can check that the cells here are
//     exactly the cells its own service has.
//   · Absence is null. derivedNounMeaning() says "no sensible English" with ''
//     (a stative's ism mafʿūl); the dump writes null, like every other absence.
//   · Lexicon order, then FORM_IDS, CHART_SHAPES and the slot order of each
//     tense, so a changed reading is a one-line diff.
//
//   node tools/dump-meanings.mjs            write the file
//   node tools/dump-meanings.mjs --check    fail if the committed file is not
//                                           what a fresh dump produces
//
// Used by: a person, after a lexicon, engine or meaning-service change; and
// --check, before a commit that touches any of them. MeaningParityTests reads
// the file.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { LEXICON } from '../js/lexicon/lexicon-service.js';
import { conjugate, derivedNoun } from '../js/conjugation/conjugation-service.js';
import { verbMeaning, derivedNounMeaning } from '../js/meaning-service.js';
import { CHART_SHAPES, FORM_IDS, DERIVED_NOUN_TYPE_IDS, slotsFor } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/meanings.json', import.meta.url));

const J = JSON.stringify;
const tally = { charts: 0, cells: 0, forms: 0, nouns: 0, unsaid: 0 };

/**
 * One chart's readings, slot by slot, or null when the chart has no word.
 *
 * Used by: the verbMeanings list below.
 */
function chartLine(root, formId, shape) {
  const spec = { root, formId, ...shape };
  const meanings = {};
  for (const slot of slotsFor(shape.tense)) {
    if (conjugate(spec, slot) === null) continue;
    const meaning = verbMeaning(spec, slot);
    // verbMeaning() is '' only for a form the root lacks, which has no word.
    if (!meaning) throw new Error(`${root.root.join('')} ${formId} ${J(shape)} ${slot}: no reading`);
    meanings[slot] = meaning;
    tally.cells += 1;
  }
  if (Object.keys(meanings).length === 0) return null;
  tally.charts += 1;
  return J({ root: root.root.join(''), form: formId, chart: shape, meanings });
}

/**
 * One root-form's derived-noun readings, or null when it has no derived noun.
 *
 * Used by: the derivedNounMeanings list below.
 */
function derivedLine(root, formId) {
  const meanings = {};
  for (const nounType of DERIVED_NOUN_TYPE_IDS) {
    if (derivedNoun(root, formId, nounType) === null) continue;
    const meaning = derivedNounMeaning(root, formId, nounType);
    meanings[nounType] = meaning || null;
    tally.nouns += 1;
    if (!meaning) tally.unsaid += 1;
  }
  if (Object.keys(meanings).length === 0) return null;
  tally.forms += 1;
  return J({ root: root.root.join(''), form: formId, meanings });
}

const rootForms = LEXICON.flatMap((root) => FORM_IDS.filter((f) => root.forms[f]).map((formId) => ({ root, formId })));
const verbLines = rootForms.flatMap(({ root, formId }) =>
  CHART_SHAPES.map((shape) => chartLine(root, formId, shape)).filter(Boolean));
const derivedLines = rootForms.map(({ root, formId }) => derivedLine(root, formId)).filter(Boolean);

const text = `{\n  "verbMeanings": [\n    ${verbLines.join(',\n    ')}\n  ],\n`
  + `  "derivedNounMeanings": [\n    ${derivedLines.join(',\n    ')}\n  ]\n}\n`;

console.error(
  `meanings.json  ${tally.cells} verb readings in ${tally.charts} charts\n`
  + `               ${tally.nouns} derived nouns in ${tally.forms} root-forms (${tally.unsaid} with no English)`,
);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-meanings.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
