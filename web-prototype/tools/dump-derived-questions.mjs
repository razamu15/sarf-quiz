// Derived questions dump — the three derived-noun questions the JS asks about each verb, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/derived-questions.json
//
//   rootsHash   the hash golden-corpus.json carries, so the Swift test can tell
//               a stale dump from a wrong question before it compares anything.
//   plans       the first-open plan and the widest standard plan of
//               product-spec/screens/03-practice.md, as derived-noun quizzes:
//               each plan, and every verb its pool draws from, in pool order.
//   widestPoolGiveUps
//               the widest derived-noun plan (every verb type, every form), and
//               the verbs of its pool that some maker makes no question about,
//               for one noun type or at all, in pool order.
//   questions   one line per verb, question kind and noun type, for every verb
//               of either plan or of widestPoolGiveUps: what builders/derived.js
//               makes when it picks that noun type.
//
// THE RULES THE FORMAT FOLLOWS
//   CHOICE: every verb the pools draw from, not a sample: the two pools hold
//   the same 50, because a derived noun has no chart and the two plans differ
//   only in their chart chips.
//   CHOICE: the widest pool's verbs are written only where a maker gives up on
//   them, so where each maker gives up is compared for every verb type without
//   writing the questions of all 626 verbs. A verb is a give-up when one draw
//   per kind and noun type makes none: whether a maker gives up hangs on the
//   verb and the noun type, not on its shuffles, and a give-up's 200 draws a
//   line check that for it.
//   · The noun type is chosen, not drawn: a maker's first random pick is its
//     noun type, so the script answers that pick itself, once for each type the
//     verb has, and stops if the question that comes back is about another one.
//   · The wrong options are drawn at random from a longer list. Each line is
//     made 200 times, on a seeded source, and writes the wrong options found in
//     every draw, those found in any draw, and how many each draw offers. The
//     script stops if the prompt, the right answer, the reading or the
//     explanation changes from one draw to the next, or the count does.
//   · Absence is null: `question` is null for a noun type the maker can't ask
//     about. A line with a null `derivedKind` is a verb the maker refuses before
//     it picks a noun type (fewer than two nouns for pick-the-derivative, none
//     for the other two).
//   · Wrong options are written in a fixed order, forms in FORM_IDS order, noun
//     types in DERIVED_NOUN_TYPE_IDS order, words sorted, so a changed option is
//     a one-line diff. The Swift test compares them as sets.
//   · The dump runs `export-content.mjs --check` first and stops if it fails,
//     because the hash it writes would then not be the hash of the lexicon it
//     read.
//
//   node tools/dump-derived-questions.mjs            write the file
//   node tools/dump-derived-questions.mjs --check    fail if the committed file is
//                                                    not what a fresh dump produces
//
// Used by: a person, after a lexicon, engine, meaning or derived-builder change;
// and --check, before a commit that touches any of them. DerivedQuestionParityTests
// reads the file.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { quizPlan } from '../js/quiz/quiz-plan.js';
import { wordPool, derivativesOf } from '../js/quiz/word-pool.js';
import {
  derivativePickQuestion, derivativeKindQuestion, derivativeFormQuestion,
} from '../js/quiz/builders/derived.js';
import { FORM_IDS, DERIVED_NOUN_TYPE_IDS, VERB_TYPE_IDS } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/derived-questions.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;

/** How many times each line's question is made. Used by: linesFor and the summary line below. */
const DRAWS = 200;

/**
 * The two setups, as dump-pool.mjs names them, on the sound verbs of forms I,
 * II and X that every standard plan shares.
 *
 * Used by: the plans list below.
 */
