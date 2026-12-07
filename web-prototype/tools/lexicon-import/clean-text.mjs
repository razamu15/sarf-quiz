// Turns one of the site's meaning strings into clean, separate meanings.
//
// A Form I meaning on the site looks like this (with <i> tags and stray marks):
//
//   (katb, كتابة kitāba) to write, pen (هـ s. th.); to compose; كتب الكتاب to draw up ...
//   └── the maṣdars ───┘ └── sense ──┘ └ object ┘  └ sense ─┘  └── an idiom: cut ─────
//
// Nothing here guesses. A part that can't be read is left out and the caller
// records that it is missing.

const ARABIC = /[ء-ي]/;
// Wehr's signs for a direct object: ه (someone) and هـ (something).
const DIRECT_OBJECT = /^(ه|هـ)(\s|,|$)/;

/**
 * The text without tags and invisible marks, and with the site's ھ written as ه.
 * Used by: every function here, parse.mjs (headwords).
 */
export function plain(text) {
  return text
    .replace(/<[^>]*>/g, '')
    .replace(/[\u200E\u200F]/g, '')
    .replace(/\u06BE/g, 'ه')
    .replace(/\s+/g, ' ')
    .trim();
}

/** The index just past the bracket group that opens at `start`, or null if it never closes. */
function endOfGroup(text, start) {
  let depth = 0;
  for (let i = start; i < text.length; i += 1) {
    if (text[i] === '(') depth += 1;
    if (text[i] === ')') {
      depth -= 1;
      if (depth === 0) return i + 1;
    }
  }
  return null;
}

/** The text as plain characters, each marked with whether the site printed it in italics. */
function withItalics(text) {
  const chars = [];
  let italic = false;
  for (const piece of text.replace(/[\u200E\u200F]/g, '').replace(/\u06BE/g, 'ه').split(/(<[^>]*>)/)) {
    if (piece === '<i>') italic = true;
    else if (piece === '</i>') italic = false;
    else if (!piece.startsWith('<')) for (const char of piece) chars.push({ char, italic });
  }
  return chars;
}

/**
 * Splits a meaning into what the site prints before the first sense, and the senses.
 *
 * Before a verb's first "to ..." the site prints only notes in brackets,
 * transliterations in italics, and Arabic. Anything else there is an English
 * word, which means the row is a noun whose gloss happens to contain "to".
 *
 *   ") (1st pers. perf. nimtu) a (naum, نيام niyām) to sleep; to go to bed"
 *     →  { isVerb: true, bracketGroups: ["1st pers. perf. nimtu", "naum, نيام niyām"],
 *          italicNotes: ["a"], senses: "to sleep; to go to bed" }
 *   "falcon"  →  { isVerb: false, ... }
 *
 * Used by: parse.mjs.
 */
export function openingOf(text) {
  const chars = withItalics(text);
  const plainText = chars.map(({ char }) => char).join('');
  // Find the first "to " that is outside brackets and not italic.
  let depth = 0;
  let sensesStart = null;
  for (let i = 0; i < chars.length && sensesStart === null; i += 1) {
    const { char, italic } = chars[i];
    if (char === '(') depth += 1;
    // OCR left stray closing brackets, so the depth never goes below zero.
    if (char === ')') depth = Math.max(0, depth - 1);
    const startsWord = i === 0 || /[\s)]/.test(chars[i - 1].char);
    if (depth === 0 && !italic && startsWord && /^to\s/.test(plainText.slice(i, i + 3))) sensesStart = i;
  }
  const notVerb = { isVerb: false, bracketGroups: [], italicNotes: [], senses: '' };
  if (sensesStart === null) return notVerb;

  const bracketGroups = [];
  const italicNotes = [];
  let group = null;
  let note = '';
  depth = 0;
  for (let i = 0; i < sensesStart; i += 1) {
    const { char, italic } = chars[i];
    if (char === '(') {
      depth += 1;
      if (depth === 1) { group = ''; continue; }
    }
    if (char === ')') {
      if (depth === 1 && group !== null) { bracketGroups.push(group.trim()); group = null; }
      depth = Math.max(0, depth - 1);
      continue;
    }
    if (depth > 0) { group += char; continue; }
    if (italic && !/[,]/.test(char)) { note += char; continue; }
    if (note.trim()) italicNotes.push(note.trim());
    note = '';
    // Outside brackets and italics, only spacing, commas and Arabic may come before a verb's senses.
    if (!/[\s,.ء-ْ]/.test(char)) return notVerb;
  }
  if (note.trim()) italicNotes.push(note.trim());
  return { isVerb: true, bracketGroups, italicNotes, senses: plainText.slice(sensesStart).replace(/\s+/g, ' ').trim() };
}

/** Cuts `text` at each `;` that is outside brackets. */
function splitOutsideBrackets(text) {
  const parts = [];
  let depth = 0;
  let from = 0;
  for (let i = 0; i < text.length; i += 1) {
    if (text[i] === '(') depth += 1;
    if (text[i] === ')') depth = Math.max(0, depth - 1);
    if (text[i] === ';' && depth === 0) {
      parts.push(text.slice(from, i));
      from = i + 1;
    }
  }
  parts.push(text.slice(from));
  return parts.map((part) => part.trim()).filter(Boolean);
}

/** A bracket that names the verb's objects: "(ه s. o.)", "(على over)". */
const isObjectMarker = (group) => ARABIC.test(group) || /s\. ?o\.|s\. ?th\./.test(group);

