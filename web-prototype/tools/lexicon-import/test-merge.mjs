// Checks the per-root merge: which source wins each fact, when a row is a
// discrepancy, and that a verified row keeps its value.
//
//   node tools/lexicon-import/test-merge.mjs

import assert from 'node:assert/strict';
import { FACT_IDS, mergeRoot } from './merge-root.mjs';

let checked = 0;
const same = (actual, expected, what) => {
  assert.deepEqual(actual, expected, what);
  checked += 1;
};

// A parsed site form, as parse.mjs writes it.
const siteForm = (meanings, extra = {}) => ({
  headword: '', transliteration: '', meanings, takesDirectObject: null, otherEntries: [], ...extra,
});
const siteFormOne = (meanings, extra = {}) => siteForm(meanings, {
  transliteration: 'kataba u', bab: 'au', babReason: null, otherBabReadings: [], masdarHints: [{ arabic: 'كتابة', transliteration: 'kitāba' }], ...extra,
});
const siteRoot = (forms) => ({ root: ['ك', 'ت', 'ب'], type: 'salim', siteRoots: ['كتب'], forms });
const ourRoot = (forms, extra = {}) => ({ root: ['ك', 'ت', 'ب'], type: 'salim', ...extra, forms });
const firstRun = { root: null, rows: [] };
const merge = ({ site = null, ours = null, fills = null, previous = firstRun }) => mergeRoot({ site, ours, fills, previous });
const rowOf = (rows, form, fact) => rows.find((row) => row.form === form && row.fact === fact);

// --- form list and meanings -----------------------------------------------
{
  const { root, rows, droppedForms } = merge({
    site: siteRoot({ I: siteFormOne(['to write']), II: siteForm(['to make write']) }),
    ours: ourRoot({ I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true }, VI: { meanings: ['to write to one another'], trans: false } }),
  });
  same(Object.keys(root.forms), ['I', 'II'], 'the form list is the site\'s');
  same(droppedForms, ['VI'], 'a form only we had is dropped and reported');
  same(rowOf(rows, 'VI', 'form'), undefined, 'a dropped form has no rows');
  same(root.forms.II.meanings, ['to make write'], 'meanings are the site\'s');
  same(rowOf(rows, 'II', 'meanings'), { root: 'كتب', form: 'II', fact: 'meanings', source: 'hans-wehr', status: 'unverified' }, 'meanings row');
  same(rowOf(rows, 'I', 'form').source, 'hans-wehr', 'a site form\'s form row');
  same(root.type, 'salim', 'type comes from classify');
  same(rows.map((row) => `${row.form} ${row.fact}`), [
    'I form', 'I bab', 'I trans', 'I masdar', 'I meanings', 'I en',
    'II form', 'II trans', 'II meanings', 'II en',
  ], 'rows go by form, then by fact; bāb and maṣdar only on Form I');
}
{
  const { rows } = merge({ site: siteRoot({ II: siteForm(['to make write'], { otherEntries: [{ siteRoot: 'كتب', headword: '', meanings: ['to draft'] }] }) }) });
  same(rowOf(rows, 'II', 'meanings').status, 'discrepancy', 'a second site entry with the same form is a discrepancy');
  assert.match(rowOf(rows, 'II', 'meanings').detail, /to draft/);
}

// --- bāb -----------------------------------------------------------------
{
  const { root, rows } = merge({
    site: siteRoot({ I: siteFormOne(['to write'], { bab: 'ai', transliteration: 'kataba i' }) }),
    ours: ourRoot({ I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true } }),
  });
  same(root.forms.I.bab, 'au', 'our hand bāb wins over the site\'s');
  same(rowOf(rows, 'I', 'bab'), {
    root: 'كتب', form: 'I', fact: 'bab', source: 'hand', status: 'discrepancy', detail: 'ours au, Hans Wehr ai (kataba i)',
  }, 'a hand bāb that disagrees with the site is a discrepancy naming both');
}
same(rowOf(merge({ site: siteRoot({ I: siteFormOne(['to write']) }) }).rows, 'I', 'bab'),
  { root: 'كتب', form: 'I', fact: 'bab', source: 'hans-wehr-rule', status: 'unverified' }, 'no hand bāb: the site\'s');
{
  const { root, rows } = merge({ site: siteRoot({ I: siteFormOne(['to write'], { bab: null, babReason: 'no-present-vowel' }) }), fills: { I: { bab: 'ia' } } });
  same([root.forms.I.bab, rowOf(rows, 'I', 'bab').source], ['ia', 'llm'], 'no hand or site bāb: the fill');
}
{
  const { root, rows } = merge({ site: siteRoot({ I: siteFormOne(['to write'], { bab: null, babReason: 'no-present-vowel' }) }) });
  same('bab' in root.forms.I, false, 'no bāb from anywhere: none is written');
  same(rowOf(rows, 'I', 'bab'), { root: 'كتب', form: 'I', fact: 'bab', source: null, status: 'missing' }, 'and the row says missing');
}
{
  const { rows } = merge({ site: siteRoot({ I: siteFormOne(['to pass'], { otherBabReadings: ['a'], transliteration: 'marra u a' }) }) });
  same(rowOf(rows, 'I', 'bab').status, 'discrepancy', 'the site printing a second reading is a discrepancy');
  assert.match(rowOf(rows, 'I', 'bab').detail, /also prints a/);
}

