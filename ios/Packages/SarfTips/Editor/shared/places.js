// Finding one box of the book, and listing every box.
//
//   { matrix: 'pronoun', tense: 'mudari', was: '3mp', picked: '3fp', path: ['naqis'] }
//   { table: 'endingInMadi', path: ['3ms', 'salim'] }

import { settledOutside } from './axes.js';

export const MATRIX_IDS = ['pronoun', 'form', 'voice', 'tense', 'irab'];
export const MATRIX_FILE = Object.fromEntries(MATRIX_IDS.map((id) => [id, `matrix-${id}.json`]));
export const TIPS_FILE = 'tips.json';
export const TABLES_FILE = 'other-tables.json';
export const BOOK_FILES = [TIPS_FILE, ...Object.values(MATRIX_FILE), TABLES_FILE];

/** The `picked` of the last column: nothing was picked, or pronouns from more than one line. */
export const NO_SINGLE_PICK = 'noSinglePick';

export const isTip = (cell) => typeof cell === 'string';
export const isSplit = (cell) => typeof cell === 'object' && cell.splitBy !== undefined;
export const isUnreached = (cell) => cell.noTip === 'noWords';
export const isMissing = (cell) => cell.noTip === 'notWritten';
export const sameCell = (a, b) => JSON.stringify(a) === JSON.stringify(b);

export const gridOf = (book, place) => book[MATRIX_FILE[place.matrix]].grids.find((g) => g.tense === place.tense);
export const tableOf = (book, id) => book[TABLES_FILE].tables.find((t) => t.id === id);

/** `pronounWrittenTheSame` is keyed by verb type and then by the pronouns spelled alike. Read as a split of splits. */
const asSplit = (bySharedSpelling) => ({
  splitBy: 'verbType',
  boxes: Object.fromEntries(Object.entries(bySharedSpelling)
    .map(([type, boxes]) => [type, { splitBy: 'sharedSpelling', boxes }])),
});

/** The whole inside of a square, or of a table. */
export function squareAt(book, place) {
  if (place.table) {
    const table = tableOf(book, place.table);
    return table?.bySharedSpelling ? asSplit(table.bySharedSpelling) : table?.cell;
  }
  const grid = gridOf(book, place);
  return place.picked === NO_SINGLE_PICK ? grid?.noSinglePick?.[place.was] : grid?.cells[place.was]?.[place.picked];
}

/** The cell a place's path leads to. Undefined when the path leads nowhere. */
export function cellAt(book, place) {
  return place.path.reduce((cell, value) => cell?.boxes?.[value], squareAt(book, place));
}

/** The object and key that hold a place's cell, so that it can be replaced in a copy of the book. */
export function holderOf(book, place) {
  let holder, key, rest = place.path;
  if (place.table) {
    const table = tableOf(book, place.table);
    if (table.bySharedSpelling) [holder, key, rest] = [table.bySharedSpelling[rest[0]], rest[1], rest.slice(2)];
    else [holder, key] = [table, 'cell'];
  } else if (place.picked === NO_SINGLE_PICK) [holder, key] = [gridOf(book, place).noSinglePick, place.was];
  else [holder, key] = [gridOf(book, place).cells[place.was], place.picked];
  for (const value of rest) [holder, key] = [holder[key].boxes, value];
  return { holder, key };
}

/** Everything settled about a word by the time you reach this box: { tense: 'mudari', pronoun: '3mp', naqis: 'naqis' }. */
export function factsAt(book, place) {
  const facts = settledOutside(place);
  let cell = squareAt(book, place);
  for (const value of place.path) {
    facts[cell.splitBy] = value;
    cell = cell.boxes[value];
  }
  return facts;
}

/** Every box under a cell, as [path, box], in reading order. */
export function boxesUnder(cell, path = []) {
  if (!isSplit(cell)) return [[path, cell]];
  return Object.entries(cell.boxes).flatMap(([value, box]) => boxesUnder(box, [...path, value]));
}

/** Every square of a matrix, in reading order, as places with an empty path. */
export function squaresOf(book, matrix) {
  return book[MATRIX_FILE[matrix]].grids.flatMap(({ tense, lines, noSinglePick }) => lines.flatMap((was) => {
    const picks = lines.filter((picked) => picked !== was);
    if (noSinglePick) picks.push(NO_SINGLE_PICK);
    return picks.map((picked) => ({ matrix, tense, was, picked, path: [] }));
  }));
}

export const tablePlaces = (book) => book[TABLES_FILE].tables.map((table) => ({ table: table.id, path: [] }));

const boxesByBook = new WeakMap();

/**
 * Every box of the book, as { place, box }. A book is never changed in place, so the list is worked out once for each.
 *
 * Used by: placesOf and the page's counts; validateBook.
 */
export function everyBox(book) {
  if (!boxesByBook.has(book)) {
    const squares = [...MATRIX_IDS.flatMap((id) => squaresOf(book, id)), ...tablePlaces(book)];
    boxesByBook.set(book, squares.flatMap((square) =>
      boxesUnder(squareAt(book, square)).map(([path, box]) => ({ place: { ...square, path }, box }))));
  }
  return boxesByBook.get(book);
}

/** Every place that uses a tip. */
export const placesOf = (book, tipId) => everyBox(book).filter(({ box }) => box === tipId).map(({ place }) => place);

/** The same box with "was" and "picked" the other way round. Null where there is none. */
export function mirrorOf(book, place) {
  if (place.table || place.picked === NO_SINGLE_PICK) return null;
  const mirror = { ...place, was: place.picked, picked: place.was };
  const cell = cellAt(book, mirror);
  return cell === undefined || isUnreached(cell) ? null : mirror;
}
