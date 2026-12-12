// node --test ios/Packages/SarfTips/Editor/test/book.test.mjs
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { axesStillOpen } from '../shared/axes.js';
import {
  changeSentenceIn, changeTip, changedSentences, hashOfTip, join, newTipId, removeTip, split, tipById, tipsWithSameSentence, useTip, writeTip,
} from '../shared/book.js';
import { BOOK_FILES, NO_SINGLE_PICK, cellAt, factsAt, mirrorOf, placesOf } from '../shared/places.js';
import { validateBook } from '../shared/validate.js';

// A book small enough to read: the command's five pronoun lines, and nothing in the other matrices.
const LINES = ['2ms', '2md+2fd', '2mp', '2fs', '2fp'];
const squares = (cellFor) => Object.fromEntries(LINES.map((was) =>
  [was, Object.fromEntries(LINES.filter((picked) => picked !== was).map((picked) => [picked, cellFor(was, picked)]))]));

function smallBook() {
  const files = Object.fromEntries(BOOK_FILES.map((name) => [name, { id: name.replace(/^matrix-|\.json$/g, ''), grids: [] }]));
  files['tips.json'] = { tips: [
    { id: 'waw', english: 'The ending ـُوا is أَنْتُمْ. Look at the end.', arabicExample: 'اُكْتُبُوا' },
    { id: 'nun', english: 'The ending ـْنَ is أَنْتُنَّ. Look at the end.', arabicExample: 'اُكْتُبْنَ' },
  ] };
  files['other-tables.json'] = { tables: [{ id: 'voiceOfAnAmr', row: 'voice', when: 'Majhūl was picked.', cell: { noTip: 'notWritten' } }] };
  files['matrix-pronoun.json'].grids = [{
    tense: 'amr', lines: LINES,
    cells: squares((was, picked) => (was === '2fp' || picked === '2fp' ? 'nun' : 'waw')),
    noSinglePick: Object.fromEntries(LINES.map((was) => [was, 'waw'])),
  }];
  return files;
}

const square = { matrix: 'pronoun', tense: 'amr', was: '2mp', picked: '2fp', path: [] };
const everyKind = () => true;

test('the small book is sound, and so is the real one apart from what it already had wrong', () => {
  assert.deepEqual(validateBook(smallBook()), []);
  const folder = new URL('../../Sources/SarfTips/Resources/Book/', import.meta.url);
  const real = Object.fromEntries(BOOK_FILES.map((name) => [name, JSON.parse(readFileSync(new URL(name, folder), 'utf8'))]));
  assert.deepEqual(validateBook(real).filter((problem) => !problem.endsWith('is used nowhere.')), []);
});

test('changing a tip changes its words and nothing else, and leaves the first book alone', () => {
  const book = smallBook();
  const next = changeTip(book, 'waw', { english: 'ـُوا is أَنْتُمْ.', arabicExample: null });
  assert.equal(tipById(next, 'waw').english, 'ـُوا is أَنْتُمْ.');
  assert.equal(tipById(next, 'waw').arabicExample, null);
  assert.deepEqual(next['matrix-pronoun.json'], book['matrix-pronoun.json']);
  assert.deepEqual(book, smallBook());
});

test('a tip of its own goes to the square and its opposite, and the old tip stays where it was', () => {
  const mirror = mirrorOf(smallBook(), square);
  assert.deepEqual([mirror.was, mirror.picked], ['2fp', '2mp']);
  const next = writeTip(smallBook(), [square, mirror], { english: 'New.', arabicExample: null });
  assert.equal(cellAt(next, square), 'pronoun-amr-2mp-2fp');
  assert.equal(cellAt(next, mirror), 'pronoun-amr-2mp-2fp');
  assert.equal(placesOf(next, 'nun').length, placesOf(smallBook(), 'nun').length - 2);
  assert.deepEqual(validateBook(next), []);
});

test('the column for no single pick has no opposite', () => {
  assert.equal(mirrorOf(smallBook(), { ...square, picked: NO_SINGLE_PICK }), null);
});

test('a split names every value, starts with the same tip in each, and joins back to what it was', () => {
  const naqis = split(smallBook(), [square], 'naqis', everyKind);
  assert.deepEqual(cellAt(naqis, square), { splitBy: 'naqis', boxes: { ordinary: 'nun', naqis: 'nun' } });
  const types = split(naqis, [{ ...square, path: ['naqis'] }], 'verbType', everyKind);
  assert.deepEqual(Object.keys(cellAt(types, { ...square, path: ['naqis'] }).boxes), ['naqis_waw', 'naqis_ya']);
  assert.deepEqual(validateBook(types), []);
  assert.deepEqual(join(types, [square], 'nun'), smallBook());
});

