// Rough automatic hints about one model answer. They are heuristics to help a
// human skim 140 answers, not a verdict: a flag can be wrong both ways.
//
//   rightWord       does the answer contain the exact word being explained?
//                   'exact' | 'reordered' (same marks, other order)
//                   | 'different-vowels' (same letters) | 'absent'
//   unknownArabic   Arabic words (2+ letters) whose bare letters are not part
//                   of any Arabic the case supplied: possible invention.
//
// Used by: runner.mjs (after every answer), report.mjs (shown beside it).

const MARK = 'ً-ٰٟـ';
const LETTER = 'ء-يٱ-ۓ';
const TOKEN = new RegExp(`[${LETTER}${MARK}]+`, 'g');
const MARKS = new RegExp(`[${MARK}]`, 'g');
const CLUSTER = new RegExp(`[${LETTER}][${MARK}]+`, 'g');

/** Letters only: marks removed, alif forms and alif maqṣūra unified. */
export const bareLetters = (s) => s.replace(MARKS, '').replace(/[أإآٱ]/g, 'ا').replace(/ى/g, 'ي');

/** The Arabic words in a string, as written. */
export const arabicTokens = (s) => s.match(TOKEN) ?? [];

/** Same text with the marks after each letter in a fixed order, so mark order does not matter. */
function canonical(s) {
  return s.normalize('NFC').replace(CLUSTER, (cluster) => {
    const [letter, ...marks] = [...cluster];
    return letter + marks.sort().join('');
  });
}

/** Every string inside a value, however deeply nested. */
function strings(value, out = []) {
  if (typeof value === 'string') out.push(value);
  else if (Array.isArray(value)) value.forEach((v) => strings(v, out));
  else if (value && typeof value === 'object') Object.values(value).forEach((v) => strings(v, out));
  return out;
}

/** The bare-letter forms of every Arabic word the case supplies, plus the root joined (ن-ص-ر -> نصر). */
export function suppliedBare(c) {
  const words = new Set();
  for (const text of strings(c)) for (const tok of arabicTokens(text)) words.add(bareLetters(tok));
  if (c.facts?.rootLetters) words.add(bareLetters(c.facts.rootLetters.replace(/[\s-]/g, '')));
  return [...words].filter(Boolean);
}

/** Hints for one answer text against its case. */
export function sanityFlags(text, c) {
  const body = text ?? '';
  const word = c.focusWord;
  let rightWord = 'absent';
  if (body.includes(word)) rightWord = 'exact';
  else if (canonical(body).includes(canonical(word))) rightWord = 'reordered';
  else if (arabicTokens(body).some((t) => bareLetters(t) === bareLetters(word))) rightWord = 'different-vowels';

  const supplied = suppliedBare(c);
  const unknown = [];
  for (const tok of arabicTokens(body)) {
    const bare = bareLetters(tok);
    if (bare.length < 2) continue;
    if (!supplied.some((s) => s.includes(bare)) && !unknown.includes(tok)) unknown.push(tok);
  }
  return { rightWord, unknownArabic: unknown };
}
