// The open box: the steps that lead to it, and the opposite mistake that changes with it.

import { cellAt, mirrorOf, sameCell, squareAt } from '../shared/places.js';
import { h } from './dom.js';
import { lineName } from './labels.js';
import { currentCell, redraw, store } from './store.js';

/** The open box with each step named: [{ axis: 'naqis', value: 'naqis' }, { axis: 'verbType', value: 'naqis_ya' }]. */
export function stepsTo(place) {
  let cell = squareAt(store.book, place);
  return place.path.map((value) => {
    const step = { axis: cell.splitBy, value };
    cell = cell.boxes[value];
    return step;
  });
}

/** Whether a change here is made to the opposite mistake too. Until it is chosen, yes when both hold the same now. */
export function changesMirror(place = store.place) {
  const mirror = mirrorOf(store.book, place);
  return mirror !== null && (store.choices.mirror ?? sameCell(cellAt(store.book, mirror), cellAt(store.book, place)));
}

/** The places a change is made at: the boxes picked, and their opposite mistakes when that is on. */
export function placesToChange() {
  const { place, book, alsoPicked } = store;
  const picked = [place, ...alsoPicked.map((path) => ({ ...place, path }))];
  return changesMirror() ? [...picked, ...picked.map((one) => mirrorOf(book, one)).filter(Boolean)] : picked;
}

/** The whole split a box is in, and the same split of the opposite mistake when that is on. Used by: the tools, to join it. */
export function splitToJoin(depth) {
  const whole = { ...store.place, path: store.place.path.slice(0, depth) };
  return changesMirror(whole) ? [whole, mirrorOf(store.book, whole)] : [whole];
}

/** "Also when it was هُنَّ and they picked هُمْ", to turn on or off. Used by: the tools below, and the foot of the tip. */
export function drawMirrorChoice() {
  const mirror = mirrorOf(store.book, store.place);
  if (!mirror) return null;
  const same = sameCell(cellAt(store.book, mirror), currentCell());
  return h('label.choice', null,
    h('input', { type: 'checkbox', checked: changesMirror(), onchange: ({ target }) => { store.choices.mirror = target.checked; redraw(); } }),
    h('span', null, 'Also when it was ', lineName(mirror.matrix, mirror.was), ' and they picked ', lineName(mirror.matrix, mirror.picked),
      same ? null : h('small', null, ' (it has something else now)')));
}
