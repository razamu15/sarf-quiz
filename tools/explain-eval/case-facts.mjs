// Turns one engine cell into the plain facts AI Explain is given.
//
// Every value here is read from the web prototype's own engine, lexicon and
// glossary. Nothing is typed by hand, and a fact the engine cannot supply is
// left out of the result instead of being filled in.
//
// A "cell" is {root, formId, tense, voice, mood, slot}: one word of one chart.
// Example: كَتَبَ يَكْتُبُ, Form I, muḍāriʿ, maʿrūf, marfūʿ, 3ms -> يَكْتُبُ.
//
// Used by: cases.mjs (every case it builds).

import { byRoot } from '../../web-prototype/js/lexicon/lexicon-service.js';
import {
  conjugate, conjugates, citation, waznOf, waznOfDerived, derivedNoun,
} from '../../web-prototype/js/conjugation/conjugation-service.js';
import { verbMeaning, derivedNounMeaning } from '../../web-prototype/js/meaning-service.js';
import {
  CHART_SHAPES, SEEGAH_TYPES, slotsFor, groupOfVerbType, DERIVED_NOUN_TYPE_IDS,
} from '../../web-prototype/js/vocabulary.js';
import {
  PRONOUNS, FORM_NAMES, TENSE_NAMES, TENSE_LABELS, VOICE_NAMES, VOICE_LABELS,
  MOOD_NAMES, MOOD_LABELS, ABWAB_LABELS, VERB_TYPE_INFO, NOUN_KIND_LABELS,
} from '../../web-prototype/js/glossary.js';

/** "English · العربية", the one way every label in a case is written. */
const both = (en, ar) => `${en} · ${ar}`;

export const formLabel = (formId) => both(FORM_NAMES[formId].nameEn, FORM_NAMES[formId].name);
export const tenseLabel = (t) => both(TENSE_NAMES[t], TENSE_LABELS[t].ar);
export const voiceLabel = (v) => both(VOICE_NAMES[v], VOICE_LABELS[v].ar);
export const moodLabel = (m) => both(MOOD_NAMES[m], MOOD_LABELS[m].ar);
export const pronounLabel = (slot) => both(PRONOUNS[slot].en, PRONOUNS[slot].ar);
export const nounKindLabel = (k) => both(NOUN_KIND_LABELS[k].en, NOUN_KIND_LABELS[k].ar);

/**
 * Does this word carry no iʿrāb? True for the whole māḍī and amr, and for the
 * muḍāriʿ with nūn al-niswa (يَكْتُبْنَ). Same rule as the parse card's iʿrāb row.
 */
export const isMabni = (tense, slot) => tense !== 'mudari' || SEEGAH_TYPES.mudari[slot] === 'mabni';

/** The iʿrāb state a cell reads as, as a mood key: 'raf' | 'nasb' | 'jazm' | 'mabni'. */
export const iraabKey = (cell) => (isMabni(cell.tense, cell.slot) ? 'mabni' : cell.mood);

/** Look up a root by its letters and fail loudly if the lexicon does not have it. */
export function rootOf(letters) {
  const root = byRoot(letters);
  if (!root) throw new Error(`explain-eval: root ${letters} is not in the lexicon`);
  return root;
}

/** The chart spec of a cell: what conjugate() takes. */
export const specOf = (cell) => ({
  root: cell.root, formId: cell.formId, tense: cell.tense, voice: cell.voice, mood: cell.mood,
});

/** Resolve a hand-picked cell definition against the lexicon and engine. */
export function resolveCell(def) {
  const root = rootOf(def.root);
  const cell = { root, formId: def.formId, tense: def.tense, voice: def.voice, mood: def.mood ?? null, slot: def.slot };
  const word = conjugate(specOf(cell), cell.slot);
  if (!word) throw new Error(`explain-eval: the engine has no word for ${JSON.stringify(def)}`);
  return { cell, word };
}

/** "past, maʿrūf, he" — a cell named in a few words. */
export function cellLabel(cell) {
  const parts = [TENSE_NAMES[cell.tense]];
  if (cell.tense !== 'amr') parts.push(VOICE_NAMES[cell.voice]);
  if (cell.tense === 'mudari') parts.push(MOOD_NAMES[iraabKey(cell)]);
  parts.push(pronounLabel(cell.slot));
  return parts.join(', ');
}

/** Every pronoun slot of the cell's chart that the engine writes, as {slot: word}. */
export function chartWords(cell) {
  const out = {};
  for (const slot of slotsFor(cell.tense)) {
    const w = conjugate(specOf(cell), slot);
    if (w) out[slot] = w;
  }
  return out;
}

/**
 * Every OTHER cell of this root (any form it has) that the engine writes as
 * exactly this word. Example: تَكْتُبُ is also 2ms; يُمَاسُّ is both voices.
 */