// --- transitivity --------------------------------------------------------
{
  const { root, rows } = merge({
    site: siteRoot({ II: siteForm(['to make write'], { takesDirectObject: true }) }),
    ours: ourRoot({ II: { meanings: ['to make write'], trans: false } }),
  });
  same(root.forms.II.trans, false, 'our hand trans wins');
  same([rowOf(rows, 'II', 'trans').source, rowOf(rows, 'II', 'trans').status], ['hand', 'discrepancy'], 'hand intransitive against a site object');
}
same(merge({ site: siteRoot({ II: siteForm(['to make write'], { takesDirectObject: true }) }) }).root.forms.II.trans, true, 'site object, nothing of ours: true');
{
  const { root, rows } = merge({ site: siteRoot({ II: siteForm(['to make write']) }) });
  same('trans' in root.forms.II, false, 'the site\'s silence never writes false');
  same(rowOf(rows, 'II', 'trans').status, 'missing', 'it is a missing fact');
}
same(rowOf(merge({ site: siteRoot({ II: siteForm(['to make write']) }), fills: { II: { trans: false } } }).rows, 'II', 'trans').source, 'llm', 'a fill supplies false');

// --- maṣdar --------------------------------------------------------------
{
  const { root, rows } = merge({ site: siteRoot({ I: siteFormOne(['to write']) }) });
  same('masdar' in root.forms.I, false, 'the site\'s unvowelled maṣdar is never written');
  same(rowOf(rows, 'I', 'masdar').status, 'missing', 'so the maṣdar is missing');
}
same(merge({ site: siteRoot({ I: siteFormOne(['to write']) }), fills: { I: { masdar: 'كِتَابَة' } } }).root.forms.I.masdar, 'كِتَابَة', 'a filled maṣdar');
assert.throws(() => merge({
  site: siteRoot({ I: siteFormOne(['to write']) }), ours: ourRoot({ I: { bab: 'au', meanings: ['to write'], masdar: 'كَتْب', trans: true } }), fills: { I: { masdar: 'كِتَابَة' } },
}), /كتب I masdar: the fill would override the hand value/, 'a fill never overrides our maṣdar');
checked += 1;

// --- en ------------------------------------------------------------------
const writes = { past: 'wrote', pp: 'written', pres3: 'writes', ing: 'writing' };
{
  const ours = ourRoot({ II: { meanings: ['to make write'], trans: true, en: writes } });
  same(merge({ site: siteRoot({ II: siteForm(['to make write']) }), ours }).root.forms.II.en, writes, 'our en stays when the first meaning is the same');
  const changed = merge({ site: siteRoot({ II: siteForm(['to make write, dictate']) }), ours });
  same('en' in changed.root.forms.II, false, 'our en goes when the first meaning changed');
  same(rowOf(changed.rows, 'II', 'en').status, 'missing', 'and the en is missing');
  const filled = merge({ site: siteRoot({ II: siteForm(['to make write, dictate']) }), ours, fills: { II: { en: writes } } });
  same(rowOf(filled.rows, 'II', 'en').source, 'llm', 'a fill supplies the en of a new first meaning');
}
{
  const { root, rows } = merge({ site: siteRoot({ II: siteForm(['to be written']) }) });
  same(['en' in root.forms.II, rowOf(rows, 'II', 'en')], [false, undefined], 'a "to be" meaning needs no en and gets no row');
}

// --- carried over --------------------------------------------------------
{
  const { root, rows } = merge({
    site: siteRoot({ I: siteFormOne(['to write']), II: siteForm(['to name']) }),
    ours: ourRoot({
      I: { bab: 'ia', faaDrops: false, meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes, manualTables: { Past: { huwa: 'x' } }, reverso: 'https://r' },
      II: { meanings: ['to name'], masdar: 'تَسْمِيَة', trans: true, en: writes },
    }, { note: 'a note' }),
  });
  same(root.note, 'a note', 'the root note is carried');
  same([root.forms.I.faaDrops, root.forms.I.manualTables, root.forms.I.reverso], [false, { Past: { huwa: 'x' } }, 'https://r'], 'faaDrops, manualTables, reverso are carried');
  same(root.forms.II.masdar, 'تَسْمِيَة', 'a mazīd maṣdar of ours is carried');
  same(rowOf(rows, 'II', 'masdar'), undefined, 'and gets no row');
  same(rows.every((row) => FACT_IDS.includes(row.fact)), true, 'carried facts get no rows');
}

