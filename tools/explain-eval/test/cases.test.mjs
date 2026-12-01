import test from 'node:test';
import assert from 'node:assert/strict';
import { buildCases } from '../cases.mjs';

const cases = buildCases();

test('there are 20 cases with unique ids, and building twice gives the same cases', () => {
  assert.equal(cases.length, 20);
  assert.equal(new Set(cases.map((c) => c.id)).size, 20);
  assert.deepEqual(buildCases(), cases);
});

test('every case carries the required facts', () => {
  for (const c of cases) {
    assert.ok(c.question.quizType && c.question.category && c.question.ask, `${c.id}: question`);
    assert.match(c.focusWord, /[ء-ي]/, `${c.id}: focus word is Arabic`);
    assert.equal(c.focusWord, c.focusWord.normalize('NFC'), `${c.id}: NFC`);
    assert.ok(c.rightAnswer.word || c.rightAnswer.labels?.length, `${c.id}: right answer`);
    assert.ok(c.wrongAnswer.word || c.wrongAnswer.labels?.length, `${c.id}: wrong answer`);
    for (const key of ['rootLetters', 'verbType', 'form', 'citation', 'gloss', 'meaning', 'wazn']) {
      assert.ok(c.facts[key], `${c.id}: facts.${key}`);
    }
  }
});

test('a wrong answer is never the right answer', () => {
  for (const c of cases) {
    if (c.wrongAnswer.word) assert.notEqual(c.wrongAnswer.word, c.rightAnswer.word, c.id);
    if (c.wrongAnswer.labels && c.rightAnswer.labels) {
      assert.notDeepEqual([...c.wrongAnswer.labels].sort(), [...c.rightAnswer.labels].sort(), c.id);
    }
  }
});

test('typed-answer cases are one ḥaraka off', () => {
  const typed = cases.filter((c) => c.question.category === 'produce');
  assert.ok(typed.length >= 5);
  for (const c of typed) {
    const a = [...c.rightAnswer.word];
    const b = [...c.wrongAnswer.word];
    assert.equal(a.length, b.length, c.id);
    assert.equal(a.filter((ch, i) => ch !== b[i]).length, 1, c.id);
  }
});

test('the set covers the five verb types, the tenses, moods, voices and kinds', () => {
  const facts = cases.map((c) => c.facts);
  const types = new Set(facts.map((f) => f.verbTypeId.split('_')[0]));
  for (const t of ['salim', 'mudaaf', 'mithal', 'ajwaf', 'naqis']) assert.ok(types.has(t), t);
  const has = (key, text) => facts.some((f) => f[key]?.includes(text));
  for (const t of ['māḍī', 'muḍāriʿ', 'amr']) assert.ok(has('tense', t), t);
  for (const m of ['marfūʿ', 'manṣūb', 'majzūm']) assert.ok(has('iraab', m), m);
  for (const v of ['maʿrūf', 'majhūl']) assert.ok(has('voice', v), v);
  const mazeedForms = new Set(facts.map((f) => f.form).filter((f) => !f.startsWith('Form I (')));
  assert.ok(mazeedForms.size >= 5, 'several mazīd forms');
  const categories = new Set(cases.map((c) => c.question.category));
  for (const k of ['parse', 'produce', 'derivedPick', 'derivedKind', 'derivedForm', 'fromMeaning']) {
    assert.ok(categories.has(k), k);
  }
  assert.ok(cases.some((c) => c.facts.alsoWrittenAs), 'an ambiguous spelling');
});
