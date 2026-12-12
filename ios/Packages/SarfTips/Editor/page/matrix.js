// The matrix: what it was down the side, what they picked along the top, and each square's inside drawn small in it.

import { NO_SINGLE_PICK, gridOf, isUnreached, squareAt, MATRIX_FILE } from '../shared/places.js';
import { h, ar } from './dom.js';
import { MATRICES, TENSES, headWord, lineName, pronouns } from './labels.js';
import { mini } from './mini.js';
import { firstPlace, go, nextMissing, nextUnchecked, progressOf, store } from './store.js';

const columnsOf = (grid) => (grid.noSinglePick ? [...grid.lines, NO_SINGLE_PICK] : grid.lines);

/** A line's name at the edge of the matrix: the Arabic word is the large part, the name sits with it. */
function head(place, line) {
  const word = headWord(store.headWords, place, line);
  const name = place.matrix === 'form' ? [line]
    : place.matrix === 'pronoun' && line !== NO_SINGLE_PICK ? pronouns(line) : lineName(place.matrix, line);
  return [h('span.line-name', null, name), word ? ar(word) : null];
}

function square(place) {
  const cell = squareAt(store.book, place);
  if (isUnreached(cell)) return h('span.square.empty', { title: 'No word lands here' });
  const open = store.place.was === place.was && store.place.picked === place.picked;
  return h('button.square', {
    'aria-pressed': String(open), tabIndex: open ? 0 : -1,
    onclick: ({ target }) => go({ ...place, path: JSON.parse(target.closest('[data-path]')?.dataset.path ?? '[]') }),
  }, mini(cell));
}

/** Used by: main.js, for the five matrices. */
export function drawMatrix() {
  const { matrix, tense } = store.place;
  const grid = gridOf(store.book, store.place), columns = columnsOf(grid);
  const at = (was, picked) => ({ matrix, tense, was, picked, path: [] });
  const gap = grid.noSinglePick ? ' 8px' : '';
  return h(`div.matrix.of-${matrix}`, {
    style: { '--lines': grid.lines.length, 'grid-template-columns': `auto repeat(${grid.lines.length}, minmax(0, 1fr))${gap && `${gap} minmax(0, 1fr)`}` },
  },
    h('span.axis.corner', null, h('b', null, 'It was ↓'), h('b', null, 'They picked →')),
    columns.map((picked) => h(`span.head.top${picked === store.place.picked ? '.on' : ''}`, { class: picked === NO_SINGLE_PICK ? 'apart' : '' },
      head(at(null, picked), picked))),
    grid.lines.map((was) => [
      h(`span.head.side${was === store.place.was ? '.on' : ''}`, null, head(at(was, null), was)),
      columns.map((picked) => {
        const drawn = picked === was ? h('span.square.diagonal') : square(at(was, picked));
        if (picked === NO_SINGLE_PICK) drawn.classList.add('apart');
        return drawn;
      }),
    ]));
}

/** The line above the matrix: what it is for, its tenses, and the two ways on. */
export function drawMatrixBar() {
  const { matrix, tense } = store.place;
  const { grids } = store.book[MATRIX_FILE[matrix]];
  return h('div.matrix-bar', null,
    h('p', null, MATRICES[matrix].when),
    grids.length > 1 && h('div.segments', { role: 'group', 'aria-label': 'Tense' }, grids.map((grid) => h('button', {
      'aria-pressed': String(grid.tense === tense),
      onclick: () => {
        const keeps = grid.lines.includes(store.place.was) && [...grid.lines, NO_SINGLE_PICK].includes(store.place.picked);
        go(keeps ? { ...store.place, tense: grid.tense } : { ...firstPlace(matrix), tense: grid.tense, was: grid.lines[0], picked: grid.lines[1] });
      },
    }, TENSES[grid.tense]))),
    waysOn());
}

/** Used by: the bar above a matrix and the one above the tables. */
export function waysOn() {
  const { tips, checked, missing } = progressOf(store.place.table ? 'tables' : store.place.matrix);
  return h('div.ways-on', null,
    missing > 0 && h('button.quiet', { onclick: () => go(nextMissing() ?? store.place) }, `Next with no tip (${missing})`),
    checked < tips && h('button.quiet', { onclick: () => go(nextUnchecked() ?? store.place) }, `Next unchecked (${tips - checked})`, h('kbd', null, 'N')));
}

/** What the colours of the pieces mean. */
export function drawKey() {
  const entry = (state, text) => h('span', null, h(`i.piece.${state}.tone-0`), text);
  return h('div.key', null, entry('unchecked', 'to check'), entry('checked', 'checked'), entry('missing', 'no tip yet'),
    entry('open-tip', 'the tip that is open, everywhere it is used'));
}

/** Moves one square with an arrow key, over the diagonal and over squares no word reaches. */
export function moveBy(down, across) {
  const grid = gridOf(store.book, store.place), columns = columnsOf(grid);
  let row = grid.lines.indexOf(store.place.was), column = columns.indexOf(store.place.picked);
  for (;;) {
    row += down;
    column += across;
    const was = grid.lines[row], picked = columns[column];
    if (was === undefined || picked === undefined) return;
    const place = { ...store.place, was, picked };
    if (was !== picked && !isUnreached(squareAt(store.book, place))) return go(place);
  }
}
