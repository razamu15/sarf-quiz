// Real words for the page, from the web prototype's engine: every word of the lexicon, worked out once at start.
//
// Used by: serve.mjs, for the heads of the matrices and the example words beside a tip.

import { COMMAND_SLOTS, MABNI_SLOTS, SLOTS } from './shared/axes.js';
import { NO_SINGLE_PICK } from './shared/places.js';

const ENGINE = new URL('../../../../web-prototype/js/', import.meta.url);
const { LEXICON } = await import(new URL('lexicon/lexicon-service.js', ENGINE));
const { CHART_SHAPES, DERIVED_NOUN_TYPE_IDS } = await import(new URL('vocabulary.js', ENGINE));
const { conjugate, derivedNoun, waznOf } = await import(new URL('conjugation/conjugation-service.js', ENGINE));

const slotsOf = (tense) => (tense === 'amr' ? COMMAND_SLOTS : SLOTS);
const naqisOf = (verbType) => (verbType.startsWith('naqis') ? 'naqis' : 'ordinary');

/** Every verb: a root in one form. The lexicon lists the common roots of each type first, and so does this. */
const verbs = LEXICON.flatMap((root, rank) => Object.keys(root.forms).map((form) =>
  ({ root, form, rank, verbType: root.type, naqis: naqisOf(root.type), key: `${root.root.join('')} ${form}` })));

const words = new Map();
const nouns = new Map();
const wordKey = (verb, f) => [verb.key, f.tense, f.voice, f.mood ?? null, f.pronoun].join(' ');
for (const verb of verbs) {
  for (const shape of CHART_SHAPES) {
    for (const pronoun of slotsOf(shape.tense)) {
      const word = conjugate({ root: verb.root, formId: verb.form, ...shape }, pronoun);
      if (word) words.set(wordKey(verb, { ...shape, pronoun }), word);
    }
  }
  for (const noun of DERIVED_NOUN_TYPE_IDS) {
    const word = derivedNoun(verb.root, verb.form, noun);
    if (word) nouns.set(`${verb.key} ${noun}`, word);
  }
}

/** The kinds that have words at all, by tense. Form IX and the two lafīf types have none yet. */
export const kindsWithWords = Object.fromEntries(['madi', 'mudari', 'amr'].map((tense) => {
  const found = { form: new Set(), verbType: new Set() };
  for (const verb of verbs) {
    const shape = CHART_SHAPES.find((s) => s.tense === tense);
    if (!slotsOf(tense).some((pronoun) => words.has(wordKey(verb, { ...shape, pronoun })))) continue;
    found.form.add(verb.form);
    found.verbType.add(verb.verbType);
  }
  return [tense, { form: [...found.form], verbType: [...found.verbType], pronoun: slotsOf(tense) }];
}));

const kataba = verbs[0];
const say = (tense, voice, mood, pronoun) => words.get(wordKey(kataba, { tense, voice, mood, pronoun })) ?? null;
const FORMS = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];

/** The word that stands for each line of a matrix: فَعَّلَ for Form II, كُتِبَ for majhūl. */
export const headWords = {
  form: Object.fromEntries(['madi', 'mudari', 'amr'].map((tense) => [tense, Object.fromEntries(FORMS.map((formId) =>
    [formId, waznOf({ formId, tense, voice: 'malum', mood: tense === 'mudari' ? 'raf' : null },
      tense === 'amr' ? '2ms' : '3ms', formId === 'I' ? 'au' : undefined)]))])),
  voice: {
    madi: { malum: say('madi', 'malum', null, '3ms'), majhul: say('madi', 'majhul', null, '3ms') },
    mudari: { malum: say('mudari', 'malum', 'raf', '3ms'), majhul: say('mudari', 'majhul', 'raf', '3ms') },
  },
  tense: { madi: say('madi', 'malum', null, '3ms'), mudari: say('mudari', 'malum', 'raf', '3ms'), amr: say('amr', 'malum', null, '2ms') },
  irab: {
    raf: say('mudari', 'malum', 'raf', '3ms'), nasb: say('mudari', 'malum', 'nasb', '3ms'),
    jazm: say('mudari', 'malum', 'jazm', '3ms'), mabni: say('mudari', 'malum', 'raf', '3fp'),
  },
};

/** The tables about two nouns mixed up: what it was, and what was picked for it. */
const NOUNS_MIXED_UP = { participlesMixedUp: 'ismMaful', masdarAndParticipleMixedUp: 'ismFail' };

const PRONOUNS_OF_TABLE = {
  'genderItWas.feminine': ['3fs', '3fp', '2fs', '2fp', '3fd'], 'genderItWas.masculine': ['3ms', '3mp', '2ms', '2mp', '3md'],
  genderBothRight: ['1s', '1p', '2md', '3fs'],
  'personItWas.first': ['1s', '1p'], 'personItWas.second': ['2ms', '2fs', '2mp', '2fp'], 'personItWas.third': ['3ms', '3fs', '3mp', '3fp'],
  'numberItWas.dual': ['3md', '3fd', '2md'], 'numberItWas.plural': ['3mp', '2mp', '3fp', '1p'], 'numberItWas.singular': ['3ms', '3fs', '2fs', '1s'],
};

/** Every word of its box is one the table is about. The others are about words that are two things at once, or a wrong pick. */
const TABLES_WITH_WORDS = new Set(['irabSeveralRight', 'endingInMadi', 'endingInMarfu', 'endingInMansub', 'endingInMajzum', 'endingInAmr',
  'vowelsInMadiMaruf', 'vowelsInMadiMajhul', 'vowelsInMudariMaruf', 'vowelsInMudariMajhul', 'vowelsInAmr', 'lettersByForm']);

