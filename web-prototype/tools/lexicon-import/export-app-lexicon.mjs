// Writes the lexicon the iOS app loads: every imported form that is complete
// and that the engines can serve.
//
//   node tools/lexicon-import/export-app-lexicon.mjs            write lexicon.json
//   node tools/lexicon-import/export-app-lexicon.mjs --check    fail if the committed file is stale
//
// Reads js/lexicon/imported, js/lexicon/verification and nouns/. The file has the
// shape of roots.json (which stays the engines' reference set, written by
// tools/export-content.mjs), plus `verified` on each form and, on a Form I that has
// them, `ismAla` (its tool nouns) and `ismZarf` (its place noun, where the rule's is wrong).
// It is generated: never edit it, re-run this and review the diff.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { citation, derivedNoun, fullTable, hasEngine } from '../../js/conjugation/conjugation-service.js';
import { checkCommonMark } from '../../js/lexicon/lexicon-service.js';
import { CHART_SHAPES, DERIVED_NOUN_TYPE_IDS, FORM_IDS } from '../../js/vocabulary.js';
import { isCompleteForm } from './complete-form.mjs';
import { LEXICON_FILE_IDS } from './lexicon-files.mjs';
import { checkPlaceNoun, checkToolNouns } from './check-form-i-nouns.mjs';
import {
  APP_LEXICON_PATH, PLACE_NOUN_EXCEPTIONS_PATH, TOOL_NOUNS_PATH, importedRootsPath, verificationPath,
} from './paths.mjs';

/** The form fields the app reads, in the order they are written. `note` and `reverso` are authoring aids. */
const APP_FORM_FIELDS = ['bab', 'trans', 'masdar', 'faaDrops', 'meanings', 'en', 'common'];

/** Verb types whose engine has no hamza seating. Sound-with-hamza and wāw/yāʾ-first roots are seated. */
const TYPES_THAT_DO_NOT_SEAT_HAMZA = ['mudaaf', 'ajwaf_waw', 'ajwaf_ya', 'naqis_waw', 'naqis_ya'];

/**
 * Why a form is kept out of the app, or null when it goes in.
 *
 *   'incomplete'            a fact the app needs is still missing
 *   'hamza-in-weak-root'    a doubled, hollow or weak-ended root that also has a hamza (ءسس, جيء, رءي); those
 *                           engines write the hamza unseated (ءَسَّسَ for أَسَّسَ), so every word would be misspelt
 *   'no-faa-drops'          a wāw-first Form I verb of bāb ia (وَسِعَ يَسَعُ, وَجِلَ يَوْجَلُ) whose record does not
 *                           say whether the wāw drops in the present; the app's engine builds no present without it
 *   'words-but-no-citation' the engine gives words or nouns but no dictionary line (عوص I, bāb ia);
 *                           a question built on such a form has nothing to name the verb by
 *
 * Used by: this script only.
 */
function heldBackReason(root, formId, form) {
  if (!isCompleteForm(formId, form)) return 'incomplete';
  // FUTURE FIX, hamza seating in the doubled, hollow and weak-ended engines.
  if (root.root.includes('ء') && TYPES_THAT_DO_NOT_SEAT_HAMZA.includes(root.type)) return 'hamza-in-weak-root';
  // FUTURE FIX, faaDrops as a filled fact: the site does not print it, so no imported verb has it yet.
  if (root.type === 'mithal_waw' && formId === 'I' && form.bab === 'ia' && form.faaDrops === undefined) return 'no-faa-drops';
  // A verb type with no engine yet (lafīf) goes in as content in wait, as it does today.
  if (!hasEngine(root)) return null;
  // The service answers '' when it can build neither half of the dictionary line.
  if (citation(root, formId) !== '') return null;
  const hasWord = CHART_SHAPES.some((shape) => Object.values(fullTable({ root, formId, ...shape }) ?? {}).some((word) => word !== null));
  const hasNoun = DERIVED_NOUN_TYPE_IDS.some((nounType) => derivedNoun(root, formId, nounType) !== null);
  return hasWord || hasNoun ? 'words-but-no-citation' : null;
}

