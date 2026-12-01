import test from 'node:test';
import assert from 'node:assert/strict';
import { buildCases } from '../cases.mjs';
import { escapeHtml, renderRich, buildReport } from '../report.mjs';
import { complete, loadKey, readUsage } from '../openrouter.mjs';
import { runEval } from '../runner.mjs';

const cases = buildCases().slice(0, 2);
const models = [{ id: 'vendor/good', note: '' }, { id: 'vendor/bad', note: '' }];

test('escapeHtml escapes the five characters', () => {
  assert.equal(escapeHtml(`<a href="x">&'</a>`), '&lt;a href=&quot;x&quot;&gt;&amp;&#39;&lt;/a&gt;');
});

test('model output cannot inject HTML; Arabic gets its own right-to-left span', () => {
  const html = renderRich('**Breakdown** <script>alert(1)</script> <img src=x onerror=1> يَنْصُرَ ends');
  assert.ok(!html.includes('<script'));
  assert.ok(!html.includes('<img'));
  assert.ok(html.includes('<strong>Breakdown</strong>'));
  assert.ok(html.includes('<bdi class="ar" dir="rtl">يَنْصُرَ</bdi>'));
});

test('a report with an answer, a failure and a hostile answer escapes all of it', async () => {
  const completeFn = async ({ model }) => (model === 'vendor/good'
    ? { ok: true, text: '**Breakdown** <script>x</script>', latencyMs: 1200, attempts: 1, usage: { promptTokens: 100, completionTokens: 50, totalTokens: 150, reportedCost: null }, finishReason: 'stop' }
    : { ok: false, error: 'HTTP 400: <b>nope</b>', latencyMs: 10, attempts: 1, usage: null, finishReason: null });
  const prices = new Map([['vendor/good', { promptPerToken: 1e-6, completionPerToken: 2e-6 }], ['vendor/bad', null]]);
  const results = await runEval({ cases, models, prices, key: 'k', completeFn, options: { concurrency: 2 } });
  const html = buildReport({ cases, models, results, meta: { timestamp: 'now', dryRun: false, maxTokens: 700, temperature: 0.2, prices } });
  assert.ok(!html.includes('<script>x'));
  assert.ok(html.includes('&lt;script&gt;x'));
  assert.ok(html.includes('&lt;b&gt;nope&lt;/b&gt;'));
  assert.ok(html.includes('$0.00020'), 'cost of 100 in + 50 out');
  assert.ok(html.includes('prefers-color-scheme: dark'));
  assert.ok(!/https?:\/\/[^"' )]*\.(css|js)/.test(html), 'no external assets');
});

const jsonResponse = (status, body, headers = {}) => new Response(JSON.stringify(body), { status, headers });
const ok = { choices: [{ message: { content: 'hello' }, finish_reason: 'stop' }], usage: { prompt_tokens: 5, completion_tokens: 2, total_tokens: 7 } };
const base = { key: 'sk-secret', model: 'm', messages: [], maxTokens: 10, sleep: async () => {} };

test('complete retries a 429 then succeeds, and reports usage', async () => {
  const replies = [jsonResponse(429, { error: { message: 'slow down', code: 429 } }), jsonResponse(200, ok)];
  const r = await complete({ ...base, fetchImpl: async () => replies.shift() });
  assert.equal(r.ok, true);
  assert.equal(r.attempts, 2);
  assert.deepEqual(r.usage, { promptTokens: 5, completionTokens: 2, totalTokens: 7, reportedCost: null });
});

test('complete does not retry a 400, gives up after repeated 500s, and never echoes the key', async () => {
  let calls = 0;
  const bad = await complete({ ...base, fetchImpl: async () => { calls++; return jsonResponse(400, { error: { message: 'bad sk-secret request' } }); } });
  assert.equal(calls, 1);
  assert.equal(bad.ok, false);
  assert.ok(!bad.error.includes('sk-secret'));
  calls = 0;
  const down = await complete({ ...base, retries: 2, fetchImpl: async () => { calls++; return jsonResponse(503, { error: { message: 'down' } }); } });
  assert.equal(calls, 3);
  assert.equal(down.ok, false);
  assert.match(down.error, /gave up after 3 attempts/);
});

test('complete times out a hung request and an empty reply is a failure', async () => {
  const hung = (url, init) => new Promise((_, reject) => init.signal.addEventListener('abort', () => reject(Object.assign(new Error('aborted'), { name: 'AbortError' }))));
  const t = await complete({ ...base, retries: 0, timeoutMs: 20, fetchImpl: hung });
  assert.equal(t.ok, false);
  assert.match(t.error, /timed out/);
  const empty = await complete({ ...base, fetchImpl: async () => jsonResponse(200, { choices: [{ message: { content: '' }, finish_reason: 'length' }] }) });
  assert.equal(empty.ok, false);
  assert.match(empty.error, /finish_reason: length/);
  assert.equal(readUsage({}), null);
});

test('loadKey reads the environment first, then a .env line, and never invents one', async () => {
  const { mkdtempSync, writeFileSync } = await import('node:fs');
  const { tmpdir } = await import('node:os');
  const { join } = await import('node:path');
  const dir = mkdtempSync(join(tmpdir(), 'explain-eval-'));
  const file = join(dir, '.env');
  writeFileSync(file, '# comment\nOPENROUTER_API_KEY="from-file"\n');
  assert.equal(loadKey({ OPENROUTER_API_KEY: 'from-env' }, file), 'from-env');
  assert.equal(loadKey({}, file), 'from-file');
  assert.equal(loadKey({}, join(dir, 'missing')), null);
  assert.equal(loadKey({ OPENROUTER_API_KEY: '  ' }, null), null);
});
