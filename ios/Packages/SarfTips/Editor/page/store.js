// What the page is showing, and the one way to change the book: every edit goes through commit(), which saves it.

import { hashOfTip, tipById, tipsOf } from '../shared/book.js';
import {
  boxesUnder, cellAt, everyBox, isMissing, isSplit, isTip, isUnreached, placesOf, squareAt, squaresOf, tablePlaces,
} from '../shared/places.js';
import { validateBook } from '../shared/validate.js';

export const store = {
  book: null, checked: {}, versions: {}, headWords: null, kindsWithWords: null,
  /** The box that is open. */
  place: null,
  /** The tip id in that box, or null. Every box that uses it is drawn in gold. */
  openTip: null,
  /** Words typed and not saved yet: { english, arabicExample }. Null when nothing is typed. */
  draft: null,
  /** The choices made in the panel since this box was opened. */
  choices: {},
  /** Paths of the boxes picked as well as the open one, with Shift. */
  alsoPicked: [],
  /** Books to go back to, the newest last: { files, label }. */
  undo: [],
  /** The line at the foot of the page: { text } or { problems, reload }. */
  notice: null,
};

const CHECKED_FILE = 'checked.json';
let render = () => {};
export const onChange = (draw) => { render = draw; };
export function redraw() {
  const cell = store.place && cellAt(store.book, store.place);
  store.openTip = isTip(cell) ? cell : null;
  render();
}

export async function load() {
  const { files, versions, headWords, kindsWithWords } = await (await fetch('/api/book')).json();
  const { [CHECKED_FILE]: checked, ...book } = files;
  Object.assign(store, { book, checked, versions, headWords, kindsWithWords });
}

/** Loads the files again when something else has written them, unless words are half typed. Used by: main.js, on focus. */
export async function reloadIfChanged() {
  const { versions } = await (await fetch('/api/versions')).json();
  if (store.draft || Object.keys(versions).every((name) => versions[name] === store.versions[name])) return;
  await reload();
}

/** Loads the files again and opens the same place. Half-typed words stay in the fields. */
export async function reload() {
  const { draft, place } = store;
  await load();
  Object.assign(store, { undo: [], notice: null, draft: null });
  go(place);
  if (!draft) return;
  store.draft = draft;
  redraw();
}

/** Saves a changed book or changed check marks. Says why when it can't. */
export async function commit({ book = store.book, checked = store.checked }, label, keepUndo = true) {
  const tips = new Set(tipsOf(book).map((tip) => tip.id));
  const kept = Object.fromEntries(Object.entries(checked).filter(([id]) => tips.has(id)).sort(([a], [b]) => (a < b ? -1 : 1)));
  const before = { ...store.book, [CHECKED_FILE]: store.checked }, after = { ...book, [CHECKED_FILE]: kept };
  const files = Object.fromEntries(Object.entries(after).filter(([name, json]) => JSON.stringify(json) !== JSON.stringify(before[name])));
  const known = validateBook(store.book);
  const problems = validateBook(book).filter((problem) => !known.includes(problem));
  if (problems.length) return refuse({ problems });
  const response = await fetch('/api/save', {
    method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ versions: store.versions, files }),
  }).catch(() => null);
  if (!response) return refuse({ problems: ['The editor’s server has stopped, so nothing was saved.'] });
  const answer = await response.json();
  if (!response.ok) return refuse({ problems: answer.problems, reload: response.status === 409 });
  if (keepUndo) store.undo.push({ book: store.book, checked: store.checked, place: store.place });
  Object.assign(store, { book, checked: kept, versions: answer.versions, draft: null, choices: {}, notice: { text: label } });
  return true;
}

function refuse(notice) {
  store.notice = notice;
  redraw();
  return false;
}

export async function undo() {
  const last = store.undo.pop();
  if (!last) return;
  if (!await commit(last, 'Undone', false)) return store.undo.push(last);
  go(last.place);
}

export const isChecked = (id) => {
  const tip = tipById(store.book, id);
  return tip !== undefined && store.checked[id] === hashOfTip(tip);
};

export const currentCell = () => cellAt(store.book, store.place);
export const currentTip = () => { const cell = currentCell(); return isTip(cell) ? tipById(store.book, cell) : null; };

/** The box to land on in a square: the same kind of word as now where there is one, or else the first with words. */
function openBoxOf(square, path) {
  const inside = squareAt(store.book, square);
  const wanted = cellAt(store.book, { ...square, path });
  if (wanted !== undefined && !isSplit(wanted)) return path;
  const boxes = boxesUnder(inside);
  const under = boxes.filter(([p]) => wanted !== undefined && path.every((value, i) => p[i] === value));
  const [first] = (under.length ? under : boxes).find(([, box]) => !isUnreached(box)) ?? boxes[0] ?? [[]];
  return first;
}

/** Opens a place. Half-typed words keep the page where it is, so they can't be lost. */
export function go(place) {
  if (store.draft) {
    store.notice = { problems: ['Save or cancel your change first.'] };
    return redraw();
  }
  const square = squareAt(store.book, place) === undefined ? firstPlace(place.matrix ?? 'pronoun') : place;
  store.place = { ...square, path: openBoxOf(square, square.path) };
  Object.assign(store, { choices: {}, alsoPicked: [] });
  if (store.notice?.problems) store.notice = null;
  history.replaceState(null, '', `#${encodeURIComponent(JSON.stringify(store.place))}`);
  redraw();
}

export const firstPlace = (tab) => (tab === 'tables' ? tablePlaces(store.book)[0]
  : squaresOf(store.book, tab).find((square) => !isUnreached(squareAt(store.book, square))));

export const tabOf = (place) => (place.table ? 'tables' : place.matrix);
const inTab = (tab) => ({ place }) => tabOf(place) === tab;
const boxesOfTab = (tab) => everyBox(store.book).filter(inTab(tab));

/** How far along a matrix is: its tips, how many are checked, and how many boxes have words and no tip. */
export function progressOf(tab) {
  const boxes = boxesOfTab(tab);
  const tips = [...new Set(boxes.map(({ box }) => box).filter(isTip))];
  return { tips: tips.length, checked: tips.filter(isChecked).length, missing: boxes.filter(({ box }) => isMissing(box)).length };
}

const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

/** The next box after the open one that passes the test, going round to the start. Undefined when there is none. */
function nextBox(test) {
  const boxes = boxesOfTab(tabOf(store.place));
  const at = boxes.findIndex(({ place }) => same(place, store.place));
  return [...boxes.slice(at + 1), ...boxes.slice(0, at)].find(({ box }) => test(box))?.place;
}

export const nextUnchecked = () => nextBox((box) => isTip(box) && !isChecked(box));
export const nextMissing = () => nextBox(isMissing);

/** The other boxes that use a tip. */
export const otherPlaces = (id) => placesOf(store.book, id).filter((place) => !same(place, store.place));
