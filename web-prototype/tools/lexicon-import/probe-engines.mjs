// Runs every complete merged form through the conjugation service and reports
// the forms the engines cannot serve: a throw, or no citation, or no past table.
//
//   node tools/lexicon-import/probe-engines.mjs
//
// Reads js/lexicon/imported/*.json; writes nothing.

import { readFileSync } from 'node:fs';
import { citation, derivedNoun, fullTable, hasEngine } from '../../js/conjugation/conjugation-service.js';
import { CHART_SHAPES, DERIVED_NOUN_TYPE_IDS } from '../../js/vocabulary.js';
import { isCompleteForm } from './complete-form.mjs';
import { LEXICON_FILE_IDS } from './lexicon-files.mjs';
import { importedRootsPath } from './paths.mjs';

const tally = {};
const examples = {};
const count = (file, what, example) => {
  ((tally[file] ??= {})[what] ??= 0);
  tally[file][what] += 1;
  ((examples[what] ??= []).length < 8) && examples[what].push(example);
};

for (const file of LEXICON_FILE_IDS) {
  for (const root of JSON.parse(readFileSync(importedRootsPath(file), 'utf8'))) {
    for (const [formId, form] of Object.entries(root.forms)) {
      const label = `${root.root.join('')} ${formId}`;
      if (!isCompleteForm(formId, form)) { count(file, 'incomplete', label); continue; }
      if (!hasEngine(root)) { count(file, 'no-engine', label); continue; }
      try {
        const cite = citation(root, formId);
        const tables = CHART_SHAPES.map((shape) => fullTable({ root, formId, ...shape }));
        for (const nounType of DERIVED_NOUN_TYPE_IDS) derivedNoun(root, formId, nounType);
        if (cite === null || cite === undefined) count(file, 'no-citation', label);
        else if (tables.every((table) => table === null)) count(file, 'no-tables', label);
        else count(file, 'ok', label);
      } catch (error) {
        count(file, `throws: ${error.message.replace(/[؀-ۿ]+/g, '_').slice(0, 60)}`, label);
      }
    }
  }
}
console.table(tally);
for (const [what, list] of Object.entries(examples)) if (what !== 'ok' && what !== 'incomplete') console.log(what, '→', list.join(', '));
