// Pool dump — the word pool the JS makes for each standard plan, and the rules relevance reads over it, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/plan-pools.json
//
//   rootsHash   the hash golden-corpus.json carries, so the Swift test can tell
//               a stale dump from a wrong pool before it compares anything.
//   parseAxes, questionRules
//               the two registries relevance reads, one row per line: each
//               row's id, a question rule's quizType, `always` or the reason it
//               retires with, and `counts`, the `varies` set its
//               distinctAnswers counts.
//   pools       the six standard plans of product-spec/screens/03-practice.md,
//               each as all four quiz types: 24 pools. For each, the JS's own
//               output under its own names: the plan, how many candidates, the
//               cell count, every `varies` set, relevance's live and dead rows,
//               and possibleQuestions.
//
// THE RULES THE FORMAT FOLLOWS
//   CHOICE: the JS's own names and values, copied as they are, so any
//   mapping sits in the Swift test beside the assertion.
//   · A `varies` set is written in the order the walk met each value. The Swift
//     test compares sets, so the order is not checked.
//   · Every plan names its verb types, so wordPool() never reads playableTypes.
//   · One line per field, so a changed fact is a one-line diff.
//   CHOICE: the registries sit in this file, beside the pools they are read
//   over, so one dump and one --check cover relevance.
//   CHOICE: a rule's `counts` is not a JS field. It is found by asking the
//   rule's distinctAnswers of pools where one `varies` set alone holds two
//   values, because a closure can't be written out.
//   CHOICE: the dump runs `export-content.mjs --check` first and stops if it
//   fails, because the hash it writes would then not be the hash of the lexicon
//   it walked.
//
//   node tools/dump-pool.mjs            write the file
//   node tools/dump-pool.mjs --check    fail if the committed file is not what
//                                       a fresh dump produces
//
// Used by: a person, after a lexicon, engine, pool or relevance change; and
// --check, before a commit that touches any of them. PoolParityTests,
// ParseAxisLiveParityTests and RelevanceParityTests read the file.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { quizPlan } from '../js/quiz/quiz-plan.js';
import { wordPool } from '../js/quiz/word-pool.js';
import { relevance, possibleQuestions, QUESTION_RULES } from '../js/quiz/relevance.js';
import { PARSE_AXES } from '../js/quiz/parse-axes.js';
import { QUIZ_TYPE_IDS } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/plan-pools.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;

/**
 * The six setups the Practice spec measures, all on sound verbs in forms I, II
 * and X: what changes from one to the next is the tense, voice and iʿrāb chips.
 *
 * Used by: the pools list below.
 */
const STANDARD_PLANS = [
  { name: 'first open', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'] },
  { name: '+ majhūl', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf'] },
  { name: 'drop the māḍī', tenses: ['mudari'], voices: ['malum'], moods: ['raf'] },
  { name: 'muḍāriʿ only, all three moods', tenses: ['mudari'], voices: ['malum'], moods: ['raf', 'nasb', 'jazm'] },
  { name: 'amr only', tenses: ['amr'], voices: ['malum'], moods: ['raf'] },
  {
    name: 'every tense, both voices, all moods',
    tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'],
  },
];

/** What every standard plan shares. */
const SOUND_VERBS = { forms: ['I', 'II', 'X'], types: ['salim'], count: 10 };

/**
 * One pool as the JS makes it, written one field per line.
 *
 * Used by: the pools list below.
 */
function poolBlock({ name, tenses, voices, moods }, quizType) {
  const plan = quizPlan({ quizType, tenses, voices, moods, ...SOUND_VERBS });
  const pool = wordPool(plan);
  const { live, dead } = relevance(pool);
  const varies = Object.fromEntries(Object.entries(pool.varies).map(([fact, values]) => [fact, [...values]]));
  const fields = [
    ['name', name],
    ['plan', plan],
    ['candidates', pool.candidates.length],
    ['cells', pool.cells],
    ['varies', varies],
    ['live', live.map((row) => row.id)],
    ['dead', dead.map((row) => ({ id: row.id, reason: row.reason }))],
    ['possibleQuestions', possibleQuestions(pool)],
  ];
  return `    {\n${fields.map(([key, value]) => `      ${J(key)}: ${J(value)}`).join(',\n')}\n    }`;
}

/** The names of a pool's `varies` sets, read off a pool. Used by: countedSet. */
const VARIES_SETS = Object.keys(wordPool(quizPlan({ types: ['salim'] })).varies);

/**
 * The `varies` set a rule's distinctAnswers counts, or undefined for a rule that
 * is always live. Each set is tried alone: the one whose two values give two
 * answers is the one counted.
 *
 * Used by: the registry rows below.
 */
function countedSet(rule) {
  if (rule.always) return undefined;
  const counted = VARIES_SETS.filter((set) => {
    const varies = Object.fromEntries(VARIES_SETS.map((s) => [s, new Set(s === set ? ['a', 'b'] : ['a'])]));
    return rule.distinctAnswers({ varies }) === 2;
  });
  if (counted.length !== 1) throw new Error(`dump-pool: ${rule.id} counts ${counted.length} sets, not one`);
  return counted[0];
}

/**
 * One registry row, written on one line: the JS's own fields relevance reads,
 * and the set it counts. A field the row lacks is left out.
 *
 * Used by: the text below.
 */
const ruleLine = (rule) => `    ${J({
  id: rule.id, quizType: rule.quizType, always: rule.always, reason: rule.reason, counts: countedSet(rule),
})}`;

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-pool: the export is stale. Run node tools/export-content.mjs first.`);
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const blocks = STANDARD_PLANS.flatMap((setup) => QUIZ_TYPE_IDS.map((quizType) => poolBlock(setup, quizType)));
const text = `{\n  "rootsHash": ${J(rootsHash)},\n`
  + `  "parseAxes": [\n${PARSE_AXES.map(ruleLine).join(',\n')}\n  ],\n`
  + `  "questionRules": [\n${QUESTION_RULES.map(ruleLine).join(',\n')}\n  ],\n`
  + `  "pools": [\n${blocks.join(',\n')}\n  ]\n}\n`;

console.error(`plan-pools.json  ${PARSE_AXES.length} parse axes, ${QUESTION_RULES.length} question rules, `
  + `${blocks.length} pools: ${STANDARD_PLANS.length} plans × ${QUIZ_TYPE_IDS.length} quiz types`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-pool.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
