// The open square's inside, drawn large, with what each box is named along its edges.

import { valuesOfSplit } from '../shared/axes.js';
import { boxesUnder, isSplit, isTip, isUnreached, sameCell } from '../shared/places.js';
import { h } from './dom.js';
import { AXES, kindName, valueName } from './labels.js';
import { mini, stateOf } from './mini.js';
import { go, isChecked, redraw, store } from './store.js';

const reached = (cell) => cell !== undefined && boxesUnder(cell).some(([, box]) => !isUnreached(box));
const onPath = (path) => path.every((value, i) => store.place.path[i] === value);

/** Adds a box to the ones a change is made at, or takes it away again. */
function pickAsWell(path, also) {
  store.alsoPicked = also ? store.alsoPicked.filter((picked) => !sameCell(picked, path)) : [...store.alsoPicked, path];
  redraw();
}

/** One box to choose. One that is split again shows its own inside, small. */
function boxOf(cell, path, style) {
  if (cell === undefined) return h('span.box.none', { style });
  if (!reached(cell)) return h('span.box.unreached', { style, title: 'No word lands here' });
  const open = onPath(path), also = store.alsoPicked.some((picked) => sameCell(picked, path));
  const looks = isSplit(cell) ? 'split' : stateOf(cell);
  return h(`button.box.${looks}`, {
    style, 'aria-pressed': String(open || also),
    onclick: ({ target, shiftKey }) => (shiftKey && !open && !isSplit(cell) && !store.draft) ? pickAsWell(path, also) : go({ ...store.place, path: JSON.parse(target.closest('[data-path]')?.dataset.path ?? JSON.stringify(path)) }),
  }, isSplit(cell) ? mini(cell, path) : isTip(cell) && isChecked(cell) ? '✓' : stateOf(cell) === 'missing' ? '+' : null);
}

/** The axis all the boxes of a split are split by in their turn, so they can be drawn as one grid. Null when there is none. */
function sharedAxis({ splitBy, boxes }) {
  const axes = new Set(Object.values(boxes).filter(isSplit).filter(reached).map((box) => box.splitBy));
  return splitBy !== 'naqis' && axes.size === 1 ? [...axes][0] : null;
}

const columnSize = (box) => (reached(box) ? 'minmax(0, 1fr)' : '12px');

/** First axis along the top, second down the side. A column with one tip is one tall box. */
function grid(cell, axis, path) {
  const columns = Object.entries(cell.boxes);
  const named = new Set(columns.flatMap(([, box]) => (isSplit(box) ? Object.keys(box.boxes) : [])));
  const order = valuesOfSplit(axis, {}) ?? [...named];
  const rows = order.filter((row) => columns.some(([, box]) => isSplit(box) && reached(box.boxes[row])));
  return h('div.inside-grid', { style: { 'grid-template-columns': `auto ${columns.map(([, box]) => columnSize(box)).join(' ')}` } },
    h('span.axis', null, AXES[axis]),
    columns.map(([value, box]) => h('span.box-name', null, reached(box) ? valueName(cell.splitBy, value) : null)),
    rows.map((row, i) => h('span.box-name.side', { style: { 'grid-row': i + 2, 'grid-column': 1 } }, valueName(axis, row))),
    columns.map(([value, box], i) => (isSplit(box) && reached(box)
      ? rows.map((row, j) => boxOf(box.boxes[row], [...path, value, row], { 'grid-column': i + 2, 'grid-row': j + 2 }))
      : boxOf(box, [...path, value], { 'grid-column': i + 2, 'grid-row': `2 / span ${rows.length}` }))));
}

/** One column for each value, each with its own inside under its name. */
function groups(cell, path) {
  const entries = Object.entries(cell.boxes);
  const size = ([, box]) => (reached(box) ? `minmax(0, ${isSplit(box) ? Object.keys(box.boxes).length : cell.splitBy === 'naqis' ? 2 : 1}fr)` : '12px');
  return h('div.inside-groups', { style: { 'grid-template-columns': entries.map(size).join(' ') } },
    entries.map(([value, box]) => h('div', null, h('span.box-name', null, reached(box) ? valueName(cell.splitBy, value) : null),
      isSplit(box) && reached(box) ? drawUnder(box, [...path, value]) : boxOf(box, [...path, value]))));
}

function drawUnder(cell, path) {
  const axis = sharedAxis(cell);
  if (!axis) return groups(cell, path);
  const chosen = store.place.path.slice(path.length, path.length + 2);
  const deeper = cell.boxes[chosen[0]]?.boxes?.[chosen[1]];
  const steps = [{ axis: cell.splitBy, value: chosen[0] }, { axis, value: chosen[1] }];
  return [grid(cell, axis, path), deeper && isSplit(deeper)
    ? [h('p.deeper', null, kindName(steps), `, by ${AXES[deeper.splitBy]}:`), drawUnder(deeper, [...path, ...chosen])] : null];
}

/**
 * The whole drawing. A square with one tip is one box that says so.
 *
 * Used by: panel.js.
 */
export function drawInside(cell) {
  if (isSplit(cell)) {
    const several = boxesUnder(cell).filter(([, box]) => !isUnreached(box)).length > 2;
    return h('div.inside', null, drawUnder(cell, []), several && h('p.hint', null, 'Shift-click to pick more than one'));
  }
  return h('div.inside', null, h(`span.box.whole.${stateOf(cell)}`, null, isUnreached(cell) ? 'No word lands here' : 'every word'));
}

