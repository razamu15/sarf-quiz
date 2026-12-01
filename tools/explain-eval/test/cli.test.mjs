import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readdirSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { main, parseArgs, modelListLines } from '../cli.mjs';

const noNetwork = async () => { throw new Error('the network must not be used'); };
const collect = () => { const lines = []; return { lines, log: (l) => lines.push(l), err: (l) => lines.push(l) }; };

test('the dry run writes a report and raw results without any network call', async () => {
  const outDir = mkdtempSync(join(tmpdir(), 'explain-eval-'));
  const out = collect();
  const code = await main(['--dry-run', '--cases', '3', '--out-dir', outDir], { fetchImpl: noNetwork, env: {}, ...out });
  assert.equal(code, 0);
  const files = readdirSync(outDir);
  assert.equal(files.filter((f) => /^report-.*\.html$/.test(f)).length, 1);
  assert.equal(files.filter((f) => /^results-.*\.json$/.test(f)).length, 1);
  const html = readFileSync(join(outDir, files.find((f) => f.endsWith('.html'))), 'utf8');
  assert.ok(html.includes('Dry run: no request was made.'));
  assert.equal((html.match(/<section class="case"/g) ?? []).length, 3);
  const raw = JSON.parse(readFileSync(join(outDir, files.find((f) => f.endsWith('.json'))), 'utf8'));
  assert.equal(raw.results.length, 3 * raw.models.length);
  assert.ok(raw.results.every((r) => r.status === 'dry-run' && r.cost.usd === null));
  // the first two prompts were printed
  assert.equal(out.lines.filter((l) => l.startsWith('--- SYSTEM ---')).length, 2);
});

test('with no key and no --dry-run it explains how to add one and exits non-zero', async () => {
  const out = collect();
  const dir = mkdtempSync(join(tmpdir(), 'explain-eval-'));
  const { copyFileSync } = await import('node:fs');
  copyFileSync(new URL('../models.json', import.meta.url), join(dir, 'models.json'));
  const code = await main([], { env: {}, fetchImpl: noNetwork, dir, ...out });
  assert.equal(code, 1);
  assert.match(out.lines.join('\n'), /OPENROUTER_API_KEY/);
  assert.match(out.lines.join('\n'), /\.env/);
});

test('a real run with a fake network records cost and never writes the key to disk', async () => {
  const outDir = mkdtempSync(join(tmpdir(), 'explain-eval-'));
  const out = collect();
  const secret = 'sk-or-SECRET-VALUE';
  const listing = { data: [{ id: 'vendor/model', pricing: { prompt: '0.000001', completion: '0.000002' } }] };
  const fetchImpl = async () => new Response(JSON.stringify(listing), { status: 200 });
  const completeFn = async () => ({ ok: true, text: '**Breakdown**', latencyMs: 5, attempts: 1, usage: { promptTokens: 10, completionTokens: 10, totalTokens: 20, reportedCost: null }, finishReason: 'stop' });
  const code = await main(['--cases', '2', '--models', 'vendor/model', '--out-dir', outDir], { env: { OPENROUTER_API_KEY: secret }, fetchImpl, completeFn, ...out });
  assert.equal(code, 0);
  for (const f of readdirSync(outDir)) assert.ok(!readFileSync(join(outDir, f), 'utf8').includes(secret), f);
  assert.ok(!out.lines.join('\n').includes(secret));
  const raw = JSON.parse(readFileSync(join(outDir, readdirSync(outDir).find((f) => f.endsWith('.json'))), 'utf8'));
  assert.ok(Math.abs(raw.results[0].cost.usd - 0.00003) < 1e-12);
});

test('argument parsing and the model list formatting', () => {
  assert.deepEqual(parseArgs(['--list-models', 'qwen']).filter, 'qwen');
  assert.equal(parseArgs(['--list-models', '--dry-run']).dryRun, true);
  assert.deepEqual(parseArgs(['--models', 'a/b, c/d']).models, ['a/b', 'c/d']);
  assert.throws(() => parseArgs(['--cases', '0']));
  assert.throws(() => parseArgs(['--nope']));
  const lines = modelListLines([
    { id: 'b/two', context_length: 8000, architecture: { output_modalities: ['text'] }, pricing: { prompt: '0.0000005', completion: '0.000001' } },
    { id: 'a/one', context_length: 4000, architecture: { output_modalities: ['text'] }, pricing: { prompt: '-1', completion: '-1' } },
    { id: 'img/gen', architecture: { output_modalities: ['image'] }, pricing: { prompt: '0', completion: '0' } },
  ], '');
  assert.equal(lines.length, 4);
  assert.match(lines[1], /^a\/one .*varies/);
  assert.match(lines[2], /0\.500\s+1\.000$/);
});
