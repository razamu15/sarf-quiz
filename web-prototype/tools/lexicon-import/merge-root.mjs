// Merges one root: the site's parsed entry, our hand-written one, the fills, and
// what the previous run wrote. Pure: everything comes in as arguments.
//
// A merged form keeps only facts something supplied; a fact nobody supplied is
// not written, and its verification row says `missing`.
//
// One verification row per fact per form:
//
//   { root: 'كتب', form: 'I', fact: 'bab', source: 'hand', status: 'discrepancy',
//     detail: 'ours au, Hans Wehr ai (kataba i)' }

import { FORM_IDS } from '../../js/vocabulary.js';
import { classify } from '../../js/lexicon/lexicon-service.js';
import { needsEn } from './complete-form.mjs';
import { masdarMatchesHints } from './fill-check.mjs';

/** What a row can be about, in the order a form's rows are written. Used by: merge.mjs, test-merge.mjs. */
export const FACT_IDS = ['form', 'bab', 'trans', 'masdar', 'meanings', 'en'];

/**
 * Where a fact came from: copied from the site, worked out from what the site prints,
 * filled by a model, or written by hand. A missing fact has source null.
 * Used by: merge.mjs, to check the rows it reads back.
 */
export const SOURCE_IDS = ['hans-wehr', 'hans-wehr-rule', 'llm', 'hand'];
export const STATUS_IDS = ['unverified', 'verified', 'discrepancy', 'missing'];

/** Facts on our forms that the merge carries over untouched and keeps no rows for. */
const CARRIED_FORM_KEYS = ['faaDrops', 'common', 'manualTables', 'reverso'];
const OUR_FORM_KEYS = ['bab', 'meanings', 'masdar', 'trans', 'en', ...CARRIED_FORM_KEYS];
const OUR_ROOT_KEYS = ['root', 'type', 'note', 'forms'];

/** Sources that mean an earlier run of this import wrote the value, not a person. */
const IMPORTED_SOURCES = ['hans-wehr', 'hans-wehr-rule', 'llm'];

/**
 * The merged root and its rows.
 *
 *   site      the parsed root (shape at the top of parse.mjs), or null when the site lacks it
 *   ours      our hand-written root (shape in js/lexicon/roots.js), or null when it is new
 *   fills     { formId: { bab?, trans?, masdar?, en? } } for this root, or null
 *   previous  { root, rows }: what the last run wrote for this root (root null, rows [] on a first run)
 *
 * Returns { root, rows, droppedForms } where droppedForms are form ids only we had.
 * Used by: merge.mjs, once per root.
 */
export function mergeRoot({ site, ours, fills, previous }) {
  if (site === null && ours === null) throw new Error('merge-root: a root needs the site\'s entry, ours, or both');
  if (ours !== null) checkOurKeys(ours);
  const rootKey = (site ?? ours).root.join('');
  const previousRows = new Map(previous.rows.map((row) => [`${row.form}|${row.fact}`, row]));
  const verifiedRows = new Map([...previousRows].filter(([, row]) => row.status === 'verified'));

  // A form a person added to the imported file because the site's entry could not be read (لعب I). Its
  // `form` row says `hand`, and the merge keeps the form and its rows as they were written.
  const addedByHand = (formId) => site !== null && previousRows.get(`${formId}|form`)?.source === 'hand';
  const formIds = FORM_IDS.filter((id) => id in (site ?? ours).forms || addedByHand(id));
  checkFillsApply(rootKey, site, fills);
  for (const row of verifiedRows.values()) {
    if (!formIds.includes(row.form)) {
      throw new Error(`merge-root: ${rootKey} ${row.form} ${row.fact} is verified, but this merge has no form ${row.form}. `
        + 'Un-verify the row or settle the form by hand before merging.');
    }
  }

  const rows = [];
  const mergedForms = {};
  for (const formId of formIds) {
    const previousForm = previous.root?.forms[formId] ?? null;
    if (addedByHand(formId)) {
      if (previousForm === null) throw new Error(`merge-root: ${rootKey} ${formId} has a hand-made form row, but the previous lexicon has no such form`);
      rows.push(...previous.rows.filter((row) => row.form === formId));
      mergedForms[formId] = structuredClone(previousForm);
      continue;
    }
    // A verified fact keeps its row and the value the previous run wrote; everything else is decided afresh.
    const settle = (fact, decision) => {
      const verified = verifiedRows.get(`${formId}|${fact}`);
      if (verified !== undefined) {
        if (fact !== 'form' && previousForm === null) {
          throw new Error(`merge-root: ${rootKey} ${formId} ${fact} is verified, but the previous lexicon has no such form to keep its value from`);
        }
        return { value: fact === 'form' ? null : previousForm[fact], row: verified };
      }
      if (decision === null) return null;
      return { value: decision.value, row: rowOf(rootKey, formId, fact, decision) };
    };
    // Our value for a fact, unless the previous row says an earlier import wrote it. Once the output is
    // the lexicon the app reads, "ours" holds imported values too, and they must not turn into `hand`.
    // FUTURE FIX, hand edits to imported values: a person who corrects an imported value must also set
    // its row's source to `hand` (or verify it), or the next run decides it afresh.
    const handOf = (fact, value) => (IMPORTED_SOURCES.includes(previousRows.get(`${formId}|${fact}`)?.source) ? undefined : value);
    const decide = site === null ? decideOurs : decideFromSite;
    const { settled, form } = decide({
      formId, settle, handOf, where: `${rootKey} ${formId}`, siteForm: site?.forms[formId], ours, fill: fills?.[formId] ?? null,
    });
    for (const fact of FACT_IDS) if (settled[fact]) rows.push(settled[fact].row);
    // The mark comes from the imported file or from our hand-written root; to unmark a verb, take it out of both.
    put(form, 'common', previousForm?.common ?? ours?.forms[formId]?.common);
    mergedForms[formId] = form;
  }

  if (site === null) return { root: { ...structuredClone(ours), forms: mergedForms }, rows, droppedForms: [] };
  const root = { root: site.root, type: classify(site.root) };
  if (ours?.note !== undefined) root.note = ours.note;
  root.forms = mergedForms;
  const droppedForms = ours === null ? [] : FORM_IDS.filter((id) => id in ours.forms && !formIds.includes(id));
  return { root, rows, droppedForms };
}

