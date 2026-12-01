import test from 'node:test';
import assert from 'node:assert/strict';
import { buildCases } from '../cases.mjs';
import { SYSTEM_PROMPT, caseMessage, messagesFor, caseLines } from '../prompt.mjs';
import { costOf, priceFromListing, perMillion, formatUsd } from '../cost.mjs';
import { sanityFlags } from '../sanity.mjs';

const cases = buildCases();
const byId = (id) => cases.find((c) => c.id === id);

test('the system prompt asks for the three parts and teach-only', () => {
  for (const part of ['**Breakdown**', '**How to tell**', '**Watch out**', '150 words', 'ONLY']) {
    assert.ok(SYSTEM_PROMPT.includes(part), part);
  }
});

test('the user message holds the word, both answers and the facts', () => {
  const c = byId('mood-yansura');
  const msg = caseMessage(c);
  assert.ok(msg.includes(c.focusWord));
  assert.ok(msg.includes('Right answer: manṣūb'));
  assert.ok(msg.includes("Student's wrong pick: marfūʿ"));
  assert.ok(msg.includes('يَنْصُرُ'), 'the "if it were" word');
  for (const [label, value] of caseLines(c)) assert.ok(msg.includes(`${label}: ${value}`));
  assert.deepEqual(messagesFor(c).map((m) => m.role), ['system', 'user']);
});

test('a fact the case lacks is not mentioned', () => {
  const msg = caseMessage(byId('derivedpick-mustaghfir'));
  assert.ok(!msg.includes('Tense:'));
  assert.ok(!msg.includes('Pronoun:'));
});

test('cost: tokens times listed price', () => {
  const price = { promptPerToken: 0.000001, completionPerToken: 0.000003 };
  const { usd, missing } = costOf({ promptTokens: 1000, completionTokens: 200 }, price);
  assert.ok(Math.abs(usd - 0.0016) < 1e-12);
  assert.deepEqual(missing, []);
});

test('cost: a missing price or missing usage is missing, not zero', () => {
  const price = { promptPerToken: 0.000001, completionPerToken: 0.000003 };
  assert.deepEqual(costOf({ promptTokens: 10, completionTokens: 10 }, null), { usd: null, missing: ['price'] });
  assert.deepEqual(costOf(null, price), { usd: null, missing: ['promptTokens', 'completionTokens'] });
  assert.deepEqual(costOf({ promptTokens: 10, completionTokens: null }, price), { usd: null, missing: ['completionTokens'] });
  assert.equal(formatUsd(null), 'missing');
});

test('listing prices: zero is free, negative and absent are missing', () => {
  assert.deepEqual(priceFromListing({ pricing: { prompt: '0', completion: '0' } }), { promptPerToken: 0, completionPerToken: 0 });
  assert.equal(priceFromListing({ pricing: { prompt: '-1', completion: '-1' } }), null);
  assert.equal(priceFromListing({ pricing: { prompt: '0.000001' } }), null);
  assert.equal(priceFromListing({}), null);
  assert.equal(perMillion(0.00000009), 0.09);
});

test('sanity flags: right word, reordered marks, other vowels, invented words', () => {
  const c = byId('mood-yansura'); // يَنْصُرَ
  assert.equal(sanityFlags('The word يَنْصُرَ ends in fatḥa.', c).rightWord, 'exact');
  assert.equal(sanityFlags('The word يَنْصُرُ ends in ḍamma.', c).rightWord, 'different-vowels');
  assert.equal(sanityFlags('No Arabic here.', c).rightWord, 'absent');
  // The same word with the fatḥa and shadda on the tā' in the other order.
  const shadda = byId('form-qattala');
  assert.equal(sanityFlags(shadda.focusWord, shadda).rightWord, 'exact');
  const swapped = shadda.focusWord.replace(/ت([َّ]{2})/, (_, marks) => `ت${[...marks].reverse().join('')}`);
  assert.notEqual(swapped, shadda.focusWord);
  assert.equal(sanityFlags(swapped, shadda).rightWord, 'reordered');
  const flags = sanityFlags('The word يَنْصُرَ and also مَكْتَبَةُ appear; segment نْصُر is a piece.', c);
  assert.deepEqual(flags.unknownArabic, ['مَكْتَبَةُ']);
});
