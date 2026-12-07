// Checks a fills file before the merge reads it: every fill must be shaped as
// the merge reads it, and a bad one stops the run with its root and form named.
//
// A fills file, one per lexicon file (fills/<file>.json):
//
//   { "كتب": { "I": { "bab": "au", "trans": true, "masdar": "كِتَابَة",
//                     "en": { "past": "wrote", "pp": "written", "pres3": "writes", "ing": "writing" } } } }
//
// Whether a fill would override a value the site or our hand supplied is
// checked by the merge, which is where each fact's source is decided.

import { BAB_IDS, FORM_IDS } from '../../js/vocabulary.js';
import { classify } from '../../js/lexicon/lexicon-service.js';
import { lexiconFileOf } from './lexicon-files.mjs';

const FILL_FACTS = ['bab', 'trans', 'masdar', 'en'];
const VOWEL_MARKS = /[ً-ْ]/;
const VOWELLED_WORD = /^[ء-يً-ْٰ]+$/;

/**
 * Throws unless every root in a fills file belongs in that lexicon file and every fill is well formed.
 * Used by: merge.mjs, as it reads each fills file.
 */
export function checkFillFile(lexiconFile, fills) {
  for (const [rootKey, forms] of Object.entries(fills)) {
    const belongsIn = lexiconFileOf(classify([...rootKey]));
    if (belongsIn !== lexiconFile) throw new Error(`fill-check: ${rootKey} is in fills/${lexiconFile}.json but belongs in ${belongsIn}`);
    for (const [formId, fill] of Object.entries(forms)) checkFill(rootKey, formId, fill);
  }
}

/**
 * Throws unless one form's fill is well formed: only known facts, a bāb from the six,
 * a boolean trans, a vowelled maṣdar, and an en with past, pres3 and ing.
 * Bāb and maṣdar are Form I only.
 * Used by: checkFillFile here, test-merge.mjs.
 */
export function checkFill(rootKey, formId, fill) {
  const where = `fill-check: ${rootKey} ${formId}`;
  if (!FORM_IDS.includes(formId)) throw new Error(`${where}: not a form id`);
  const unknown = Object.keys(fill).filter((key) => !FILL_FACTS.includes(key));
  if (unknown.length > 0) throw new Error(`${where}: unknown keys ${unknown.join(', ')}`);
  if (Object.keys(fill).length === 0) throw new Error(`${where}: an empty fill`);
  if ((fill.bab !== undefined || fill.masdar !== undefined) && formId !== 'I') throw new Error(`${where}: bāb and maṣdar are Form I only`);
  if (fill.bab !== undefined && !BAB_IDS.includes(fill.bab)) throw new Error(`${where}: bāb ${fill.bab} is not one of ${BAB_IDS.join(' ')}`);
  if (fill.trans !== undefined && typeof fill.trans !== 'boolean') throw new Error(`${where}: trans must be true or false`);
  if (fill.masdar !== undefined && !(typeof fill.masdar === 'string' && VOWELLED_WORD.test(fill.masdar) && VOWEL_MARKS.test(fill.masdar))) {
    throw new Error(`${where}: maṣdar ${JSON.stringify(fill.masdar)} is not one vowelled Arabic word`);
  }
  if (fill.en !== undefined) checkEn(where, fill.en);
}

function checkEn(where, en) {
  if (typeof en !== 'object' || en === null) throw new Error(`${where}: en must be an object`);
  const unknown = Object.keys(en).filter((key) => !['past', 'pp', 'pres3', 'ing'].includes(key));
  if (unknown.length > 0) throw new Error(`${where}: en has unknown keys ${unknown.join(', ')}`);
  const isWords = (value) => typeof value === 'string' && value.trim() !== '';
  if (!['past', 'pres3', 'ing'].every((part) => isWords(en[part]))) throw new Error(`${where}: en needs past, pres3 and ing`);
  if (en.pp !== undefined && !isWords(en.pp)) throw new Error(`${where}: en.pp, when given, must be words`);
}

/** The letters of an Arabic word without its vowel marks: "كِتَابَة" → "كتابة". */
const skeletonOf = (word) => word.replace(/[ً-ْٰـ]/g, '');

/**
 * Whether a filled maṣdar has the letters of one of the site's unvowelled maṣdars,
 * or null when the site printed none in Arabic.
 *   ("كِتَابَة", [{ arabic: "كتابة" }]) → true      ("كَتْب", [{ arabic: "كتابة" }]) → false
 * Used by: merge-root.mjs, to flag a filled maṣdar the site doesn't print.
 */
export function masdarMatchesHints(masdar, masdarHints) {
  const printed = masdarHints.filter((hint) => hint.arabic !== null).map((hint) => hint.arabic);
  if (printed.length === 0) return null;
  return printed.some((arabic) => skeletonOf(arabic) === skeletonOf(masdar));
}
