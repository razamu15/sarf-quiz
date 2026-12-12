// Starts the page, draws it again after every change, and answers the keyboard.

import { MATRIX_IDS } from '../shared/places.js';
import { $, h } from './dom.js';
import { MATRICES } from './labels.js';
import { drawKey, drawMatrix, drawMatrixBar, moveBy } from './matrix.js';
import { drawPanel } from './panel.js';
import { setUpSearch } from './picker.js';
import { firstPlace, go, load, nextUnchecked, onChange, progressOf, reload, reloadIfChanged, store, tabOf, undo } from './store.js';
import { drawTables, drawTablesBar, moveTableBy } from './tables.js';
import { cancel, checkAndGoOn, fitToText, save } from './tip-form.js';

/** A matrix's name, with how much of it is checked as a number and as the line under it. */
function drawTab(tab, name) {
  const { tips, checked } = progressOf(tab);
  return h(`button.tab${tab === 'tables' ? '.quieter' : ''}`, {
    'aria-pressed': String(tabOf(store.place) === tab), style: { '--done': `${(100 * checked) / tips}%` },
    title: `${checked} of ${tips} tips checked`, onclick: () => go(firstPlace(tab)),
  }, name, h('small', null, `${checked}/${tips}`));
}

/** What was just done leaves by itself. Undo still works after that, from the keyboard. */
let leaving;
function letNoticeLeave(notice) {
  clearTimeout(leaving);
  if (notice && !notice.problems) leaving = setTimeout(() => { store.notice = null; $('#notice').replaceChildren(); }, 10_000);
}

function drawNotice() {
  const { notice } = store;
  if (!notice) return [];
  if (!notice.problems) {
    return [h('div.notice', null, notice.text, store.undo.length > 0 && h('button.plain', { onclick: undo }, 'Undo', h('kbd', null, '⌘Z')))];
  }
  return [h('div.notice.problem', null, h('span', null, notice.problems.slice(0, 3).map((problem) => h('span', null, problem))),
    notice.reload && h('button.plain', { onclick: reload }, 'Load them again'))];
}

function draw() {
  const onTables = Boolean(store.place.table), kept = { tab: $('#stage').dataset.tab, top: $('.tables')?.scrollTop };
  const focused = document.activeElement?.closest('.square, .table-line, .box');
  $('#tabs').replaceChildren(...MATRIX_IDS.map((id) => drawTab(id, MATRICES[id].name)), drawTab('tables', 'Other tips'));
  $('#stage').replaceChildren(...(onTables ? [drawTablesBar(), drawTables()] : [drawMatrixBar(), drawMatrix()]), drawKey());
  $('#stage').dataset.tab = document.body.dataset.tab = tabOf(store.place);
  if (onTables && kept.tab === 'tables') $('.tables').scrollTop = kept.top;
  $('#panel').replaceChildren(...drawPanel());
  $('#panel').classList.toggle('editing', store.draft !== null);
  $('#notice').replaceChildren(...drawNotice());
  letNoticeLeave(store.notice);
  if (focused) $(focused.matches('.box') ? '.box[aria-pressed=true]' : '[aria-pressed=true]:is(.square, .table-line)')?.focus({ preventScroll: true });
}

const ARROWS = { ArrowUp: [-1, 0], ArrowDown: [1, 0], ArrowLeft: [0, -1], ArrowRight: [0, 1] };

document.addEventListener('keydown', (event) => {
  const { key, target } = event, command = event.metaKey || event.ctrlKey;
  if (key === 'Enter' && command) return save();
  if (key === 'Escape' && (store.draft || store.notice?.problems)) return cancel();
  if (target.matches('input, textarea')) return key === 'Escape' && target.blur();
  if (key === 'z' && command) { event.preventDefault(); return undo(); }
  if (command || event.altKey) return;
  const act = {
    Enter: target.matches('button:not(.square, .table-line, .box)') ? null : checkAndGoOn,
    n: () => go(nextUnchecked() ?? store.place),
    e: () => $('#sentence')?.focus(),
    '/': () => $('#search input').focus(),
    ...Object.fromEntries(Object.entries(ARROWS).map(([name, [down, across]]) =>
      [name, () => (store.place.table ? moveTableBy(down) : moveBy(down, across))])),
  }[key];
  if (!act) return;
  event.preventDefault();
  act();
});

window.addEventListener('beforeunload', (event) => { if (store.draft) event.preventDefault(); });
window.addEventListener('focus', reloadIfChanged);
window.addEventListener('resize', () => fitToText($('#sentence')));

/** The place in the address, so a reload opens what was open. */
function placeInAddress() {
  try { return JSON.parse(decodeURIComponent(location.hash.slice(1))); } catch { return null; }
}

await load();
onChange(draw);
setUpSearch($('#search'));
go(placeInAddress() ?? firstPlace('pronoun'));
// The sentence wraps differently once its fonts are in.
document.fonts.ready.then(() => fitToText($('#sentence')));