// --- a root only we have -------------------------------------------------
{
  const ours = ourRoot({ I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes, reverso: 'https://r' } }, { note: 'n' });
  const { root, rows } = merge({ ours });
  same(root, ours, 'a root only we have is kept whole');
  same(rowOf(rows, 'I', 'form'), { root: 'كتب', form: 'I', fact: 'form', source: 'hand', status: 'discrepancy', detail: 'not in Hans Wehr' }, 'flagged on its form row');
  same(rows.filter((row) => row.fact !== 'form').every((row) => row.source === 'hand' && row.status === 'unverified'), true, 'every other fact is hand');
}

// --- a verified row survives ---------------------------------------------
{
  const site = siteRoot({ I: siteFormOne(['to write, pen'], { bab: 'ai', transliteration: 'kataba i' }) });
  const ours = ourRoot({ I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes } });
  const verifiedMeanings = { root: 'كتب', form: 'I', fact: 'meanings', source: 'hans-wehr', status: 'verified' };
  const verifiedBab = { root: 'كتب', form: 'I', fact: 'bab', source: 'hand', status: 'verified', detail: 'ours au, Hans Wehr ai (kataba i)' };
  const previous = {
    root: { root: ['ك', 'ت', 'ب'], type: 'salim', forms: { I: { bab: 'uu', meanings: ['to write'], trans: true } } },
    rows: [verifiedMeanings, verifiedBab, { root: 'كتب', form: 'I', fact: 'trans', source: 'hand', status: 'discrepancy', detail: 'x' }],
  };
  const { root, rows } = merge({ site, ours, previous });
  same(root.forms.I.meanings, ['to write'], 'verified meanings keep the previous value, not the site\'s');
  same(rowOf(rows, 'I', 'meanings'), verifiedMeanings, 'and the verified row is kept as it was');
  same([root.forms.I.bab, rowOf(rows, 'I', 'bab')], ['uu', verifiedBab], 'a verified bāb keeps its previous value and row');
  same(rowOf(rows, 'I', 'trans'), { root: 'كتب', form: 'I', fact: 'trans', source: 'hand', status: 'unverified' }, 'an unverified row is decided afresh');
  same([root.forms.I.en, rowOf(rows, 'I', 'en').source], [writes, 'hand'], 'en is judged against the kept first meaning');
  assert.throws(() => merge({ site: siteRoot({ II: siteForm(['to make write']) }), previous }), /verified, but this merge has no form I/,
    'a verified fact on a form the merge would drop stops the run');
  checked += 1;
}

// --- the common mark -----------------------------------------------------
{
  const site = siteRoot({ I: siteFormOne(['to write']) });
  const unmarked = { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes };
  const marked = { ...unmarked, common: true };
  same(merge({ site, ours: ourRoot({ I: marked }) }).root.forms.I.common, true, 'our mark is brought over');
  same('common' in merge({ site, ours: ourRoot({ I: unmarked }) }).root.forms.I, false, 'no mark anywhere: none is written');
  const first = merge({ site, previous: { root: ourRoot({ I: marked }), rows: [] } });
  same(first.root.forms.I.common, true, 'a mark made in the imported file survives a merge');
  const second = merge({ site, previous: first });
  same([second.root, second.rows], [first.root, first.rows], 'and a second merge changes nothing');
  same(merge({ ours: ourRoot({ I: unmarked }), previous: { root: ourRoot({ I: marked }), rows: [] } }).root.forms.I.common, true, 'also on a root only we have');
  same(first.rows.some((row) => row.fact === 'common'), false, 'a mark gets no row');
}

// --- a form added by hand ------------------------------------------------
{
  const site = siteRoot({ II: siteForm(['to make write']) });
  const added = { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: writes, common: true };
  const addedRows = FACT_IDS.map((fact) => ({ root: 'كتب', form: 'I', fact, source: 'hand', status: 'unverified' }));
  const { root, rows } = merge({ site, previous: { root: ourRoot({ I: added }), rows: addedRows } });
  same([Object.keys(root.forms), root.forms.I], [['I', 'II'], added], 'a form added by hand is kept as written');
  same(rows.filter((row) => row.form === 'I'), addedRows, 'and so are its rows');
  assert.throws(() => merge({ site, previous: { root: null, rows: addedRows } }), /no such form/, 'a hand-made form row with no form stops the run');
  assert.throws(() => merge({ site, fills: { I: { masdar: 'كَتْب' } }, previous: { root: ourRoot({ I: added }), rows: addedRows } }), /fills for forms/,
    'a fill for a form added by hand stops the run');
  checked += 2;
}

console.log(`lexicon-import merge: ${checked} checks passed`);
