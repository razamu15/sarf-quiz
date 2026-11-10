// Derived questions dump — the three derived-noun questions the JS asks about each verb, with the random numbers each used, for the Swift port to replay.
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
//   entries     ENTRY_DRAWS draws of each kind's entry, drawDerived(), from each
//               plan's pool, one line each: the plan, the kind, the random
//               numbers it used, and the question it made.
//   questions   one line per verb, question kind and noun type, for every verb
//               of either plan or of widestPoolGiveUps: what builders/derived.js
//               makes when it picks that noun type, and DRAWS draws of it, each
//               the random numbers the maker used and the options it offered.
//
// THE RULES THE FORMAT FOLLOWS
//   CHOICE: Math.random is replaced by a seeded source, and every number it
//   hands out is written down. The makers draw their wrong options at random
//   from a longer list; with the numbers, the Swift test hands its makers the
//   same ones and must offer the same options.
//   · Each number is an odd whole number below 2^32, and Math.random returns it
//     over 2^32. JS picks floor(r × n); Swift's randomElement and Int.random(in:)
//     pick the high word of (number << 32) × n, the same index. Odd, so Swift
//     never draws again to stay unbiased.
//   · The noun type is chosen, not drawn: a maker's first number picks its noun
//     type, so the script writes that number itself, once for each type the verb
//     has, and stops if the question that comes back is about another one.
//   CHOICE: every verb the pools draw from, not a sample: the two pools hold
//   the same 50, because a derived noun has no chart and the two plans differ
//   only in their chart chips.
//   CHOICE: the widest pool's verbs are written only where a maker gives up on
//   them, so where each maker gives up is compared for every verb type without
//   writing the questions of all 626 verbs. A verb is a give-up when one draw
//   per kind and noun type makes none: whether a maker gives up hangs on the
//   verb and the noun type, not on its shuffles, and the script stops if a
//   line's draws disagree.
//   · Absence is null: `question` is null for a noun type the maker can't ask
//     about, and each of its draws' `options` too. A line with a null
//     `derivedKind` is a verb the maker refuses before it picks a noun type
//     (fewer than two nouns for pick-the-derivative, none for the other two):
//     its one draw used no numbers.
//   · The prompt, the right answer, the reading and the explanation are written
//     once a line, and the script stops if one changes from one draw to the next.
//   · The options are value keys, in the JS's shuffled order. The Swift test
//     compares them as a set: the last shuffle only orders them, and its order
//     is the one thing the two don't share.
//   · One line per verb, kind and noun type, so a changed option is a one-line diff.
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
  derivativePickQuestion, derivativeKindQuestion, derivativeFormQuestion, drawDerived,
} from '../js/quiz/builders/derived.js';
import { FORM_IDS, VERB_TYPE_IDS } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/derived-questions.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;

// CHOICE: four draws a line and twenty of each entry a plan (about 625 KB):
// each draw is compared whole, so a few show a wrong pick order, and the file
// stays small enough to read in a diff.
/** How many times each line's question is made. */
const DRAWS = 4;

/** How many times each kind's entry draws from each plan's pool. */
const ENTRY_DRAWS = 20;

/**
 * The two setups, as dump-pool.mjs names them, on the sound verbs of forms I,
 * II and X that every standard plan shares.
 *
 * Used by: the plans list and the entries below.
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

// FUTURE FIX, one seeded random: dump-from-meaning-questions.mjs has the same
// odd-number mulberry32; the dumps that replay Math.random should share one copy.
/**
 * Mulberry32: the same odd numbers below 2^32 for the same seed, on every run.
 *
 * Used by: linesFor, someMakerGivesUpOn and the entries below.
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

/**
 * The numbers `numbers` hands out, the first replaced by the odd number that
 * makes a pick of `count` choose item `pick`.
 *
 *     pickingFirst(2, 3, next)   first 0xD555_5555, which is 5/6: floor(5/6 × 3) = 2
 *
 * Used by: linesFor and someMakerGivesUpOn below.
 */
function pickingFirst(pick, count, numbers) {
  let picked = false;
  return () => {
    if (picked) return numbers();
    picked = true;
    return (Math.floor(((pick + 0.5) / count) * 2 ** 32) | 1) >>> 0;
  };
}

/**
 * Runs `make` with Math.random answered by `numbers`, and gives back what it
 * made and every number it used, in order.
 *
 * Used by: linesFor, someMakerGivesUpOn and the entries below.
 */
function recorded(numbers, make) {
  const real = Math.random;
  const used = [];
  Math.random = () => {
    const number = numbers();
    used.push(number);
    return number / 2 ** 32;
  };
  try {
    return { value: make(), used };
  } finally {
    Math.random = real;
  }
}

/**
 * What a question says that no draw changes: its identity, prompt, right
 * answer, reading and explanation.
 *
 * Used by: linesFor and entryLine below.
 */
const factsOf = (q) => ({
  identity: q.identity,
  prompt: q.prompt,
  correct: q.response.correct,
  meaning: q.feedback.meaning,
  explanation: q.feedback.explanation,
});

