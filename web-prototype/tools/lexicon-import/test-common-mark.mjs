// Checks that a `common` mark reaches every file it should: the hand-written
// roots into roots.json, and the imported lexicon into lexicon.json.
//
//   node tools/lexicon-import/test-common-mark.mjs
//
// Reads the committed files; run both export scripts first.

import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { LEXICON, checkCommonMark } from '../../js/lexicon/lexicon-service.js';
import { LEXICON_FILE_IDS } from './lexicon-files.mjs';
import { APP_LEXICON_PATH, importedRootsPath } from './paths.mjs';

const ROOTS_JSON_URL = new URL('../../../ios/Packages/SarfCore/Sources/SarfCore/Resources/roots.json', import.meta.url);
const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));

/** The marked forms of a list of roots, as 'كتب I', sorted: the files list roots in different orders. */
const markedForms = (roots) => roots.flatMap((root) => Object.entries(root.forms)
  .filter(([, form]) => 'common' in form)
  .map(([formId, form]) => {
    assert.equal(form.common, true, `${root.root.join('')} ${formId}: a mark is true or left out`);
    return `${root.root.join('')} ${formId}`;
  })).sort();

const handWritten = markedForms(LEXICON);
const imported = markedForms(LEXICON_FILE_IDS.flatMap((file) => readJson(importedRootsPath(file))));

assert.deepEqual(markedForms(readJson(ROOTS_JSON_URL).roots), handWritten, 'roots.json has the hand-written marks');
assert.deepEqual(markedForms(readJson(APP_LEXICON_PATH).roots), imported, 'lexicon.json has the imported marks');
assert.deepEqual(handWritten.filter((form) => !imported.includes(form)), [], 'every hand-written mark is in the imported lexicon');

checkCommonMark('كتب', 'I', undefined);
checkCommonMark('كتب', 'I', true);
for (const wrong of [false, null, 'true', 1]) {
  assert.throws(() => checkCommonMark('كتب', 'I', wrong), /write true or leave it out/, `${wrong} is rejected`);
}

console.log(`common mark: ${handWritten.length} forms in roots.json, ${imported.length} in lexicon.json, all checks passed`);