export function alsoWrittenAs(cell, word) {
  const out = [];
  for (const formId of Object.keys(cell.root.forms)) {
    if (!conjugates(formId)) continue;
    for (const shape of CHART_SHAPES) {
      for (const slot of slotsFor(shape.tense)) {
        const other = { root: cell.root, formId, ...shape, slot };
        const isSelf = formId === cell.formId && shape.tense === cell.tense
          && shape.voice === cell.voice && shape.mood === cell.mood && slot === cell.slot;
        if (isSelf || conjugate(specOf(other), slot) !== word) continue;
        out.push(formId === cell.formId ? cellLabel(other) : `Form ${formId}, ${cellLabel(other)}`);
      }
    }
  }
  return out;
}

const isHaraka = (ch) => ch >= 'ً' && ch <= 'ْ';

/** Do the two words differ in exactly one code point, and is it a ḥaraka (or shadda) in both? */
export function oneHarakaApart(a, b) {
  const x = [...a];
  const y = [...b];
  if (x.length !== y.length) return false;
  const diffs = x.map((ch, i) => i).filter((i) => x[i] !== y[i]);
  return diffs.length === 1 && isHaraka(x[diffs[0]]) && isHaraka(y[diffs[0]]);
}

/**
 * The engine's own word, from this root and form, that is one ḥaraka away from
 * `word` — the form it is most easily confused with. The cell's own chart is
 * searched first, then the rest in chart order, so the answer is deterministic.
 * Null when there is none.
 *
 * Example: يَنْصُرَ (manṣūb) -> يَنْصُرُ (marfūʿ).
 */
export function closestForm(cell, word) {
  const shapes = [
    { tense: cell.tense, voice: cell.voice, mood: cell.mood },
    ...CHART_SHAPES,
  ];
  for (const shape of shapes) {
    for (const slot of slotsFor(shape.tense)) {
      const other = { root: cell.root, formId: cell.formId, ...shape, slot };
      const w = conjugate(specOf(other), slot);
      if (w && w !== word && oneHarakaApart(w, word)) return { word: w, reading: cellLabel(other) };
    }
  }
  return null;
}

/** A copy of the root that has every form, so a form it lacks can be asked "what would you write?". */
export function probeRoot(root, formId) {
  const usage = root.forms[formId] ?? (formId === 'I' ? null : { trans: true });
  if (!usage) return null;
  return { ...root, forms: { ...root.forms, [formId]: usage } };
}

/** The facts every verb case carries, for one resolved cell. Absent facts are left out. */
export function verbFacts(cell, word) {
  const { root, formId } = cell;
  const usage = root.forms[formId];
  const bab = usage.bab ?? null;
  const facts = {
    rootLetters: root.root.join(' - '),
    verbType: both(VERB_TYPE_INFO[groupOfVerbType(root.type)].en, VERB_TYPE_INFO[groupOfVerbType(root.type)].ar),
    verbTypeId: root.type,
    form: formLabel(formId),
    tense: tenseLabel(cell.tense),
    iraab: moodLabel(iraabKey(cell)),
    pronoun: pronounLabel(cell.slot),
    citation: citation(root, formId),
    gloss: usage.gloss,
    meaning: verbMeaning(specOf(cell), cell.slot),
  };
  if (bab) facts.bab = both(ABWAB_LABELS[bab].name, ABWAB_LABELS[bab].en);
  // The amr has neither voice nor iʿrāb of its own, so voice is left out there.
  if (cell.tense !== 'amr') facts.voice = voiceLabel(cell.voice);
  const wazn = waznOf(specOf(cell), cell.slot, bab ?? undefined);
  if (wazn) facts.wazn = wazn;
  const also = alsoWrittenAs(cell, word);
  if (also.length) facts.alsoWrittenAs = also;
  const near = closestForm(cell, word);
  if (near) facts.closestForm = near;
  for (const key of Object.keys(facts)) if (facts[key] === undefined || facts[key] === '') delete facts[key];
  return facts;
}

/** The facts every derived-noun case carries. */
export function derivedFacts(root, formId, kind, word) {
  const usage = root.forms[formId];
  const bab = usage.bab ?? null;
  const facts = {
    rootLetters: root.root.join(' - '),
    verbType: both(VERB_TYPE_INFO[groupOfVerbType(root.type)].en, VERB_TYPE_INFO[groupOfVerbType(root.type)].ar),
    verbTypeId: root.type,
    form: formLabel(formId),
    derivedKind: nounKindLabel(kind),
    citation: citation(root, formId),
    gloss: usage.gloss,
    meaning: derivedNounMeaning(root, formId, kind),
  };
  if (bab) facts.bab = both(ABWAB_LABELS[bab].name, ABWAB_LABELS[bab].en);
  const wazn = waznOfDerived(formId, kind, bab ?? undefined);
  if (wazn) facts.wazn = wazn;
  const also = DERIVED_NOUN_TYPE_IDS
    .filter((k) => k !== kind && derivedNoun(root, formId, k) === word)
    .map(nounKindLabel);
  if (also.length) facts.alsoWrittenAs = also;
  for (const key of Object.keys(facts)) if (facts[key] === undefined || facts[key] === '') delete facts[key];
  return facts;
}
