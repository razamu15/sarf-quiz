// Tips dump — the tip table, and the tips the JS gives real wrong answers, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/tips.json
//
//   tips        the table, row by row in registration order: id, category,
//               en, and ar (null when the tip has no Arabic example).
//   judgements  one line per distinct wrong judgement: its category, the word
//               drawn, what was picked or typed against what was wanted, and
//               tipsFor() of it, in order. A parse row's line also carries its
//               card's Tense row's right chips, or null on a card that asks no
//               tense, since the two-tense tips read them.
//   sheets      one line per parse card answered wrong on more than one row:
//               each row's picks and verdict, and the two tips the answer sheet
//               shows.
//
// WHERE THE ANSWERS COME FROM
//   CHOICE: the four plans the smoke test's tip sweep drives, and three more
//   that reach the amr, a word written alike in both voices, and a word spelt
//   alike in two tenses. 300 questions a plan, from a seeded Math.random, so
//   the file is the same on every run.
//   CHOICE: each question is answered every way the sweep answers it, and a few
//   more, so triggers the sweep never reaches are compared too:
//   · a parse card: each row with each wrong chip, the rest right (the sweep);
//     each row left blank; each many-row with its right chips plus one wrong
//     one, with only its first right chip, and with its last right chip
//     swapped for a wrong one; every row wrong at once.
//   · a choice question: each wrong option (the sweep).
//   · a typed question: خطأ (the sweep); the word with its last letter's vowel
//     changed, its first letter's vowel changed, every mark taken off, its
//     last letter dropped, and an alif added after its last letter.
//   CHOICE: a judgement is dumped once: two with the same category, the same
//   drawn verb type, form, tense, mood and slot, the same picks or text, and
//   the same Tense row, are one line, as first met. Those are all a tip can read.
//
// THE RULES THE FORMAT FOLLOWS
//   · Value keys are the JS's own strings; the Swift test reads each one as the
//     option key its category holds.
//   · Absence is null: a tip with no Arabic, a word with no mood, a divergence
//     that does not apply.
//
//   node tools/dump-tips.mjs            write the file
//   node tools/dump-tips.mjs --check    fail if the committed file is not what
//                                       a fresh dump produces
//
// Used by: a person, after a change to tips.js, a builder or grading; and
// --check, before a commit that touches any of them. TipParityTests reads the
// file.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

/**
 * A seeded stand-in for Math.random (mulberry32), installed before the quiz
 * modules load so every draw and shuffle in the dump is the same on every run.
 *
 * Used by: everything below, through Math.random.
 */
function seededRandom(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6D2B79F5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
Math.random = seededRandom(20261107);

const { availableTypes } = await import('../js/lexicon/lexicon-service.js');
const { quizPlan } = await import('../js/quiz/quiz-plan.js');
const { wordPool } = await import('../js/quiz/word-pool.js');
const { questionStream } = await import('../js/quiz/quiz-run.js');
const { grade } = await import('../js/quiz/grading.js');
const { TIPS, tipsFor } = await import('../js/tips/tips.js');
const { clusters } = await import('../js/arabic-text.js');

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/tips.json', import.meta.url));

const J = JSON.stringify;
const PLAYABLE = availableTypes({ mahmuz: false, lafif: false });
const QUESTIONS_PER_PLAN = 300;

const PLANS = [
  // The smoke test's tip sweep, plan for plan.
  { quizType: 'identify', tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'II', 'IV', 'VIII', 'X'],
    types: ['salim', 'mudaaf', 'ajwaf_waw', 'naqis_ya', 'mithal_waw'], count: 10 },
  { quizType: 'derived', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I', 'II', 'IV', 'VIII', 'X'], types: ['salim', 'mudaaf'], count: 10 },
  { quizType: 'produce', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'IV'], types: ['salim', 'naqis_ya'], count: 10 },
  { quizType: 'fromMeaning', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'II'], types: ['salim'], count: 10 },
  // The active voice alone, so the voice row retires and an amr can be drawn.
  { quizType: 'identify', tenses: ['madi', 'mudari', 'amr'], voices: ['malum'], moods: ['raf', 'jazm'],
    forms: ['I', 'V'], types: ['salim', 'ajwaf_ya', 'naqis_waw'], count: 10 },
  // Hollow māḍīs, where بِعْتَ is both voices.
  { quizType: 'identify', tenses: ['madi'], voices: ['malum', 'majhul'], moods: ['raf'],
    forms: ['I'], types: ['ajwaf_ya', 'ajwaf_waw', 'mudaaf'], count: 10 },
  // Form IV's past and present, where أُكْتِبَ is past majhūl and present maʿlūm manṣūb.
  { quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb'],
    forms: ['IV'], types: ['salim', 'mudaaf'], count: 10 },
];

