// Parse questions dump — the parse card the JS builds for a fixed sample of drawn words, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/parse-questions.json
//
//   rootsHash   the hash golden-corpus.json carries, so the Swift test can tell
//               a stale dump from a wrong question before it compares anything.
//   plans       three of the six standard plans of product-spec/screens/03-practice.md:
//               the first-open plan, the widest one, and the amr alone; the
//               present in Forms I and IV, whose passive is one word in both; the
//               past and the command in Form VI, which spell some words alike; and
//               Form IV's past and present, whose readings differ in voice and iʿrāb.
//               For each: its name, the plan, relevance's live rows, and the
//               questions.
//   questions   one line per card parseQuestion() built from that pool: the
//               word drawn, the prompt's text and gloss, each row's select,
//               option values in the order shown and right values, the
//               feedback's meaning and its explanation.
//
// WHERE THE WORDS COME FROM
//   CHOICE: parseQuestion() itself, handed relevance's live rows, 200 times a
//   plan, from a seeded Math.random, so the file is the same on every run. Not
//   the question stream: its recent-question window would only change which
//   words are drawn, and the card is what is compared.
//
// THE RULES THE FORMAT FOLLOWS
//   · The JS's own names and values, copied as they are, so any mapping sits in
//     the Swift test beside the assertion: a row's label is not written, since
//     the glossary owns it, but the explanation is written as the JS words it.
//   · Option values are in the order the JS shows them. The doer row's are
//     shuffled and sampled, so the Swift test compares its right values and its
//     count, not which wrong slots were picked.
//   · Absence is null: a word with no mood, a word with no English reading
//     (the JS's '').
//   · One question per line, so a changed card is a one-line diff.
//   CHOICE: the dump runs `export-content.mjs --check` first and stops if it
//   fails, because the hash it writes would then not be the hash of the lexicon
//   it drew from.
//
//   node tools/dump-parse-questions.mjs            write the file
//   node tools/dump-parse-questions.mjs --check    fail if the committed file is
//                                                  not what a fresh dump produces
//
// Used by: a person, after a lexicon, engine, pool, relevance or parse builder
// change; and --check, before a commit that touches any of them.
// ParseQuestionParityTests reads the file.

import { execFileSync } from 'node:child_process';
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
Math.random = seededRandom(20261109);

const { quizPlan } = await import('../js/quiz/quiz-plan.js');
const { wordPool } = await import('../js/quiz/word-pool.js');
const { relevance } = await import('../js/quiz/relevance.js');
const { parseQuestion } = await import('../js/quiz/builders/parse.js');

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/parse-questions.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;
const QUESTIONS_PER_PLAN = 200;

/**
 * The first-open plan, the widest standard plan and the amr alone, on sound
 * verbs in forms I, II and X, as dump-pool.mjs writes them; then the present in
 * Forms I and IV, the past and the command in Form VI, and Form IV's past and
 * present.
 *
 * CHOICE: the amr alone is here because the widest plan never draws a command:
 * with both voices live a word needs a passive, and a command has none.
 * CHOICE: Forms I and IV are here because no form of I, II and X spells a word
 * as another does, so the Form row's right chips are always one there. In I and
 * IV the present passive is one word, يُكْتَبُ, and every mood is in, so a
 * mabnī يُكْتَبْنَ is spelt alike in two forms and three moods.
 * CHOICE: Form VI's past and command are here because no word of the plans
 * above is spelt alike in two tenses, so their Tense rows have one right chip.
 * In Form VI تَكَاتَبُوا is past هُمْ and command أَنْتُمْ. Form VI alone, not V
 * and VI: the JS offers forms as its walk meets them, VI before V, and the
 * Swift test compares a Form row's chips in the order shown.
 * CHOICE: Form IV's past and present, both voices, rafʿ and naṣb, are here
 * because the Form VI plan has one voice and no mood, so no Voice or Iʿrāb row
 * there names another tense's reading. In Form IV أُكْتِبَ is past majhūl هُوَ
 * and present maʿlūm manṣūb أَنَا.
 *
 * Used by: the loop below.
 */
const PLANS = [
  { name: 'first open', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'], forms: ['I', 'II', 'X'] },
  {
    name: 'every tense, both voices, all moods',
    tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'],
    forms: ['I', 'II', 'X'],
  },
  // These last, so the cards of the plans above stay those of a dump without them.
  { name: 'amr only', tenses: ['amr'], voices: ['malum'], moods: ['raf'], forms: ['I', 'II', 'X'] },
  {
    name: 'forms I and IV, the present',
    tenses: ['mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'IV'],
  },
  {
    name: 'form VI, the past and the command',
    tenses: ['madi', 'amr'], voices: ['malum'], moods: ['raf'], forms: ['VI'],
  },
  {
    name: 'form IV, the past and the present',
    tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb'], forms: ['IV'],
  },
];

/**
 * What every plan above shares: sound verbs, ten cards.
 *
 * Used by: planBlock().
 */
const SOUND_VERBS = { quizType: 'identify', types: ['salim'], count: 10 };

/**
 * One card, written on one line: the word drawn as keys, what the prompt shows,
 * each row as offered, and the feedback.
 *
 * Used by: planBlock().
 */
function questionLine(q) {
  const { rootKey, formId, tense, voice, mood, slot } = q.identity;
  return `        ${J({
    word: { rootKey, form: formId, tense, voice, mood, slot },
    text: q.prompt.text,
    gloss: q.prompt.gloss,
    rows: q.response.axes.map((r) => ({
      axis: r.axis, select: r.select, options: r.options.map((o) => o.valueKey), correct: r.correct,
    })),
    meaning: q.feedback.meaning || null,
    explanation: q.feedback.explanation,
  })}`;
}

/**
 * One plan's pool, its live rows and its sample of cards.
 *
 * Used by: the text below.
 */
function planBlock({ name, tenses, voices, moods, forms }) {
  const plan = quizPlan({ tenses, voices, moods, forms, ...SOUND_VERBS });
  const pool = wordPool(plan);
  const { live } = relevance(pool);
  const lines = [];
  for (let n = 0; n < QUESTIONS_PER_PLAN; n++) {
    const q = parseQuestion(pool, live);
    if (!q) throw new Error(`dump-parse-questions: ${name} drew no word on card ${n + 1}`);
    lines.push(questionLine(q));
  }
  return `    {\n      "name": ${J(name)},\n      "plan": ${J(plan)},\n      "live": ${J(live.map((a) => a.id))},\n`
    + `      "questions": [\n${lines.join(',\n')}\n      ]\n    }`;
}

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-parse-questions: the export is stale. Run node tools/export-content.mjs first.`);
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const text = `{\n  "rootsHash": ${J(rootsHash)},\n  "plans": [\n${PLANS.map(planBlock).join(',\n')}\n  ]\n}\n`;

console.error(`parse-questions.json  ${PLANS.length} plans × ${QUESTIONS_PER_PLAN} parse cards`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-parse-questions.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
