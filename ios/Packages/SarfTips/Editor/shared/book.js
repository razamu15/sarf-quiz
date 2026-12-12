// What can be done to the tip book. Each change takes a book and gives back a new one; nothing is changed in place.
// A book is its files, by name: { 'tips.json': …, 'matrix-pronoun.json': …, … }.
//
// Used by: the page, for every edit; test/book.test.mjs. The server checks the result with validate.js.

import { valuesOfSplit } from './axes.js';
import { TIPS_FILE, boxesUnder, cellAt, everyBox, factsAt, holderOf, isSplit, isTip, isUnreached } from './places.js';

export const tipsOf = (book) => book[TIPS_FILE].tips;
export const tipById = (book, id) => tipsOf(book).find((tip) => tip.id === id);

const usedTips = (book) => new Set(everyBox(book).map(({ box }) => box).filter(isTip));

/** Puts a new cell at each place. A tip nothing uses any more leaves the book with it. */
function replaceCells(book, places, cellFor, addedTip = null) {
  const next = structuredClone(book);
  if (addedTip) tipsOf(next).push(addedTip);
  for (const place of places) {
    const { holder, key } = holderOf(next, place);
    holder[key] = cellFor(place);
  }
  const before = usedTips(book), after = usedTips(next);
  next[TIPS_FILE].tips = tipsOf(next).filter((tip) => after.has(tip.id) || !before.has(tip.id));
  return next;
}

/** Changes a tip's words wherever it is used. */
export function changeTip(book, id, { english, arabicExample }) {
  const next = structuredClone(book);
  Object.assign(tipById(next, id), { english, arabicExample });
  return next;
}

/** Gives these boxes a new tip of their own. */
export function writeTip(book, places, { english, arabicExample }) {
  const id = newTipId(book, places[0]);
  return replaceCells(book, places, () => id, { id, english, arabicExample });
}

/** Gives these boxes a tip that is already in the book. */
export const useTip = (book, places, id) => replaceCells(book, places, () => id);

/** Leaves these boxes with no tip, so the student sees none. */
export const removeTip = (book, places) => replaceCells(book, places, () => ({ noTip: 'notWritten' }));

/**
 * Splits each box by an axis. Every new box starts with what the whole one held, so nothing a student sees changes yet.
 * `hasWords(axis, value, facts)` says whether a word of that kind can exist; a kind with none gets no tip.
 */
export function split(book, places, axis, hasWords) {
  return replaceCells(book, places, (place) => {
    const facts = factsAt(book, place), held = cellAt(book, place);
    const boxes = valuesOfSplit(axis, facts)
      .map((value) => [value, hasWords(axis, value, facts) ? structuredClone(held) : { noTip: 'noWords' }]);
    return { splitBy: axis, boxes: Object.fromEntries(boxes) };
  });
}

/** Turns a split back into one box that holds this tip. */
export const join = (book, places, tipId) => replaceCells(book, places, () => tipId);

/** The tips a split holds, each once: what a join would choose from. */
export const tipsUnder = (cell) => [...new Set(boxesUnder(cell).map(([, box]) => box).filter(isTip))];

/** Whether a place can be given a tip: some word reaches it and it is one box. */
export const takesATip = (cell) => cell !== undefined && !isSplit(cell) && !isUnreached(cell);

/** An id in the book's own style, from where the tip is first used: `pronoun-mudari-3mp-3fp-naqis`. */
export function newTipId(book, place) {
  const where = place.table ? [place.table.replace(/[A-Z]/g, (c) => `-${c}`)]
    : [place.matrix, place.tense, place.was, place.picked.replace(/[A-Z]{1}(?=[a-z])/g, (c) => `-${c}`)];
  const base = [...where, ...place.path].filter(Boolean).join('-').toLowerCase().replace(/[^a-z0-9]+/g, '-');
  const taken = new Set(tipsOf(book).map((tip) => tip.id));
  let id = base;
  for (let n = 2; taken.has(id); n += 1) id = `${base}-${n}`;
  return id;
}

const sentences = (text) => text.split(/(?<=[.!?])\s+/).filter(Boolean);

/** The sentences an edit changed, as [before, after]. Added and removed sentences have no pair, so they are left out. */
export function changedSentences(before, after) {
  const a = sentences(before), b = sentences(after);
  while (a.length && b.length && a[0] === b[0]) { a.shift(); b.shift(); }
  while (a.length && b.length && a.at(-1) === b.at(-1)) { a.pop(); b.pop(); }
  if (!a.length || !b.length) return [];
  return a.length === b.length ? a.map((from, i) => [from, b[i]]).filter(([from, to]) => from !== to)
    : [[a.join(' '), b.join(' ')]];
}

function withSentence(text, from, to) {
  const all = sentences(text), run = sentences(from);
  const at = all.findIndex((_, i) => run.every((sentence, j) => all[i + j] === sentence));
  if (at === -1) return text;
  all.splice(at, run.length, to);
  return all.join(' ');
}

const withSentences = (text, changes) => changes.reduce((t, [from, to]) => withSentence(t, from, to), text);

/** The other tips that hold one of the changed sentences word for word. */
export const tipsWithSameSentence = (book, id, changes) =>
  tipsOf(book).filter((tip) => tip.id !== id && withSentences(tip.english, changes) !== tip.english);

/** Makes the same sentence change in these tips. */
export function changeSentenceIn(book, ids, changes) {
  const next = structuredClone(book);
  for (const id of ids) {
    const tip = tipById(next, id);
    tip.english = withSentences(tip.english, changes);
  }
  return next;
}

/** A short fingerprint of a tip's words. A checked tip is stored with it, so an edited one is unchecked again. */
export function hashOfTip({ english, arabicExample }) {
  let a = 0xdeadbeef, b = 0x41c6ce57;
  for (const letter of `${english}\n${arabicExample ?? ''}`) {
    const code = letter.codePointAt(0);
    a = Math.imul(a ^ code, 2654435761);
    b = Math.imul(b ^ code, 1597334677);
  }
  a = Math.imul(a ^ (a >>> 16), 2246822507) ^ Math.imul(b ^ (b >>> 13), 3266489909);
  b = Math.imul(b ^ (b >>> 16), 2246822507) ^ Math.imul(a ^ (a >>> 13), 3266489909);
  return (b >>> 0).toString(16).padStart(8, '0') + (a >>> 0).toString(16).padStart(8, '0');
}