/** A question's options, as value keys in the order it shows them. Used by: linesFor and entryLine below. */
const optionsOf = (q) => q.response.options.map((o) => o.valueKey);

/**
 * One verb's lines for one question kind: one per noun type it has, or one
 * with no noun type when the maker refuses the verb outright.
 *
 * Used by: the questions list below.
 */
function linesFor({ root, formId }, category, make, seed) {
  const verb = { root: root.root.join(''), formId };
  const kinds = Object.keys(derivativesOf(root, formId));
  const next = seededNumbers(seed);
  const probe = recorded(pickingFirst(0, Math.max(kinds.length, 1), next), () => make(root, formId));
  if (probe.used.length === 0) {
    if (probe.value) throw new Error(`${J(verb)} ${category}: a question with no noun type picked`);
    return [{ ...verb, category, derivedKind: null, question: null, draws: [{ random: [], options: null }] }];
  }
  return kinds.map((kind, pick) => {
    const draws = Array.from({ length: DRAWS },
      () => recorded(pickingFirst(pick, kinds.length, next), () => make(root, formId)));
    const where = `${J(verb)} ${category} ${kind}`;
    const made = draws.map((draw) => draw.value);
    if (made.every((q) => q === null)) {
      return {
        ...verb, category, derivedKind: kind, question: null,
        draws: draws.map((draw) => ({ random: draw.used, options: null })),
      };
    }
    if (made.some((q) => q === null)) throw new Error(`${where}: some draws made no question`);
    if (new Set(made.map((q) => J(factsOf(q)))).size !== 1) throw new Error(`${where}: a fact changes between draws`);
    const question = factsOf(made[0]);
    if (question.identity.derivedKind !== kind) throw new Error(`${where}: asked about ${question.identity.derivedKind}`);
    return {
      ...verb, category, derivedKind: kind, question,
      draws: draws.map((draw) => ({ random: draw.used, options: optionsOf(draw.value) })),
    };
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
  const count = Math.max(kinds.length, 1);
  const next = seededNumbers(0);
  return MAKERS.some(([, make]) => Array.from({ length: count },
    (_, pick) => recorded(pickingFirst(pick, count, next), () => make(root, formId)).value)
    .some((question) => question === null));
}

/**
 * One draw of a kind's entry from a plan's pool, on one line.
 *
 * Used by: the entries list below.
 */
function entryLine(name, pool, category, make, next) {
  const { value: q, used } = recorded(next, () => drawDerived(pool, make));
  return { plan: name, category, random: used, question: q && factsOf(q), options: q && optionsOf(q) };
}

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-derived-questions: the export is stale. `
    + 'Run node tools/export-content.mjs first.');
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const pools = PLANS.map(({ name, plan }) => ({ name, plan, pool: wordPool(plan) }));
const giveUps = wordPool(WIDEST_PLAN).candidates.filter(someMakerGivesUpOn);
const verbs = [];
for (const candidates of [...pools.map(({ pool }) => pool.candidates), giveUps]) {
  for (const c of candidates) {
    if (!verbs.some((v) => v.root === c.root && v.formId === c.formId)) verbs.push(c);
  }
}
// Each plan and kind's entry gets its own seed, after the lines' seeds.
const entries = pools.flatMap(({ name, pool }, p) => MAKERS.flatMap(([category, make], m) => {
  const next = seededNumbers(0x5eed + p * MAKERS.length + m);
  return Array.from({ length: ENTRY_DRAWS }, () => entryLine(name, pool, category, make, next));
}));
// Each verb and kind gets its own seed, so adding a verb changes no other line.
const questions = verbs.flatMap((verb, v) => MAKERS.flatMap(([category, make], m) =>
  linesFor(verb, category, make, 1 + v * MAKERS.length + m)));

const verbLine = (c) => ({ root: c.root.root.join(''), formId: c.formId });
const planLine = ({ name, plan, pool }) => `    ${J({ name, plan, verbs: pool.candidates.map(verbLine) })}`;
const text = `{\n  "rootsHash": ${J(rootsHash)},\n`
  + `  "plans": [\n${pools.map(planLine).join(',\n')}\n  ],\n`
  + `  "widestPoolGiveUps": ${J({ plan: WIDEST_PLAN, verbs: giveUps.map(verbLine) })},\n`
  + `  "entries": [\n    ${entries.map((line) => J(line)).join(',\n    ')}\n  ],\n`
  + `  "questions": [\n    ${questions.map((line) => J(line)).join(',\n    ')}\n  ]\n}\n`;

const asked = questions.filter((line) => line.question !== null).length;
console.error(`derived-questions.json  ${pools.length} plans and ${giveUps.length} give-ups of the widest pool, `
  + `${verbs.length} verbs × ${MAKERS.length} kinds: `
  + `${questions.length} lines, ${asked} with a question, each drawn ${DRAWS} times; `
  + `${entries.length} entry draws`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-derived-questions.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