// Every tashkeel mark, as tips.js strips them, and the two vowels a changed
// letter is given.
const TASHKEEL = /[ً-ْٰ]/g;
const SHADDA = 'ّ';
const FATHA = 'َ';
const DAMMA = 'ُ';

/**
 * One letter of a word with its vowel changed: its marks off, its shadda kept,
 * and a ḍamma put on, or a fatḥa where it already had a ḍamma.
 *
 * Used by: typedWrongs().
 */
function revowel(cluster) {
  const letter = cluster.replace(TASHKEEL, '');
  const shadda = cluster.includes(SHADDA) ? SHADDA : '';
  return letter + shadda + (cluster.includes(DAMMA) ? FATHA : DAMMA);
}

/**
 * What a typed question is answered with, each one wrong.
 *
 * Used by: submissionsOf().
 */
function typedWrongs(accepted) {
  const cs = clusters(accepted);
  const last = cs.length - 1;
  return [
    'خطأ',
    [...cs.slice(0, last), revowel(cs[last])].join(''),
    [revowel(cs[0]), ...cs.slice(1)].join(''),
    accepted.replace(TASHKEEL, ''),
    cs.slice(0, last).join(''),
    // One letter past the word: يَنْصُرَا for يَنْصُرَ.
    accepted + 'ا',
  ].map((w) => w.normalize('NFC')).filter((w) => w !== accepted);
}

/**
 * Every submission one question is answered with here, as grade() takes it.
 * The last one for a parse card is every row wrong at once.
 *
 * Used by: the loop below.
 */
function submissionsOf(q) {
  if (q.response.mode === 'parse') {
    const rows = q.response.axes;
    // CHOICE: a one-pick row is answered right with its first right chip:
    // يُكْتَبُ's Form row is I and IV alike, and the screen sends one of them.
    const right = Object.fromEntries(rows.map((r) => [
      r.axis, r.select === 'one' ? r.correct.slice(0, 1) : [...r.correct],
    ]));
    const wrongKeys = (row) => row.options.map((o) => o.valueKey).filter((k) => !row.correct.includes(k));
    const out = [];
    for (const row of rows) {
      for (const k of wrongKeys(row)) out.push({ ...right, [row.axis]: [k] });
      out.push({ ...right, [row.axis]: [] });
      // A one-row takes a single chip: a second tap replaces the first.
      if (row.select === 'many') {
        const [firstWrong] = wrongKeys(row);
        if (firstWrong) out.push({ ...right, [row.axis]: [...row.correct, firstWrong] });
        if (row.correct.length > 1) out.push({ ...right, [row.axis]: [row.correct[0]] });
        // As many picks as right chips, one of them wrong: هِيَ and هُوَ for هِيَ and أَنْتَ.
        if (row.correct.length > 1 && firstWrong) {
          out.push({ ...right, [row.axis]: [...row.correct.slice(0, -1), firstWrong] });
        }
      }
    }
    out.push(Object.fromEntries(rows.map((r) => [r.axis, wrongKeys(r).slice(0, 1)])));
    return out;
  }
  if (q.response.mode === 'choice') {
    return q.response.options.map((o) => o.valueKey)
      .filter((k) => !q.response.correct.includes(k)).map((k) => [k]);
  }
  return typedWrongs(q.response.accepted[0]).map((w) => [w]);
}

/**
 * The word a question drew, as the Swift test rebuilds its WordSpec.
 *
 * Used by: judgementLine(), sheetLine().
 */
