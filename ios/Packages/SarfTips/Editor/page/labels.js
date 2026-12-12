// The plain name of everything the book writes as a key: 3mp is هُمْ, naqis_ya is nāqiṣ with yāʾ.

import { NO_SINGLE_PICK } from '../shared/places.js';
import { ar, h } from './dom.js';

export const MATRICES = {
  pronoun: { name: 'Pronoun', when: 'Opened when the Pronoun row is wrong.' },
  form: { name: 'Form', when: 'Opened when the Form row is wrong.' },
  voice: { name: 'Voice', when: 'Opened when the Voice row is wrong.' },
  tense: { name: 'Tense', when: 'Opened when the Tense row is wrong.' },
  irab: { name: 'Iʿrāb', when: 'Opened when the Iʿrāb row is wrong.' },
};

export const TENSES = { madi: 'Past', mudari: 'Present', amr: 'Command' };
export const VOICES = { malum: 'maʿrūf', majhul: 'majhūl' };
export const IRAB = { raf: 'marfūʿ', nasb: 'manṣūb', jazm: 'majzūm', mabni: 'mabnī' };
const NAQIS = { ordinary: 'ordinary', naqis: 'nāqiṣ' };

const PRONOUNS = {
  '3ms': 'هُوَ', '3md': 'هُمَا', '3mp': 'هُمْ', '3fs': 'هِيَ', '3fd': 'هُمَا', '3fp': 'هُنَّ',
  '2ms': 'أَنْتَ', '2md': 'أَنْتُمَا', '2mp': 'أَنْتُمْ', '2fs': 'أَنْتِ', '2fd': 'أَنْتُمَا', '2fp': 'أَنْتُنَّ',
  '1s': 'أَنَا', '1p': 'نَحْنُ',
};

/** هُمَا is two pronouns, so each says which one it is. */
const HUMA_NOTE = { '3md': '(m)', '3fd': '(f)' };

const VERB_TYPES = {
  salim: ['sālim'], mahmuz: ['mahmūz'], mudaaf: ['muḍāʿaf'], mithal_waw: ['mithāl', 'و'], mithal_ya: ['mithāl', 'ي'],
  ajwaf_waw: ['ajwaf', 'و'], ajwaf_ya: ['ajwaf', 'ي'], naqis_waw: ['nāqiṣ', 'و'], naqis_ya: ['nāqiṣ', 'ي'],
  lafif_mafruq: ['lafīf mafrūq'], lafif_maqrun: ['lafīf maqrūn'],
};

export const AXES = {
  naqis: 'nāqiṣ or not', verbType: 'verb type', form: 'form', voice: 'maʿrūf or majhūl', tense: 'tense', mood: 'iʿrāb',
  pronoun: 'pronoun', sharedSpelling: 'pronouns spelled alike',
};

/** One matrix line or pronoun: هُوَ, or هِيَ أَنْتَ for two always written the same. `apart` names 2md and 2fd once each. */
export function pronouns(line) {
  const names = [];
  for (const slot of line.split('+')) {
    const note = HUMA_NOTE[slot];
    if (!names.some((name) => name.word === PRONOUNS[slot] && name.note === note)) names.push({ word: PRONOUNS[slot], note });
  }
  return names.map(({ word, note }) => h('span.pronoun', null, ar(word), note ? h('small', null, note) : null));
}

/** A line's pronouns as a sentence says them: هِيَ or أَنْتَ. */
const eitherOf = (line) => pronouns(line).flatMap((name, i) => (i ? [' or ', name] : [name]));

/** The name of one value of an axis, as elements. */
export function valueName(axis, value) {
  if (axis === 'pronoun' || axis === 'sharedSpelling') return pronouns(value);
  if (axis === 'verbType') return VERB_TYPES[value].map((part, i) => (i ? ar(part) : part));
  if (axis === 'form') return [value];
  if (axis === 'naqis') return [NAQIS[value]];
  if (axis === 'voice') return [VOICES[value]];
  if (axis === 'mood') return [IRAB[value]];
  return [TENSES[value]];
}

/** The word that stands for a line of a matrix, where the line's name is not Arabic already: فَعَّلَ for Form II. */
export function headWord(headWords, { matrix, tense }, line) {
  if (matrix === 'pronoun') return null;
  const words = matrix === 'form' || matrix === 'voice' ? headWords[matrix][tense] : headWords[matrix];
  return words[line];
}

/** A matrix line's name inside a sentence: هِيَ or أَنْتَ, Form II, majhūl, past, marfūʿ. */
export function lineName(matrix, line) {
  if (line === NO_SINGLE_PICK) return ['none or several'];
  if (matrix === 'pronoun') return eitherOf(line);
  if (matrix === 'form') return [`Form\u00a0${line}`];
  if (matrix === 'voice') return [VOICES[line]];
  return [matrix === 'tense' ? TENSES[line].toLowerCase() : IRAB[line]];
}

/** "It was هُمْ. They picked هُنَّ." */
export function mistake(place, headWords) {
  const side = (line) => {
    const word = headWord(headWords, place, line);
    return [lineName(place.matrix, line), word ? [' ', ar(word)] : null];
  };
  const picked = place.picked === NO_SINGLE_PICK ? 'nothing, or several pronouns' : side(place.picked);
  return ['It was ', side(place.was), '. They picked ', picked, '.'];
}

const ROWS = {
  pronoun: 'Pronoun row', form: 'Form row', voice: 'Voice row', tense: 'Tense row', irab: 'Iʿrāb row', gender: 'Gender row',
  person: 'Person row', number: 'Number row', derivedForm: 'Form of a noun', derivedKind: 'Kind of noun', produce: 'Write the word',
  fromMeaning: 'Pick the verb from its meaning',
};
export const rowName = (row) => ROWS[row] ?? row;

/** What kind of word a box holds, from its path: nāqiṣ ي, Form V. */
export function kindName(steps) {
  return steps.flatMap(({ axis, value }, i) => [i ? ', ' : null,
    axis === 'form' ? 'Form ' : null, valueName(axis, value).flatMap((part, j) => (j ? [' ', part] : [part]))]);
}