/** One form of a root the site has. Facts follow the order of precedence the owner set for each. */
function decideFromSite({ formId, settle, handOf, where, siteForm, ours, fill }) {
  const ourForm = ours?.forms[formId] ?? null;
  const settled = { form: settle('form', supplied(true, 'hans-wehr')) };

  const otherEntryNotes = siteForm.otherEntries.map((other) => `Hans Wehr's entry ${other.siteRoot} also has this form: "${other.meanings[0]}"`);
  settled.meanings = settle('meanings', supplied(siteForm.meanings, 'hans-wehr', otherEntryNotes));
  const meanings = settled.meanings.value;

  if (formId === 'I') {
    const handBab = handOf('bab', ours?.forms.I?.bab);
    const babNotes = [];
    if (handBab !== undefined && siteForm.bab !== null && handBab !== siteForm.bab) {
      babNotes.push(`ours ${handBab}, Hans Wehr ${siteForm.bab} (${siteForm.transliteration})`);
    }
    if (siteForm.otherBabReadings.length > 0) {
      babNotes.push(`Hans Wehr also prints ${siteForm.otherBabReadings.join(', ')} (${siteForm.transliteration})`);
    }
    settled.bab = settle('bab', firstSupplied(`${where} bab`, [
      [handBab, 'hand'], [siteForm.bab ?? undefined, 'hans-wehr-rule'], [fill?.bab, 'llm'],
    ], babNotes));
    // The site's maṣdars are unvowelled, so they are never written; only ours or a fill. A filled
    // one whose letters match none the site prints is flagged.
    const masdarNotes = fill?.masdar !== undefined && masdarMatchesHints(fill.masdar, siteForm.masdarHints) === false
      ? [`fill ${fill.masdar}, Hans Wehr prints ${siteForm.masdarHints.map((hint) => hint.arabic).filter((arabic) => arabic !== null).join(', ')}`] : [];
    settled.masdar = settle('masdar', firstSupplied(`${where} masdar`, [[handOf('masdar', ours?.forms.I?.masdar), 'hand'], [fill?.masdar, 'llm']], masdarNotes));
  }

  const handTrans = handOf('trans', ourForm?.trans);
  const transNotes = siteForm.takesDirectObject === true && handTrans === false
    ? ['ours intransitive, Hans Wehr shows a direct object'] : [];
  // The site's silence is not "intransitive", so the site only ever supplies true.
  settled.trans = settle('trans', firstSupplied(`${where} trans`, [
    [handTrans, 'hand'], [siteForm.takesDirectObject === true ? true : undefined, 'hans-wehr-rule'], [fill?.trans, 'llm'],
  ], transNotes));

  // Our `en` conjugates our old first meaning; it only fits if that meaning is still first.
  const handEn = ourForm !== null && ourForm.meanings[0] === meanings[0] ? handOf('en', ourForm.en) : undefined;
  if (!needsEn(meanings) && fill?.en !== undefined) throw new Error(`merge-root: ${where}: a filled en for "${meanings[0]}", which needs none`);
  settled.en = settle('en', needsEn(meanings) ? firstSupplied(`${where} en`, [[handEn, 'hand'], [fill?.en, 'llm']]) : null);

  const form = {};
  put(form, 'bab', settled.bab?.value);
  put(form, 'faaDrops', ourForm?.faaDrops);
  put(form, 'meanings', meanings);
  // A mazīd maṣdar of ours (تَسْمِيَة on سمو II) is carried like faaDrops; only Form I's is a tracked fact.
  put(form, 'masdar', formId === 'I' ? settled.masdar.value : ourForm?.masdar);
  put(form, 'trans', settled.trans.value);
  put(form, 'en', settled.en?.value);
  put(form, 'manualTables', ourForm?.manualTables);
  put(form, 'reverso', ourForm?.reverso);
  return { settled, form };
}

