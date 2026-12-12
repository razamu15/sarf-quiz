// The sixth item: the tips that answer no mix-up between two values, as a list under the row each belongs to.

import { TABLES_FILE, squareAt } from '../shared/places.js';
import { h } from './dom.js';
import { rowName } from './labels.js';
import { waysOn } from './matrix.js';
import { mini } from './mini.js';
import { go, store } from './store.js';

export const drawTablesBar = () => h('div.matrix-bar', null,
  h('p', null, 'Tips for everything that is not one value mixed up with another.'), waysOn());

/** Used by: main.js. */
export function drawTables() {
  const { tables } = store.book[TABLES_FILE];
  const rows = [...new Set(tables.map((table) => table.row))];
  return h('div.tables', null, rows.map((row) => h('section', null, h('h2', null, rowName(row)),
    tables.filter((table) => table.row === row).map(({ id, when }) => {
      const place = { table: id, path: [] };
      return h('button.table-line', {
        'aria-pressed': String(store.place.table === id),
        onclick: ({ target }) => go({ ...place, path: JSON.parse(target.closest('[data-path]')?.dataset.path ?? '[]') }),
      }, h('span', null, when), mini(squareAt(store.book, place)));
    }))));
}

/** Moves one table up or down. Used by: main.js, for the arrow keys. */
export function moveTableBy(step) {
  const order = [...document.querySelectorAll('.table-line')];
  const at = order.findIndex((line) => line.getAttribute('aria-pressed') === 'true');
  order[at + step]?.click();
  document.querySelector('.table-line[aria-pressed=true]')?.scrollIntoView({ block: 'nearest' });
}