test('a kind with no words gets no tip when a square is split', () => {
  const next = split(smallBook(), [square], 'form', (axis, value) => value !== 'IX');
  assert.deepEqual(cellAt(next, { ...square, path: ['IX'] }), { noTip: 'noWords' });
  assert.deepEqual(validateBook(next), []);
});

test('only what still varies can split a square', () => {
  assert.deepEqual(axesStillOpen(factsAt(smallBook(), square)), ['naqis', 'verbType', 'form']);
  assert.deepEqual(axesStillOpen({ tense: 'mudari', form: 'I', verbType: 'salim' }), ['voice', 'mood', 'pronoun']);
});

test('a tip that nothing uses any more leaves the book', () => {
  const nunPlaces = placesOf(smallBook(), 'nun');
  const next = useTip(smallBook(), nunPlaces, 'waw');
  assert.equal(tipById(next, 'nun'), undefined);
  assert.deepEqual(validateBook(next), []);
});

test('a place can be left with no tip, and a missing one filled', () => {
  const table = { table: 'voiceOfAnAmr', path: [] };
  const filled = writeTip(smallBook(), [table], { english: 'A command is always maʿrūf.', arabicExample: 'اُكْتُبْ' });
  assert.equal(cellAt(filled, table), 'voice-of-an-amr');
  assert.deepEqual(removeTip(filled, [table]), smallBook());
});

test('a new id never repeats one', () => {
  const book = writeTip(smallBook(), [square], { english: 'One.', arabicExample: null });
  assert.equal(newTipId(book, square), 'pronoun-amr-2mp-2fp-2');
  assert.equal(newTipId(book, { ...square, was: '2md+2fd', picked: NO_SINGLE_PICK, path: ['naqis'] }), 'pronoun-amr-2md-2fd-no-single-pick-naqis');
});

test('a changed sentence is offered to the tips that say it word for word', () => {
  const changes = changedSentences('The ending ـُوا is أَنْتُمْ. Look at the end.', 'The ending ـُوا is أَنْتُمْ. Read the last letters.');
  assert.deepEqual(changes, [['Look at the end.', 'Read the last letters.']]);
  const alike = tipsWithSameSentence(smallBook(), 'waw', changes);
  assert.deepEqual(alike.map((tip) => tip.id), ['nun']);
  const next = changeSentenceIn(smallBook(), ['nun'], changes);
  assert.equal(tipById(next, 'nun').english, 'The ending ـْنَ is أَنْتُنَّ. Read the last letters.');
});

test('a sentence added at the end changes no other tip', () => {
  assert.deepEqual(changedSentences('One.', 'One. Two.'), []);
});

test('an edited tip no longer matches the hash it was checked with', () => {
  const [tip] = smallBook()['tips.json'].tips;
  assert.equal(hashOfTip(tip), hashOfTip({ ...tip }));
  assert.notEqual(hashOfTip(tip), hashOfTip({ ...tip, english: `${tip.english} ` }));
  assert.notEqual(hashOfTip(tip), hashOfTip({ ...tip, arabicExample: null }));
});

test('the check names what is wrong', () => {
  const broken = (change) => { const book = smallBook(); change(book); return validateBook(book); };
  const cells = (book) => book['matrix-pronoun.json'].grids[0].cells;
  assert.deepEqual(broken((b) => { cells(b)['2mp']['2fp'] = 'gone'; }), ['pronoun amr: was 2mp, picked 2fp uses gone, which is not in the book.']);
  assert.deepEqual(broken((b) => { delete cells(b)['2mp']['2fp']; }), ['pronoun amr: was 2mp, picked 2fp is missing.']);
  assert.deepEqual(broken((b) => { cells(b)['2mp']['2mp'] = 'waw'; }), ['pronoun amr: 2mp against itself is no mistake and has no square.']);
  assert.deepEqual(broken((b) => { cells(b)['2mp']['2fp'] = { splitBy: 'naqis', boxes: { naqis: 'nun', other: 'nun' } }; }),
    ['pronoun amr: was 2mp, picked 2fp has a box for other, which does not belong there.', 'pronoun amr: was 2mp, picked 2fp › ordinary is missing.']);
  assert.deepEqual(broken((b) => { b['tips.json'].tips.push({ id: 'waw', english: 'Again.', arabicExample: null }); }), ['Two tips are called waw.']);
  assert.deepEqual(broken((b) => { b['tips.json'].tips.push({ id: 'idle', english: 'Idle.', arabicExample: null }); }), ['The tip idle is used nowhere.']);
});
