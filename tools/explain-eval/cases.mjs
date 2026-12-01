// The test cases for the AI Explain comparison.
//
// CASE_SPECS is a hand-picked list of WHICH cells to test and which wrong
// answer the student gave. buildCases() resolves every one against the web
// prototype's engine, so each word, label and fact in a case is something the
// engine produced. Nothing is random; the same list gives the same cases.
//
// A case, in short:
//   { id, title, question, focusWord, rightAnswer, wrongAnswer, facts }
//
// Used by: run.mjs (the cases sent to each model), prompt.mjs (turns a case
// into the user message), report.mjs (shows the facts beside each answer).

import { wordPool } from '../../web-prototype/js/quiz/word-pool.js';
import { quizPlan } from '../../web-prototype/js/quiz/quiz-plan.js';
import { axisById } from '../../web-prototype/js/quiz/parse-axes.js';
import { conjugate, derivedNoun, citation } from '../../web-prototype/js/conjugation/conjugation-service.js';
import { verbMeaning } from '../../web-prototype/js/meaning-service.js';
import { derivativesOf } from '../../web-prototype/js/quiz/word-pool.js';
import { TENSES, VOICES, MOODS, FORM_IDS } from '../../web-prototype/js/vocabulary.js';
import {
  resolveCell, specOf, verbFacts, derivedFacts, probeRoot, rootOf, cellLabel, closestForm,
  oneHarakaApart, formLabel, tenseLabel, voiceLabel, moodLabel, pronounLabel, nounKindLabel,
  chartWords,
} from './case-facts.mjs';
import { CASE_SPECS } from './case-specs.mjs';

// ---------------------------------------------------------------------------
// Parse card (quizType identify, category parse): one axis row at a time.
// ---------------------------------------------------------------------------

const AXIS_KEY_LABEL = {
  form: formLabel, tense: tenseLabel, voice: voiceLabel, mood: moodLabel, doer: pronounLabel,
};

/** The widest pool for a verb type, so every row offers what a real quiz would. One per type. */
const poolCache = new Map();
function poolOfType(type) {
  if (!poolCache.has(type)) {
    const plan = quizPlan({
      quizType: 'identify', tenses: TENSES, voices: VOICES, moods: MOODS, forms: FORM_IDS, types: [type],
    });
    poolCache.set(type, wordPool(plan, []));
  }
  return poolCache.get(type);
}

/**
 * What the picked-but-wrong answer would have been, per axis: the engine's
 * word if the word were read that way. Null when the engine has no such word.
 * Example: يَنْصُرَ read as marfūʿ would be يَنْصُرُ.
 */
function contrastFor(axisId, key, cell) {
  const spec = specOf(cell);
  const slot = cell.slot;
  if (axisId === 'form') {
    const probe = probeRoot(cell.root, key);
    const word = probe && conjugate({ ...spec, root: probe, formId: key }, slot);
    return word ? { pick: formLabel(key), word, reading: `${formLabel(key)}, ${cellLabel(cell)}` } : null;
  }
  let alt = null;
  if (axisId === 'tense') {
    // The mood of a present-tense reading has to be named; marfūʿ is the base state.
    alt = { ...cell, tense: key, voice: key === 'amr' ? 'malum' : cell.voice, mood: key === 'mudari' ? 'raf' : null };
  } else if (axisId === 'mood' && cell.tense === 'mudari' && key !== 'mabni') {
    alt = { ...cell, mood: key };
  } else if (axisId === 'voice') {
    alt = { ...cell, voice: key };
  } else if (axisId === 'doer') {
    alt = { ...cell, slot: key };
  }
  const word = alt && conjugate(specOf(alt), alt.slot);
  return word ? { pick: AXIS_KEY_LABEL[axisId](key), word, reading: cellLabel(alt) } : null;
}

