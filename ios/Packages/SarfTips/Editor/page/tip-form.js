// The tip itself, set as the app sets it and edited where it stands, and the foot that saves or checks it.

import { changeSentenceIn, changeTip, changedSentences, hashOfTip, tipsWithSameSentence, writeTip } from '../shared/book.js';
import { $, h } from './dom.js';
import { changesMirror, drawMirrorChoice, placesToChange } from './open-box.js';
import { drawPlaces } from './place-list.js';
import { commit, currentTip, go, isChecked, nextUnchecked, otherPlaces, redraw, store } from './store.js';

const saved = () => currentTip() ?? { english: '', arabicExample: null };
const tidy = ({ english, arabicExample }) => ({ english: english.trim().replace(/\s+/g, ' '), arabicExample: arabicExample.trim().replace(/\s+/g, ' ') || null });

/** Typing redraws only the foot, so the cursor stays where it is. */
function typed() {
  const english = $('#sentence').value, arabicExample = $('#example').value;
  const was = store.draft !== null;
  const changed = english !== saved().english || arabicExample !== (saved().arabicExample ?? '');
  store.draft = changed ? { english, arabicExample } : null;
  fitToText($('#sentence'));
  if (was !== changed) $('#panel').classList.toggle('editing', changed);
  $('.foot').replaceWith(drawFoot());
}

/** Makes the sentence's field as tall as its text, where the browser can't do it from the style sheet. Used by: typing; main.js. */
export function fitToText(area) {
  if (!area || CSS.supports('field-sizing', 'content')) return;
  area.style.height = 'auto';
  area.style.height = `${area.scrollHeight}px`;
}

/** Used by: panel.js. */
export function drawFields() {
  const tip = currentTip();
  const { english, arabicExample } = store.draft ?? saved();
  const sentence = h('textarea', { id: 'sentence', rows: 1, value: english, oninput: typed, spellcheck: false, 'aria-label': 'Sentence', placeholder: 'No tip yet. Write its sentence here.' });
  requestAnimationFrame(() => fitToText(sentence));
  return h(`div.tip${tip ? '' : '.unwritten'}`, null, sentence,
    h('input', { id: 'example', type: 'text', value: arabicExample ?? '', oninput: typed, dir: 'rtl', lang: 'ar', spellcheck: false, 'aria-label': 'Arabic example', placeholder: 'مِثَال · مِثَال' }),
    tip && h('span.tip-id', null, tip.id));
}

/** What a save would change, worked out from what is typed. */
function plan() {
  const tip = currentTip(), words = tidy(store.draft);
  const others = tip ? otherPlaces(tip.id) : [];
  const changes = tip ? changedSentences(tip.english, words.english) : [];
  const alike = tip && changes.length ? tipsWithSameSentence(store.book, tip.id, changes) : [];
  const several = store.alsoPicked.length > 0;
  return { tip, words, others, changes, alike, several, onlyHere: !tip || (store.choices.onlyHere ?? several) };
}

/** Used by: the Save button and Command-Return. */
export async function save() {
  if (!store.draft) return;
  const { tip, words, changes, alike, onlyHere } = plan();
  if (!words.english) {
    store.notice = { problems: ['A tip needs a sentence.'] };
    return redraw();
  }
  let book = onlyHere ? writeTip(store.book, placesToChange(), words) : changeTip(store.book, tip.id, words);
  if (store.choices.alike) book = changeSentenceIn(book, alike.map(({ id }) => id), changes);
  if (await commit({ book }, tip ? 'Tip saved' : 'Tip written')) go(store.place);
}

/** Used by: the Cancel button and Escape. */
export function cancel() {
  Object.assign(store, { draft: null, notice: null, choices: {} });
  redraw();
}

/** Marks the open tip as checked and goes on to the next one that is not. Used by: its button and Return. */
export async function checkAndGoOn() {
  const tip = currentTip();
  if (!tip || store.draft) return;
  if (!isChecked(tip.id) && !await commit({ checked: { ...store.checked, [tip.id]: hashOfTip(tip) } }, 'Checked')) return;
  go(nextUnchecked() ?? store.place);
}

const uncheck = async (tip) => {
  const { [tip.id]: _, ...rest } = store.checked;
  if (await commit({ checked: rest }, 'No longer checked')) redraw();
};

/** "in 12 other places and for 1 more kind of word here". A square counts once, however many kinds of word it holds. */
function countOf(places) {
  const isHere = ({ path, ...square }) => JSON.stringify({ ...square, path: [] }) === JSON.stringify({ ...store.place, path: [] });
  const here = places.filter(isHere).length;
  const elsewhere = new Set(places.filter((place) => !isHere(place)).map(({ path, ...square }) => JSON.stringify(square))).size;
  return [elsewhere && `in ${elsewhere} other ${elsewhere === 1 ? 'place' : 'places'}`,
    here && `for ${here} more ${here === 1 ? 'kind' : 'kinds'} of word here`].filter(Boolean).join(' and ');
}

/** A line that opens into the list it counts. */
function opening(name, text, list) {
  const open = store.choices[name];
  return [h('button.plain', { 'aria-expanded': String(!!open), onclick: () => { store.choices[name] = !open; $('.foot').replaceWith(drawFoot()); } }, text),
    open && list()];
}

const chooseScope = (onlyHere, checked, text) => h('label.choice', null, h('input', {
  type: 'radio', name: 'scope', checked, onchange: () => { store.choices.onlyHere = onlyHere; $('.foot').replaceWith(drawFoot()); },
}), h('span', null, text));

/** Used by: panel.js, and every keystroke in the fields. */
export function drawFoot() {
  const tip = currentTip();
  if (!store.draft) {
    const others = tip ? otherPlaces(tip.id) : [];
    const usedIn = others.length > 0 ? opening('places', `Also used ${countOf(others)}`, () => drawPlaces(others)) : [];
    return h('div.foot', null, tip && h('div.foot-row', null,
      isChecked(tip.id) ? [h('span.is-checked', null, '✓ Checked'), h('button.quiet', { onclick: () => uncheck(tip) }, 'Uncheck')]
        : h('button.main', { onclick: checkAndGoOn }, 'Checked, next', h('kbd', null, '↵')),
      usedIn[0]), usedIn[1]);
  }
  const { others, alike, several, onlyHere } = plan();
  return h('div.foot', null,
    tip && (others.length > 0 || several) && h('div.choices', null,
      chooseScope(false, !onlyHere, 'Change it everywhere it is used'),
      chooseScope(true, onlyHere, several ? `Change only the ${store.alsoPicked.length + 1} picked` : 'Change only this one'),
      others.length > 0 && opening('places', `Also used ${countOf(others)}`, () => drawPlaces(others))),
    onlyHere && drawMirrorChoice(),
    alike.length > 0 && h('div.choices', null, h('label.choice', null,
      h('input', { type: 'checkbox', checked: store.choices.alike === true, onchange: ({ target }) => { store.choices.alike = target.checked; } }),
      h('span', null, `Change the same sentence in ${alike.length === 1 ? '1 other tip' : `${alike.length} other tips`}`)),
    opening('alikeList', alike.length === 1 ? 'Show it' : 'Show them', () => h('ul.alike', null, alike.map(({ english }) => h('li', null, english))))),
    h('div.foot-row', null, h('button.main', { onclick: save }, 'Save', h('kbd', null, '⌘↵')), h('button.quiet', { onclick: cancel }, 'Cancel', h('kbd', null, 'esc'))));
}