const PLANS = [
  { name: 'first open', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'] },
  {
    name: 'every tense, both voices, all moods',
    tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'],
  },
].map(({ name, ...charts }) => ({
  name, plan: quizPlan({ quizType: 'derived', ...charts, forms: ['I', 'II', 'X'], types: ['salim'], count: 10 }),
}));

/**
 * Every verb type in every form, on the first-open chart chips: the widest pool
 * a derived-noun quiz can draw from.
 *
 * Used by: the widestPoolGiveUps list below.
 */
const WIDEST_PLAN = quizPlan({
  quizType: 'derived', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'],
  forms: FORM_IDS, types: VERB_TYPE_IDS, count: 10,
});

/**
 * Each question kind, by its category, and the JS maker that asks it.
 *
 * Used by: someMakerGivesUpOn and the questions list below.
 */
const MAKERS = [
  ['derivedPick', derivativePickQuestion],
  ['derivedKind', derivativeKindQuestion],
  ['derivedForm', derivativeFormQuestion],
];

/**
 * A seeded source of numbers in [0, 1): mulberry32. The same seed gives the
 * same numbers on every run, so the file is the same on every run.
 *
 * Used by: linesFor and someMakerGivesUpOn below.
 */
function seededRandom(seed) {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6D2B79F5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/**
 * Runs `make` once with Math.random answered: its first pick is item `pick`
 * of `count`, every later one is the seeded source's. Says whether the first
 * pick was asked for at all.
 *
 * Used by: linesFor and someMakerGivesUpOn below.
 */
function withFirstPick(pick, count, next, make) {
  const real = Math.random;
  let picked = false;
  Math.random = () => {
    if (picked) return next();
    picked = true;
    return (pick + 0.5) / count;
  };
  try {
    return { question: make(), picked };
  } finally {
    Math.random = real;
  }
}

/** The order wrong options are written in. Used by: linesFor below. */
const ORDER = {
  derivedPick: (a, b) => (a < b ? -1 : a > b ? 1 : 0),
  derivedKind: (a, b) => DERIVED_NOUN_TYPE_IDS.indexOf(a) - DERIVED_NOUN_TYPE_IDS.indexOf(b),
  derivedForm: (a, b) => FORM_IDS.indexOf(a) - FORM_IDS.indexOf(b),
};

/**
 * One verb's lines for one question kind: one per noun type it has, or one
 * with no noun type when the maker refuses the verb outright.
 *
 * Used by: the questions list below.
 */
function linesFor({ root, formId }, category, make, seed) {
  const verb = { root: root.root.join(''), formId };
  const kinds = Object.keys(derivativesOf(root, formId));
  const next = seededRandom(seed);
  const probe = withFirstPick(0, Math.max(kinds.length, 1), next, () => make(root, formId));
  if (!probe.picked) {
    if (probe.question) throw new Error(`${J(verb)} ${category}: a question with no noun type picked`);
    return [{ ...verb, category, derivedKind: null, question: null }];
  }
  return kinds.map((kind, pick) => {
    const draws = Array.from({ length: DRAWS }, () => withFirstPick(pick, kinds.length, next,
      () => make(root, formId)).question);
    const where = `${J(verb)} ${category} ${kind}`;
    if (draws.every((q) => q === null)) return { ...verb, category, derivedKind: kind, question: null };
    if (draws.some((q) => q === null)) throw new Error(`${where}: some draws made no question`);

    const wrongSets = draws.map((q) => q.response.options.map((o) => o.valueKey)
      .filter((key) => !q.response.correct.includes(key)));
    const same = (field, read) => {
      if (new Set(draws.map((q) => J(read(q)))).size !== 1) throw new Error(`${where}: the ${field} changes`);
      return read(draws[0]);
    };
    const question = {
      identity: same('identity', (q) => q.identity),
      prompt: same('prompt', (q) => q.prompt),
      correct: same('right answer', (q) => q.response.correct),
      wrongCount: same('wrong-option count', (q) => q.response.options.length - q.response.correct.length),
      wrongInEveryDraw: [...new Set(wrongSets[0])].filter((key) => wrongSets.every((set) => set.includes(key)))
        .sort(ORDER[category]),
      wrongInAnyDraw: [...new Set(wrongSets.flat())].sort(ORDER[category]),
      meaning: same('reading', (q) => q.feedback.meaning),
      explanation: same('explanation', (q) => q.feedback.explanation),
    };
    if (question.identity.derivedKind !== kind) throw new Error(`${where}: asked about ${question.identity.derivedKind}`);
    return { ...verb, category, derivedKind: kind, question };
  });
}

/**
 * Whether some maker makes no question about this verb, for one of its noun
 * types or before it picks one: one draw for each kind and noun type.
 *
 * Used by: the widestPoolGiveUps list below.
 */
function someMakerGivesUpOn({ root, formId }) {
  const kinds = Object.keys(derivativesOf(root, formId));
  const next = seededRandom(0);
  return MAKERS.some(([, make]) => Array.from({ length: Math.max(kinds.length, 1) }, (_, pick) =>
    withFirstPick(pick, Math.max(kinds.length, 1), next, () => make(root, formId)).question)
    .some((question) => question === null));
}

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-derived-questions: the export is stale. `
    + 'Run node tools/export-content.mjs first.');
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const pools = PLANS.map(({ name, plan }) => ({ name, plan, candidates: wordPool(plan).candidates }));
const giveUps = wordPool(WIDEST_PLAN).candidates.filter(someMakerGivesUpOn);
const verbs = [];
for (const candidates of [...pools.map((pool) => pool.candidates), giveUps]) {
  for (const c of candidates) {
    if (!verbs.some((v) => v.root === c.root && v.formId === c.formId)) verbs.push(c);
  }
}
// Each verb and kind gets its own seed, so adding a verb changes no other line.
const questions = verbs.flatMap((verb, v) => MAKERS.flatMap(([category, make], m) =>
  linesFor(verb, category, make, 1 + v * MAKERS.length + m)));

const verbLine = (c) => ({ root: c.root.root.join(''), formId: c.formId });
const planLine = ({ name, plan, candidates }) => `    ${J({ name, plan, verbs: candidates.map(verbLine) })}`;
const text = `{\n  "rootsHash": ${J(rootsHash)},\n`
  + `  "plans": [\n${pools.map(planLine).join(',\n')}\n  ],\n`
  + `  "widestPoolGiveUps": ${J({ plan: WIDEST_PLAN, verbs: giveUps.map(verbLine) })},\n`
  + `  "questions": [\n    ${questions.map((line) => J(line)).join(',\n    ')}\n  ]\n}\n`;

const asked = questions.filter((line) => line.question !== null).length;
console.error(`derived-questions.json  ${pools.length} plans and ${giveUps.length} give-ups of the widest pool, `
  + `${verbs.length} verbs × ${MAKERS.length} kinds: `
  + `${questions.length} lines, ${asked} with a question, each made ${DRAWS} times`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-derived-questions.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