/** One sense with its object brackets taken out and its abbreviations spelled out. */
function cleanSense(sense) {
  let out = '';
  let i = 0;
  while (i < sense.length) {
    if (sense[i] === '(') {
      const end = endOfGroup(sense, i);
      if (end !== null && isObjectMarker(sense.slice(i + 1, end - 1))) {
        i = end;
        continue;
      }
    }
    out += sense[i];
    i += 1;
  }
  return out
    .replace(/\bs\. ?o\.(’s|'s)?/g, (_, possessive) => (possessive ? 'someone’s' : 'someone'))
    .replace(/\bs\. ?th\./g, 'something')
    .replace(/\bo\. ?s\./g, 'oneself')
    // A bracket holding an abbreviation is a usage tag, not meaning: "(med.)", "(q. v.)".
    .replace(/\s*\((?:[a-z]+\. ?)+\)/g, '')
    .replace(/\s+([,.])/g, '$1')
    .replace(/\s+/g, ' ')
    .replace(/[\s,.]+$/, '')
    .trim();
}

/** Verbs that mean nothing as a quiz meaning without the words after them. */
const VERBS_THAT_NEED_THEIR_REST = new Set(['be', 'become', 'make', 'get', 'have', 'cause', 'let']);

/**
 * The quiz meaning: the first sense up to its first comma outside brackets, or
 * null when it has no such comma or the cut leaves no meaning.
 * "to write, pen, write down" → "to write".
 * Used by: meaningsOf.
 */
export function quizHeadOf(sense) {
  let depth = 0;
  for (let i = 0; i < sense.length; i += 1) {
    if (sense[i] === '(') depth += 1;
    if (sense[i] === ')') depth = Math.max(0, depth - 1);
    if (sense[i] === ',' && depth === 0) {
      const head = sense.slice(0, i).trim();
      // A head is a whole "to ..." phrase; anything shorter is no head at all.
      if (!/^to \S/.test(head)) return null;
      // "to be, come, go, or act, before someone": the verb alone says nothing.
      if (VERBS_THAT_NEED_THEIR_REST.has(head.slice(3))) return null;
      // "to take, or seek to take, fire": the comma opens an aside, not a list of meanings.
      if (/^\s*(or|and)\s/.test(sense.slice(i + 1))) return null;
      return head;
    }
  }
  return null;
}

/**
 * The separate meanings of a verb, in the site's order, and whether any of them
 * names a direct object. The quiz asks meanings[0]: the first sense cut at its
 * first comma, put in front of the full list when the cut makes it shorter.
 *
 *   "to write, pen (هـ s. th.); to compose; كتب الكتاب to draw up the contract"
 *     →  { meanings: ["to write", "to write, pen", "to compose"],
 *          firstSense: "to write, pen", takesDirectObject: true }
 *
 * It stops at the first part that isn't a plain "to ..." sense, because what
 * follows a verb's senses is idioms and examples. `takesDirectObject` is true
 * or null, never false: no object sign is not proof the verb takes none.
 * `firstSense` is null when there is no meaning at all.
 * Used by: parse.mjs.
 */
export function meaningsOf(senses) {
  const { senses: readSenses, takesDirectObject } = sensesOf(senses);
  const firstSense = readSenses[0] ?? null;
  const head = firstSense === null ? null : quizHeadOf(firstSense);
  const meanings = head === null ? readSenses : [head, ...readSenses];
  return { meanings, firstSense, takesDirectObject };
}

/** The cleaned senses, in order, and whether any names a direct object. */
function sensesOf(senses) {
  const meanings = [];
  let takesDirectObject = null;
  for (const part of splitOutsideBrackets(senses)) {
    const whole = cleanSense(part);
    // An idiom runs on after a comma inside a sense: "to study, على العلم درس to study under ...".
    // The sense is kept up to the comma before the Arabic, and nothing after it is read.
    const arabicAt = whole.search(ARABIC);
    const cleaned = arabicAt === -1 ? whole : whole.slice(0, whole.lastIndexOf(',', arabicAt) + 1).replace(/[\s,]+$/, '');
    if (!/^to\s/.test(cleaned)) break;
    for (const group of part.matchAll(/\(([^()]*)\)/g)) {
      if (DIRECT_OBJECT.test(group[1].trim())) takesDirectObject = true;
    }
    if (!meanings.includes(cleaned)) meanings.push(cleaned);
    if (arabicAt !== -1) break;
  }
  return { senses: meanings, takesDirectObject };
}

/**
 * The maṣdars a Form I meaning opens with, as the site prints them.
 *
 *   ["1st pers. perf. nimtu", "naum, نيام niyām"]
 *     →  [{ arabic: null, transliteration: "naum" }, { arabic: "نيام", transliteration: "niyām" }]
 *
 * The Arabic is unvowelled where the site gives it, and null where it doesn't.
 * A bracket that is a grammar note ("1st pers. perf.") holds no maṣdar.
 * Used by: parse.mjs.
 */
export function masdarHintsOf(bracketGroups) {
  return bracketGroups
    .filter((group) => !/pers\.|perf\.|pass\.|imp\./.test(group))
    .flatMap((group) => group.split(','))
    .map((item) => {
      const arabic = item.match(/[ء-ي]+/)?.[0] ?? null;
      const transliteration = item.replace(/[ء-ْ]+/g, '').trim();
      return { arabic, transliteration: transliteration || null };
    })
    .filter((hint) => hint.arabic !== null || hint.transliteration !== null);
}
