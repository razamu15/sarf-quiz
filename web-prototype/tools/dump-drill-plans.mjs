// Drill plans dump — the plan the JS makes for each Home drill, and whether its pool has words, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/drill-plans.json
//
//   rootsHash      the hash golden-corpus.json carries, so the Swift test can
//                  tell a stale dump from a wrong pool before it compares anything.
//   wordsPerDrill  WORDS_PER_DRILL: how many words buildDrill() takes.
//   cases          one per list of playable types. Each names the list, the gate
//                  it came from (or null), the list itself, and one line per
//                  preset of DRILL_PRESETS: planOf() as quizPlan() returns it,
//                  presetAvailable(), and the cell count of its pool.
//
// THE PLAYABLE TYPES
//   CHOICE: four lists, each for a part of planOf() the others don't reach:
//     the shipped gate    what v1 plays: mahmūz and lafīf held back
//     mahmūz released     the Sound verbs drill takes mahmūz in
//     every verb type     lafīf too, engine or not: the Weak verbs drill keeps
//                         both lafīf types, and lafīf adds no cell
//     sālim alone         the Weak verbs drill keeps no type at all
//
// THE RULES THE FORMAT FOLLOWS
//   · The JS's own names and values, copied as they are, so any mapping sits in
//     the Swift test beside the assertion: `types` and `count`, the JS's verb
//     type ids, the preset ids.
//   · The plan's `count` is quizPlan()'s default; buildDrill() takes
//     wordsPerDrill words and never reads it.
//   · A pool is wordPool(plan, playableTypes), as presetAvailable() makes it. It
//     reads a plan with no types as every playable type.
//   · One preset per line, so a changed plan is a one-line diff.
//   CHOICE: the dump runs `export-content.mjs --check` first and stops if it
//   fails, because the hash it writes would then not be the hash of the lexicon
//   it walked.
//
//   node tools/dump-drill-plans.mjs            write the file
//   node tools/dump-drill-plans.mjs --check    fail if the committed file is not
//                                              what a fresh dump produces
//
// Used by: a person, after a change to the drills, the lexicon or the pool; and
// --check, before a commit that touches any of them. DrillPresetPlanParityTests
// reads the file.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { DRILL_PRESETS, planOf, presetAvailable, WORDS_PER_DRILL } from '../js/quiz/drills.js';
import { wordPool } from '../js/quiz/word-pool.js';
import { availableTypes } from '../js/lexicon/lexicon-service.js';
import { VERB_TYPE_IDS } from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/drill-plans.json', import.meta.url));
const CORPUS_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfCore/Sources/SarfCore/Resources/golden-corpus.json', import.meta.url));
const EXPORT_SCRIPT = fileURLToPath(new URL('./export-content.mjs', import.meta.url));

const J = JSON.stringify;

/**
 * The lists of playable types the drills are planned for: two from a gate, as
 * the app makes them, and two written out, which no gate gives.
 *
 * Used by: the cases below.
 */
const PLAYABLE_LISTS = [
  { name: 'the shipped gate', gate: { mahmuz: false, lafif: false } },
  { name: 'mahmūz released', gate: { mahmuz: true, lafif: false } },
  { name: 'every verb type', gate: null, playableTypes: VERB_TYPE_IDS },
  { name: 'sālim alone', gate: null, playableTypes: ['salim'] },
];

/** The plan as quizPlan() returns it, one line. Used by: drillLine. */
const planLine = (plan) => J({
  quizType: plan.quizType, tenses: plan.tenses, voices: plan.voices, moods: plan.moods,
  forms: plan.forms, types: plan.types, count: plan.count,
});

/**
 * One preset under one list of playable types: its plan, whether Home would
 * offer it, and how many cells its pool holds.
 *
 * Used by: caseBlock.
 */
function drillLine(preset, playableTypes) {
  const plan = planOf(preset, playableTypes);
  const { cells } = wordPool(plan, playableTypes);
  return `        { "preset": ${J(preset.id)}, "plan": ${planLine(plan)}, `
    + `"available": ${J(presetAvailable(preset, playableTypes))}, "cells": ${J(cells)} }`;
}

/**
 * One list of playable types and every preset planned for it.
 *
 * Used by: the text below.
 */
function caseBlock(list) {
  const playableTypes = list.gate ? availableTypes(list.gate) : list.playableTypes;
  return `    {\n      "name": ${J(list.name)},\n      "gate": ${J(list.gate)},\n`
    + `      "playableTypes": ${J(playableTypes)},\n      "drills": [\n`
    + `${DRILL_PRESETS.map((preset) => drillLine(preset, playableTypes)).join(',\n')}\n      ]\n    }`;
}

try {
  execFileSync(process.execPath, [EXPORT_SCRIPT, '--check'], { stdio: ['ignore', 'ignore', 'pipe'] });
} catch (failure) {
  console.error(`${failure.stderr ?? ''}dump-drill-plans: the export is stale. Run node tools/export-content.mjs first.`);
  process.exit(1);
}
const { rootsHash } = JSON.parse(readFileSync(CORPUS_FILE, 'utf8'));

const text = `{\n  "rootsHash": ${J(rootsHash)},\n  "wordsPerDrill": ${J(WORDS_PER_DRILL)},\n`
  + `  "cases": [\n${PLAYABLE_LISTS.map(caseBlock).join(',\n')}\n  ]\n}\n`;

console.error(`drill-plans.json  ${DRILL_PRESETS.length} presets × ${PLAYABLE_LISTS.length} lists of playable types`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-drill-plans.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
