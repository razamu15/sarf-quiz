// Finding a tip by its words: the search at the top of the page, and "Use another tip" in the panel.

import { tipsOf } from '../shared/book.js';
import { placesOf } from '../shared/places.js';
import { ar, h } from './dom.js';
import { go, store } from './store.js';

/** Text without its vowels, macrons and hamzas, so that "damma" finds ḍamma and يكتب finds يَكْتُبُ. */
const bare = (text) => text.normalize('NFD').replace(/[\p{M}ʿʾـ]/gu, '').toLowerCase();

const matches = (query) => {
  const words = bare(query).split(/\s+/).filter(Boolean);
  return tipsOf(store.book).filter(({ id, english, arabicExample }) => {
    const text = `${bare(english)} ${bare(arabicExample ?? '')} ${id}`;
    return words.every((word) => text.includes(word));
  });
};

const LONGEST_LIST = 60;

function results(query, choose) {
  const found = matches(query);
  if (!found.length) return h('p.note', null, 'No tip has those words.');
  return h('ul.tip-list', null, found.slice(0, LONGEST_LIST).map((tip) => h('li', null,
    h('button', { onclick: () => choose(tip) }, h('span', null, tip.english), tip.arabicExample && ar(tip.arabicExample)))));
}

/** Arrow keys walk the list; Return in the field takes the first. */
function walkWithKeys(event, root) {
  const buttons = [...root.querySelectorAll('.tip-list button')];
  const at = buttons.indexOf(document.activeElement);
  if (event.key === 'ArrowDown') buttons[at + 1]?.focus();
  else if (event.key === 'ArrowUp') (buttons[at - 1] ?? root.querySelector('input')).focus();
  else if (event.key === 'Enter' && at === -1) buttons[0]?.click();
  else return;
  event.preventDefault();
}

/** Used by: the panel, to give a box a tip that is already written. */
export function drawPicker(choose, close) {
  const list = h('div', null, results('', choose));
  const field = h('input.field', { type: 'search', placeholder: 'Find a tip by its words', oninput: () => list.replaceChildren(results(field.value, choose)) });
  const picker = h('div.picker', { onkeydown: (event) => (event.key === 'Escape' ? close() : walkWithKeys(event, picker)) },
    h('div.picker-top', null, field, h('button.quiet', { onclick: close }, 'Cancel')), list);
  requestAnimationFrame(() => field.focus());
  return picker;
}

/** Used by: main.js, once. Choosing a tip opens the first place that uses it. */
export function setUpSearch(root) {
  const field = root.querySelector('input'), list = root.querySelector('.search-results');
  const close = () => { list.hidden = true; };
  const open = () => {
    list.hidden = !field.value.trim();
    if (!list.hidden) {
      list.replaceChildren(results(field.value, (tip) => {
        const [place] = placesOf(store.book, tip.id);
        if (!place) return list.replaceChildren(h('p.note', null, `${tip.id} is in the file, and nothing uses it.`));
        close();
        field.value = '';
        field.blur();
        go(place);
      }));
    }
  };
  field.oninput = field.onfocus = open;
  root.onkeydown = (event) => {
    if (event.key === 'Escape') { close(); field.blur(); } else walkWithKeys(event, root);
    event.stopPropagation();
  };
  document.addEventListener('pointerdown', ({ target }) => { if (!root.contains(target)) close(); });
}
