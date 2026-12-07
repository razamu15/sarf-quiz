// Checks the fill checker, the complete-form rule, and fills flowing through
// the per-root merge.
//
//   node tools/lexicon-import/test-fill.mjs

import assert from 'node:assert/strict';
import { isCompleteForm } from './complete-form.mjs';
import { checkFill, checkFillFile, masdarMatchesHints } from './fill-check.mjs';
import { mergeRoot } from './merge-root.mjs';

let checked = 0;
const same = (actual, expected, what) => {
  assert.deepEqual(actual, expected, what);
  checked += 1;
};
const rejects = (run, pattern, what) => {
  assert.throws(run, pattern, what);
  checked += 1;
};

const writes = { past: 'wrote', pp: 'written', pres3: 'writes', ing: 'writing' };

// --- checkFill -----------------------------------------------------------
checkFill('كتب', 'I', { bab: 'au', trans: true, masdar: 'كِتَابَة', en: writes });
checkFill('كتب', 'II', { trans: false, en: { past: 'made write', pres3: 'makes write', ing: 'making write' } });
checked += 2;
rejects(() => checkFill('كتب', 'I', { bab: 'ua' }), /كتب I: bāb ua is not one of/, 'a bāb outside the six');
rejects(() => checkFill('كتب', 'II', { bab: 'au' }), /كتب II: bāb and maṣdar are Form I only/, 'a bāb on Form II');
rejects(() => checkFill('كتب', 'II', { masdar: 'تَكْتِيب' }), /Form I only/, 'a maṣdar on Form II');
rejects(() => checkFill('كتب', 'I', { trans: 'yes' }), /trans must be true or false/, 'trans as a string');
rejects(() => checkFill('كتب', 'I', { masdar: 'كتابة' }), /not one vowelled Arabic word/, 'an unvowelled maṣdar');
rejects(() => checkFill('كتب', 'I', { masdar: 'kitaba' }), /not one vowelled Arabic word/, 'a transliterated maṣdar');
rejects(() => checkFill('كتب', 'I', { en: { past: 'wrote', pres3: 'writes' } }), /en needs past, pres3 and ing/, 'an en without ing');
rejects(() => checkFill('كتب', 'I', { en: { ...writes, pp: '' } }), /en.pp/, 'an empty pp');
rejects(() => checkFill('كتب', 'I', { gloss: 'x' }), /unknown keys gloss/, 'an unknown fact');
rejects(() => checkFill('كتب', 'I', {}), /an empty fill/, 'an empty fill');
rejects(() => checkFill('كتب', 'XI', { trans: true }), /not a form id/, 'a form above X');
rejects(() => checkFillFile('naqis', { كتب: { I: { trans: true } } }), /كتب is in fills\/naqis.json but belongs in salim/, 'a root in the wrong file');

// --- masdarMatchesHints --------------------------------------------------
same(masdarMatchesHints('كِتَابَة', [{ arabic: null, transliteration: 'katb' }, { arabic: 'كتابة', transliteration: 'kitāba' }]), true, 'the letters match a printed maṣdar');
same(masdarMatchesHints('كَتْب', [{ arabic: 'كتابة', transliteration: 'kitāba' }]), false, 'the letters match none');
same(masdarMatchesHints('كَتْب', [{ arabic: null, transliteration: 'katb' }]), null, 'the site printed none in Arabic');

// --- isCompleteForm ------------------------------------------------------
same(isCompleteForm('I', { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes }), true, 'a full Form I');
same(isCompleteForm('I', { meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes }), false, 'Form I without a bāb');
same(isCompleteForm('II', { meanings: ['to make write'], trans: true }), false, 'no en for an active meaning');
same(isCompleteForm('II', { meanings: ['to be written'], trans: false }), true, 'a "to be" meaning needs no en');
same(isCompleteForm('II', { meanings: ['to make write'], en: writes }), false, 'no trans');

