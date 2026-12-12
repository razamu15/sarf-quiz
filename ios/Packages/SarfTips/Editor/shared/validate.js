// The README's rules for the book. Gives back what is wrong, in words; an empty list means the book is sound.
//
// Used by: the server, before every write; the page, to say so before sending; test/book.test.mjs.

import { COMMAND_SLOTS, SLOTS, settledOutside, valuesOfSplit } from './axes.js';
import { MATRIX_FILE, MATRIX_IDS, TABLES_FILE, TIPS_FILE, NO_SINGLE_PICK, isSplit, isTip } from './places.js';

const NO_TIP_REASONS = ['noWords', 'notWritten'];

export function validateBook(book) {
  const problems = [];
  const tipIds = new Set(), used = new Set();

  for (const { id, english, arabicExample } of book[TIPS_FILE].tips) {
    if (tipIds.has(id)) problems.push(`Two tips are called ${id}.`);
    tipIds.add(id);
    if (typeof english !== 'string' || !english.trim()) problems.push(`The tip ${id} has no sentence.`);
    if (arabicExample !== null && (typeof arabicExample !== 'string' || !arabicExample.trim())) {
      problems.push(`The tip ${id} has an empty Arabic example.`);
    }
  }

  const checkCell = (cell, facts, where) => {
    if (cell === undefined) return problems.push(`${where} is missing.`);
    if (isTip(cell)) {
      used.add(cell);
      if (!tipIds.has(cell)) problems.push(`${where} uses ${cell}, which is not in the book.`);
    } else if (isSplit(cell)) checkSplit(cell, facts, where);
    else if (!NO_TIP_REASONS.includes(cell?.noTip)) problems.push(`${where} is neither a tip, a split nor a reason for no tip.`);
  };

  const checkSplit = ({ splitBy, boxes }, facts, where) => {
    const values = valuesOfSplit(splitBy, facts);
    if (!values) return problems.push(`${where} is split by ${splitBy}, which is not something a tip can depend on.`);
    if (splitBy in facts) problems.push(`${where} is split by ${splitBy}, which is already settled there.`);
    if (splitBy === 'naqis' && facts.verbType) problems.push(`${where} is split by naqis inside one verb type.`);
    for (const extra of Object.keys(boxes).filter((value) => !values.includes(value))) {
      problems.push(`${where} has a box for ${extra}, which does not belong there.`);
    }
    for (const value of values) checkCell(boxes[value], { ...facts, [splitBy]: value }, `${where} › ${value}`);
  };

  for (const matrix of MATRIX_IDS) {
    const { id, grids } = book[MATRIX_FILE[matrix]];
    if (id !== matrix) problems.push(`${MATRIX_FILE[matrix]} calls itself ${id}.`);
    for (const { tense, lines, cells, noSinglePick } of grids) {
      const grid = [matrix, tense].filter(Boolean).join(' ');
      if (matrix === 'pronoun') {
        const named = lines.flatMap((line) => line.split('+')).sort().join();
        const slots = tense === 'amr' ? COMMAND_SLOTS : SLOTS;
        if (named !== [...slots].sort().join()) problems.push(`The lines of ${grid} do not name each pronoun once.`);
      }
      for (const was of lines) {
        const square = (picked) => ({ matrix, tense, was, picked, path: [] });
        for (const picked of Object.keys(cells[was] ?? {})) {
          if (picked === was) problems.push(`${grid}: ${was} against itself is no mistake and has no square.`);
          else if (!lines.includes(picked)) problems.push(`${grid}: ${picked} is not one of its lines.`);
        }
        for (const picked of lines.filter((line) => line !== was)) {
          checkCell(cells[was]?.[picked], settledOutside(square(picked)), `${grid}: was ${was}, picked ${picked}`);
        }
        if (matrix === 'pronoun') {
          checkCell(noSinglePick?.[was], settledOutside(square(NO_SINGLE_PICK)), `${grid}: was ${was}, no single pick`);
        }
      }
    }
  }

  const tableIds = new Set();
  for (const table of book[TABLES_FILE].tables) {
    if (tableIds.has(table.id)) problems.push(`Two tables are called ${table.id}.`);
    tableIds.add(table.id);
    if (!table.row || !table.when) problems.push(`The table ${table.id} does not say its row or when it is used.`);
    if (!table.bySharedSpelling) checkCell(table.cell, {}, table.id);
    else for (const [type, boxes] of Object.entries(table.bySharedSpelling)) {
      for (const [spelling, cell] of Object.entries(boxes)) checkCell(cell, { verbType: type }, `${table.id} › ${type} › ${spelling}`);
    }
  }

  for (const id of tipIds) if (!used.has(id)) problems.push(`The tip ${id} is used nowhere.`);
  return problems;
}
