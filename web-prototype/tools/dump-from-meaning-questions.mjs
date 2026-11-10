// From-meaning questions dump — the JS's match-the-meaning question for a fixed sample of drawn words, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/from-meaning-questions.json
//
//   rootsHash   the hash golden-corpus.json carries, so the Swift test can tell
//               a stale dump from a wrong question before it compares anything.
//   plans       two standard plans of product-spec/screens/03-practice.md as
//               the fromMeaning quiz type: the first-open plan and the widest
//               (every tense, both voices, all moods). For each, the plan, and
//               QUESTIONS_PER_PLAN draws, one line each:
//     draw      the random numbers pool.draw() used, in order
//     drawn     the word it drew: root, form, chart, slot and the word itself
//     build     the random numbers fromMeaningQuestion() used, in order
//     question  what fromMeaningQuestion() made of it, under the JS's own
//               names: its identity, prompt, response and feedback. null when
//               it made none.
//
// THE RULES THE FORMAT FOLLOWS
//   CHOICE: Math.random is replaced by a seeded source, and every number it
//   hands out is written down. The builder picks its wrong options at random,
//   so the same word gives different options on each run; with the numbers,
//   the Swift test hands its builder the same ones and must pick the same
//   options. The draw's numbers are kept apart from the builder's, so the Swift
//   maker can be handed the drawn word alone.
//   · Each number is an odd whole number below 2^32, and Math.random returns it
//     over 2^32. JS picks floor(r × n); Swift's randomElement picks the high
//     word of (number << 32) × n, the same index. Odd, so Swift never draws again
//     to stay unbiased.
//   · The JS's own names and values, copied as they are, so any mapping sits in
//     the Swift test beside the assertion. The options are in the JS's shuffled
//     order; the Swift test compares them as a set.
//   · Each plan lists its tenses, voices and moods in their case order, so the
//     JS's charts come in the order Swift's QuizPlan.charts gives them.
//   · One line per draw, so a changed question is a one-line diff.
//   CHOICE: the dump runs `export-content.mjs --check` first and stops if it
//   fails, because the hash it writes would then not be the hash of the lexicon
//   it drew from.
//
//   node tools/dump-from-meaning-questions.mjs            write the file
//   node tools/dump-from-meaning-questions.mjs --check    fail if the committed
//                                                         file is not what a
//                                                         fresh dump produces
//
// Used by: a person, after a lexicon, engine, meaning or from-meaning builder
// change; and --check, before a commit that touches any of them.
// FromMeaningQuestionParityTests reads the file.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { quizPlan } from '../js/quiz/quiz-plan.js';
import { wordPool } from '../js/quiz/word-pool.js';
import { fromMeaningQuestion } from '../js/quiz/builders/from-meaning.js';

const OUT_FILE = fileURLToPath(new URL(
  '../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/from-meaning-questions.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;
// CHOICE: 60 draws per plan, 120 in all (about 154 KB): each plan draws every
// one of its charts and forms, and the file stays small enough to read in a diff.
const QUESTIONS_PER_PLAN = 60;
const SEED = 0x5eed;

/**
 * The two standard plans dumped, as dump-pool.mjs names them. Both are sound
 * verbs in forms I, II and X.
 *
 * Used by: the plans list below.
 */
const PLANS = [
  { name: 'first open', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'] },
  {
    name: 'every tense, both voices, all moods',
    tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'],
  },
];

/**
 * What both plans share.
 *
 * Used by: planBlock below.
 */
const SOUND_VERBS = { forms: ['I', 'II', 'X'], types: ['salim'], count: 10 };

/**
 * Mulberry32: the same odd numbers below 2^32 for the same seed, on every run.
 *
 * Used by: Math.random below.
 */
function seededNumbers(seed) {
  let state = seed;
  return () => {
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) | 1) >>> 0;
  };
}

const nextNumber = seededNumbers(SEED);
/**
 * The numbers handed out since the last `record()`, or null when nothing is listening.
 *
 * Used by: Math.random and record below.
 */
let tape = null;
Math.random = () => {
  const number = nextNumber();
  tape?.push(number);
  return number / 2 ** 32;
};

/**
 * What `run` returns, and the random numbers it used.
 *
 * Used by: drawLine below.
 */
function record(run) {
  tape = [];
  const value = run();
  const used = tape;
  tape = null;
  return { value, used };
}

/**
 * One draw and the question made of it, on one line.
 *
 * Used by: planBlock below.
 */
function drawLine(pool) {
  const draw = record(() => pool.draw());
  if (!draw.value) throw new Error('dump-from-meaning-questions: a standard plan drew no word');
  const { spec, slot, word } = draw.value;
  const build = record(() => fromMeaningQuestion(draw.value, pool.charts));
  const q = build.value;
  return J({
    draw: draw.used,
    drawn: {
      rootKey: spec.root.root.join(''), formId: spec.formId,
      tense: spec.tense, voice: spec.voice, mood: spec.mood, slot, word,
    },
    build: build.used,
    question: q && {
      identity: q.identity,
      prompt: q.prompt,
      response: { mode: q.response.mode, options: q.response.options, correct: q.response.correct },
      feedback: q.feedback,
    },
  });
}

/**
 * How many draws made a question and how many made none, for the summary line.
 *
 * Used by: planBlock, and the summary line below.
 */
const tally = { questions: 0, none: 0 };

/**
 * One plan and its draws.
 *
 * Used by: the text below.
 */
function planBlock({ name, tenses, voices, moods }) {
  const plan = quizPlan({ quizType: 'fromMeaning', tenses, voices, moods, ...SOUND_VERBS });
  const pool = wordPool(plan);
  const lines = Array.from({ length: QUESTIONS_PER_PLAN }, () => drawLine(pool));
  for (const line of lines) tally[JSON.parse(line).question ? 'questions' : 'none'] += 1;
  return `    {\n      "name": ${J(name)},\n      "plan": ${J(plan)},\n`
    + `      "draws": [\n        ${lines.join(',\n        ')}\n      ]\n    }`;
}

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-from-meaning-questions: the export is stale. `
    + 'Run node tools/export-content.mjs first.');
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const blocks = PLANS.map(planBlock);
const text = `{\n  "rootsHash": ${J(rootsHash)},\n  "plans": [\n${blocks.join(',\n')}\n  ]\n}\n`;

console.error(`from-meaning-questions.json  ${PLANS.length} plans × ${QUESTIONS_PER_PLAN} draws: `
  + `${tally.questions} questions, ${tally.none} draws that made none`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-from-meaning-questions.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