/** Throws unless every string is NFC, the form the engines expect. */
function checkNfc(value, where) {
  if (typeof value === 'string' && value !== value.normalize('NFC')) throw new Error(`export-app-lexicon: not NFC: ${where}: ${value}`);
  if (value && typeof value === 'object') Object.values(value).forEach((inner) => checkNfc(inner, where));
}

const toolNouns = JSON.parse(readFileSync(TOOL_NOUNS_PATH, 'utf8'));
const placeNounExceptions = JSON.parse(readFileSync(PLACE_NOUN_EXCEPTIONS_PATH, 'utf8'));
const rootsWithFormI = new Set();

const heldBack = {};
const rootTexts = [];
let formCount = 0;
let verifiedCount = 0;
for (const file of LEXICON_FILE_IDS) {
  const rows = JSON.parse(readFileSync(verificationPath(file), 'utf8'));
  // A form is verified only when every one of its facts is.
  const unverifiedForms = new Set(rows.filter((row) => row.status !== 'verified').map((row) => `${row.root} ${row.form}`));
  for (const root of JSON.parse(readFileSync(importedRootsPath(file), 'utf8'))) {
    const rootKey = root.root.join('');
    const formLines = [];
    for (const formId of FORM_IDS.filter((id) => root.forms[id])) {
      const form = root.forms[formId];
      checkCommonMark(rootKey, formId, form.common);
      const reason = heldBackReason(root, formId, form);
      if (reason !== null) {
        (heldBack[reason] ??= []).push(`${rootKey} ${formId}`);
        continue;
      }
      const record = {};
      for (const field of APP_FORM_FIELDS) if (form[field] !== undefined) record[field] = form[field];
      if (formId === 'I') {
        rootsWithFormI.add(rootKey);
        if (placeNounExceptions[rootKey] !== undefined) record.ismZarf = checkPlaceNoun(rootKey, placeNounExceptions[rootKey]);
        if (toolNouns[rootKey] !== undefined) record.ismAla = checkToolNouns(rootKey, toolNouns[rootKey]);
      }
      record.verified = !unverifiedForms.has(`${rootKey} ${formId}`);
      checkNfc(record, `${rootKey} ${formId}`);
      formLines.push(`      ${JSON.stringify(formId)}:${JSON.stringify(record)}`);
      formCount += 1;
      if (record.verified) verifiedCount += 1;
    }
    // A root with no form left has nothing to show.
    if (formLines.length === 0) {
      (heldBack['root-with-no-form-left'] ??= []).push(rootKey);
      continue;
    }
    rootTexts.push(`    {"root":${JSON.stringify(root.root)},"type":${JSON.stringify(root.type)},"forms":{\n${formLines.join(',\n')}\n    }}`);
  }
}
// A noun of a verb the file leaves out would be lost without a word.
const strayNouns = [...Object.keys(toolNouns), ...Object.keys(placeNounExceptions)].filter((key) => !rootsWithFormI.has(key));
if (strayNouns.length > 0) throw new Error(`export-app-lexicon: nouns of verbs with no Form I in the app: ${strayNouns.join(', ')}`);
const text = `{\n  "roots": [\n${rootTexts.join(',\n')}\n  ]\n}\n`;

if (process.argv.includes('--check')) {
  if (!existsSync(APP_LEXICON_PATH) || readFileSync(APP_LEXICON_PATH, 'utf8') !== text) {
    throw new Error('export-app-lexicon: lexicon.json is stale; run export-app-lexicon.mjs');
  }
  console.log('lexicon.json is current');
} else {
  writeFileSync(APP_LEXICON_PATH, text);
  console.log(`wrote ${APP_LEXICON_PATH}`);
}
console.log(`${rootTexts.length} roots, ${formCount} forms (${verifiedCount} verified), ${(text.length / 1e6).toFixed(1)} MB of text`);
console.log(`tool nouns for ${Object.keys(toolNouns).length} verbs, ${Object.keys(placeNounExceptions).length} place nouns that are not the rule's`);
for (const [reason, list] of Object.entries(heldBack)) console.log(`held back, ${reason}: ${list.length}${list.length <= 12 ? ` (${list.join(', ')})` : ''}`);
