// A cell's inside drawn small: one solid piece when every word gets the same tip, and one piece for each tip when not.

import { boxesUnder, isSplit, isTip, isUnreached, sameCell } from '../shared/places.js';
import { tipsUnder } from '../shared/book.js';
import { h } from './dom.js';
import { isChecked, store, tabOf } from './store.js';

/** The look of one box: is it written, checked, or the tip that is open now. */
export function stateOf(box) {
  if (isUnreached(box)) return 'unreached';
  if (!isTip(box)) return 'missing';
  if (store.openTip === box) return 'open-tip';
  return isChecked(box) ? 'checked' : 'unchecked';
}

const reached = (cell) => boxesUnder(cell).some(([, box]) => !isUnreached(box));

/** Neighbours that hold the same thing, as one run: the nine verb types of one tip are one piece, nine wide. */
function runsOf(cell) {
  const runs = [];
  for (const [value, box] of Object.entries(cell.boxes)) {
    if (!reached(box)) continue;
    const last = runs.at(-1);
    if (last && sameCell(last.box, box)) last.width += 1;
    else runs.push({ value, box, width: 1 });
  }
  return runs;
}

/**
 * The drawing. Each piece carries the path of its first box, so a click on the piece opens that box.
 *
 * Used by: matrix.js, in every square; tables.js, beside every table; inside.js, for a box that is split again.
 */
export function mini(cell, path = []) {
  const tips = tipsUnder(cell);
  const draw = (part, partPath, depth) => {
    if (!isSplit(part)) {
      return h(`i.piece.${stateOf(part)}.tone-${Math.max(0, tips.indexOf(part)) % 4}`, { 'data-path': JSON.stringify(partPath) });
    }
    const runs = runsOf(part);
    if (runs.length === 1) return draw(runs[0].box, [...partPath, runs[0].value], depth);
    return h(`span.${depth % 2 ? 'down' : 'across'}`, null, runs.map(({ value, box, width }) => {
      const piece = draw(box, [...partPath, value], depth + 1);
      piece.style.flexGrow = width;
      return piece;
    }));
  };
  return h('span.mini', { 'data-tab': tabOf(store.place) }, draw(cell, path, 0));
}
