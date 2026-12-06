// Produce questions dump — the JS's write-the-word question for a fixed sample of drawn words, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/produce-questions.json
//
//   plans       two of the six standard plans of product-spec/screens/03-practice.md,
//               as write-the-word quizzes: the first-open plan, and the widest
//               (every tense, both voices, all moods). For each, its name, the
//               plan, and the questions.
//   questions   one line per question: its quizType and category, the word it
//               asks for (identity, the JS word spec), the prompt, the response,
//               and the feedback.
//
// WHERE THE WORDS COME FROM
//   CHOICE: 100 questions a plan, each made by the produce rule's own build
//   (relevance.js), which draws a word from the pool and hands it to
//   produceQuestion(), as a quiz does. Math.random is seeded first, so the same
//   words are drawn on every run. A word drawn twice is written twice.
//
// THE RULES THE FORMAT FOLLOWS
//   · The JS's own names and values, as dump-pool.mjs writes them, so any
//     mapping sits in the Swift test beside the assertion.
//   · CHOICE: the prompt's chips are left out. The Swift question has none:
//     the app makes the card's pills from the word spec.
//   · CHOICE: absence is null: a feedback with no reading ('' in the JS).
//   · One line per question, so a changed fact is a one-line diff.
//
//   node tools/dump-produce-questions.mjs            write the file
//   node tools/dump-produce-questions.mjs --check    fail if the committed file is
//                                                    not what a fresh dump produces
//
// Used by: a person, after a lexicon, engine, meaning or produce-builder change;
// and --check, before a commit that touches any of them. ProduceQuestionParityTests
// reads the file.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// FUTURE FIX, one seeded random: dump-parse-questions.mjs and
// dump-derived-questions.mjs have the same mulberry32; the
// dumps that seed Math.random should share one copy.
/**
 * A seeded stand-in for Math.random (mulberry32), installed before the quiz
 * modules load so every draw in the dump is the same on every run.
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
Math.random = seededRandom(20261109);

const { quizPlan } = await import('../js/quiz/quiz-plan.js');
const { wordPool } = await import('../js/quiz/word-pool.js');
const { QUESTION_RULES } = await import('../js/quiz/relevance.js');

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/produce-questions.json', import.meta.url));

const J = JSON.stringify;
const QUESTIONS_PER_PLAN = 100;
const PRODUCE = QUESTION_RULES.find((rule) => rule.id === 'produce');

/**
 * The two setups, out of the six the Practice spec measures: the one Practice
 * opens on, and the one that holds every chart.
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

/** What every standard plan shares. */
const SOUND_VERBS = { forms: ['I', 'II', 'X'], types: ['salim'], count: 10 };

/**
 * One question, written on one line, without the prompt's chips.
 *
 * Used by: planBlock below.
 */
function questionLine({ quizType, category, identity, prompt, response, feedback }) {
  const { kind, ask, radicals, gloss } = prompt;
  return `        ${J({
    quizType, category, identity,
    prompt: { kind, ask, radicals, gloss },
    response,
    feedback: { meaning: feedback.meaning || null, explanation: feedback.explanation },
  })}`;
}

/**
 * One plan's block: its name, the plan, and its questions.
 *
 * Used by: the text below.
 */
function planBlock({ name, tenses, voices, moods }) {
  const plan = quizPlan({ quizType: 'produce', tenses, voices, moods, ...SOUND_VERBS });
  const pool = wordPool(plan);
  const questions = [];
  for (let i = 0; i < QUESTIONS_PER_PLAN; i++) {
    const q = PRODUCE.build(pool);
    if (!q) throw new Error(`dump-produce-questions: ${name} drew no word`);
    questions.push(questionLine(q));
  }
  return `    {\n      "name": ${J(name)},\n      "plan": ${J(plan)},\n`
    + `      "questions": [\n${questions.join(',\n')}\n      ]\n    }`;
}

const text = `{\n  "plans": [\n${PLANS.map(planBlock).join(',\n')}\n  ]\n}\n`;

console.error(`produce-questions.json  ${PLANS.length} plans × ${QUESTIONS_PER_PLAN} questions`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-produce-questions.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