/** One form of a root only we have. It is kept as written; every fact is ours. */
function decideOurs({ formId, settle, ours }) {
  const ourForm = ours.forms[formId];
  const handFact = (value) => firstSupplied(null, [[value, 'hand']]);
  const settled = { form: settle('form', supplied(true, 'hand', ['not in Hans Wehr'])) };
  settled.meanings = settle('meanings', handFact(ourForm.meanings));
  if (formId === 'I') {
    settled.bab = settle('bab', handFact(ourForm.bab));
    settled.masdar = settle('masdar', handFact(ourForm.masdar));
  }
  settled.trans = settle('trans', handFact(ourForm.trans));
  settled.en = settle('en', needsEn(settled.meanings.value) ? handFact(ourForm.en) : null);

  // Our key order is kept; only a verified fact can change a value, back to what the previous run wrote.
  const form = structuredClone(ourForm);
  for (const fact of FACT_IDS.filter((id) => id !== 'form')) {
    if (settled[fact] && settled[fact].row.status === 'verified') {
      if (settled[fact].value === undefined) delete form[fact];
      else form[fact] = settled[fact].value;
    }
  }
  return { settled, form };
}

/** A decision: the value and where it came from, plus any disagreement worth a row's detail. */
const supplied = (value, source, notes = []) => ({ value, source, notes });

/**
 * The first [value, source] pair with a value, or a decision with no value and source null.
 * A fill is last in line; one given where an earlier source already has a value stops the run.
 */
function firstSupplied(where, candidates, notes = []) {
  const found = candidates.find(([value]) => value !== undefined);
  const fill = candidates.find(([, source]) => source === 'llm');
  if (fill !== undefined && fill[0] !== undefined && found[1] !== 'llm') {
    throw new Error(`merge-root: ${where}: the fill would override the ${found[1]} value ${JSON.stringify(found[0])}`);
  }
  return found ? supplied(found[0], found[1], notes) : supplied(undefined, null, notes);
}

/** Fills only apply to forms the site has; a fill with nowhere to go stops the run. */
function checkFillsApply(rootKey, site, fills) {
  if (fills === null) return;
  if (site === null) throw new Error(`merge-root: ${rootKey} has fills but is not in Hans Wehr; a root only we have takes none`);
  const strays = Object.keys(fills).filter((formId) => !(formId in site.forms));
  if (strays.length > 0) throw new Error(`merge-root: ${rootKey} has fills for forms the site doesn't have: ${strays.join(', ')}`);
}

function rowOf(rootKey, formId, fact, { source, notes }) {
  let status = 'unverified';
  if (notes.length > 0) status = 'discrepancy';
  if (source === null) status = 'missing';
  const row = { root: rootKey, form: formId, fact, source, status };
  if (notes.length > 0) row.detail = notes.join('; ');
  return row;
}

const put = (form, key, value) => {
  if (value !== undefined) form[key] = value;
};

/** A key on our root the merge doesn't know would be lost without a word, so it stops instead. */
function checkOurKeys(ours) {
  const rootKey = ours.root.join('');
  const unknownRootKeys = Object.keys(ours).filter((key) => !OUR_ROOT_KEYS.includes(key));
  if (unknownRootKeys.length > 0) throw new Error(`merge-root: ${rootKey} has keys the merge doesn't know: ${unknownRootKeys.join(', ')}`);
  for (const [formId, form] of Object.entries(ours.forms)) {
    const unknown = Object.keys(form).filter((key) => !OUR_FORM_KEYS.includes(key));
    if (unknown.length > 0) throw new Error(`merge-root: ${rootKey} ${formId} has keys the merge doesn't know: ${unknown.join(', ')}`);
  }
}
