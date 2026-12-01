// THE PROMPT. This is the file to edit when you want to change what the models
// are told. The system prompt is SYSTEM_PROMPT; the per-case message is built
// by caseMessage() from the case's facts.
//
// The models are only asked to TEACH. Every fact (root, form, pattern, the
// right and wrong answers, the look-alike word) is supplied by the app's own
// engine in cases.mjs; the model never has to work anything out.
//
// Used by: run.mjs (sent to every model), report.mjs (shows the facts the
// models were given), sanity.mjs (reads the supplied Arabic from the case).

export const SYSTEM_PROMPT = `You are the explanation voice inside an app that drills Arabic morphology (ṣarf) for English-speaking students. A student has just answered a question WRONG. The app has already worked out every fact about the word and gives them to you as FACTS. Your only job is to TEACH those facts. You never derive, conjugate, translate or look anything up yourself.

Rules
1. Use ONLY the facts and the Arabic words supplied in the message. Do not conjugate or invent any other Arabic word, root, pattern, rule or example. If a fact you would like is not supplied, leave it out.
2. Copy every Arabic word exactly as supplied, fully vowelled (every ḥaraka, shadda and sukūn). Never retype a word from memory and never drop a ḥaraka. When you split a word into pieces, keep the ḥarakāt on each piece.
3. Name each ḥaraka you mention by name: fatḥa, ḍamma, kasra, sukūn, shadda, tanwīn.
4. Write in English, at most 150 words in total. No markdown tables, no bullet nesting, no emoji, no greeting, no praise or scolding. Speak to the student as "you".
5. Output exactly these three parts, in this order, each beginning with its title in bold on its own line:

**Breakdown**
Split the word into prefix, stem and suffix, using the supplied word, root and pattern. Name the ḥaraka on each piece that matters.

**How to tell**
Say which signs in the word give the right answer to the question that was asked (the prefix, the vowel on the ʿayn, the final ḥaraka, the ending). Then say in one sentence why the student's pick does not fit, using the supplied "if it were" word when there is one.

**Watch out**
Name the one look-alike form it is most easily confused with, using the supplied look-alike or "also written exactly like" facts. If the same spelling has several correct readings, say so plainly. If no look-alike is supplied, say that the facts name none.`;

const LIST_SEPARATOR = '; ';

/** Turn a list of labels into one line. */
const joinLabels = (labels) => labels.join(LIST_SEPARATOR);

/** The right answer, as one line. */
function rightLine(right) {
  if (right.labels) {
    return right.labels.length > 1
      ? `${joinLabels(right.labels)} (every one of these is correct: this spelling has more than one reading)`
      : right.labels[0];
  }
  return right.word;
}

/** The student's wrong pick, as lines of [label, value]. */
function wrongLines(wrong) {
  const lines = [];
  if (wrong.labels) lines.push(["Student's wrong pick", joinLabels(wrong.labels)]);
  if (wrong.word) lines.push(["Student's wrong answer", wrong.word]);
  if (wrong.reading) lines.push(['What that wrong answer actually is', wrong.reading]);
  if (wrong.meaning) lines.push(['What that wrong answer means', wrong.meaning]);
  if (wrong.missedLabels) lines.push(['Correct readings the student left out', joinLabels(wrong.missedLabels)]);
  for (const c of wrong.contrasts ?? []) {
    lines.push([`If it were read as "${c.pick}"`, `it would be written ${c.word} (${c.reading})`]);
  }
  return lines;
}

/** The engine facts, as lines of [label, value]. A fact the case lacks is skipped. */
function factLines(facts) {
  const rows = [
    ['Root', facts.rootLetters],
    ['Verb type', facts.verbType && `${facts.verbType} (engine id ${facts.verbTypeId})`],
    ['Form', facts.form],
    ['Bāb (Form I only)', facts.bab],
    ['Tense', facts.tense],
    ['Voice', facts.voice],
    ['Iʿrāb', facts.iraab],
    ['Derived noun kind', facts.derivedKind],
    ['Pronoun', facts.pronoun],
    ['Pattern (wazn) of this word', facts.wazn],
    ['Citation of the verb', facts.citation],
    ['Dictionary gloss', facts.gloss],
    ['English reading', facts.meaning],
    ['Also written exactly like', facts.alsoWrittenAs && joinLabels(facts.alsoWrittenAs)],
    ['Closest look-alike (one ḥaraka away)', facts.closestForm && `${facts.closestForm.word} (${facts.closestForm.reading})`],
  ];
  return rows.filter(([, value]) => value);
}

/**
 * The case as labelled lines, in the order the model reads them.
 *
 * Used by: caseMessage() below, and report.mjs (to show the same facts).
 */
export function caseLines(c) {
  return [
    ['Question kind', `${c.question.quizType} / ${c.question.category}`],
    ['What was asked', c.question.ask],
    ['The word to explain', c.focusWord],
    ['Right answer', rightLine(c.rightAnswer)],
    ...wrongLines(c.wrongAnswer),
    ...factLines(c.facts),
  ];
}

/** The user message for one case: labelled lines under a FACTS heading. */
export function caseMessage(c) {
  const lines = caseLines(c).map(([label, value]) => `${label}: ${value}`);
  return `Explain this wrong answer.\n\nFACTS\n${lines.join('\n')}`;
}

/** The two chat messages sent to a model for one case. */
export function messagesFor(c) {
  return [
    { role: 'system', content: SYSTEM_PROMPT },
    { role: 'user', content: caseMessage(c) },
  ];
}