// --- fills through the merge ---------------------------------------------
const siteForm = (meanings, extra = {}) => ({ headword: '', transliteration: '', meanings, firstSense: meanings[0], takesDirectObject: null, otherEntries: [], ...extra });
const siteFormOne = (meanings, extra = {}) => siteForm(meanings, {
  transliteration: 'kataba u', bab: null, babReason: 'no-present-vowel', otherBabReadings: [], masdarHints: [{ arabic: 'كتابة', transliteration: 'kitāba' }], ...extra,
});
const site = { root: ['ك', 'ت', 'ب'], type: 'salim', siteRoots: ['كتب'], forms: { I: siteFormOne(['to write']), II: siteForm(['to make write']) } };
const firstRun = { root: null, rows: [] };
const rowOf = (rows, form, fact) => rows.find((row) => row.form === form && row.fact === fact);
const fills = { I: { bab: 'au', trans: true, masdar: 'كِتَابَة', en: writes }, II: { trans: true, en: writes } };
{
  const { root, rows } = mergeRoot({ site, ours: null, fills, previous: firstRun });
  same(root.forms.I, { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes }, 'every filled fact is written');
  same(rows.filter((row) => ['bab', 'trans', 'masdar', 'en'].includes(row.fact)).every((row) => row.source === 'llm' && row.status === 'unverified'), true,
    'filled facts get llm, unverified rows');
}
{
  const { rows } = mergeRoot({ site, ours: null, fills: { I: { masdar: 'كَتْب' } }, previous: firstRun });
  same(rowOf(rows, 'I', 'masdar'), { root: 'كتب', form: 'I', fact: 'masdar', source: 'llm', status: 'discrepancy', detail: 'fill كَتْب, Hans Wehr prints كتابة' },
    'a filled maṣdar the site doesn\'t print is kept, as a discrepancy naming both');
}
rejects(() => mergeRoot({ site: { ...site, forms: { I: siteFormOne(['to write'], { bab: 'ai' }) } }, ours: null, fills: { I: { bab: 'au' } }, previous: firstRun }),
  /كتب I bab: the fill would override the hans-wehr-rule value "ai"/, 'a fill never overrides the site');
rejects(() => mergeRoot({ site, ours: null, fills: { IV: { trans: true } }, previous: firstRun }), /forms the site doesn't have: IV/, 'a fill for a form the site lacks');
rejects(() => mergeRoot({ site: { ...site, forms: { II: siteForm(['to be written']) } }, ours: null, fills: { II: { en: writes } }, previous: firstRun }),
  /a filled en for "to be written", which needs none/, 'an en for a "to be" meaning');
rejects(() => mergeRoot({ site: null, ours: { root: ['ك', 'ت', 'ب'], type: 'salim', forms: { I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes } } }, fills, previous: firstRun }),
  /not in Hans Wehr; a root only we have takes none/, 'a fill for a root only we have');
{
  // The first run wrote a filled trans; on the next run that value sits in "ours" but its row says llm.
  const ours = { root: ['ك', 'ت', 'ب'], type: 'salim', forms: { II: { meanings: ['to make write'], trans: true } } };
  const previous = { root: null, rows: [{ root: 'كتب', form: 'II', fact: 'trans', source: 'llm', status: 'unverified' }] };
  const { root, rows } = mergeRoot({ site: { ...site, forms: { II: siteForm(['to make write']) } }, ours, fills: { II: { trans: false } }, previous });
  same([root.forms.II.trans, rowOf(rows, 'II', 'trans').source], [false, 'llm'], 'a value an earlier run imported is not relabelled hand');
}
{
  const previousRoot = { root: ['ك', 'ت', 'ب'], type: 'salim', forms: { I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes } } };
  const verifiedBab = { root: 'كتب', form: 'I', fact: 'bab', source: 'llm', status: 'verified' };
  const { root, rows } = mergeRoot({ site, ours: null, fills: { I: { bab: 'ai' } }, previous: { root: previousRoot, rows: [verifiedBab] } });
  same([root.forms.I.bab, rowOf(rows, 'I', 'bab')], ['au', verifiedBab], 'a verified filled bāb wins over a changed fill');
}

console.log(`lexicon-import fill: ${checked} checks passed`);
