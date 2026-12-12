// Where a tip is used, as a list of mistakes to open: "Past: it was هُمْ, they picked هُنَّ. nāqiṣ".

import { tableOf } from '../shared/places.js';
import { h } from './dom.js';
import { MATRICES, TENSES, kindName, lineName } from './labels.js';
import { stepsTo } from './open-box.js';
import { go, store, tabOf } from './store.js';

const squareKey = ({ path, ...square }) => JSON.stringify(square);

function name(place) {
  if (place.table) return [tableOf(store.book, place.table).when];
  const matrix = tabOf(place) === tabOf(store.place) ? null : MATRICES[place.matrix].name;
  const where = [matrix, place.matrix === 'tense' ? null : TENSES[place.tense]].filter(Boolean).join(', ');
  return [where && `${where}: `, 'was ', lineName(place.matrix, place.was), ', picked ', lineName(place.matrix, place.picked)];
}

/** One line for each square, with the kind of word when it is one box and a count when it is more. Used by: tip-form.js. */
export function drawPlaces(places) {
  const squares = Map.groupBy(places, squareKey);
  return h('ul.places', null, [...squares.values()].map((boxes) => h('li', null,
    h('button.plain', { onclick: () => go(boxes[0]) }, name(boxes[0]),
      h('small', null, boxes.length > 1 ? `, ${boxes.length} kinds of word` : boxes[0].path.length > 0 && [', ', kindName(stepsTo(boxes[0]))])))));
}
