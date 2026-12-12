// Real words of the kind the open box is about, each beside the word that was picked for it.

import { NO_SINGLE_PICK, factsAt, squareAt } from '../shared/places.js';
import { ar, h } from './dom.js';
import { IRAB, VOICES, lineName, pronouns, valueName } from './labels.js';
import { store } from './store.js';

const NOUNS = { ismFail: 'ism fāʿil', ismMaful: 'ism mafʿūl', masdar: 'maṣdar' };

/** What a row's word is, leaving out what the box has settled already: ajwaf و, Form IV, majzūm. */
function caption(row, facts, place) {
  const parts = [];
  if (!facts.verbType) parts.push(valueName('verbType', row.verbType).flatMap((part, i) => (i ? [' ', part] : [part])));
  if (!facts.form) parts.push(`Form ${row.form}`);
  if (row.voice === 'majhul' && !facts.voice) parts.push(VOICES.majhul);
  if (row.mood && row.mood !== 'raf' && !facts.mood) parts.push(IRAB[row.mood]);
  if (row.pronoun && (!facts.pronoun || facts.sharedSpelling) && place.matrix !== 'pronoun') parts.push(pronouns(row.pronoun));
  return parts.flatMap((part, i) => (i ? [', ', part] : [part]));
}

/** Why nothing stands beside the words, in one line. Null when something does, or nothing should. */
function noPickNote(place, rows) {
  if (!rows.length) return ['No verb in the app makes a word of this kind yet.'];
  if (place.table || place.picked === NO_SINGLE_PICK || rows.some((row) => row.picked)) return null;
  if (place.matrix === 'irab') return ['Only ', pronouns('3fp'), ' and ', pronouns('2fp'), ' are mabnī, so no word stands against these.'];
  return ['No verb in the app has both ', lineName(place.matrix, place.was), ' and ', lineName(place.matrix, place.picked), ' here.'];
}

const fetched = new Map();
async function wordsFor(place, facts, skip) {
  const at = JSON.stringify({ place, facts, skip });
  if (!fetched.has(at)) fetched.set(at, await (await fetch(`/api/words?at=${encodeURIComponent(at)}`)).json());
  return fetched.get(at);
}

/** Used by: panel.js. The words arrive after the panel is drawn and fill the space kept for them. */
export function drawWords() {
  const { place } = store;
  if (squareAt(store.book, place) === undefined) return null;
  const facts = factsAt(store.book, place);
  const section = h('section.words', null);
  const show = async (skip) => {
    const { rows, more } = await wordsFor(place, facts, skip);
    if (!rows.length && place.table && !skip) return section.remove();
    const picked = rows.some((row) => row.picked);
    const names = facts.noun ? [NOUNS[facts.noun], rows[0]?.pickedNoun && NOUNS[rows[0].pickedNoun]]
      : place.table ? [] : [lineName(place.matrix, place.was), picked && lineName(place.matrix, place.picked)];
    const note = noPickNote(place, rows);
    section.replaceChildren(h('table', null,
      names.length > 0 && h('thead', null, h('tr', null, h('th', null, names[0]), picked && h('th', null, names[1]), h('th', null))),
      h('tbody', null, rows.map((row) => h('tr', null, h('td', null, ar(row.was)),
        picked && h('td', null, row.picked ? ar(row.picked) : '–'), h('td.caption', null, caption(row, facts, place)))))),
    ...(note ? [h('p.note', null, note)] : []),
    ...(more || skip ? [h('button.plain', { onclick: () => show(more ? skip + 4 : 0) }, more ? 'Other words' : 'First words')] : []));
  };
  show(0);
  return section;
}
