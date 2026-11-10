// The results screen: score, breakdown, vocab recap and the missed-question
// review. Reads a finished QuizRun — every number here is counted from its
// answers rather than tracked as the quiz went along.

import { el } from '../ui/dom.js';
import { state } from '../ui/state.js';
import { endSession } from '../history/store.js';
import { basicSummary } from '../history/queries.js';
import { PARSE_AXES } from '../quiz/parse-axes.js';
import { QUESTION_RULES } from '../quiz/relevance.js';

/**
 * Category id → what the breakdown calls it, taken from the registries rather
 * than retyped. Both, because a parse card's buckets are AXES and every other
 * type's are question kinds (D-72).
 */
const LABELS = Object.fromEntries(
  [...PARSE_AXES, ...QUESTION_RULES].map((r) => [r.id, r.label]),
);

let app;
let onExit;
let onStartRun;

// `onStartRun` is injected rather than imported. Results needs to begin a new
// run for "same setup", and quiz.js needs to hand off to results when a run
// ends — importing each other would make that a cycle. The router owns starting
// a run, so both screens call up to it instead of across to each other.
export function initResultsScreen(root, exit, startRun) {
  app = root; onExit = exit; onStartRun = startRun;
}

export function renderResults() {
  const run = state.run;
  endSession();   // commit before the numbers are read back

  const { right, total } = run.score;
  const pct = total ? Math.round((right / total) * 100) : 0;

  app.innerHTML = '';
  app.append(el('<h1>Results</h1>'));
  app.append(el(`<div class="score-ring" style="--pct:${pct}"><b>${pct}%</b><span>${right} / ${total}</span></div>`));

  // BY QUESTION KIND — 🔒 D-49, and the one place the two denominators are both
  // on screen. The ring above counts CARDS; this counts the judgements inside
  // them, which for a parse card is one per axis (D-77). Without the fan-out
  // every identify quiz would report a single row reading "parse 1 / 5", which
  // is the score restated rather than a breakdown.
  //
  // It reads `answer.parts` rather than history rows for the same reason every
  // other number on this screen is counted from the run: a finished run is the
  // thing being summarised, and history has the identical shape when a stored
  // session is redisplayed (history/store.js rowsFor).
  const byCat = {};
  for (const a of run.answers) {
    // A judgement is the whole Answer, or one part of a parse card. Both carry
    // `{correct, axis}`; `axis` is null on the whole-card one.
    for (const j of a.parts ?? [a]) {
      const c = (byCat[j.axis ?? a.question.category] ??= { right: 0, total: 0 });
      c.total++;
      if (j.correct) c.right++;
    }
  }
  const breakdown = el('<div class="breakdown"></div>');
  for (const [cat, c] of Object.entries(byCat)) {
    breakdown.append(el(`<div class="row"><span>${LABELS[cat] ?? cat}</span><span>${c.right} / ${c.total}</span></div>`));
  }
  app.append(el('<div class="section-label">By question</div>'), breakdown);

  // The recap reads the embedded question, which is why a stored session could
  // reproduce this screen — the meaning is on the record, not only in memory.
  // CHOICE: each entry lists its word beside its meaning, as the design's recap does.
  const vocab = vocabularyOf(run.answers);
  if (vocab.length) {
    const list = el('<div class="review"></div>');
    for (const { word, meaning } of vocab) {
      list.append(el(`<div class="item vocab"><span class="ar" lang="ar">${word}</span> “${meaning}”</div>`));
    }
    app.append(el('<div class="section-label">Vocab from this quiz</div>'), list);
  }

  const missed = run.answers.filter((a) => !a.correct);
  if (missed.length) {
    const review = el('<div class="review"></div>');
    for (const m of missed) {
      review.append(el(`<div class="item">${m.question.feedback.explanation}</div>`));
    }
    app.append(el('<div class="section-label">Review</div>'), review);
  }

  const s = basicSummary();
  app.append(el(`<p class="fullwidth-note">Added to your streak · ${s.streak} day${s.streak === 1 ? '' : 's'} 🔥</p>`));
  app.append(el('<div class="spacer"></div>'));

  if (state.replay) {
    const again = el('<button class="btn primary">New round (same setup)</button>');
    again.onclick = () => onStartRun(state.replay());
    app.append(again);
  }
  const home = el('<button class="btn ghost">Back to home</button>');
  home.onclick = () => onExit();
  app.append(home);
}

/**
 * The word a question was about, as Results writes it. A question has no word
 * field: the word is on the card when the card shows it, and is the answer when
 * the card describes it — the right option, with its particle (لَمْ يُعَلِّمَا),
 * or the accepted spelling.
 *
 * Used by: vocabularyOf, below.
 */
export function wordOf(question) {
  const { prompt, response } = question;
  switch (prompt.kind) {
    case 'word':
    case 'derivedWord':
      return prompt.text;
    case 'spec':
      return response.accepted[0];
    case 'meaning':
    case 'derivedRequest': {
      const right = response.options.filter((o) => response.correct.includes(o.valueKey));
      if (right.length !== 1) {
        throw new Error(`a question that describes its word has one right option, not ${right.length}`);
      }
      return right[0].ar;
    }
    default:
      throw new Error(`no word for a ${prompt.kind} prompt`);
  }
}

/**
 * The session's vocabulary: one entry per root and written word, in the order
 * first asked, each beside its meaning. So each written word is listed once and
 * none is dropped: تَنْصُرُونَ (Form I) and تَسْتَنْصِرُونَ (Form X) are two
 * entries, تَنْصُرُ asked as she and again as you (m) is one. A word asked again
 * keeps its first place and takes the later meaning; a question with no meaning
 * is left out.
 *
 * Used by: renderResults, the smoke test.
 */
export function vocabularyOf(answers) {
  const vocab = new Map();
  for (const a of answers) {
    if (!a.question.feedback.meaning) continue;
    const word = wordOf(a.question);
    vocab.set(`${a.question.identity.rootKey} ${word}`, { word, meaning: a.question.feedback.meaning });
  }
  return [...vocab.values()];
}