function parseCase(def) {
  const { cell, word } = resolveCell(def.cell);
  const axis = axisById(def.axis);
  const pool = poolOfType(cell.root.type);
  const drawn = { spec: specOf(cell), slot: cell.slot, word };
  const correct = axis.correctKeys(pool, drawn);

  // The picks must be ones the real quiz row would offer, and must not be the right answer.
  const offered = def.axis === 'doer'
    ? Object.keys(chartWords(cell))
    : axis.options(pool, drawn).map((o) => o.valueKey);
  for (const key of def.given) {
    if (!offered.includes(key)) throw new Error(`${def.id}: "${key}" is not offered on the ${def.axis} row`);
  }
  if ([...def.given].sort().join() === [...correct].sort().join()) {
    throw new Error(`${def.id}: the given answer is the right answer`);
  }

  const label = AXIS_KEY_LABEL[def.axis];
  const contrasts = def.given.filter((k) => !correct.includes(k))
    .map((k) => contrastFor(def.axis, k, cell)).filter(Boolean);
  // "Left out" only means something when the pick was partly right.
  const partlyRight = def.given.some((k) => correct.includes(k));
  const missed = partlyRight ? correct.filter((k) => !def.given.includes(k)).map(label) : [];
  return {
    id: def.id,
    title: `${word} — ${axis.label} row`,
    question: {
      quizType: 'identify', category: 'parse', axis: def.axis,
      ask: `Parse the word. (The student answered the "${axis.label}" row wrongly.)`,
    },
    focusWord: word,
    rightAnswer: { labels: correct.map(label) },
    wrongAnswer: {
      labels: def.given.map(label),
      ...(missed.length ? { missedLabels: missed } : {}),
      ...(contrasts.length ? { contrasts } : {}),
    },
    facts: verbFacts(cell, word),
  };
}

// ---------------------------------------------------------------------------
// Write the word (quizType produce): a typed answer one ḥaraka off.
// ---------------------------------------------------------------------------

/** The word the student typed: the engine's own near-miss cell, or the same verb under another bāb. */
function typedWrong(def, cell, word) {
  if (def.wrong === 'closest') {
    const near = closestForm(cell, word);
    if (!near) throw new Error(`${def.id}: the engine has no word one ḥaraka away from ${word}`);
    return near;
  }
  const babRoot = { ...cell.root, forms: { ...cell.root.forms, [cell.formId]: { ...cell.root.forms[cell.formId], bab: def.wrong.bab } } };
  const typed = conjugate({ ...specOf(cell), root: babRoot }, cell.slot);
  if (!typed || typed === word || !oneHarakaApart(typed, word)) {
    throw new Error(`${def.id}: bāb ${def.wrong.bab} gives no word one ḥaraka away from ${word}`);
  }
  return { word: typed, reading: `the same verb written as if it followed bāb ${def.wrong.bab} (a different ʿayn vowel)` };
}

function produceCase(def) {
  const { cell, word } = resolveCell(def.cell);
  const typed = typedWrong(def, cell, word);
  const facts = verbFacts(cell, word);
  // For a typed answer the near-miss IS the wrong answer, so it is not repeated as a fact.
  if (facts.closestForm?.word === typed.word) delete facts.closestForm;
  return {
    id: def.id,
    title: `${word} — typed answer`,
    question: {
      quizType: 'produce', category: 'produce',
      ask: 'Write this verb, fully vowelled, for the grammar given. (Typed answer; only the exact word is right.)',
    },
    focusWord: word,
    rightAnswer: { word },
    wrongAnswer: { word: typed.word, reading: typed.reading },
    facts,
  };
}

// ---------------------------------------------------------------------------
// Derived nouns (quizType derived): pick, kind and form questions.
// ---------------------------------------------------------------------------