/** Which words a place is about: the values each fact may take, the likeliest first. Null when a table is not about one kind. */
function choicesAt(place, facts) {
  const known = facts.sharedSpelling || TABLES_WITH_WORDS.has(place.table) || PRONOUNS_OF_TABLE[place.table];
  if (place.table && !known) return null;
  const commandInvolved = facts.tense === 'amr' || (place.matrix === 'tense' && place.picked === 'amr');
  const mabni = place.matrix === 'irab' && place.was === 'mabni';
  const usual = commandInvolved ? COMMAND_SLOTS : mabni ? MABNI_SLOTS : ['3ms', '3mp', '3fs', '1s', '2fs', '3fp', '1p', '2mp'];
  return {
    tense: facts.tense ? [facts.tense] : ['madi', 'mudari'],
    voice: facts.voice ? [facts.voice] : commandInvolved ? ['malum'] : ['malum', 'majhul'],
    mood: facts.mood ? [facts.mood] : mabni ? ['raf'] : ['raf', 'jazm', 'nasb'],
    pronoun: facts.sharedSpelling?.split('+') ?? facts.pronoun?.split('+').slice(0, 1) ?? PRONOUNS_OF_TABLE[place.table] ?? usual,
  };
}

/** What was picked, as a change to the word: { pronoun: '3fp' }. Null when no one other word was picked. */
function pickAt(place, was) {
  if (place.table || place.picked === NO_SINGLE_PICK) return null;
  if (place.matrix === 'pronoun') return { pronoun: place.picked.split('+')[0] };
  if (place.matrix === 'form') return { form: place.picked };
  if (place.matrix === 'voice') return { voice: place.picked };
  if (place.matrix === 'irab') return { mood: place.picked };
  return { tense: place.picked, mood: place.picked === 'mudari' ? 'raf' : null };
}

function pickedWord(place, verb, was) {
  const pick = pickAt(place, was);
  if (!pick) return null;
  if (place.matrix === 'irab' && (place.was === 'mabni' || place.picked === 'mabni')) return null;
  const other = pick.form ? verbs.find((v) => v.root === verb.root && v.form === pick.form) : verb;
  return other ? words.get(wordKey(other, { ...was, ...pick })) ?? null : null;
}

const fits = (facts) => (verb) =>
  (!facts.verbType || verb.verbType === facts.verbType) && (!facts.naqis || verb.naqis === facts.naqis)
  && (!facts.form || verb.form === facts.form);

/** Verbs in an order that keeps changing verb type and form, the common roots first within that. */
function varied(list, count) {
  const left = [...list], seen = new Map(), order = [];
  const timesSeen = (value) => seen.get(value) ?? 0;
  const cost = (verb) => 2 * timesSeen(verb.verbType) + timesSeen(verb.form) * (verb.form === 'I' ? 0.25 : 0.5);
  while (left.length && order.length < count) {
    const next = left.reduce((best, verb) => (cost(verb) < cost(best) ? verb : best));
    left.splice(left.indexOf(next), 1);
    for (const value of [next.verbType, next.form]) seen.set(value, timesSeen(value) + 1);
    order.push(next);
  }
  return order;
}

/**
 * A few words of the kind a box is about, each beside the word that was picked for it.
 *
 *   { rows: [{ was: 'يَكْتُبُونَ', picked: 'يَكْتُبْنَ', form: 'I', verbType: 'salim' }], more: true }
 *
 * `picked` is null where the pick makes no word. Used by: serve.mjs, GET /api/words.
 */
export function wordsAt(place, facts, skip = 0, count = 4) {
  if (facts.noun) return nounsAt(place, facts, skip, count);
  const choices = choicesAt(place, facts);
  if (!choices) return { rows: [], more: false };
  const rows = [], seen = new Set();
  const list = varied(verbs.filter(fits(facts)), skip + 40);
  for (let round = 0; round < 6 && rows.length <= skip + count; round += 1) {
    list.forEach((verb, i) => {
      if (rows.length > skip + count) return;
      const turn = round + i, at = (values, n) => values[n % values.length];
      const tense = at(choices.tense, turn);
      const was = {
        tense, voice: at(choices.voice, turn % 4 === 2 ? 1 : round > 2 ? 1 : 0),
        mood: tense === 'mudari' ? at(choices.mood, turn % 4 === 1 ? 1 : turn % 4 === 3 ? 2 : 0) : null,
        pronoun: at(choices.pronoun, turn),
      };
      const word = words.get(wordKey(verb, was)), picked = pickedWord(place, verb, was);
      if (!word || seen.has(word)) return;
      if (round < 4 && pickAt(place, was) && !picked && place.matrix !== 'irab') return;
      seen.add(word);
      rows.push({ was: word, picked, form: verb.form, verbType: verb.verbType, ...was });
    });
  }
  return { rows: rows.slice(skip, skip + count), more: rows.length > skip + count };
}

/** For two nouns mixed up, the verbs that have both come before the ones that have no second noun, such as خَرَجَ. */
function nounsAt(place, facts, skip, count) {
  const other = NOUNS_MIXED_UP[place.table];
  const all = varied(verbs.filter(fits(facts)), verbs.length)
    .map((verb) => ({ was: nouns.get(`${verb.key} ${facts.noun}`), picked: other ? nouns.get(`${verb.key} ${other}`) ?? null : null,
      form: verb.form, verbType: verb.verbType, pickedNoun: other ?? null }))
    .filter((row) => row.was);
  const rows = other ? [...all.filter((row) => row.picked), ...all.filter((row) => !row.picked)] : all;
  return { rows: rows.slice(skip, skip + count), more: rows.length > skip + count };
}
