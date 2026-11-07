// Derived nouns as if in form — what the which-form question's made-up root gives, for the Swift port to match.
//
//   ios/Packages/SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json
//
// The which-form question (builders/derived.js, derivativeFormQuestion) keeps
// a wrong form only when that form writes a different word for the noun asked.
// To ask a form the root is not used in, it builds a copy of the root that has
// every form: a form the root lacks takes an object and the asked form's bāb.
// This dumps that copy's noun for every root, every form that conjugates, and
// every noun type, so the Swift ConjugationService.derivedNoun(_:asIfInForm:type:)
// can be checked against it.
//
// THE RULES THE FORMAT FOLLOWS
//   · One line per root, in lexicon order; forms in FORM_IDS order, Form IX left
//     out (the question never offers it); noun types in DERIVED_NOUN_TYPE_IDS
//     order. A changed noun is a one-line diff.
//   · Absence is null: a noun the made-up root doesn't have, and every noun of a
//     verb type with no engine.
//   · The copy's bāb is the asked form's, so in principle the noun depends on
//     which form was asked. It never does: the script builds the copy once for
//     each form the root is used in, and stops if any two copies disagree.
//   · rootsHash is the hash of the bundled roots.json, written the way
//     golden-corpus.json writes it, so the Swift test can say "regenerate"
//     instead of failing on a changed root.
//
//   node tools/dump-derived-nouns-as-if-in-form.mjs           write the file
//   node tools/dump-derived-nouns-as-if-in-form.mjs --check   fail if the committed
//                                                             file is not what a
//                                                             fresh dump produces
//
// Used by: a person, after a lexicon or engine change; and --check, before a
// commit that touches either. DerivedNounAsIfInFormTests reads the file.

import { createHash } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { LEXICON } from '../js/lexicon/lexicon-service.js';
import { conjugates, derivedNoun } from '../js/conjugation/conjugation-service.js';
import { FORM_IDS, DEFAULT_BAB, DERIVED_NOUN_TYPE_IDS } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json', import.meta.url));
const ROOTS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/roots.json', import.meta.url));

const J = JSON.stringify;
const ASKED_FORMS = FORM_IDS.filter((f) => conjugates(f));
const tally = { roots: 0, nouns: 0, words: 0, unrecordedWords: 0 };

/**
 * The made-up root, exactly as derivativeFormQuestion builds it when it asks
 * about this root in `formId`.
 *
 * Used by: nounsOf below.
 */
const madeUpRoot = (root, formId) => ({
  ...root,
  forms: Object.fromEntries(FORM_IDS.map(
    (f) => [f, root.forms[f] ?? { trans: true, bab: root.forms[formId]?.bab ?? DEFAULT_BAB }],
  )),
});

/**
 * Every noun the made-up root has, by form then noun type, built from one
 * asked form.
 *
 * Used by: rootLine below.
 */
const nounsOf = (root, formId) => {
  const copy = madeUpRoot(root, formId);
  return Object.fromEntries(ASKED_FORMS.map((f) => [f, Object.fromEntries(
    DERIVED_NOUN_TYPE_IDS.map((type) => [type, derivedNoun(copy, f, type)]),
  )]));
};

/**
 * One root's line. Stops when two asked forms give different nouns.
 *
 * Used by: the file below.
 */
function rootLine(root) {
  const letters = root.root.join('');
  const askedFrom = Object.keys(root.forms);
  if (!askedFrom.length) throw new Error(`${letters}: a root with no form can't be asked about`);
  const lines = askedFrom.map((formId) => J(nounsOf(root, formId)));
  if (new Set(lines).size !== 1) throw new Error(`${letters}: the made-up root's nouns depend on the asked form`);
  const forms = nounsOf(root, askedFrom[0]);
  tally.roots += 1;
  for (const f of ASKED_FORMS) {
    for (const type of DERIVED_NOUN_TYPE_IDS) {
      tally.nouns += 1;
      if (forms[f][type] === null) continue;
      tally.words += 1;
      if (!root.forms[f]) tally.unrecordedWords += 1;
    }
  }
  return J({ root: letters, type: root.type, forms });
}

const rootsHash = `sha256:${createHash('sha256').update(readFileSync(ROOTS_FILE)).digest('hex')}`;
const text = `{\n  "rootsHash": ${J(rootsHash)},\n  "roots": [\n    ${LEXICON.map(rootLine).join(',\n    ')}\n  ]\n}\n`;

console.error(
  `derived-nouns-as-if-in-form.json  ${tally.roots} roots × ${ASKED_FORMS.length} forms × `
  + `${DERIVED_NOUN_TYPE_IDS.length} noun types = ${tally.nouns}\n`
  + `                                  ${tally.words} words (${tally.unrecordedWords} in a form the root `
  + `isn't used in) + ${tally.nouns - tally.words} nulls`,
);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-derived-nouns-as-if-in-form.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