function derivedCase(def) {
  const root = rootOf(def.root);
  const word = derivedNoun(root, def.formId, def.derivedKind);
  if (!word) throw new Error(`${def.id}: the engine has no ${def.derivedKind} for ${def.root} Form ${def.formId}`);
  const facts = derivedFacts(root, def.formId, def.derivedKind, word);
  const base = { id: def.id, focusWord: word, facts };

  if (def.category === 'derivedPick') {
    const wrongWord = def.wrong.kind
      ? derivedNoun(root, def.formId, def.wrong.kind)
      : derivedNoun(root, def.wrong.formId, def.derivedKind);
    if (!wrongWord || wrongWord === word) throw new Error(`${def.id}: no distinct wrong option`);
    const reading = def.wrong.kind
      ? `the ${nounKindLabel(def.wrong.kind)} of the same verb`
      : `the ${nounKindLabel(def.derivedKind)} of Form ${def.wrong.formId}`;
    return {
      ...base,
      title: `${word} — pick the ${def.derivedKind}`,
      question: {
        quizType: 'derived', category: 'derivedPick',
        ask: `Which is the ${nounKindLabel(def.derivedKind)} of this verb? (Shown: ${citation(root, def.formId).split(' ')[0]}, "${facts.gloss}")`,
      },
      rightAnswer: { word },
      wrongAnswer: { word: wrongWord, reading },
    };
  }
  if (def.category === 'derivedKind') {
    const mine = derivativesOf(root, def.formId);
    const rightKinds = Object.keys(mine).filter((k) => mine[k] === word);
    if (rightKinds.includes(def.givenKind)) throw new Error(`${def.id}: the given kind is right`);
    const picked = mine[def.givenKind];
    return {
      ...base,
      title: `${word} — which derivative`,
      question: { quizType: 'derived', category: 'derivedKind', ask: 'Which derivative is this? (Shown: the noun only.)' },
      rightAnswer: { labels: rightKinds.map(nounKindLabel) },
      wrongAnswer: {
        labels: [nounKindLabel(def.givenKind)],
        ...(picked ? { contrasts: [{ pick: nounKindLabel(def.givenKind), word: picked, reading: `the ${nounKindLabel(def.givenKind)} of the same verb` }] } : {}),
      },
    };
  }
  // derivedForm
  const probe = probeRoot(root, def.givenFormId);
  const wrongWord = derivedNoun(probe, def.givenFormId, def.derivedKind);
  if (def.givenFormId === def.formId || !wrongWord || wrongWord === word) throw new Error(`${def.id}: no distinct wrong form`);
  return {
    ...base,
    title: `${word} — which form`,
    question: { quizType: 'derived', category: 'derivedForm', ask: 'Which form is this derivative from? (Shown: the noun only.)' },
    rightAnswer: { labels: [formLabel(def.formId)] },
    wrongAnswer: {
      labels: [formLabel(def.givenFormId)],
      contrasts: [{ pick: formLabel(def.givenFormId), word: wrongWord, reading: `the ${nounKindLabel(def.derivedKind)} of Form ${def.givenFormId}` }],
    },
  };
}

// ---------------------------------------------------------------------------
// Match the meaning (quizType fromMeaning): English in, pick the Arabic word.
// ---------------------------------------------------------------------------

function fromMeaningCase(def) {
  const { cell, word } = resolveCell(def.cell);
  const wrong = resolveCell(def.wrongCell);
  const meaning = verbMeaning(specOf(cell), cell.slot);
  const wrongMeaning = verbMeaning(specOf(wrong.cell), wrong.cell.slot);
  if (wrong.word === word || wrongMeaning === meaning) throw new Error(`${def.id}: the wrong option is not distinct`);
  return {
    id: def.id,
    title: `${word} — match the meaning`,
    question: {
      quizType: 'fromMeaning', category: 'fromMeaning',
      ask: `Which verb says: "${meaning}"? (Shown: the English and the root ${cell.root.root.join(' - ')}.)`,
    },
    focusWord: word,
    rightAnswer: { word },
    wrongAnswer: { word: wrong.word, reading: cellLabel(wrong.cell), meaning: wrongMeaning },
    facts: verbFacts(cell, word),
  };
}

const BUILDERS = {
  parse: parseCase, produce: produceCase, derived: derivedCase, fromMeaning: fromMeaningCase,
};

/** Every case, built from the engine. Throws if a hand-picked cell no longer exists. */
export function buildCases() {
  return CASE_SPECS.map((def) => BUILDERS[def.kind](def));
}
