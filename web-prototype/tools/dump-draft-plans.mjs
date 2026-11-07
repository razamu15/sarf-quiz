// Practice draft dump — the plan the JS Practice draft makes, for the Swift port to match.
//
//   ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/draft-plans.json
//
//   playableTypes   playableTypes(): what a verb-type chip can put in the draft
//   firstOpen       draftPlan() before anything is tapped
//   taps            one line per chip of the Practice screen: the chip tapped once
//                   on the first-open draft, and draftPlan() after it
//
// THE RULES THE FORMAT FOLLOWS
//   · CHOICE: the taps are the screen's own. renderClassic() is drawn into a
//     stand-in for the DOM that keeps each chip's onclick, and the chip is clicked,
//     so the draft is changed by the screen's code and not by a copy of it.
//   · A tap names its row's control and the chip's value: the plan's own ids, the
//     JS group id for a verb-type chip, a number or 'endless' for a length.
//   · The plan is written as quizPlan() returns it: the lists in the order they
//     were ticked, `types` and `count` under the JS names.
//   · Every chip of every row, in the screen's order, each from the first-open
//     draft. A tap that changes nothing (a verb type with no content) is kept.
//
//   node tools/dump-draft-plans.mjs            write the file
//   node tools/dump-draft-plans.mjs --check    fail if the committed file is not
//                                              what a fresh dump produces
//
// Used by: a person, after a change to the Practice draft or its screen; and
// --check, before a commit that touches either. PlanDraftParityTests reads the file.

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { state, draftPlan, playableTypes } from '../js/ui/state.js';
import { renderClassic } from '../js/screens/practice-classic.js';
import {
  QUIZ_TYPE_IDS, TENSES, VOICES, MOODS, FORM_IDS, VERB_TYPE_GROUP_IDS,
} from '../js/vocabulary.js';

const OUT_FILE = fileURLToPath(
  new URL('../../ios/Packages/SarfQuiz/Tests/SarfQuizTests/Fixtures/draft-plans.json', import.meta.url));

const J = JSON.stringify;

/**
 * An element as dom.js's el() makes it: its HTML, what is appended to it, and
 * the onclick a chip is given. Enough for renderClassic() to draw into.
 */
class StandInElement {
  constructor(html) {
    this.html = html;
    this.children = [];
    this.onclick = null;
    this.disabled = false;
  }

  append(...children) { this.children.push(...children); }
}

// el() parses its HTML through a <template>; this one keeps the HTML as it is.
globalThis.document = {
  createElement() {
    const template = { content: {} };
    Object.defineProperty(template, 'innerHTML', {
      set(html) { template.content.firstElementChild = new StandInElement(html); },
    });
    return template;
  },
};

/**
 * The screen's chip rows, by their section label, with the value each chip
 * stands for, in the screen's order.
 */
const ROWS = [
  { label: 'Quiz type', control: 'quizType', values: QUIZ_TYPE_IDS },
  { label: 'Tense', control: 'tense', values: TENSES },
  { label: 'Voice', control: 'voice', values: VOICES },
  { label: 'Iʿrāb', control: 'mood', values: MOODS },
  { label: 'Abwāb / forms', control: 'form', values: FORM_IDS },
  { label: 'Verb types', control: 'verbTypeGroup', values: VERB_TYPE_GROUP_IDS },
  { label: 'Questions', control: 'length', values: [5, 10, 20, 'endless'] },
];

/**
 * The chips of one row of the screen as it draws the current draft: the first
 * chip row after the section label.
 *
 * Used by: tapped() below.
 */
function chipsUnder(label) {
  const app = new StandInElement('<main>');
  renderClassic(app, { onStart: () => {}, rerender: () => {} });
  const at = app.children.findIndex((child) =>
    child.html.match(/^<div class="section-label[^"]*">([^<]*)/)?.[1].trim() === label);
  const row = app.children.slice(at + 1).find((child) => child.html.startsWith('<div class="chips'));
  if (at < 0 || !row) throw new Error(`no chip row under "${label}"`);
  return row.children;
}

/** The plan as quizPlan() returns it, one line. */
const planLine = (plan) => J({
  quizType: plan.quizType, tenses: plan.tenses, voices: plan.voices, moods: plan.moods,
  forms: plan.forms, types: plan.types, count: plan.count,
});

const firstOpenDraft = structuredClone(state.draft);
const firstOpenPlan = planLine(draftPlan());

/**
 * The plan after one chip of a row is tapped on the first-open draft.
 *
 * Used by: the taps list below.
 */
function tapped(row, index) {
  state.draft = structuredClone(firstOpenDraft);
  const chips = chipsUnder(row.label);
  if (chips.length !== row.values.length) {
    throw new Error(`"${row.label}" has ${chips.length} chips, not ${row.values.length}`);
  }
  if (!chips[index].onclick) throw new Error(`"${row.label}" ${row.values[index]} can't be tapped`);
  chips[index].onclick();
  const plan = planLine(draftPlan());
  if (plan === firstOpenPlan) tally.unchanged += 1;
  return `{ "tap": ${J({ control: row.control, value: row.values[index] })}, "plan": ${plan} }`;
}

const tally = { unchanged: 0 };
const tapLines = ROWS.flatMap((row) => row.values.map((_, index) => tapped(row, index)));

const text = `{\n  "playableTypes": ${J(playableTypes())},\n  "firstOpen": ${firstOpenPlan},\n`
  + `  "taps": [\n    ${tapLines.join(',\n    ')}\n  ]\n}\n`;

console.error(`draft-plans.json  first open, and ${tapLines.length} taps (${tally.unchanged} change nothing)`);

if (process.argv.includes('--check')) {
  if (!existsSync(OUT_FILE) || readFileSync(OUT_FILE, 'utf8') !== text) {
    console.error(`STALE: ${OUT_FILE}\nRegenerate: node tools/dump-draft-plans.mjs`);
    process.exit(1);
  }
  console.error('up to date');
} else {
  writeFileSync(OUT_FILE, text);
}