function wordOf(q) {
  const { rootKey, formId, tense, voice, mood, slot, derivedKind } = q.identity;
  return { rootKey, form: formId, tense, voice, mood, slot, derivedNounType: derivedKind };
}

/**
 * The right chips of a parse card's Tense row: madi and mudari for أُكْتِبَ.
 * Null on a card that asks no tense.
 *
 * Used by: judgementLine().
 */
function tenseRowWanted(q) {
  const row = q.response.axes.find((r) => r.axis === 'tense');
  return row ? row.correct : null;
}

// What has been dumped so far, by what the tips can read of it.
const seenJudgements = new Set();
const seenSheets = new Set();

/**
 * One wrong judgement and its tips, or null when one the tips cannot tell
 * apart from it is already dumped.
 *
 * Used by: the loop below.
 */
function judgementLine(q, j) {
  const { verbType, formId, tense, mood, slot } = q.identity;
  const tenseRow = q.response.mode === 'parse' ? tenseRowWanted(q) : null;
  const signature = J([
    q.category, j.axis, verbType, formId, tense, mood, slot, j.given, j.expected, j.divergeAt, tenseRow,
  ]);
  if (seenJudgements.has(signature)) return null;
  seenJudgements.add(signature);
  const category = j.axis ?? q.category;
  const tips = tipsFor(q, j).map((t) => t.id);
  if (q.response.mode === 'input') {
    return J({ category, word: wordOf(q), typed: j.given[0], acceptedWord: j.expected[0], divergeAt: j.divergeAt, tips });
  }
  if (q.response.mode === 'parse') {
    return J({ category, word: wordOf(q), picked: j.given, wanted: j.expected, tenseRowWanted: tenseRow, tips });
  }
  return J({ category, word: wordOf(q), picked: j.given, wanted: j.expected, tips });
}

/**
 * One parse card answered wrong on more than one row, with the two tips its
 * sheet shows, picked as the quiz screen picks them: each judgement's tips in
 * card order, the first two. Null when already dumped.
 *
 * Used by: the loop below.
 */
function sheetLine(q, a) {
  const rows = a.parts.map((p) => ({ axis: p.axis, wanted: p.expected, picked: p.given, isCorrect: p.correct }));
  const word = wordOf(q);
  const signature = J([q.identity.verbType, word.form, word.tense, word.mood, word.slot, rows]);
  if (seenSheets.has(signature)) return null;
  seenSheets.add(signature);
  const shown = a.parts.flatMap((p) => tipsFor(q, p)).slice(0, 2).map((t) => t.id);
  return J({ word, rows, shown });
}

const tally = { questions: 0, judgements: 0, sheets: 0 };
const judgementLines = [];
const sheetLines = [];
for (const plan of PLANS) {
  let n = 0;
  for (const q of questionStream(wordPool(quizPlan(plan), PLAYABLE))) {
    if (++n > QUESTIONS_PER_PLAN) break;
    tally.questions += 1;
    for (const given of submissionsOf(q)) {
      const a = grade(q, given);
      if (a.correct) throw new Error(`${q.category}: ${J(given)} graded right`);
      for (const j of a.parts ?? [a]) {
        if (j.correct) continue;
        const line = judgementLine(q, j);
        if (line) judgementLines.push(line);
      }
      if (a.parts && a.parts.filter((p) => !p.correct).length > 1) {
        const line = sheetLine(q, a);
        if (line) sheetLines.push(line);
      }
    }
  }
}
tally.judgements = judgementLines.length;
tally.sheets = sheetLines.length;

const tipLines = TIPS.map((t) => J({ id: t.id, category: t.category, en: t.en, ar: t.ar ?? null }));
const text = `{\n  "tips": [\n    ${tipLines.join(',\n    ')}\n  ],\n`
  + `  "judgements": [\n    ${judgementLines.join(',\n    ')}\n  ],\n`
  + `  "sheets": [\n    ${sheetLines.join(',\n    ')}\n  ]\n}\n`;

console.error(
  `tips.json  ${TIPS.length} tips\n`
  + `           ${tally.judgements} distinct wrong judgements and ${tally.sheets} cards wrong on several rows,`
  + ` from ${tally.questions} questions`,
);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-tips.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
